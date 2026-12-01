package com.foodinventory.receiving;

import java.io.InputStream;

public record AttachmentDownload(AttachmentResponse metadata, InputStream content) {
}
