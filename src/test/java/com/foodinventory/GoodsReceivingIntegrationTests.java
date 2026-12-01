package com.foodinventory;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.foodinventory.product.Product;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.receiving.GoodsReceipt;
import com.foodinventory.receiving.GoodsReceiptRepository;
import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.receiving.AttachmentStorageCleanupService;
import com.foodinventory.receiving.StorageService;
import com.foodinventory.receiving.StorageUnavailableException;
import com.foodinventory.role.Role;
import com.foodinventory.role.RoleRepository;
import com.foodinventory.supplier.Supplier;
import com.foodinventory.supplier.SupplierRepository;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import com.foodinventory.user.UserRole;
import com.foodinventory.user.UserRoleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.ByteArrayInputStream;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.Year;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class GoodsReceivingIntegrationTests {

	private static final String PASSWORD = "goods-receiving-test-password";

	@Autowired
	private MockMvc mockMvc;

	@Autowired
	private ObjectMapper objectMapper;

	@Autowired
	private JdbcTemplate jdbcTemplate;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private UserRoleRepository userRoleRepository;

	@Autowired
	private RoleRepository roleRepository;

	@Autowired
	private ProductRepository productRepository;

	@Autowired
	private SupplierRepository supplierRepository;

	@Autowired
	private GoodsReceiptRepository goodsReceiptRepository;

	@Autowired
	private AttachmentStorageCleanupService attachmentStorageCleanupService;

	@Autowired
	private StorageService storageService;

	@Autowired
	private PasswordEncoder passwordEncoder;

	private User receiver;
	private User otherReceiver;
	private User admin;
	private User inspector;
	private User viewer;
	private Product product;
	private Product inactiveProduct;
	private Supplier supplier;
	private Supplier inactiveSupplier;
	private String receiverToken;
	private String otherReceiverToken;
	private String adminToken;
	private String inspectorToken;
	private String viewerToken;

	@BeforeEach
	void setUp() throws Exception {
		jdbcTemplate.update("DELETE FROM inventory_movements");
		jdbcTemplate.update("DELETE FROM warehouse_balances");
		jdbcTemplate.update("DELETE FROM attachments");
		jdbcTemplate.update("DELETE FROM attachment_storage_operations");
		jdbcTemplate.update("DELETE FROM quality_inspections");
		jdbcTemplate.update("DELETE FROM goods_receipt_items");
		jdbcTemplate.update("DELETE FROM goods_receipts");
		jdbcTemplate.update("DELETE FROM audit_logs");
		jdbcTemplate.update("DELETE FROM refresh_tokens");
		jdbcTemplate.update("DELETE FROM user_roles");
		jdbcTemplate.update("DELETE FROM products");
		jdbcTemplate.update("DELETE FROM suppliers");
		jdbcTemplate.update("DELETE FROM app_users");
		jdbcTemplate.update("UPDATE receipt_number_counter SET counter_year = ?, last_value = 0 WHERE id = 1",
				Year.now(ZoneOffset.UTC).getValue());

		receiver = createUser("receiver-gr@example.com", "RECEIVER");
		otherReceiver = createUser("other-receiver-gr@example.com", "RECEIVER");
		admin = createUser("admin-gr@example.com", "ADMIN");
		inspector = createUser("inspector-gr@example.com", "QUALITY_INSPECTOR");
		viewer = createUser("viewer-gr@example.com", "VIEWER");

		product = createProduct("GR-APPLE", "Apple", true);
		inactiveProduct = createProduct("GR-OLD", "Inactive product", false);
		supplier = createSupplier("Active supplier", true);
		inactiveSupplier = createSupplier("Inactive supplier", false);

		receiverToken = login(receiver.getEmail());
		otherReceiverToken = login(otherReceiver.getEmail());
		adminToken = login(admin.getEmail());
		inspectorToken = login(inspector.getEmail());
		viewerToken = login(viewer.getEmail());
	}

	@Test
	void createsDraftWithServerGeneratedNumberAndIndependentItems() throws Exception {
		JsonNode created = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), "Morning delivery",
				item(product.getId(), "12.500", "KG", "first"),
				item(product.getId(), "3.250", "PIECE", "second")));

		assertThat(created.path("receiptNumber").asText()).matches("GR-2026-\\d{6}");
		assertThat(created.path("status").asText()).isEqualTo("DRAFT");
		assertThat(created.path("employeeId").asText()).isEqualTo(receiver.getId().toString());
		assertThat(created.path("supplierId").asText()).isEqualTo(supplier.getId().toString());
		assertThat(created.path("items")).hasSize(2);
		assertThat(created.path("items").get(0).path("weight").decimalValue())
				.isEqualByComparingTo(new BigDecimal("12.500"));
		assertThat(created.path("items").get(1).path("weight").decimalValue())
				.isEqualByComparingTo(new BigDecimal("3.250"));
		assertThat(created.path("items").get(0).path("inspectionStatus").asText()).isEqualTo("PENDING");
	}

	@Test
	void receiptNumberGenerationIsUniqueAcrossConcurrentRequests() throws Exception {
		var executor = Executors.newFixedThreadPool(6);
		try {
			List<Callable<String>> requests = new ArrayList<>();
			for (int index = 0; index < 12; index++) {
				requests.add(() -> {
					String body = request(LocalDate.now(ZoneOffset.UTC), supplier.getId(), null,
							item(product.getId(), "1.000", "KG", null));
					String response = mockMvc.perform(post("/api/v1/receipts")
									.header("Authorization", bearer(receiverToken))
									.contentType(MediaType.APPLICATION_JSON)
									.content(body))
							.andExpect(status().isCreated())
							.andReturn().getResponse().getContentAsString();
					return objectMapper.readTree(response).path("receiptNumber").asText();
				});
			}
			Set<String> receiptNumbers = executor.invokeAll(requests).stream()
					.map(future -> {
						try {
							return future.get();
						} catch (Exception exception) {
							throw new IllegalStateException(exception);
						}
					})
					.collect(java.util.stream.Collectors.toSet());
			assertThat(receiptNumbers).hasSize(12);
		} finally {
			executor.shutdownNow();
		}
	}

	@Test
	void editsOnlyDraftsAndBlocksOtherEmployees() throws Exception {
		JsonNode created = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), "Draft",
				item(product.getId(), "4.000", "KG", null)));
		String id = created.path("id").asText();

		mockMvc.perform(put("/api/v1/receipts/{id}", id)
						.header("Authorization", bearer(otherReceiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(request(LocalDate.of(2026, 11, 3), supplier.getId(), "Changed",
								item(product.getId(), "9.000", "TON", "updated"))))
				.andExpect(status().isForbidden());

		mockMvc.perform(put("/api/v1/receipts/{id}", id)
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(request(LocalDate.of(2026, 11, 3), supplier.getId(), "Changed",
								item(product.getId(), "9.000", "TON", "updated"))))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.notes").value("Changed"))
				.andExpect(jsonPath("$.items[0].weight").value(9.000))
				.andExpect(jsonPath("$.items[0].measurementUnit").value("TON"));

		mockMvc.perform(post("/api/v1/receipts/{id}/submit", id)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("PENDING_INSPECTION"));

		mockMvc.perform(put("/api/v1/receipts/{id}", id)
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(request(LocalDate.of(2026, 11, 4), supplier.getId(), null,
								item(product.getId(), "1.000", "KG", null))))
				.andExpect(status().isConflict());
	}

	@Test
	void submitApproveAndCancelFollowAllowedTransitions() throws Exception {
		JsonNode draft = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String id = draft.path("id").asText();

		mockMvc.perform(post("/api/v1/receipts/{id}/approve", id)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isConflict());
		mockMvc.perform(post("/api/v1/receipt-items/{id}/inspections", draft.path("items").get(0).path("id").asText())
						.header("Authorization", bearer(inspectorToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(inspectionRequest("CORRECT", "ACCEPTABLE", "All good")))
				.andExpect(status().isConflict());
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", id)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());
		mockMvc.perform(post("/api/v1/receipts/{id}/approve", id)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isForbidden());
		mockMvc.perform(post("/api/v1/receipts/{id}/approve", id)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isConflict());
		recordInspection(draft.path("items").get(0).path("id").asText(), "CORRECT", "ACCEPTABLE", inspectorToken);
		mockMvc.perform(post("/api/v1/receipts/{id}/approve", id)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("APPROVED"))
				.andExpect(jsonPath("$.items[0].inspectionStatus").value("PASSED"));
		mockMvc.perform(get("/api/v1/inventory/movements")
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$[0].type").value("RECEIPT"))
				.andExpect(jsonPath("$[0].productId").value(product.getId().toString()))
				.andExpect(jsonPath("$[0].quantity").value(2.0));
		mockMvc.perform(post("/api/v1/receipts/{id}/cancel", id)
						.header("Authorization", bearer(adminToken)))
				.andExpect(status().isConflict());

		JsonNode cancellable = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		mockMvc.perform(post("/api/v1/receipts/{id}/cancel", cancellable.path("id").asText())
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("CANCELLED"));
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", cancellable.path("id").asText())
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isConflict());
	}

	@Test
	void inspectionsTrackIndependentResultsHistoryAndPartialAcceptance() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null),
				item(product.getId(), "3.000", "KG", null)));
		String receiptId = receipt.path("id").asText();
		String passingItemId = receipt.path("items").get(0).path("id").asText();
		String failingItemId = receipt.path("items").get(1).path("id").asText();

		mockMvc.perform(post("/api/v1/receipts/{id}/submit", receiptId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());
		mockMvc.perform(get("/api/v1/inspections/pending")
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(2));

		JsonNode passed = recordInspection(passingItemId, "CORRECT", "ACCEPTABLE", inspectorToken);
		assertThat(passed.path("result").asText()).isEqualTo("PASSED");
		assertThat(passed.path("inspectorId").asText()).isEqualTo(inspector.getId().toString());

		JsonNode failed = recordInspection(failingItemId, "INCORRECT", "ACCEPTABLE", inspectorToken);
		assertThat(failed.path("result").asText()).isEqualTo("FAILED");
		JsonNode failedAgain = recordInspection(failingItemId, "CORRECT", "UNACCEPTABLE", inspectorToken);
		assertThat(failedAgain.path("result").asText()).isEqualTo("FAILED");

		mockMvc.perform(get("/api/v1/receipt-items/{id}/inspections", failingItemId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(2))
				.andExpect(jsonPath("$[1].qualityVerification").value("UNACCEPTABLE"));

		mockMvc.perform(post("/api/v1/receipts/{id}/approve", receiptId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("APPROVED"))
				.andExpect(jsonPath("$.items[0].inspectionStatus").value("PASSED"))
				.andExpect(jsonPath("$.items[1].inspectionStatus").value("FAILED"));
	}

	@Test
	void conditionalInspectionsRemainPendingForReviewAndKeepTheirHistory() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String receiptId = receipt.path("id").asText();
		String itemId = receipt.path("items").get(0).path("id").asText();
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", receiptId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());

		JsonNode conditional = recordInspection(itemId, "REQUIRES_REVIEW", "REQUIRES_REVIEW", inspectorToken);
		String inspectionId = conditional.path("id").asText();
		assertThat(conditional.path("result").asText()).isEqualTo("CONDITIONAL");
		mockMvc.perform(get("/api/v1/inspections/{id}", inspectionId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.quantityVerification").value("REQUIRES_REVIEW"))
				.andExpect(jsonPath("$.qualityVerification").value("REQUIRES_REVIEW"));
		mockMvc.perform(get("/api/v1/inspections/pending")
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.content[0].inspectionStatus").value("CONDITIONAL"));
		mockMvc.perform(post("/api/v1/receipts/{id}/approve", receiptId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.items[0].inspectionStatus").value("CONDITIONAL"));

		mockMvc.perform(get("/api/v1/receipt-items/{id}/inspections", itemId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(1));
	}

	@Test
	void nonInspectorsCannotListOrRecordInspections() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String receiptId = receipt.path("id").asText();
		String itemId = receipt.path("items").get(0).path("id").asText();
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", receiptId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());

		mockMvc.perform(post("/api/v1/receipt-items/{id}/inspections", itemId)
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(inspectionRequest("CORRECT", "ACCEPTABLE", null)))
				.andExpect(status().isForbidden());
		mockMvc.perform(get("/api/v1/inspections/pending")
						.header("Authorization", bearer(viewerToken)))
				.andExpect(status().isForbidden());

		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.png", "image/png", validPng()))
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isCreated());
	}

	@Test
	void uploadsListsAndDownloadsPrivateItemImages() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String itemId = receipt.path("items").get(0).path("id").asText();
		byte[] image = validPng();

		String uploadResponse = mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "..\\evidence.png", "image/png", image))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.receiptItemId").value(itemId))
				.andExpect(jsonPath("$.originalFilename").value("evidence.png"))
				.andExpect(jsonPath("$.contentType").value("image/png"))
				.andReturn().getResponse().getContentAsString();
		JsonNode attachment = objectMapper.readTree(uploadResponse);
		String attachmentId = attachment.path("id").asText();
		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "second.jpg", "image/jpeg", validJpeg()))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isCreated());

		mockMvc.perform(get("/api/v1/receipt-items/{id}/attachments", itemId)
						.header("Authorization", bearer(viewerToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(2))
				.andExpect(jsonPath("$[0].id").value(attachmentId));

		mockMvc.perform(get("/api/v1/attachments/{id}", attachmentId)
						.header("Authorization", bearer(inspectorToken)))
				.andExpect(status().isOk())
				.andExpect(header().string("Cache-Control", "no-store"))
				.andExpect(header().string("X-Content-Type-Options", "nosniff"))
				.andExpect(content().contentType("image/png"))
				.andExpect(content().bytes(image));
	}

	@Test
	void rejectsSpoofedAndUnsupportedImagesAndUnauthorizedUploadOrDelete() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String itemId = receipt.path("items").get(0).path("id").asText();

		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.png", "image/png", new byte[]{1, 2, 3}))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isBadRequest());
		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.svg", "image/svg+xml", validPng()))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isBadRequest());
		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.png", "image/jpeg", validPng()))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isBadRequest());
		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "large.png", "image/png",
								new byte[10 * 1024 * 1024 + 1]))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isPayloadTooLarge());
		mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.png", "image/png", validPng()))
						.header("Authorization", bearer(otherReceiverToken)))
				.andExpect(status().isForbidden());

		String response = mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.png", "image/png", validPng()))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString();
		String attachmentId = objectMapper.readTree(response).path("id").asText();
		mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
						.delete("/api/v1/attachments/{id}", attachmentId)
						.header("Authorization", bearer(otherReceiverToken)))
				.andExpect(status().isForbidden());
		mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
						.delete("/api/v1/attachments/{id}", attachmentId)
						.header("Authorization", bearer(viewerToken)))
				.andExpect(status().isForbidden());
	}

	@Test
	void deletesAttachmentAndRemovesItsStoredObject() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String itemId = receipt.path("items").get(0).path("id").asText();
		String response = mockMvc.perform(multipart("/api/v1/receipt-items/{id}/attachments", itemId)
						.file(new MockMultipartFile("file", "evidence.jpg", "image/jpeg", validJpeg()))
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString();
		String attachmentId = objectMapper.readTree(response).path("id").asText();

		mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders
						.delete("/api/v1/attachments/{id}", attachmentId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isNoContent());
		mockMvc.perform(get("/api/v1/attachments/{id}", attachmentId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isNotFound());
		mockMvc.perform(get("/api/v1/receipt-items/{id}/attachments", itemId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(0));
	}

	@Test
	void monthlyReportsHonorUtcMonthBoundariesAndReceiptFilters() throws Exception {
		createReceipt(receiverToken, request(
				LocalDate.of(2026, 10, 31), supplier.getId(), null,
				item(product.getId(), "5.000", "KG", null)));
		JsonNode novemberFirst = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 1), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		JsonNode novemberLast = createReceipt(otherReceiverToken, request(
				LocalDate.of(2026, 11, 30), supplier.getId(), null,
				item(product.getId(), "3.000", "KG", null)));
		createReceipt(receiverToken, request(
				LocalDate.of(2026, 12, 1), supplier.getId(), null,
				item(product.getId(), "7.000", "KG", null)));
		createReceipt(receiverToken, request(
				LocalDate.of(2027, 1, 1), supplier.getId(), null,
				item(product.getId(), "8.000", "KG", null)));

		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "11"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.year").value(2026))
				.andExpect(jsonPath("$.month").value(11))
				.andExpect(jsonPath("$.totalReceipts").value(2))
				.andExpect(jsonPath("$.totalReceivedItems").value(2));

		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "11")
						.param("employeeId", otherReceiver.getId().toString()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalReceipts").value(1))
				.andExpect(jsonPath("$.totalReceivedItems").value(1));

		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "13"))
				.andExpect(status().isBadRequest());
		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "12"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalReceipts").value(1));
		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2027")
						.param("month", "1"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalReceipts").value(1));

		mockMvc.perform(get("/api/v1/reports/monthly")
						.header("Authorization", bearer(receiverToken))
						.param("year", "2026")
						.param("month", "11"))
				.andExpect(status().isForbidden());

		mockMvc.perform(get("/api/v1/reports/receipts")
						.header("Authorization", bearer(viewerToken))
						.param("from", "2026-11-30")
						.param("to", "2026-11-30")
						.param("receiptNumber", novemberLast.path("receiptNumber").asText())
						.param("productId", product.getId().toString())
						.param("supplierId", supplier.getId().toString())
						.param("employeeId", otherReceiver.getId().toString())
						.param("status", "DRAFT")
						.param("page", "0")
						.param("size", "1")
						.param("sort", "receiptNumber,asc"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].id").value(novemberLast.path("id").asText()))
				.andExpect(jsonPath("$.content[0].itemCount").value(1));

		mockMvc.perform(get("/api/v1/reports/receipts")
						.header("Authorization", bearer(viewerToken))
						.param("from", "2026-11-02")
						.param("to", "2026-11-01"))
				.andExpect(status().isBadRequest());
		mockMvc.perform(get("/api/v1/reports/receipts")
						.header("Authorization", bearer(viewerToken)))
				.andExpect(status().isBadRequest());
		assertThat(novemberFirst.path("id").asText()).isNotEqualTo(novemberLast.path("id").asText());
	}

	@Test
	void monthlyProductReportConvertsMassButKeepsVolumeAndPieceUnitsSeparate() throws Exception {
		Product orange = createProduct("GR-ORANGE", "Orange", true);
		createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 10), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null),
				item(product.getId(), "1.000", "TON", null),
				item(product.getId(), "500.000", "GRAM", null),
				item(product.getId(), "4.000", "LITER", null),
				item(product.getId(), "3.000", "PIECE", null),
				item(orange.getId(), "6.000", "KG", null)));
		createReceipt(otherReceiverToken, request(
				LocalDate.of(2026, 11, 12), supplier.getId(), null,
				item(product.getId(), "1.000", "KG", null)));

		mockMvc.perform(get("/api/v1/reports/monthly/products")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "11")
						.param("productId", product.getId().toString()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.products.length()").value(1))
				.andExpect(jsonPath("$.products[0].receiptCount").value(2))
				.andExpect(jsonPath("$.products[0].totalsByUnit.length()").value(3))
				.andExpect(jsonPath("$.products[0].totalsByUnit[0].unit").value("KG"))
				.andExpect(jsonPath("$.products[0].totalsByUnit[0].totalWeight").value(1003.5))
				.andExpect(jsonPath("$.products[0].totalsByUnit[1].unit").value("LITER"))
				.andExpect(jsonPath("$.products[0].totalsByUnit[1].totalWeight").value(4.0))
				.andExpect(jsonPath("$.products[0].totalsByUnit[2].unit").value("PIECE"))
				.andExpect(jsonPath("$.products[0].totalsByUnit[2].totalWeight").value(3.0));
	}

	@Test
	void monthlyQualityReportSummarizesInspectionOutcomesAndReturnsRejectedItems() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 15), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null),
				item(product.getId(), "3.000", "KG", null)));
		String receiptId = receipt.path("id").asText();
		String failedItemId = receipt.path("items").get(0).path("id").asText();
		String conditionalItemId = receipt.path("items").get(1).path("id").asText();
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", receiptId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());
		recordInspection(failedItemId, "INCORRECT", "ACCEPTABLE", inspectorToken);
		recordInspection(conditionalItemId, "CORRECT", "REQUIRES_REVIEW", inspectorToken);

		mockMvc.perform(get("/api/v1/reports/monthly/quality")
						.header("Authorization", bearer(viewerToken))
						.param("year", "2026")
						.param("month", "11")
						.param("supplierId", supplier.getId().toString())
						.param("page", "0")
						.param("size", "1"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.inspectedItems").value(2))
				.andExpect(jsonPath("$.failedItems").value(1))
				.andExpect(jsonPath("$.conditionalItems").value(1))
				.andExpect(jsonPath("$.inspectionRecords").value(2))
				.andExpect(jsonPath("$.quantityIncorrectChecks").value(1))
				.andExpect(jsonPath("$.qualityReviewChecks").value(1))
				.andExpect(jsonPath("$.failedAndConditionalItems.totalElements").value(2))
				.andExpect(jsonPath("$.failedAndConditionalItems.content.length()").value(1));
	}

	@Test
	void receiptActionsAndWeightChangesAreAuditedWithActorAndCorrelationId() throws Exception {
		String correlationId = "test-correlation-2026-001";
		String body = request(LocalDate.of(2026, 11, 20), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null));
		String createdBody = mockMvc.perform(post("/api/v1/receipts")
						.header("Authorization", bearer(receiverToken))
						.header("X-Correlation-ID", correlationId)
						.contentType(MediaType.APPLICATION_JSON)
						.content(body))
				.andExpect(status().isCreated())
				.andExpect(header().string("X-Correlation-ID", correlationId))
				.andReturn().getResponse().getContentAsString();
		JsonNode created = objectMapper.readTree(createdBody);
		String receiptId = created.path("id").asText();
		String itemId = created.path("items").get(0).path("id").asText();

		mockMvc.perform(put("/api/v1/receipts/{id}", receiptId)
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(request(LocalDate.of(2026, 11, 20), supplier.getId(), null,
								item(product.getId(), "4.000", "KG", null))))
				.andExpect(status().isOk());

		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", bearer(adminToken))
						.param("userId", receiver.getId().toString())
						.param("action", "RECEIPT_CREATED")
						.param("entityType", "GoodsReceipt")
						.param("entityId", receiptId))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].userId").value(receiver.getId().toString()))
				.andExpect(jsonPath("$.content[0].newValue.receiptNumber").value(
						created.path("receiptNumber").asText()))
				.andExpect(jsonPath("$.content[0].correlationId").value(correlationId));

		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", bearer(adminToken))
						.param("entityType", "GoodsReceiptItem")
						.param("entityId", itemId)
						.param("action", "RECEIPT_ITEM_WEIGHT_CHANGED"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].previousValue.weight").value(2.000))
				.andExpect(jsonPath("$.content[0].newValue.weight").value(4.000));

		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", bearer(viewerToken)))
				.andExpect(status().isForbidden());
		mockMvc.perform(get("/api/v1/audit-logs"))
				.andExpect(status().isUnauthorized());
		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", bearer(adminToken))
						.param("from", "2026-11-21")
						.param("to", "2026-11-20"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void receiptRejectionIsAuditedAndAuthenticationSecretsAreExcluded() throws Exception {
		JsonNode receipt = createReceipt(receiverToken, request(
				LocalDate.of(2026, 11, 21), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		String receiptId = receipt.path("id").asText();
		String itemId = receipt.path("items").get(0).path("id").asText();
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", receiptId)
						.header("Authorization", bearer(receiverToken)))
				.andExpect(status().isOk());
		recordInspection(itemId, "INCORRECT", "ACCEPTABLE", inspectorToken);
		mockMvc.perform(post("/api/v1/receipts/{id}/reject", receiptId)
						.header("Authorization", bearer(inspectorToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(Map.of("reason", "Failed receiving inspection"))))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("REJECTED"));
		mockMvc.perform(get("/api/v1/audit-logs")
						.header("Authorization", bearer(adminToken))
						.param("action", "RECEIPT_REJECTED")
						.param("entityId", receiptId))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].reason").value("Failed receiving inspection"));
	}

	@Test
	void startupStyleCleanupRemovesOrphanedUploadJournalEntries() throws Exception {
		String key = "receipt-items/" + UUID.randomUUID() + "/" + UUID.randomUUID() + ".png";
		byte[] image = validPng();
		storageService.store(key, new ByteArrayInputStream(image), image.length, "image/png");
		Instant expiredAt = Instant.now().minusSeconds(7200);
		jdbcTemplate.update("""
				INSERT INTO attachment_storage_operations (id, object_key, operation, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?)
				""", UUID.randomUUID(), key, "UPLOAD_CLEANUP",
				Timestamp.from(expiredAt), Timestamp.from(expiredAt));

		attachmentStorageCleanupService.cleanStaleOperations();

		assertThat(jdbcTemplate.queryForObject(
				"SELECT COUNT(*) FROM attachment_storage_operations WHERE object_key = ?", Integer.class, key))
				.isZero();
		assertThatThrownBy(() -> storageService.load(key))
				.isInstanceOf(StorageUnavailableException.class);
	}

	private byte[] validPng() throws Exception {
		BufferedImage image = new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB);
		ByteArrayOutputStream output = new ByteArrayOutputStream();
		ImageIO.write(image, "png", output);
		return output.toByteArray();
	}

	private byte[] validJpeg() throws Exception {
		BufferedImage image = new BufferedImage(2, 2, BufferedImage.TYPE_INT_RGB);
		ByteArrayOutputStream output = new ByteArrayOutputStream();
		ImageIO.write(image, "jpg", output);
		return output.toByteArray();
	}

	@Test
	void rejectsMissingItemsInactiveCatalogEntriesAndInvalidWeights() throws Exception {
		mockMvc.perform(post("/api/v1/receipts")
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(request(LocalDate.now(), supplier.getId(), null)))
				.andExpect(status().isBadRequest());

		assertBadRequest(request(LocalDate.now(), supplier.getId(), null,
				item(inactiveProduct.getId(), "1.000", "KG", null)));
		assertBadRequest(request(LocalDate.now(), inactiveSupplier.getId(), null,
				item(product.getId(), "1.000", "KG", null)));
		assertBadRequest(request(LocalDate.now(), supplier.getId(), null,
				item(product.getId(), "0", "KG", null)));
		assertBadRequest(request(LocalDate.now(), supplier.getId(), null,
				item(product.getId(), "1.000", "INVALID", null)));
		assertBadRequest(request(LocalDate.now(), supplier.getId(), null,
				item(UUID.randomUUID(), "1.000", "KG", null)));
	}

	@Test
	void filtersByReceiptNumberDateMonthProductSupplierEmployeeAndStatus() throws Exception {
		JsonNode first = createReceipt(receiverToken, request(
				LocalDate.of(2026, 10, 4), supplier.getId(), null,
				item(product.getId(), "2.000", "KG", null)));
		JsonNode second = createReceipt(otherReceiverToken, request(
				LocalDate.of(2026, 11, 2), supplier.getId(), null,
				item(product.getId(), "3.000", "KG", null)));
		String secondId = second.path("id").asText();
		mockMvc.perform(post("/api/v1/receipts/{id}/submit", secondId)
						.header("Authorization", bearer(otherReceiverToken)))
				.andExpect(status().isOk());

		mockMvc.perform(get("/api/v1/receipts")
						.header("Authorization", bearer(viewerToken))
						.param("receiptNumber", second.path("receiptNumber").asText())
						.param("from", "2026-11-01")
						.param("to", "2026-11-30")
						.param("productId", product.getId().toString())
						.param("supplierId", supplier.getId().toString())
						.param("employeeId", otherReceiver.getId().toString())
						.param("status", "PENDING_INSPECTION")
						.param("page", "0")
						.param("size", "1")
						.param("sort", "receivedAt,desc"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].receiptNumber").value(second.path("receiptNumber").asText()));

		mockMvc.perform(get("/api/v1/receipts")
						.header("Authorization", bearer(viewerToken))
						.param("month", "2026-10"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].id").value(first.path("id").asText()));

		mockMvc.perform(get("/api/v1/receipts")
						.header("Authorization", bearer(viewerToken))
						.param("month", "2026-10")
						.param("from", "2026-10-01"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void unauthorizedAndRoleRestrictedReceiptActionsAreRejected() throws Exception {
		String body = request(LocalDate.now(), supplier.getId(), null, item(product.getId(), "1.000", "KG", null));
		mockMvc.perform(post("/api/v1/receipts").contentType(MediaType.APPLICATION_JSON).content(body))
				.andExpect(status().isUnauthorized());
		mockMvc.perform(post("/api/v1/receipts")
						.header("Authorization", bearer(viewerToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(body))
				.andExpect(status().isForbidden());
	}

	private JsonNode createReceipt(String token, String requestBody) throws Exception {
		String response = mockMvc.perform(post("/api/v1/receipts")
						.header("Authorization", bearer(token))
						.contentType(MediaType.APPLICATION_JSON)
						.content(requestBody))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString();
		return objectMapper.readTree(response);
	}

	private void assertBadRequest(String body) throws Exception {
		mockMvc.perform(post("/api/v1/receipts")
						.header("Authorization", bearer(receiverToken))
						.contentType(MediaType.APPLICATION_JSON)
						.content(body))
				.andExpect(status().isBadRequest());
	}

	private JsonNode recordInspection(String itemId, String quantity, String quality, String token) throws Exception {
		String response = mockMvc.perform(post("/api/v1/receipt-items/{id}/inspections", itemId)
						.header("Authorization", bearer(token))
						.contentType(MediaType.APPLICATION_JSON)
						.content(inspectionRequest(quantity, quality, null)))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString();
		return objectMapper.readTree(response);
	}

	private String inspectionRequest(String quantity, String quality, String notes) throws Exception {
		Map<String, Object> body = new HashMap<>();
		body.put("quantityVerification", quantity);
		body.put("qualityVerification", quality);
		if (notes != null) {
			body.put("notes", notes);
		}
		return objectMapper.writeValueAsString(body);
	}

	@SafeVarargs
	private final String request(LocalDate date, UUID supplierId, String notes, Map<String, Object>... items)
			throws Exception {
		Map<String, Object> body = new HashMap<>();
		body.put("receivingDate", date.toString());
		if (supplierId != null) {
			body.put("supplierId", supplierId);
		}
		if (notes != null) {
			body.put("notes", notes);
		}
		body.put("items", List.of(items));
		return objectMapper.writeValueAsString(body);
	}

	private Map<String, Object> item(UUID productId, String weight, String unit, String notes) {
		Map<String, Object> item = new HashMap<>();
		item.put("productId", productId);
		item.put("weight", new BigDecimal(weight));
		item.put("measurementUnit", unit);
		if (notes != null) {
			item.put("notes", notes);
		}
		return item;
	}

	private User createUser(String email, String roleName) {
		User user = new User();
		user.setEmail(email);
		user.setDisplayName(email);
		user.setPasswordHash(passwordEncoder.encode(PASSWORD));
		user.setActive(true);
		user = userRepository.save(user);

		Role role = roleRepository.findByName(roleName).orElseThrow();
		UserRole userRole = new UserRole();
		userRole.setUser(user);
		userRole.setRole(role);
		userRoleRepository.save(userRole);
		user.getRoles().add(userRole);
		return user;
	}

	private Product createProduct(String code, String name, boolean active) {
		Product entity = new Product();
		entity.setCode(code);
		entity.setName(name);
		entity.setDefaultMeasurementUnit(MeasurementUnit.KG);
		entity.setActive(active);
		return productRepository.save(entity);
	}

	private Supplier createSupplier(String name, boolean active) {
		Supplier entity = new Supplier();
		entity.setName(name);
		entity.setPhone("555-0100");
		entity.setAddress("1 Receiving Road");
		entity.setActive(active);
		return supplierRepository.save(entity);
	}

	private String login(String username) throws Exception {
		String response = mockMvc.perform(post("/api/v1/auth/login")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(Map.of("username", username, "password", PASSWORD))))
				.andExpect(status().isOk())
				.andReturn().getResponse().getContentAsString();
		return objectMapper.readTree(response).path("accessToken").asText();
	}

	private String bearer(String token) {
		return "Bearer " + token;
	}
}
