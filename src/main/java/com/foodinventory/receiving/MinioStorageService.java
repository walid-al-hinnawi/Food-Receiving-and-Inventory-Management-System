package com.foodinventory.receiving;

import io.minio.GetObjectArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.InputStream;

@Service
@ConditionalOnProperty(name = "app.storage.provider", havingValue = "minio", matchIfMissing = true)
public class MinioStorageService implements StorageService {

	private final MinioClient client;
	private final String bucket;

	public MinioStorageService(
			@Value("${app.storage.minio.endpoint}") String endpoint,
			@Value("${app.storage.minio.access-key}") String accessKey,
			@Value("${app.storage.minio.secret-key}") String secretKey,
			@Value("${app.storage.minio.bucket}") String bucket) {
		this.client = MinioClient.builder()
				.endpoint(endpoint)
				.credentials(accessKey, secretKey)
				.build();
		this.bucket = bucket;
	}

	@Override
	public void store(String storageKey, InputStream content, long size, String contentType) {
		try {
			client.putObject(PutObjectArgs.builder()
					.bucket(bucket)
					.object(storageKey)
					.stream(content, size, -1)
					.contentType(contentType)
					.build());
		} catch (Exception exception) {
			throw storageFailure("Unable to store the attachment.", exception);
		}
	}

	@Override
	public InputStream load(String storageKey) {
		try {
			return client.getObject(GetObjectArgs.builder()
					.bucket(bucket)
					.object(storageKey)
					.build());
		} catch (Exception exception) {
			throw storageFailure("Unable to retrieve the attachment.", exception);
		}
	}

	@Override
	public void delete(String storageKey) {
		try {
			client.removeObject(RemoveObjectArgs.builder()
					.bucket(bucket)
					.object(storageKey)
					.build());
		} catch (Exception exception) {
			throw storageFailure("Unable to remove the attachment from storage.", exception);
		}
	}

	private StorageUnavailableException storageFailure(String message, Exception exception) {
		if (exception instanceof InterruptedException) {
			Thread.currentThread().interrupt();
		}
		return new StorageUnavailableException(message, exception);
	}
}
