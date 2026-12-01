package com.foodinventory.receiving;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "receipt_number_counter")
public class ReceiptNumberCounter {

	@Id
	private Integer id;

	@Column(name = "counter_year", nullable = false)
	private int year;

	@Column(name = "last_value", nullable = false)
	private long lastValue;

	public ReceiptNumberCounter() {
	}

	public long nextValue(int currentYear) {
		if (year != currentYear) {
			year = currentYear;
			lastValue = 0;
		}
		lastValue++;
		return lastValue;
	}
}
