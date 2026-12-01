package com.foodinventory.receiving;

import com.foodinventory.common.api.PageResponse;
import jakarta.validation.Valid;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@PreAuthorize("hasAnyRole('ADMIN', 'QUALITY_INSPECTOR')")
public class QualityInspectionController {

	private final QualityInspectionService inspectionService;

	public QualityInspectionController(QualityInspectionService inspectionService) {
		this.inspectionService = inspectionService;
	}

	@GetMapping("/api/v1/inspections/pending")
	public PageResponse<PendingInspectionResponse> pending(
			@PageableDefault(size = 20, sort = "createdAt", direction = Sort.Direction.ASC) Pageable pageable) {
		return inspectionService.pending(pageable);
	}

	@PostMapping("/api/v1/receipt-items/{id}/inspections")
	@ResponseStatus(HttpStatus.CREATED)
	public QualityInspectionResponse record(
			@PathVariable UUID id,
			@Valid @RequestBody InspectionRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return inspectionService.record(id, request, UUID.fromString(jwt.getSubject()));
	}

	@GetMapping("/api/v1/receipt-items/{id}/inspections")
	public List<QualityInspectionResponse> history(@PathVariable UUID id) {
		return inspectionService.history(id);
	}

	@GetMapping("/api/v1/inspections/{id}")
	public QualityInspectionResponse get(@PathVariable UUID id) {
		return inspectionService.get(id);
	}
}
