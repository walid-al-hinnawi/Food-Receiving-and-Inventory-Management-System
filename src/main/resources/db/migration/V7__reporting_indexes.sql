CREATE INDEX idx_goods_receipts_date_status
    ON goods_receipts (received_at, status);
CREATE INDEX idx_goods_receipts_date_supplier
    ON goods_receipts (received_at, supplier_id);
CREATE INDEX idx_goods_receipts_date_employee
    ON goods_receipts (received_at, received_by_user_id);
CREATE INDEX idx_receipt_items_product_receipt
    ON goods_receipt_items (product_id, goods_receipt_id);
CREATE INDEX idx_receipt_items_receipt_unit
    ON goods_receipt_items (goods_receipt_id, measurement_unit);
CREATE INDEX idx_receipt_items_inspection_receipt
    ON goods_receipt_items (inspection_status, goods_receipt_id);
