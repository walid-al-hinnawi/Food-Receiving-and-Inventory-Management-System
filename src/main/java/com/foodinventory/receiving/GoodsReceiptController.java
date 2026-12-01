package com.foodinventory.receiving;

import com.foodinventory.common.api.PageResponse;
import jakarta.validation.Valid;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/receipts")
public class GoodsReceiptController {

	private final GoodsReceiptService goodsReceiptService;

	public GoodsReceiptController(GoodsReceiptService goodsReceiptService) {
		this.goodsReceiptService = goodsReceiptService;
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public GoodsReceiptResponse create(
			@Valid @RequestBody GoodsReceiptRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return goodsReceiptService.create(request, UUID.fromString(jwt.getSubject()));
	}

	@GetMapping
	public PageResponse<GoodsReceiptSummaryResponse> search(
			@RequestParam(required = false) String receiptNumber,
			@RequestParam(required = false) LocalDate from,
			@RequestParam(required = false) LocalDate to,
			@RequestParam(required = false) YearMonth month,
			@RequestParam(required = false) UUID productId,
			@RequestParam(required = false) UUID supplierId,
			@RequestParam(required = false) UUID employeeId,
			@RequestParam(required = false) ReceiptStatus status,
			@PageableDefault(size = 20, sort = "receivedAt", direction = Sort.Direction.DESC) Pageable pageable) {
		return goodsReceiptService.search(
				receiptNumber, from, to, month, productId, supplierId, employeeId, status, pageable);
	}

	@GetMapping("/{id}")
	public GoodsReceiptResponse get(@PathVariable UUID id) {
		return goodsReceiptService.get(id);
	}

	@PutMapping("/{id}")
	public GoodsReceiptResponse update(
			@PathVariable UUID id,
			@Valid @RequestBody GoodsReceiptRequest request,
			@AuthenticationPrincipal Jwt jwt,
			Authentication authentication) {
		return goodsReceiptService.update(id, request, UUID.fromString(jwt.getSubject()), isAdmin(authentication));
	}

	@PostMapping("/{id}/submit")
	public GoodsReceiptResponse submit(
			@PathVariable UUID id,
			@AuthenticationPrincipal Jwt jwt,
			Authentication authentication) {
		return goodsReceiptService.submit(id, UUID.fromString(jwt.getSubject()), isAdmin(authentication));
	}

	@PostMapping("/{id}/approve")
	public GoodsReceiptResponse approve(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
		return goodsReceiptService.approve(id, UUID.fromString(jwt.getSubject()));
	}

	@PostMapping("/{id}/reject")
	public GoodsReceiptResponse reject(
			@PathVariable UUID id,
			@Valid @RequestBody(required = false) ReceiptRejectionRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return goodsReceiptService.reject(id, UUID.fromString(jwt.getSubject()),
				request == null ? null : request.reason());
	}

	@PostMapping("/{id}/cancel")
	public GoodsReceiptResponse cancel(
			@PathVariable UUID id,
			@AuthenticationPrincipal Jwt jwt,
			Authentication authentication) {
		return goodsReceiptService.cancel(id, UUID.fromString(jwt.getSubject()), isAdmin(authentication));
	}

	private boolean isAdmin(Authentication authentication) {
		return authentication.getAuthorities().stream()
				.anyMatch(authority -> authority.getAuthority().equals("ROLE_ADMIN"));
	}
}
