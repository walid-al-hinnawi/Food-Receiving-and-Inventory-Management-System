package com.foodinventory;

import com.foodinventory.inventory.InventoryAdjustmentRequest;
import com.foodinventory.inventory.InventoryIssueRequest;
import com.foodinventory.inventory.InventoryOperationException;
import com.foodinventory.inventory.InventoryService;
import com.foodinventory.inventory.InventoryTransferRequest;
import com.foodinventory.inventory.Warehouse;
import com.foodinventory.inventory.WarehouseRepository;
import com.foodinventory.product.Product;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.product.ProductRequest;
import com.foodinventory.product.ProductService;
import com.foodinventory.catalog.CatalogConflictException;
import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest(properties = "app.inventory.allow-negative-stock=false")
class InventoryIntegrationTests {

	@Autowired
	private InventoryService inventoryService;

	@Autowired
	private WarehouseRepository warehouseRepository;

	@Autowired
	private ProductRepository productRepository;

	@Autowired
	private ProductService productService;

	@Autowired
	private UserRepository userRepository;

	private Warehouse source;
	private Warehouse destination;
	private Product product;
	private User actor;

	@BeforeEach
	void setUp() {
		String suffix = UUID.randomUUID().toString();
		source = warehouseRepository.saveAndFlush(new Warehouse("Inventory source " + suffix));
		destination = warehouseRepository.saveAndFlush(new Warehouse("Inventory destination " + suffix));
		product = new Product();
		product.setCode("INV-" + suffix.substring(0, 8).toUpperCase());
		product.setName("Inventory test product");
		product.setDefaultMeasurementUnit(MeasurementUnit.KG);
		product = productRepository.saveAndFlush(product);
		actor = new User();
		actor.setEmail("inventory-" + suffix + "@example.test");
		actor.setDisplayName("Inventory test user");
		actor = userRepository.saveAndFlush(actor);
	}

	@Test
	void adjustsIssuesAndTransfersAtomically() {
		inventoryService.adjust(new InventoryAdjustmentRequest(
				source.getId(), product.getId(), com.foodinventory.inventory.AdjustmentDirection.INCREASE,
				new BigDecimal("10.000"), "opening count"), actor.getId());
		inventoryService.issue(new InventoryIssueRequest(
				source.getId(), product.getId(), new BigDecimal("2.500"), "kitchen use"), actor.getId());
		var transfer = inventoryService.transfer(new InventoryTransferRequest(
				source.getId(), destination.getId(), product.getId(),
				new BigDecimal("3.000"), "restock"), actor.getId());

		assertThat(transfer).hasSize(2);
		assertThat(balance(source.getId())).isEqualByComparingTo("4.500");
		assertThat(balance(destination.getId())).isEqualByComparingTo("3.000");
		assertThat(transfer).extracting("type")
				.containsExactlyInAnyOrder(
						com.foodinventory.inventory.InventoryMovementType.TRANSFER_IN,
						com.foodinventory.inventory.InventoryMovementType.TRANSFER_OUT);
	}

	@Test
	void concurrentIssuesCannotOverdrawStock() throws Exception {
		inventoryService.adjust(new InventoryAdjustmentRequest(
				source.getId(), product.getId(), com.foodinventory.inventory.AdjustmentDirection.INCREASE,
				new BigDecimal("5.000"), "opening count"), actor.getId());
		var executor = Executors.newFixedThreadPool(10);
		try {
			List<Callable<Boolean>> attempts = new ArrayList<>();
			for (int i = 0; i < 10; i++) {
				attempts.add(() -> {
					try {
						inventoryService.issue(new InventoryIssueRequest(
								source.getId(), product.getId(), BigDecimal.ONE, "concurrent issue"), actor.getId());
						return true;
					} catch (InventoryOperationException expected) {
						return false;
					}
				});
			}
			long successfulIssues = executor.invokeAll(attempts).stream()
					.filter(future -> {
						try {
							return future.get();
						} catch (Exception exception) {
							throw new AssertionError(exception);
						}
					})
					.count();

			assertThat(successfulIssues).isEqualTo(5);
			assertThat(balance(source.getId())).isEqualByComparingTo(BigDecimal.ZERO);
		} finally {
			executor.shutdownNow();
		}
	}

	@Test
	void productUnitCannotChangeAfterStockHasBeenRecorded() {
		inventoryService.adjust(new InventoryAdjustmentRequest(
				source.getId(), product.getId(), com.foodinventory.inventory.AdjustmentDirection.INCREASE,
				BigDecimal.ONE, "opening count"), actor.getId());

		assertThatThrownBy(() -> productService.update(product.getId(),
				new ProductRequest(product.getCode(), product.getName(), null, MeasurementUnit.TON, null),
				actor.getId()))
				.isInstanceOf(CatalogConflictException.class);
	}

	private BigDecimal balance(UUID warehouseId) {
		return inventoryService.balances(warehouseId).stream()
				.filter(item -> item.productId().equals(product.getId()))
				.findFirst()
				.orElseThrow()
				.onHand();
	}
}
