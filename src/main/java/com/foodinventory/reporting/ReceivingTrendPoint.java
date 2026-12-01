package com.foodinventory.reporting;

import java.time.LocalDate;

public record ReceivingTrendPoint(LocalDate period, long receipts) {
}
