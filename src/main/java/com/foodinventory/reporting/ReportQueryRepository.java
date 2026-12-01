package com.foodinventory.reporting;

import com.foodinventory.receiving.ReceiptStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface ReportQueryRepository extends Repository<com.foodinventory.receiving.GoodsReceipt, UUID> {

	@Query("select count(product) from com.foodinventory.product.Product product")
	long totalProducts();

	@Query("select count(supplier) from com.foodinventory.supplier.Supplier supplier")
	long totalSuppliers();

	@Query("select count(receipt) from com.foodinventory.receiving.GoodsReceipt receipt")
	long totalReceipts();

	@Query("""
			select count(receipt)
			from com.foodinventory.receiving.GoodsReceipt receipt
			where receipt.status = :status
			""")
	long receiptsByStatus(@Param("status") ReceiptStatus status);

	@Query(value = """
			select count(distinct r.id) as totalReceipts, count(i.id) as totalReceivedItems
			from goods_receipts r
			left join goods_receipt_items i on i.goods_receipt_id = r.id
			where r.received_at >= :fromInclusive and r.received_at < :toExclusive
			  and (:productId is null or i.product_id = :productId)
			  and (:supplierId is null or r.supplier_id = :supplierId)
			  and (:employeeId is null or r.received_by_user_id = :employeeId)
			  and (:status is null or r.status = :status)
			""", nativeQuery = true)
	MonthlyReceiptAggregate monthlySummary(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") String status);

	@Query("""
			select new com.foodinventory.reporting.ProductWeightRow(
				product.id, product.code, product.name,
				case when item.measurementUnit in (
					com.foodinventory.receiving.MeasurementUnit.KG,
					com.foodinventory.receiving.MeasurementUnit.TON,
					com.foodinventory.receiving.MeasurementUnit.GRAM)
					then com.foodinventory.receiving.MeasurementUnit.KG
					else item.measurementUnit end,
				sum(case
					when item.measurementUnit = com.foodinventory.receiving.MeasurementUnit.TON
						then item.weight * 1000
					when item.measurementUnit = com.foodinventory.receiving.MeasurementUnit.GRAM
						then item.weight / 1000
					else item.weight
				end))
			from com.foodinventory.receiving.GoodsReceipt receipt
			join receipt.items item
			join item.product product
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			  and (:productId is null or product.id = :productId)
			  and (:supplierId is null or receipt.supplier.id = :supplierId)
			  and (:employeeId is null or receipt.receivedBy.id = :employeeId)
			  and (:status is null or receipt.status = :status)
			group by product.id, product.code, product.name,
				case when item.measurementUnit in (
					com.foodinventory.receiving.MeasurementUnit.KG,
					com.foodinventory.receiving.MeasurementUnit.TON,
					com.foodinventory.receiving.MeasurementUnit.GRAM)
					then com.foodinventory.receiving.MeasurementUnit.KG
					else item.measurementUnit end
			order by product.name,
				case when item.measurementUnit in (
					com.foodinventory.receiving.MeasurementUnit.KG,
					com.foodinventory.receiving.MeasurementUnit.TON,
					com.foodinventory.receiving.MeasurementUnit.GRAM)
					then com.foodinventory.receiving.MeasurementUnit.KG
					else item.measurementUnit end
			""")
	List<ProductWeightRow> monthlyProductWeights(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") ReceiptStatus status);

	@Query("""
			select new com.foodinventory.reporting.ProductReceiptCountRow(product.id, count(distinct receipt.id))
			from com.foodinventory.receiving.GoodsReceipt receipt
			join receipt.items item
			join item.product product
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			  and (:productId is null or product.id = :productId)
			  and (:supplierId is null or receipt.supplier.id = :supplierId)
			  and (:employeeId is null or receipt.receivedBy.id = :employeeId)
			  and (:status is null or receipt.status = :status)
			group by product.id
			""")
	List<ProductReceiptCountRow> monthlyProductReceiptCounts(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") ReceiptStatus status);

	@Query("""
			select count(receipt)
			from com.foodinventory.receiving.GoodsReceipt receipt
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			  and receipt.status = com.foodinventory.receiving.ReceiptStatus.APPROVED
			""")
	long approvedReceipts(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive);

	@Query("""
			select count(item)
			from com.foodinventory.receiving.GoodsReceiptItem item
			join item.goodsReceipt receipt
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			  and item.inspectionStatus = com.foodinventory.receiving.ItemInspectionStatus.FAILED
			""")
	long rejectedItems(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive);

	@Query("""
			select count(item)
			from com.foodinventory.receiving.GoodsReceiptItem item
			join item.goodsReceipt receipt
			where receipt.status = com.foodinventory.receiving.ReceiptStatus.PENDING_INSPECTION
			  and item.inspectionStatus in (
			      com.foodinventory.receiving.ItemInspectionStatus.PENDING,
			      com.foodinventory.receiving.ItemInspectionStatus.CONDITIONAL)
			""")
	long itemsAwaitingInspection();

	@Query("""
			select new com.foodinventory.reporting.ReceivingTrendAggregate(
				year(receipt.receivedAt), month(receipt.receivedAt), day(receipt.receivedAt),
				count(receipt))
			from com.foodinventory.receiving.GoodsReceipt receipt
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			group by year(receipt.receivedAt), month(receipt.receivedAt), day(receipt.receivedAt)
			order by year(receipt.receivedAt), month(receipt.receivedAt), day(receipt.receivedAt)
			""")
	List<ReceivingTrendAggregate> dailyReceivingTrends(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive);

	@Query("""
			select new com.foodinventory.reporting.ReceivingTrendAggregate(
				year(receipt.receivedAt), month(receipt.receivedAt), 1, count(receipt))
			from com.foodinventory.receiving.GoodsReceipt receipt
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			group by year(receipt.receivedAt), month(receipt.receivedAt)
			order by year(receipt.receivedAt), month(receipt.receivedAt)
			""")
	List<ReceivingTrendAggregate> monthlyReceivingTrends(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive);

	@Query("""
			select distinct new com.foodinventory.reporting.EmployeeReportOption(
				employee.id, employee.displayName)
			from com.foodinventory.receiving.GoodsReceipt receipt
			join receipt.receivedBy employee
			order by employee.displayName
			""")
	List<EmployeeReportOption> reportEmployees();

	@Query(value = """
			select count(distinct case when i.inspection_status in ('PASSED', 'FAILED', 'CONDITIONAL')
			                            then i.id end) as inspectedItems,
			       count(distinct case when i.inspection_status = 'PASSED' then i.id end) as passedItems,
			       count(distinct case when i.inspection_status = 'FAILED' then i.id end) as failedItems,
			       count(distinct case when i.inspection_status = 'CONDITIONAL' then i.id end) as conditionalItems,
			       count(distinct case when i.inspection_status = 'PENDING' then i.id end) as pendingItems,
			       count(distinct qi.id) as inspectionRecords,
			       count(distinct case when qi.quantity_verification = 'CORRECT' then qi.id end) as quantityCorrectChecks,
			       count(distinct case when qi.quantity_verification = 'INCORRECT' then qi.id end) as quantityIncorrectChecks,
			       count(distinct case when qi.quantity_verification = 'REQUIRES_REVIEW' then qi.id end) as quantityReviewChecks,
			       count(distinct case when qi.quality_verification = 'ACCEPTABLE' then qi.id end) as qualityAcceptableChecks,
			       count(distinct case when qi.quality_verification = 'UNACCEPTABLE' then qi.id end) as qualityUnacceptableChecks,
			       count(distinct case when qi.quality_verification = 'REQUIRES_REVIEW' then qi.id end) as qualityReviewChecks
			from goods_receipts r
			join goods_receipt_items i on i.goods_receipt_id = r.id
			left join quality_inspections qi on qi.goods_receipt_item_id = i.id
			where r.received_at >= :fromInclusive and r.received_at < :toExclusive
			  and (:productId is null or i.product_id = :productId)
			  and (:supplierId is null or r.supplier_id = :supplierId)
			  and (:employeeId is null or r.received_by_user_id = :employeeId)
			  and (:status is null or r.status = :status)
			""", nativeQuery = true)
	MonthlyQualityAggregate monthlyQuality(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") String status);

	@Query(value = """
			select new com.foodinventory.reporting.ReportItemResponse(
				receipt.id, receipt.receiptReference, receipt.receivedAt,
				item.id, product.id, product.code, product.name, item.weight,
				item.measurementUnit, item.inspectionStatus, supplier.id, employee.id)
			from com.foodinventory.receiving.GoodsReceipt receipt
			join receipt.items item
			join item.product product
			left join receipt.supplier supplier
			join receipt.receivedBy employee
			where receipt.receivedAt >= :fromInclusive and receipt.receivedAt < :toExclusive
			  and item.inspectionStatus in (
			      com.foodinventory.receiving.ItemInspectionStatus.FAILED,
			      com.foodinventory.receiving.ItemInspectionStatus.CONDITIONAL)
			  and (:productId is null or product.id = :productId)
			  and (:supplierId is null or supplier.id = :supplierId)
			  and (:employeeId is null or employee.id = :employeeId)
			  and (:status is null or receipt.status = :status)
			order by receipt.receivedAt desc, item.id asc
			""")
	Page<ReportItemResponse> failedAndConditionalItems(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") ReceiptStatus status,
			Pageable pageable);

	@Query("""
			select new com.foodinventory.reporting.ReceiptHistoryResponse(
				r.id, r.receiptReference, r.receivedAt,
				s.id, s.name, u.id, u.displayName, r.status,
				(select count(i.id) from com.foodinventory.receiving.GoodsReceiptItem i
				 where i.goodsReceipt = r),
				r.createdAt)
			from com.foodinventory.receiving.GoodsReceipt r
			left join r.supplier s
			join r.receivedBy u
			where (:fromInclusive is null or r.receivedAt >= :fromInclusive)
			  and (:toExclusive is null or r.receivedAt < :toExclusive)
			  and (:receiptNumber is null or lower(r.receiptReference) like lower(concat('%', :receiptNumber, '%')))
			  and (:supplierId is null or s.id = :supplierId)
			  and (:employeeId is null or u.id = :employeeId)
			  and (:status is null or r.status = :status)
			  and (:productId is null or exists (
			      select i.id from com.foodinventory.receiving.GoodsReceiptItem i
			      where i.goodsReceipt = r and i.product.id = :productId))
			""")
	Page<ReceiptHistoryResponse> receiptHistory(
			@Param("fromInclusive") Instant fromInclusive,
			@Param("toExclusive") Instant toExclusive,
			@Param("receiptNumber") String receiptNumber,
			@Param("productId") UUID productId,
			@Param("supplierId") UUID supplierId,
			@Param("employeeId") UUID employeeId,
			@Param("status") ReceiptStatus status,
			Pageable pageable);
}
