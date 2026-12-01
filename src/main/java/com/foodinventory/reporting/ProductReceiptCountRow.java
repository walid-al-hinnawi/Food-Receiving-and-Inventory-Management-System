package com.foodinventory.reporting;

import java.util.UUID;

public record ProductReceiptCountRow(UUID productId, Long receiptCount) {
}
