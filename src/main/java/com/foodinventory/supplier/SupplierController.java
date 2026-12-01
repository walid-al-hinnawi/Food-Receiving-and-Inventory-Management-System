package com.foodinventory.supplier;

import com.foodinventory.common.api.PageResponse;
import jakarta.validation.Valid;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/suppliers")
public class SupplierController {

	private final SupplierService supplierService;

	public SupplierController(SupplierService supplierService) {
		this.supplierService = supplierService;
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public SupplierResponse create(
			@Valid @RequestBody SupplierRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return supplierService.create(request, UUID.fromString(jwt.getSubject()));
	}

	@GetMapping
	public PageResponse<SupplierResponse> search(
			@RequestParam(required = false) String search,
			@RequestParam(required = false) Boolean active,
			@PageableDefault(size = 20, sort = "name", direction = Sort.Direction.ASC) Pageable pageable) {
		return supplierService.search(search, active, pageable);
	}

	@GetMapping("/{id}")
	public SupplierResponse get(@PathVariable UUID id) {
		return supplierService.get(id);
	}

	@PutMapping("/{id}")
	public SupplierResponse update(
			@PathVariable UUID id,
			@Valid @RequestBody SupplierRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return supplierService.update(id, request, UUID.fromString(jwt.getSubject()));
	}

	@PatchMapping("/{id}/status")
	public SupplierResponse setActive(
			@PathVariable UUID id,
			@Valid @RequestBody SupplierStatusRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return supplierService.setActive(id, request.active(), UUID.fromString(jwt.getSubject()));
	}

	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void delete(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
		supplierService.delete(id, UUID.fromString(jwt.getSubject()));
	}
}
