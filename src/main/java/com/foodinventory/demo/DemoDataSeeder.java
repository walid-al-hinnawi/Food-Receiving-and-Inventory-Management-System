package com.foodinventory.demo;

import com.foodinventory.product.ProductRepository;
import com.foodinventory.product.ProductRequest;
import com.foodinventory.product.ProductResponse;
import com.foodinventory.product.ProductService;
import com.foodinventory.receiving.GoodsReceiptRepository;
import com.foodinventory.receiving.GoodsReceiptRequest;
import com.foodinventory.receiving.GoodsReceiptResponse;
import com.foodinventory.receiving.GoodsReceiptService;
import com.foodinventory.receiving.InspectionRequest;
import com.foodinventory.receiving.ItemInspectionStatus;
import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.receiving.QualityInspectionService;
import com.foodinventory.receiving.QualityVerificationResult;
import com.foodinventory.receiving.QuantityVerificationResult;
import com.foodinventory.receiving.ReceiptItemRequest;
import com.foodinventory.receiving.ReceiptStatus;
import com.foodinventory.supplier.SupplierRepository;
import com.foodinventory.supplier.SupplierRequest;
import com.foodinventory.supplier.SupplierResponse;
import com.foodinventory.supplier.SupplierService;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class DemoDataSeeder {

	private static final Logger logger = LoggerFactory.getLogger(DemoDataSeeder.class);
	private static final String SENTINEL_PRODUCT_CODE = "DEMO-RICE-001";
	private static final List<DemoProduct> PRODUCTS = List.of(
			new DemoProduct("DEMO-RICE-001", "Long Grain Rice", "Dry Goods",
					MeasurementUnit.KG, "Long-grain white rice for food service."),
			new DemoProduct("DEMO-WHEAT-002", "Whole Wheat", "Grains",
					MeasurementUnit.KG, "Clean whole wheat grain."),
			new DemoProduct("DEMO-FLOUR-003", "All-Purpose Flour", "Baking",
					MeasurementUnit.KG, "Unbleached all-purpose wheat flour."),
			new DemoProduct("DEMO-SUGAR-004", "Granulated Sugar", "Dry Goods",
					MeasurementUnit.KG, "Refined granulated sugar."),
			new DemoProduct("DEMO-OIL-005", "Cooking Oil", "Oils",
					MeasurementUnit.LITER, "Refined vegetable cooking oil."),
			new DemoProduct("DEMO-LENTIL-006", "Red Lentils", "Pulses",
					MeasurementUnit.KG, "Sorted red lentils."),
			new DemoProduct("DEMO-CHICKPEA-007", "Chickpeas", "Pulses",
					MeasurementUnit.KG, "Dried whole chickpeas."),
			new DemoProduct("DEMO-BEAN-008", "White Beans", "Pulses",
					MeasurementUnit.KG, "Dried white beans."),
			new DemoProduct("DEMO-PASTA-009", "Penne Pasta", "Dry Goods",
					MeasurementUnit.KG, "Durum wheat penne pasta."),
			new DemoProduct("DEMO-SALT-010", "Fine Table Salt", "Seasonings",
					MeasurementUnit.KG, "Food-grade refined salt."),
			new DemoProduct("DEMO-MILK-011", "Milk Powder", "Dairy",
					MeasurementUnit.KG, "Full-cream milk powder."),
			new DemoProduct("DEMO-TOMATO-012", "Tomato Paste", "Canned Goods",
					MeasurementUnit.KG, "Concentrated canned tomato paste."),
			new DemoProduct("DEMO-TEA-013", "Black Tea", "Beverages",
					MeasurementUnit.KG, "Loose-leaf black tea."),
			new DemoProduct("DEMO-COFFEE-014", "Ground Coffee", "Beverages",
					MeasurementUnit.KG, "Medium-roast ground coffee."),
			new DemoProduct("DEMO-DATES-015", "Pitted Dates", "Produce",
					MeasurementUnit.KG, "Pitted dried dates."),
			new DemoProduct("DEMO-CORN-016", "Yellow Corn", "Grains",
					MeasurementUnit.KG, "Dried yellow corn kernels."),
			new DemoProduct("DEMO-POTATO-017", "Potatoes", "Produce",
					MeasurementUnit.KG, "Fresh washed potatoes."),
			new DemoProduct("DEMO-ONION-018", "Onions", "Produce",
					MeasurementUnit.KG, "Fresh yellow onions."),
			new DemoProduct("DEMO-CHICKEN-019", "Frozen Chicken", "Frozen Foods",
					MeasurementUnit.KG, "Frozen whole chicken, food-service grade."),
			new DemoProduct("DEMO-CANNED-020", "Canned Beans", "Canned Goods",
					MeasurementUnit.KG, "Canned beans in water."),
			new DemoProduct("DEMO-OLIVE-021", "Olive Oil", "Oils",
					MeasurementUnit.LITER, "Extra virgin olive oil."),
			new DemoProduct("DEMO-PEAS-022", "Frozen Peas", "Frozen Foods",
					MeasurementUnit.KG, "Frozen green peas."),
			new DemoProduct("DEMO-OATS-023", "Rolled Oats", "Grains",
					MeasurementUnit.KG, "Whole-grain rolled oats."),
			new DemoProduct("DEMO-BULGUR-024", "Bulgur Wheat", "Grains",
					MeasurementUnit.KG, "Coarse cracked bulgur wheat."));
	private static final List<DemoSupplier> SUPPLIERS = List.of(
			new DemoSupplier("Northfield Food Supply", "Maya Haddad", "555-0101",
					"orders@northfield.example.test", "18 Market Road, Cedar District"),
			new DemoSupplier("Harvest Gate Trading", "Omar Nasser", "555-0102",
					"sales@harvestgate.example.test", "42 Mill Street, River Quarter"),
			new DemoSupplier("Green Valley Produce", "Lina Faris", "555-0103",
					"contact@greenvalley.example.test", "7 Orchard Lane, West Market"),
			new DemoSupplier("PantryPro Wholesale", "Samir Khalil", "555-0104",
					"service@pantrypro.example.test", "93 Depot Avenue, Central Ward"),
			new DemoSupplier("Blue Harbor Foods", "Nadia Saleh", "555-0105",
					"orders@blueharbor.example.test", "25 Harbor Road, East Wharf"),
			new DemoSupplier("Cedar Ridge Grains", "Tariq Mansour", "555-0106",
					"sales@cedarridge.example.test", "61 Grain Road, North Estate"),
			new DemoSupplier("Fresh Route Distribution", "Rana Younis", "555-0107",
					"hello@freshroute.example.test", "12 Logistics Park, South Gate"),
			new DemoSupplier("Frostline Provisions", "Karim Darwish", "555-0108",
					"orders@frostline.example.test", "5 Cold Store Way, Industrial Zone"));
	private static final List<ReceiptStatus> RECEIPT_STATUSES = List.of(
			ReceiptStatus.APPROVED, ReceiptStatus.APPROVED, ReceiptStatus.APPROVED, ReceiptStatus.APPROVED,
			ReceiptStatus.APPROVED, ReceiptStatus.APPROVED, ReceiptStatus.APPROVED, ReceiptStatus.APPROVED,
			ReceiptStatus.APPROVED, ReceiptStatus.APPROVED,
			ReceiptStatus.REJECTED, ReceiptStatus.REJECTED, ReceiptStatus.REJECTED, ReceiptStatus.REJECTED,
			ReceiptStatus.REJECTED,
			ReceiptStatus.PENDING_INSPECTION, ReceiptStatus.PENDING_INSPECTION,
			ReceiptStatus.PENDING_INSPECTION, ReceiptStatus.PENDING_INSPECTION,
			ReceiptStatus.DRAFT, ReceiptStatus.DRAFT, ReceiptStatus.DRAFT,
			ReceiptStatus.DRAFT, ReceiptStatus.DRAFT);

	private final ProductRepository productRepository;
	private final SupplierRepository supplierRepository;
	private final GoodsReceiptRepository goodsReceiptRepository;
	private final UserRepository userRepository;
	private final ProductService productService;
	private final SupplierService supplierService;
	private final GoodsReceiptService goodsReceiptService;
	private final QualityInspectionService qualityInspectionService;

	public DemoDataSeeder(
			ProductRepository productRepository,
			SupplierRepository supplierRepository,
			GoodsReceiptRepository goodsReceiptRepository,
			UserRepository userRepository,
			ProductService productService,
			SupplierService supplierService,
			GoodsReceiptService goodsReceiptService,
			QualityInspectionService qualityInspectionService) {
		this.productRepository = productRepository;
		this.supplierRepository = supplierRepository;
		this.goodsReceiptRepository = goodsReceiptRepository;
		this.userRepository = userRepository;
		this.productService = productService;
		this.supplierService = supplierService;
		this.goodsReceiptService = goodsReceiptService;
		this.qualityInspectionService = qualityInspectionService;
	}

	@Transactional
	public void seedIfEmpty() {
		if (productRepository.existsByCodeIgnoreCase(SENTINEL_PRODUCT_CODE)) {
			logger.info("Demo data is already initialized; no records were changed.");
			return;
		}
		if (productRepository.count() > 0
				|| supplierRepository.count() > 0
				|| goodsReceiptRepository.count() > 0) {
			logger.warn("Demo data initialization skipped because business records already exist.");
			return;
		}

		List<UUID> employeeIds = userRepository.findAll().stream()
				.filter(User::isActive)
				.sorted(Comparator.comparing(User::getDisplayName).thenComparing(User::getEmail))
				.map(User::getId)
				.toList();
		if (employeeIds.isEmpty()) {
			logger.warn("Demo data initialization skipped because no active user exists.");
			return;
		}

		List<UUID> productIds = createProducts(employeeIds.get(0));
		List<UUID> supplierIds = createSuppliers(employeeIds.get(0));
		createReceipts(employeeIds, productIds, supplierIds);
		logger.info("Initialized demo data: {} products, {} suppliers, {} receipts.",
				PRODUCTS.size(), SUPPLIERS.size(), RECEIPT_STATUSES.size());
	}

	private List<UUID> createProducts(UUID actorId) {
		List<UUID> ids = new ArrayList<>(PRODUCTS.size());
		for (DemoProduct product : PRODUCTS) {
			ProductResponse created = productService.create(
					new ProductRequest(product.code(), product.name(), product.description(),
							product.unit(), product.category()),
					actorId);
			ids.add(created.id());
		}
		return ids;
	}

	private List<UUID> createSuppliers(UUID actorId) {
		List<UUID> ids = new ArrayList<>(SUPPLIERS.size());
		for (DemoSupplier supplier : SUPPLIERS) {
			SupplierResponse created = supplierService.create(
					new SupplierRequest(supplier.name(), supplier.contactName(), supplier.phone(),
							supplier.address(), supplier.email(), "Fictional demo supplier."),
					actorId);
			ids.add(created.id());
		}
		return ids;
	}

	private void createReceipts(List<UUID> employeeIds, List<UUID> productIds, List<UUID> supplierIds) {
		for (int index = 0; index < RECEIPT_STATUSES.size(); index++) {
			ReceiptStatus intendedStatus = RECEIPT_STATUSES.get(index);
			UUID employeeId = employeeIds.get(index % employeeIds.size());
			int firstProduct = (index * 2) % productIds.size();
			int secondProduct = (firstProduct + 5) % productIds.size();
			GoodsReceiptResponse receipt = goodsReceiptService.create(
					new GoodsReceiptRequest(
							LocalDate.now().minusDays(index * 7L),
							supplierIds.get(index % supplierIds.size()),
							"Fictional demo delivery.",
							List.of(
									receiptItem(firstProduct, productIds),
									receiptItem(secondProduct, productIds))),
					employeeId);

			if (intendedStatus == ReceiptStatus.DRAFT) {
				continue;
			}
			goodsReceiptService.submit(receipt.id(), employeeId, true);

			if (intendedStatus == ReceiptStatus.PENDING_INSPECTION) {
				recordPendingInspections(receipt, index, employeeId);
				continue;
			}

			boolean rejected = intendedStatus == ReceiptStatus.REJECTED;
			for (int itemIndex = 0; itemIndex < receipt.items().size(); itemIndex++) {
				boolean failed = rejected && itemIndex == 0;
				qualityInspectionService.record(
						receipt.items().get(itemIndex).id(),
						new InspectionRequest(
								failed ? QuantityVerificationResult.INCORRECT : QuantityVerificationResult.CORRECT,
								failed ? QualityVerificationResult.UNACCEPTABLE : QualityVerificationResult.ACCEPTABLE,
								failed ? "Demo inspection: delivery did not meet acceptance criteria."
										: "Demo inspection: delivery meets acceptance criteria."),
						employeeId);
			}

			if (rejected) {
				goodsReceiptService.reject(
						receipt.id(), employeeId, "Demo rejection due to a failed item inspection.");
			} else {
				goodsReceiptService.approve(receipt.id(), employeeId);
			}
		}
	}

	private void recordPendingInspections(GoodsReceiptResponse receipt, int receiptIndex, UUID inspectorId) {
		if (receiptIndex % 2 == 0) {
			qualityInspectionService.record(
					receipt.items().get(0).id(),
					new InspectionRequest(
							QuantityVerificationResult.REQUIRES_REVIEW,
							QualityVerificationResult.REQUIRES_REVIEW,
							"Demo inspection requires a supervisor review."),
					inspectorId);
		} else {
			qualityInspectionService.record(
					receipt.items().get(0).id(),
					new InspectionRequest(
							QuantityVerificationResult.CORRECT,
							QualityVerificationResult.ACCEPTABLE,
							"Demo inspection completed; remaining items are awaiting inspection."),
					inspectorId);
		}
	}

	private ReceiptItemRequest receiptItem(int productIndex, List<UUID> productIds) {
		return new ReceiptItemRequest(
				productIds.get(productIndex),
				BigDecimal.valueOf(40 + (productIndex * 13L) % 160),
				PRODUCTS.get(productIndex).unit(),
				"Fictional demo receipt item.");
	}

	private record DemoProduct(
			String code,
			String name,
			String category,
			MeasurementUnit unit,
			String description) {
	}

	private record DemoSupplier(
			String name,
			String contactName,
			String phone,
			String email,
			String address) {
	}
}
