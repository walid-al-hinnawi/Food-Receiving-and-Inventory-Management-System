package com.foodinventory.receiving;

import com.foodinventory.audit.AuditLogService;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.common.api.PageResponse;
import com.foodinventory.user.User;
import com.foodinventory.user.UserRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
public class QualityInspectionService {

	private final GoodsReceiptItemRepository itemRepository;
	private final GoodsReceiptRepository receiptRepository;
	private final QualityInspectionRepository inspectionRepository;
	private final UserRepository userRepository;
	private final QualityInspectionMapper mapper;
	private final AuditLogService auditLogService;

	public QualityInspectionService(
			GoodsReceiptItemRepository itemRepository,
			GoodsReceiptRepository receiptRepository,
			QualityInspectionRepository inspectionRepository,
			UserRepository userRepository,
			QualityInspectionMapper mapper,
			AuditLogService auditLogService) {
		this.itemRepository = itemRepository;
		this.receiptRepository = receiptRepository;
		this.inspectionRepository = inspectionRepository;
		this.userRepository = userRepository;
		this.mapper = mapper;
		this.auditLogService = auditLogService;
	}

	@Transactional(readOnly = true)
	public PageResponse<PendingInspectionResponse> pending(Pageable pageable) {
		if (pageable.getPageSize() > 100) {
			throw new InvalidCatalogQueryException("Page size cannot exceed 100.");
		}
		Page<PendingInspectionResponse> result = itemRepository.findPendingInspections(
						ReceiptStatus.PENDING_INSPECTION,
						List.of(ItemInspectionStatus.PENDING, ItemInspectionStatus.CONDITIONAL),
						pageable)
				.map(mapper::toPendingResponse);
		return PageResponse.from(result);
	}

	@Transactional
	public QualityInspectionResponse record(UUID itemId, InspectionRequest request, UUID inspectorId) {
		GoodsReceiptItem item = itemRepository.findById(itemId).orElseThrow(ReceiptItemNotFoundException::new);
		GoodsReceipt receipt = receiptRepository.findByIdForUpdate(item.getGoodsReceipt().getId())
				.orElseThrow(ReceiptNotFoundException::new);
		if (receipt.getStatus() != ReceiptStatus.PENDING_INSPECTION) {
			throw new InvalidReceiptTransitionException("Only items on receipts pending inspection can be inspected.");
		}
		ItemInspectionStatus previousStatus = item.getInspectionStatus();

		User inspector = userRepository.findWithRolesById(inspectorId)
				.filter(User::isActive)
				.orElseThrow(() -> new InvalidReceiptDataException("Authenticated inspector is no longer active."));
		ItemInspectionStatus result = resultFor(request);

		QualityInspection inspection = new QualityInspection();
		inspection.setGoodsReceiptItem(item);
		inspection.setInspectedBy(inspector);
		inspection.setResult(result);
		inspection.setQuantityVerification(request.quantityVerification());
		inspection.setQualityVerification(request.qualityVerification());
		inspection.setNotes(request.notes() == null || request.notes().isBlank() ? null : request.notes().trim());
		inspection.setInspectedAt(Instant.now());

		item.setInspectionStatus(result);
		item.getInspections().add(inspection);
		inspectionRepository.saveAndFlush(inspection);
		auditLogService.record(inspectorId, "QUALITY_INSPECTION_RECORDED", "QualityInspection",
				inspection.getId(),
				java.util.Map.of("receiptItemId", item.getId(), "inspectionStatus", previousStatus),
				java.util.Map.of(
						"receiptItemId", item.getId(),
						"inspectionStatus", result,
						"quantityVerification", request.quantityVerification(),
						"qualityVerification", request.qualityVerification()),
				null);
		return mapper.toResponse(inspection);
	}

	@Transactional(readOnly = true)
	public List<QualityInspectionResponse> history(UUID itemId) {
		if (!itemRepository.existsById(itemId)) {
			throw new ReceiptItemNotFoundException();
		}
		return inspectionRepository.findAllByGoodsReceiptItemIdOrderByInspectedAtAscIdAsc(itemId)
				.stream()
				.map(mapper::toResponse)
				.toList();
	}

	@Transactional(readOnly = true)
	public QualityInspectionResponse get(UUID id) {
		return inspectionRepository.findById(id)
				.map(mapper::toResponse)
				.orElseThrow(InspectionNotFoundException::new);
	}

	private ItemInspectionStatus resultFor(InspectionRequest request) {
		if (request.quantityVerification() == QuantityVerificationResult.INCORRECT
				|| request.qualityVerification() == QualityVerificationResult.UNACCEPTABLE) {
			return ItemInspectionStatus.FAILED;
		}
		if (request.quantityVerification() == QuantityVerificationResult.REQUIRES_REVIEW
				|| request.qualityVerification() == QualityVerificationResult.REQUIRES_REVIEW) {
			return ItemInspectionStatus.CONDITIONAL;
		}
		return ItemInspectionStatus.PASSED;
	}
}
