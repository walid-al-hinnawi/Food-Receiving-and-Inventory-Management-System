package com.foodinventory.inventory;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record WarehouseRequest(
		@NotBlank @Size(max = 120) String name) {
}
