package com.foodinventory.receiving;

import java.util.UUID;

public record AttachmentDeletion(UUID operationId, String storageKey) {
}
