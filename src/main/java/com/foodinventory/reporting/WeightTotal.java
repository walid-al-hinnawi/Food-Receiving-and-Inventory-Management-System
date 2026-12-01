package com.foodinventory.reporting;

import com.foodinventory.receiving.MeasurementUnit;

import java.math.BigDecimal;

public record WeightTotal(MeasurementUnit unit, BigDecimal totalWeight) {
}
