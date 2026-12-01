package com.foodinventory.receiving;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public record GoodsReceiptRequest(
		@NotNull LocalDate receivingDate,
		UUID supplierId,
		@Size(max = 2000) String notes,
		@NotEmpty List<@Valid ReceiptItemRequest> items) {
}
