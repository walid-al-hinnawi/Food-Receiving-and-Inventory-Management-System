package com.foodinventory;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.foodinventory.role.Role;
import com.foodinventory.role.RoleRepository;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class CatalogIntegrationTests {

	private static final String PASSWORD = "catalog-test-password";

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
	private PasswordEncoder passwordEncoder;

	private String adminToken;
	private UUID adminId;

	@BeforeEach
	void setUp() throws Exception {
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

		User admin = new User();
		admin.setEmail("catalog-admin@example.com");
		admin.setDisplayName("Catalog Admin");
		admin.setPasswordHash(passwordEncoder.encode(PASSWORD));
		admin.setActive(true);
		admin = userRepository.save(admin);
		adminId = admin.getId();

		Role role = roleRepository.findByName("ADMIN").orElseThrow();
		UserRole userRole = new UserRole();
		userRole.setUser(admin);
		userRole.setRole(role);
		userRoleRepository.save(userRole);

		adminToken = login();
	}

	@Test
	void productCrudSearchPaginationSortingAndStatusWork() throws Exception {
		JsonNode rice = createProduct("rice-01", "Brown Rice", "KG");
		JsonNode lentil = createProduct("LENTIL-02", "Red Lentil", "GRAM");

		mockMvc.perform(get("/api/v1/products/{id}", rice.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.code").value("RICE-01"))
				.andExpect(jsonPath("$.defaultMeasurementUnit").value("KG"));

		mockMvc.perform(put("/api/v1/products/{id}", rice.path("id").asText())
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(productBody("rice-updated", "Brown Rice Premium", "TON", "Grain")))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.code").value("RICE-UPDATED"))
				.andExpect(jsonPath("$.category").value("Grain"));

		mockMvc.perform(patch("/api/v1/products/{id}/status", lentil.path("id").asText())
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"active\":false}"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.active").value(false));

		mockMvc.perform(get("/api/v1/products")
						.header("Authorization", bearer())
						.param("name", "brown")
						.param("code", "updated")
						.param("active", "true")
						.param("sort", "code,desc"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].name").value("Brown Rice Premium"));

		createProduct("APPLE-03", "Apple", "PIECE");
		mockMvc.perform(get("/api/v1/products")
						.header("Authorization", bearer())
						.param("page", "0")
						.param("size", "1")
						.param("sort", "name,asc"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.size").value(1))
				.andExpect(jsonPath("$.totalElements").value(3))
				.andExpect(jsonPath("$.content[0].name").value("Apple"));

		mockMvc.perform(get("/api/v1/products")
						.header("Authorization", bearer())
						.param("sort", "unknownField,asc"))
				.andExpect(status().isBadRequest());
		mockMvc.perform(get("/api/v1/products")
						.header("Authorization", bearer())
						.param("size", "101"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void duplicateProductCodesAreRejectedWithoutCaseDifferences() throws Exception {
		createProduct("MILK-01", "Milk", "LITER");

		mockMvc.perform(post("/api/v1/products")
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(productBody("milk-01", "Whole Milk", "LITER", null)))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.error").value("conflict"));
	}

	@Test
	void invalidProductPayloadIsRejected() throws Exception {
		mockMvc.perform(post("/api/v1/products")
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content("""
								{"code":" ","name":" ","defaultMeasurementUnit":"OUNCE"}
								"""))
				.andExpect(status().isBadRequest());
	}

	@Test
	void supplierCrudSearchPaginationAndStatusWork() throws Exception {
		JsonNode supplier = createSupplier("Fresh Farms", "+1-555-0101", "12 Market Road", "sales@fresh.example");
		createSupplier("Green Valley", "+1-555-0202", "8 Hill Street", null);

		mockMvc.perform(get("/api/v1/suppliers/{id}", supplier.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.address").value("12 Market Road"))
				.andExpect(jsonPath("$.email").value("sales@fresh.example"));

		mockMvc.perform(put("/api/v1/suppliers/{id}", supplier.path("id").asText())
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content("""
								{"name":"Fresh Farms","contactName":"Maya Haddad","phone":"+1-555-0101",
								 "address":"12 Market Road","email":"sales@fresh.example"}
								"""))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.contactName").value("Maya Haddad"));

		mockMvc.perform(put("/api/v1/suppliers/{id}", supplier.path("id").asText())
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(supplierBody("Fresh Farms Ltd", "+1-555-0111", "14 Market Road", null, "Seasonal")))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.name").value("Fresh Farms Ltd"))
				.andExpect(jsonPath("$.notes").value("Seasonal"))
				.andExpect(jsonPath("$.contactName").value("Maya Haddad"));

		mockMvc.perform(patch("/api/v1/suppliers/{id}/status", supplier.path("id").asText())
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"active\":false}"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.active").value(false));

		mockMvc.perform(get("/api/v1/suppliers")
						.header("Authorization", bearer())
						.param("search", "fresh")
						.param("active", "false")
						.param("sort", "name,desc"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(1))
				.andExpect(jsonPath("$.content[0].name").value("Fresh Farms Ltd"));

		mockMvc.perform(get("/api/v1/suppliers")
						.header("Authorization", bearer())
						.param("size", "101"))
				.andExpect(status().isBadRequest());
	}

	@Test
	void supplierValidationAndEmailAreChecked() throws Exception {
		mockMvc.perform(post("/api/v1/suppliers")
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(supplierBody("Supplier", "", "Warehouse Road", "not-an-email", null)))
				.andExpect(status().isBadRequest());
	}

	@Test
	void recordsReferencedByReceiptsCannotBeDeletedButUnreferencedRecordsCan() throws Exception {
		JsonNode product = createProduct("HIST-01", "Historic Product", "KG");
		JsonNode supplier = createSupplier("Historic Supplier", "+1-555-0000", "1 Old Road", null);
		insertReceipt(product.path("id").asText(), supplier.path("id").asText());

		mockMvc.perform(delete("/api/v1/products/{id}", product.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isConflict());
		mockMvc.perform(delete("/api/v1/suppliers/{id}", supplier.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isConflict());

		JsonNode unusedProduct = createProduct("UNUSED-01", "Unused", "KG");
		JsonNode unusedSupplier = createSupplier("Unused Supplier", "+1-555-9999", "2 New Road", null);
		mockMvc.perform(delete("/api/v1/products/{id}", unusedProduct.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isNoContent());
		mockMvc.perform(delete("/api/v1/suppliers/{id}", unusedSupplier.path("id").asText())
						.header("Authorization", bearer()))
				.andExpect(status().isNoContent());
	}

	private JsonNode createProduct(String code, String name, String unit) throws Exception {
		return objectMapper.readTree(mockMvc.perform(post("/api/v1/products")
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(productBody(code, name, unit, null)))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString());
	}

	private JsonNode createSupplier(String name, String phone, String address, String email) throws Exception {
		return objectMapper.readTree(mockMvc.perform(post("/api/v1/suppliers")
						.header("Authorization", bearer())
						.contentType(MediaType.APPLICATION_JSON)
						.content(supplierBody(name, phone, address, email, null)))
				.andExpect(status().isCreated())
				.andReturn().getResponse().getContentAsString());
	}

	private String productBody(String code, String name, String unit, String category) throws Exception {
		return objectMapper.writeValueAsString(Map.of(
				"code", code,
				"name", name,
				"defaultMeasurementUnit", unit,
				"description", "Catalog test product",
				"category", category == null ? "" : category));
	}

	private String supplierBody(String name, String phone, String address, String email, String notes) throws Exception {
		var body = new java.util.HashMap<String, Object>();
		body.put("name", name);
		body.put("phone", phone);
		body.put("address", address);
		if (email != null) {
			body.put("email", email);
		}
		if (notes != null) {
			body.put("notes", notes);
		}
		return objectMapper.writeValueAsString(body);
	}

	private String bearer() {
		return "Bearer " + adminToken;
	}

	private String login() throws Exception {
		String response = mockMvc.perform(post("/api/v1/auth/login")
						.contentType(MediaType.APPLICATION_JSON)
						.content(objectMapper.writeValueAsString(
								Map.of("username", "catalog-admin@example.com", "password", PASSWORD))))
				.andExpect(status().isOk())
				.andReturn().getResponse().getContentAsString();
		return objectMapper.readTree(response).path("accessToken").asText();
	}

	private void insertReceipt(String productId, String supplierId) {
		UUID receiptId = UUID.randomUUID();
		UUID itemId = UUID.randomUUID();
		Instant now = Instant.now();
		jdbcTemplate.update("""
				INSERT INTO goods_receipts
					(id, receipt_reference, supplier_id, received_by_user_id, received_at, status, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?)
				""", receiptId, "HISTORY-" + receiptId, UUID.fromString(supplierId), adminId, now, "DRAFT", now, now);
		jdbcTemplate.update("""
				INSERT INTO goods_receipt_items
					(id, goods_receipt_id, product_id, weight, measurement_unit, inspection_status, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?)
				""", itemId, receiptId, UUID.fromString(productId), 10.000, "KG", "PENDING", now, now);
	}
}
