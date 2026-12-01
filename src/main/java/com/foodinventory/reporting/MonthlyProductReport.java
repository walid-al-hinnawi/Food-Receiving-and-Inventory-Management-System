package com.foodinventory.reporting;

import java.util.List;

public record MonthlyProductReport(int year, int month, List<MonthlyProductTotal> products) {
}
