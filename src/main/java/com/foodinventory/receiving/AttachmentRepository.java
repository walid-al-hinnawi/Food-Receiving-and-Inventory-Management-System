package com.foodinventory.receiving;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

public interface AttachmentRepository extends JpaRepository<Attachment, UUID> {

	List<Attachment> findAllByGoodsReceiptItemIdOrderByCreatedAtAsc(UUID goodsReceiptItemId);

	boolean existsByObjectKey(String objectKey);
}
