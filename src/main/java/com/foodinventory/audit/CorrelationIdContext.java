package com.foodinventory.audit;

public final class CorrelationIdContext {

	private static final ThreadLocal<String> CURRENT = new ThreadLocal<>();

	private CorrelationIdContext() {
	}

	static void set(String correlationId) {
		CURRENT.set(correlationId);
	}

	static void clear() {
		CURRENT.remove();
	}

	public static String current() {
		return CURRENT.get();
	}
}
