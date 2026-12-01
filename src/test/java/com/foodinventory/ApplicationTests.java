package com.foodinventory;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.Set;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class ApplicationTests {

	@Autowired
	private JdbcTemplate jdbcTemplate;

	@Test
	void contextLoadsAndFlywayCreatesValidSchema() {
		Set<String> tables = jdbcTemplate.queryForList("""
				SELECT table_name
				FROM information_schema.tables
				WHERE table_schema = current_schema()
				""", String.class).stream()
				.map(String::toLowerCase)
				.collect(Collectors.toSet());

		assertThat(tables).contains(
				"app_users",
				"roles",
				"user_roles",
				"products",
				"suppliers",
				"goods_receipts",
				"goods_receipt_items",
				"quality_inspections",
				"attachments",
				"attachment_storage_operations",
				"audit_logs",
				"refresh_tokens");
		assertThat(columnIsRequired("audit_logs", "action")).isTrue();
		assertThat(columnExists("audit_logs", "previous_value")).isTrue();
		assertThat(columnExists("audit_logs", "new_value")).isTrue();
		assertThat(columnExists("audit_logs", "reason")).isTrue();
		assertThat(columnExists("audit_logs", "correlation_id")).isTrue();
		assertThat(indexExists("audit_logs", "idx_audit_logs_action_created_at")).isTrue();

		assertThat(columnExists("goods_receipt_items", "product_id")).isTrue();
		assertThat(columnExists("goods_receipt_items", "weight")).isTrue();
		assertThat(columnExists("goods_receipt_items", "measurement_unit")).isTrue();
		assertThat(columnIsRequired("goods_receipt_items", "product_id")).isTrue();
		assertThat(columnIsRequired("goods_receipt_items", "weight")).isTrue();
		assertThat(columnIsRequired("goods_receipt_items", "measurement_unit")).isTrue();
		assertThat(numericPrecision("goods_receipt_items", "weight")).isEqualTo(12);
		assertThat(numericScale("goods_receipt_items", "weight")).isEqualTo(3);
		assertThat(foreignKeyCount("goods_receipt_items")).isEqualTo(2);
		assertThat(foreignKeyCount("quality_inspections")).isEqualTo(2);
		assertThat(foreignKeyCount("attachments")).isEqualTo(2);
		assertThat(uniqueConstraintCount("user_roles")).isEqualTo(1);
		assertThat(columnExists("app_users", "password_hash")).isTrue();
		assertThat(columnIsRequired("refresh_tokens", "token_hash")).isTrue();
		assertThat(columnIsRequired("products", "default_measurement_unit")).isTrue();
		assertThat(columnExists("products", "category")).isTrue();
		assertThat(columnIsRequired("suppliers", "phone")).isTrue();
		assertThat(columnIsRequired("suppliers", "address")).isTrue();
		assertThat(columnExists("suppliers", "notes")).isTrue();
		assertThat(columnIsRequired("goods_receipts", "status")).isTrue();
		assertThat(columnExists("goods_receipts", "notes")).isTrue();
		assertThat(columnIsRequired("goods_receipt_items", "inspection_status")).isTrue();
		assertThat(tables).contains("receipt_number_counter");
		assertThat(columnIsRequired("quality_inspections", "result")).isTrue();
		assertThat(columnIsRequired("quality_inspections", "quantity_verification")).isTrue();
		assertThat(columnIsRequired("quality_inspections", "quality_verification")).isTrue();
		assertThat(columnIsRequired("attachments", "object_key")).isTrue();
		assertThat(indexExists("goods_receipts", "idx_goods_receipts_date_status")).isTrue();
		assertThat(indexExists("goods_receipt_items", "idx_receipt_items_product_receipt")).isTrue();
		assertThat(jdbcTemplate.queryForList("SELECT name FROM roles", String.class))
				.contains("ADMIN", "RECEIVER", "QUALITY_INSPECTOR", "VIEWER");
	}

	private boolean columnExists(String tableName, String columnName) {
		Integer count = jdbcTemplate.queryForObject("""
				SELECT COUNT(*)
				FROM information_schema.columns
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND column_name = ?
				""", Integer.class, tableName, columnName);
		return count != null && count > 0;
	}

	private boolean columnIsRequired(String tableName, String columnName) {
		return "NO".equals(jdbcTemplate.queryForObject("""
				SELECT is_nullable
				FROM information_schema.columns
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND column_name = ?
				""", String.class, tableName, columnName));
	}

	private int numericPrecision(String tableName, String columnName) {
		return jdbcTemplate.queryForObject("""
				SELECT numeric_precision
				FROM information_schema.columns
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND column_name = ?
				""", Integer.class, tableName, columnName);
	}

	private int numericScale(String tableName, String columnName) {
		return jdbcTemplate.queryForObject("""
				SELECT numeric_scale
				FROM information_schema.columns
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND column_name = ?
				""", Integer.class, tableName, columnName);
	}

	private int foreignKeyCount(String tableName) {
		Integer count = jdbcTemplate.queryForObject("""
				SELECT COUNT(*)
				FROM information_schema.table_constraints
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND constraint_type = 'FOREIGN KEY'
				""", Integer.class, tableName);
		return count == null ? 0 : count;
	}

	private int uniqueConstraintCount(String tableName) {
		Integer count = jdbcTemplate.queryForObject("""
				SELECT COUNT(*)
				FROM information_schema.table_constraints
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND constraint_type = 'UNIQUE'
				""", Integer.class, tableName);
		return count == null ? 0 : count;
	}

	private boolean indexExists(String tableName, String indexName) {
		Integer count = jdbcTemplate.queryForObject("""
				SELECT COUNT(*)
				FROM information_schema.indexes
				WHERE table_schema = current_schema()
				  AND table_name = ?
				  AND index_name = ?
				""", Integer.class, tableName, indexName);
		return count != null && count > 0;
	}
}
