package com.foodinventory;

import com.foodinventory.config.DemoDataInitializer;
import com.foodinventory.demo.DemoDataSeeder;
import com.foodinventory.product.Product;
import com.foodinventory.product.ProductRepository;
import com.foodinventory.receiving.GoodsReceiptRepository;
import com.foodinventory.receiving.MeasurementUnit;
import com.foodinventory.supplier.SupplierRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationContext;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(properties = {
		"spring.datasource.url=jdbc:h2:mem:demo_profile_guard_test;MODE=PostgreSQL;DB_CLOSE_DELAY=-1;DATABASE_TO_LOWER=TRUE",
		"app.demo-data.enabled=true"
})
@Transactional
class DemoDataProfileGuardIntegrationTests {

	@Autowired
	private ApplicationContext applicationContext;

	@Autowired
	private DemoDataSeeder demoDataSeeder;

	@Autowired
	private ProductRepository productRepository;

	@Autowired
	private SupplierRepository supplierRepository;

	@Autowired
	private GoodsReceiptRepository goodsReceiptRepository;

	@Test
	void enabledFlagDoesNotSeedWithoutTheDemoProfile() {
		assertThat(applicationContext.getBeansOfType(DemoDataInitializer.class)).isEmpty();
		assertThat(productRepository.count()).isZero();
		assertThat(supplierRepository.count()).isZero();
		assertThat(goodsReceiptRepository.count()).isZero();
	}

	@Test
	void existingBusinessDataPreventsSeeding() {
		Product existingProduct = new Product();
		existingProduct.setCode("EXISTING-001");
		existingProduct.setName("Existing product");
		existingProduct.setDefaultMeasurementUnit(MeasurementUnit.KG);
		productRepository.saveAndFlush(existingProduct);

		demoDataSeeder.seedIfEmpty();

		assertThat(productRepository.count()).isEqualTo(1);
		assertThat(supplierRepository.count()).isZero();
		assertThat(goodsReceiptRepository.count()).isZero();
	}
}
