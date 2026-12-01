package com.foodinventory.receiving;

import java.io.InputStream;

public interface StorageService {

	void store(String storageKey, InputStream content, long size, String contentType);

	InputStream load(String storageKey);

	void delete(String storageKey);
}
