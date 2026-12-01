package com.foodinventory.product;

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
@RequestMapping("/api/v1/products")
public class ProductController {

	private final ProductService productService;

	public ProductController(ProductService productService) {
		this.productService = productService;
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public ProductResponse create(
			@Valid @RequestBody ProductRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return productService.create(request, UUID.fromString(jwt.getSubject()));
	}

	@GetMapping
	public PageResponse<ProductResponse> search(
			@RequestParam(required = false) String name,
			@RequestParam(required = false) String code,
			@RequestParam(required = false) Boolean active,
			@PageableDefault(size = 20, sort = "name", direction = Sort.Direction.ASC) Pageable pageable) {
		return productService.search(name, code, active, pageable);
	}

	@GetMapping("/{id}")
	public ProductResponse get(@PathVariable UUID id) {
		return productService.get(id);
	}

	@PutMapping("/{id}")
	public ProductResponse update(
			@PathVariable UUID id,
			@Valid @RequestBody ProductRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return productService.update(id, request, UUID.fromString(jwt.getSubject()));
	}

	@PatchMapping("/{id}/status")
	public ProductResponse setActive(
			@PathVariable UUID id,
			@Valid @RequestBody ProductStatusRequest request,
			@AuthenticationPrincipal Jwt jwt) {
		return productService.setActive(id, request.active(), UUID.fromString(jwt.getSubject()));
	}

	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void delete(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
		productService.delete(id, UUID.fromString(jwt.getSubject()));
	}
}
