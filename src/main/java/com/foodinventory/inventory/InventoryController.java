package com.foodinventory.inventory;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
public class InventoryController {

	private final InventoryService inventoryService;

	public InventoryController(InventoryService inventoryService) {
		this.inventoryService = inventoryService;
	}

	@GetMapping("/warehouses")
	public List<WarehouseResponse> warehouses() {
		return inventoryService.warehouses();
	}

	@PostMapping("/warehouses")
	@ResponseStatus(HttpStatus.CREATED)
	public WarehouseResponse createWarehouse(@Valid @RequestBody WarehouseRequest request) {
		return inventoryService.createWarehouse(request);
	}

	@GetMapping("/inventory/balances")
	public List<InventoryBalanceResponse> balances(@RequestParam(required = false) UUID warehouseId) {
		return inventoryService.balances(warehouseId);
	}

	@GetMapping("/inventory/movements")
	public List<InventoryMovementResponse> movements(@RequestParam(required = false) UUID warehouseId) {
		return inventoryService.movements(warehouseId);
	}

	@PostMapping("/inventory/issues")
	@ResponseStatus(HttpStatus.CREATED)
	public InventoryMovementResponse issue(
			@Valid @RequestBody InventoryIssueRequest request, @AuthenticationPrincipal Jwt jwt) {
		return inventoryService.issue(request, UUID.fromString(jwt.getSubject()));
	}

	@PostMapping("/inventory/adjustments")
	@ResponseStatus(HttpStatus.CREATED)
	public InventoryMovementResponse adjust(
			@Valid @RequestBody InventoryAdjustmentRequest request, @AuthenticationPrincipal Jwt jwt) {
		return inventoryService.adjust(request, UUID.fromString(jwt.getSubject()));
	}

	@PostMapping("/inventory/transfers")
	@ResponseStatus(HttpStatus.CREATED)
	public List<InventoryMovementResponse> transfer(
			@Valid @RequestBody InventoryTransferRequest request, @AuthenticationPrincipal Jwt jwt) {
		return inventoryService.transfer(request, UUID.fromString(jwt.getSubject()));
	}
}
