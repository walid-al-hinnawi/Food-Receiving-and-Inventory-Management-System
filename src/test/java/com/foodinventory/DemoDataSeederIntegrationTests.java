package com.foodinventory;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.foodinventory.demo.DemoDataSeeder;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.receiving.GoodsReceipt;
import com.foodinventory.receiving.GoodsReceiptRepository;
import com.foodinventory.receiving.ItemInspectionStatus;
import com.foodinventory.receiving.ReceiptStatus;
import com.foodinventory.supplier.SupplierRepository;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = {
		"spring.datasource.url=jdbc:h2:mem:demo_data_seed_test;MODE=PostgreSQL;DB_CLOSE_DELAY=-1;DATABASE_TO_LOWER=TRUE",
		"app.demo-data.enabled=true",
		"INITIAL_ADMIN_USERNAME=demo.admin@example.test",
		"INITIAL_ADMIN_PASSWORD=Demo-only-password-123!"
})
@ActiveProfiles("demo")
@AutoConfigureMockMvc
@Transactional
class DemoDataSeederIntegrationTests {

	@Autowired
	private MockMvc mockMvc;

	@Autowired
	private ObjectMapper objectMapper;

	@Autowired
	private DemoDataSeeder demoDataSeeder;

	@Autowired
	private ProductRepository productRepository;

	@Autowired
	private SupplierRepository supplierRepository;

	@Autowired
	private GoodsReceiptRepository goodsReceiptRepository;

	@Autowired
	private UserRepository userRepository;

	@Test
	void demoProfileSeedsRealisticRecordsWithConsistentStatuses() {
		assertThat(productRepository.count()).isEqualTo(24);
		assertThat(supplierRepository.count()).isEqualTo(8);

		List<GoodsReceipt> receipts = goodsReceiptRepository.findAll();
		assertThat(receipts).hasSize(24);
		Map<ReceiptStatus, Long> counts = receipts.stream()
				.collect(Collectors.groupingBy(GoodsReceipt::getStatus, Collectors.counting()));
		assertThat(counts).containsAllEntriesOf(Map.of(
				ReceiptStatus.APPROVED, 10L,
				ReceiptStatus.REJECTED, 5L,
				ReceiptStatus.PENDING_INSPECTION, 4L,
				ReceiptStatus.DRAFT, 5L));

		assertThat(receipts.stream()
				.filter(receipt -> receipt.getStatus() == ReceiptStatus.APPROVED)
				.flatMap(receipt -> receipt.getItems().stream())
				.map(item -> item.getInspectionStatus()))
				.containsOnly(ItemInspectionStatus.PASSED);
		assertThat(receipts.stream()
				.filter(receipt -> receipt.getStatus() == ReceiptStatus.REJECTED)
				.flatMap(receipt -> receipt.getItems().stream())
				.map(item -> item.getInspectionStatus()))
				.contains(ItemInspectionStatus.FAILED);
		assertThat(receipts.stream()
				.filter(receipt -> receipt.getStatus() == ReceiptStatus.PENDING_INSPECTION)
				.flatMap(receipt -> receipt.getItems().stream())
				.map(item -> item.getInspectionStatus()))
				.contains(ItemInspectionStatus.PENDING, ItemInspectionStatus.CONDITIONAL);
		assertThat(supplierRepository.findAll())
				.allSatisfy(supplier -> assertThat(supplier.getContactName()).isNotBlank());
	}

	@Test
	void repeatedInitializationIsIdempotentAndDoesNotChangeExistingCredentials() {
		long originalProductCount = productRepository.count();
		long originalSupplierCount = supplierRepository.count();
		long originalReceiptCount = goodsReceiptRepository.count();
		List<User> users = userRepository.findAll();
		assertThat(users).hasSize(1);
		String originalPasswordHash = users.get(0).getPasswordHash();

		demoDataSeeder.seedIfEmpty();

		assertThat(productRepository.count()).isEqualTo(originalProductCount);
		assertThat(supplierRepository.count()).isEqualTo(originalSupplierCount);
		assertThat(goodsReceiptRepository.count()).isEqualTo(originalReceiptCount);
		assertThat(userRepository.findAll()).singleElement()
				.extracting(User::getPasswordHash)
				.isEqualTo(originalPasswordHash);
	}

	@Test
	void seededRecordsAreAvailableThroughExistingRestApisAndDashboard() throws Exception {
		MockHttpServletResponse loginResponse = mockMvc.perform(post("/api/v1/auth/login")
						.contentType(MediaType.APPLICATION_JSON)
						.content("""
								{"username":"demo.admin@example.test","password":"Demo-only-password-123!"}
								"""))
				.andExpect(status().isOk())
				.andReturn()
				.getResponse();
		String accessToken = objectMapper.readTree(loginResponse.getContentAsString())
				.path("accessToken").asText();

		mockMvc.perform(get("/api/v1/products")
						.header("Authorization", "Bearer " + accessToken))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(24));
		mockMvc.perform(get("/api/v1/suppliers")
						.header("Authorization", "Bearer " + accessToken))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(8));
		mockMvc.perform(get("/api/v1/receipts")
						.header("Authorization", "Bearer " + accessToken))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.totalElements").value(24));
		mockMvc.perform(get("/api/v1/reports/dashboard")
						.header("Authorization", "Bearer " + accessToken)
						.param("date", LocalDate.now().toString()))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.receiptsToday").value(1))
				.andExpect(jsonPath("$.monthlyReceiptCount").isNumber())
				.andExpect(jsonPath("$.totalProducts").value(24))
				.andExpect(jsonPath("$.totalSuppliers").value(8))
				.andExpect(jsonPath("$.totalReceipts").value(24))
				.andExpect(jsonPath("$.rejectedReceipts").value(5));
	}
}
