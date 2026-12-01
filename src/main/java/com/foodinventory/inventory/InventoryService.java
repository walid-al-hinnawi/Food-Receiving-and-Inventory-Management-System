package com.foodinventory.inventory;

import com.foodinventory.product.Product;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.receiving.GoodsReceipt;
import com.foodinventory.receiving.GoodsReceiptItem;
import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class InventoryService {

	private final WarehouseRepository warehouseRepository;
	private final WarehouseBalanceRepository balanceRepository;
	private final InventoryMovementRepository movementRepository;
	private final ProductRepository productRepository;
	private final UserRepository userRepository;
	private final boolean allowNegativeStock;

	public InventoryService(
			WarehouseRepository warehouseRepository,
			WarehouseBalanceRepository balanceRepository,
			InventoryMovementRepository movementRepository,
			ProductRepository productRepository,
			UserRepository userRepository,
			@Value("${app.inventory.allow-negative-stock:false}") boolean allowNegativeStock) {
		this.warehouseRepository = warehouseRepository;
		this.balanceRepository = balanceRepository;
		this.movementRepository = movementRepository;
		this.productRepository = productRepository;
		this.userRepository = userRepository;
		this.allowNegativeStock = allowNegativeStock;
	}

	@Transactional(readOnly = true)
	public List<WarehouseResponse> warehouses() {
		return warehouseRepository.findAllByOrderByNameAsc().stream()
				.map(WarehouseResponse::from).toList();
	}

	@Transactional
	public WarehouseResponse createWarehouse(WarehouseRequest request) {
		String name = request.name().trim();
		if (warehouseRepository.existsByNameIgnoreCase(name)) {
			throw new InventoryOperationException("A warehouse with this name already exists.");
		}
		return WarehouseResponse.from(warehouseRepository.saveAndFlush(new Warehouse(name)));
	}

	@Transactional(readOnly = true)
	public List<InventoryBalanceResponse> balances(UUID warehouseId) {
		if (warehouseId == null) {
			return balanceRepository.findAllByOrderByWarehouseNameAscProductNameAsc().stream()
					.map(InventoryBalanceResponse::from).toList();
		}
		return balanceRepository.findAllByWarehouseIdOrderByProductName(warehouseId).stream()
				.map(InventoryBalanceResponse::from).toList();
	}

	@Transactional(readOnly = true)
	public List<InventoryMovementResponse> movements(UUID warehouseId) {
		List<InventoryMovement> movements = warehouseId == null
				? movementRepository.findTop200ByOrderByCreatedAtDescIdDesc()
				: movementRepository.findTop200ByWarehouseIdOrderByCreatedAtDescIdDesc(warehouseId);
		return movements.stream().map(InventoryMovementResponse::from).toList();
	}

	@Transactional
	public InventoryMovementResponse issue(InventoryIssueRequest request, UUID actorId) {
		Warehouse warehouse = lockActiveWarehouse(request.warehouseId());
		Product product = activeProduct(request.productId());
		BigDecimal quantity = amount(request.quantity());
		User actor = activeUser(actorId);
		WarehouseBalance balance = lockBalance(warehouse, product);
		BigDecimal before = balance.getOnHand();
		BigDecimal after = before.subtract(quantity);
		requireAllowedStock(after);
		balance.setOnHand(after);
		InventoryMovement movement = new InventoryMovement(warehouse, null, product, null, null, actor,
				InventoryMovementType.ISSUE, quantity, before, after, normalize(request.reason()));
		balanceRepository.save(balance);
		return InventoryMovementResponse.from(movementRepository.saveAndFlush(movement));
	}

	@Transactional
	public InventoryMovementResponse adjust(InventoryAdjustmentRequest request, UUID actorId) {
		Warehouse warehouse = lockActiveWarehouse(request.warehouseId());
		Product product = activeProduct(request.productId());
		BigDecimal quantity = amount(request.quantity());
		User actor = activeUser(actorId);
		WarehouseBalance balance = lockBalance(warehouse, product);
		BigDecimal before = balance.getOnHand();
		BigDecimal delta = request.direction() == AdjustmentDirection.INCREASE ? quantity : quantity.negate();
		BigDecimal after = before.add(delta);
		requireAllowedStock(after);
		balance.setOnHand(after);
		InventoryMovement movement = new InventoryMovement(warehouse, null, product, null, null, actor,
				InventoryMovementType.ADJUSTMENT, delta, before, after, normalize(request.reason()));
		balanceRepository.save(balance);
		return InventoryMovementResponse.from(movementRepository.saveAndFlush(movement));
	}

	@Transactional
	public List<InventoryMovementResponse> transfer(InventoryTransferRequest request, UUID actorId) {
		if (request.sourceWarehouseId().equals(request.targetWarehouseId())) {
			throw new InventoryOperationException("Source and destination warehouses must be different.");
		}
		List<UUID> lockOrder = new ArrayList<>(List.of(request.sourceWarehouseId(), request.targetWarehouseId()));
		lockOrder.sort(Comparator.comparing(UUID::toString));
		List<Warehouse> lockedWarehouses = lockOrder.stream().map(this::lockActiveWarehouse).toList();
		Warehouse source = lockedWarehouses.stream()
				.filter(warehouse -> warehouse.getId().equals(request.sourceWarehouseId())).findFirst().orElseThrow();
		Warehouse target = lockedWarehouses.stream()
				.filter(warehouse -> warehouse.getId().equals(request.targetWarehouseId())).findFirst().orElseThrow();
		Product product = activeProduct(request.productId());
		BigDecimal quantity = amount(request.quantity());
		User actor = activeUser(actorId);
		WarehouseBalance sourceBalance = lockBalance(source, product);
		WarehouseBalance targetBalance = lockBalance(target, product);
		BigDecimal sourceBefore = sourceBalance.getOnHand();
		BigDecimal sourceAfter = sourceBefore.subtract(quantity);
		requireAllowedStock(sourceAfter);
		BigDecimal targetBefore = targetBalance.getOnHand();
		BigDecimal targetAfter = targetBefore.add(quantity);
		sourceBalance.setOnHand(sourceAfter);
		targetBalance.setOnHand(targetAfter);
		String reason = normalize(request.reason());
		balanceRepository.saveAll(List.of(sourceBalance, targetBalance));
		InventoryMovement out = new InventoryMovement(source, target, product, null, null, actor,
				InventoryMovementType.TRANSFER_OUT, quantity, sourceBefore, sourceAfter, reason);
		InventoryMovement in = new InventoryMovement(target, source, product, null, null, actor,
				InventoryMovementType.TRANSFER_IN, quantity, targetBefore, targetAfter, reason);
		return movementRepository.saveAllAndFlush(List.of(out, in)).stream()
				.map(InventoryMovementResponse::from).toList();
	}

	@Transactional
	public void recordApprovedReceipt(GoodsReceipt receipt, UUID actorId) {
		if (movementRepository.existsByReceiptId(receipt.getId())) {
			return;
		}
		Warehouse warehouse = warehouseRepository.findFirstByDefaultWarehouseTrue()
				.map(item -> warehouseRepository.findByIdForUpdate(item.getId()).orElseThrow(WarehouseNotFoundException::new))
				.orElseThrow(() -> new IllegalStateException("The default warehouse has not been initialized."));
		if (!warehouse.isActive()) {
			throw new InventoryOperationException("The default warehouse is inactive.");
		}
		User actor = activeUser(actorId);
		List<GoodsReceiptItem> items = receipt.getItems().stream()
				.sorted(Comparator.comparing(item -> item.getProduct().getId().toString())).toList();
		for (GoodsReceiptItem item : items) {
			Product product = productRepository.findByIdForUpdate(item.getProduct().getId())
					.orElseThrow(() -> new InventoryOperationException("Receipt product no longer exists."));
			BigDecimal quantity = convert(item.getWeight(), item.getMeasurementUnit(),
					product.getDefaultMeasurementUnit());
			WarehouseBalance balance = lockBalance(warehouse, product);
			BigDecimal before = balance.getOnHand();
			BigDecimal after = before.add(quantity);
			balance.setOnHand(after);
			balanceRepository.save(balance);
			movementRepository.save(new InventoryMovement(warehouse, null, product, receipt, item, actor,
					InventoryMovementType.RECEIPT, quantity, before, after, "Approved goods receipt"));
		}
		movementRepository.flush();
	}

	private Warehouse lockActiveWarehouse(UUID id) {
		Warehouse warehouse = warehouseRepository.findByIdForUpdate(id)
				.orElseThrow(WarehouseNotFoundException::new);
		if (!warehouse.isActive()) {
			throw new InventoryOperationException("Inactive warehouses cannot be used for inventory operations.");
		}
		return warehouse;
	}

	private Product activeProduct(UUID id) {
		return productRepository.findByIdForUpdate(id)
				.filter(Product::isActive)
				.orElseThrow(() -> new InventoryOperationException("Product does not exist or is inactive."));
	}

	private User activeUser(UUID id) {
		return userRepository.findById(id)
				.filter(User::isActive)
				.orElseThrow(() -> new InventoryOperationException("Authenticated user is no longer active."));
	}

	private WarehouseBalance lockBalance(Warehouse warehouse, Product product) {
		return balanceRepository.findForUpdate(warehouse.getId(), product.getId())
				.orElseGet(() -> balanceRepository.saveAndFlush(new WarehouseBalance(warehouse, product)));
	}

	private void requireAllowedStock(BigDecimal balance) {
		if (!allowNegativeStock && balance.signum() < 0) {
			throw new InventoryOperationException("The operation would result in negative stock.");
		}
	}

	private BigDecimal amount(BigDecimal amount) {
		if (amount == null || amount.signum() <= 0 || amount.scale() > 3) {
			throw new InventoryOperationException("Quantity must be positive and have at most 3 decimal places.");
		}
		return amount.setScale(3, RoundingMode.UNNECESSARY);
	}

	private BigDecimal convert(BigDecimal quantity, MeasurementUnit from, MeasurementUnit to) {
		if (from == to) {
			return amount(quantity);
		}
		if (from == MeasurementUnit.PIECE || from == MeasurementUnit.LITER
				|| to == MeasurementUnit.PIECE || to == MeasurementUnit.LITER) {
			throw new InventoryOperationException("Receipt and product units are not compatible.");
		}
		BigDecimal inGrams = switch (from) {
			case TON -> quantity.multiply(BigDecimal.valueOf(1_000_000));
			case KG -> quantity.multiply(BigDecimal.valueOf(1_000));
			case GRAM -> quantity;
			default -> throw new IllegalStateException("Unexpected unit.");
		};
		BigDecimal converted = switch (to) {
			case TON -> inGrams.divide(BigDecimal.valueOf(1_000_000), 3, RoundingMode.HALF_UP);
			case KG -> inGrams.divide(BigDecimal.valueOf(1_000), 3, RoundingMode.HALF_UP);
			case GRAM -> inGrams.setScale(3, RoundingMode.HALF_UP);
			default -> throw new InventoryOperationException("Receipt and product units are not compatible.");
		};
		return amount(converted);
	}

	private String normalize(String value) {
		return value == null || value.isBlank() ? null : value.trim();
	}
}
