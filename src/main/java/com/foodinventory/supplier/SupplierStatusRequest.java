package com.foodinventory.supplier;

import jakarta.validation.constraints.NotNull;

public record SupplierStatusRequest(@NotNull Boolean active) {
}
