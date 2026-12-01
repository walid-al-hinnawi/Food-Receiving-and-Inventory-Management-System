package com.foodinventory.receiving;

import jakarta.validation.constraints.Size;

public record ReceiptRejectionRequest(@Size(max = 1000) String reason) {
}
