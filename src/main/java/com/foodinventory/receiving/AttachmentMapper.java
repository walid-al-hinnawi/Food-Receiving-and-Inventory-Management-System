package com.foodinventory.receiving;

import org.springframework.stereotype.Component;

@Component
public class AttachmentMapper {

	public AttachmentResponse toResponse(Attachment attachment) {
		return new AttachmentResponse(
				attachment.getId(),
				attachment.getGoodsReceiptItem().getId(),
				attachment.getOriginalFilename(),
				attachment.getContentType(),
				attachment.getSizeBytes(),
				attachment.getUploadedBy().getId(),
				attachment.getUploadedBy().getDisplayName(),
				attachment.getCreatedAt());
	}
}
