ALTER TABLE goods_receipt_items
    DROP CONSTRAINT ck_receipt_items_inspection_status;

UPDATE goods_receipt_items
SET inspection_status = CASE inspection_status
    WHEN 'APPROVED' THEN 'PASSED'
    WHEN 'REJECTED' THEN 'FAILED'
    ELSE inspection_status
END;

ALTER TABLE goods_receipt_items
    ADD CONSTRAINT ck_receipt_items_inspection_status
        CHECK (inspection_status IN ('PENDING', 'PASSED', 'FAILED', 'CONDITIONAL'));

ALTER TABLE quality_inspections
    ADD COLUMN quantity_verification VARCHAR(24);

ALTER TABLE quality_inspections
    ADD COLUMN quality_verification VARCHAR(24);

UPDATE quality_inspections
SET result = CASE UPPER(result)
        WHEN 'APPROVED' THEN 'PASSED'
        WHEN 'REJECTED' THEN 'FAILED'
        WHEN 'PASSED' THEN 'PASSED'
        WHEN 'FAILED' THEN 'FAILED'
        WHEN 'CONDITIONAL' THEN 'CONDITIONAL'
        ELSE 'PENDING'
    END,
    quantity_verification = CASE UPPER(result)
        WHEN 'APPROVED' THEN 'CORRECT'
        WHEN 'PASSED' THEN 'CORRECT'
        WHEN 'REJECTED' THEN 'INCORRECT'
        WHEN 'FAILED' THEN 'INCORRECT'
        ELSE 'REQUIRES_REVIEW'
    END,
    quality_verification = CASE UPPER(result)
        WHEN 'APPROVED' THEN 'ACCEPTABLE'
        WHEN 'PASSED' THEN 'ACCEPTABLE'
        WHEN 'REJECTED' THEN 'UNACCEPTABLE'
        WHEN 'FAILED' THEN 'UNACCEPTABLE'
        ELSE 'REQUIRES_REVIEW'
    END;

ALTER TABLE quality_inspections
    ALTER COLUMN quantity_verification SET NOT NULL;

ALTER TABLE quality_inspections
    ALTER COLUMN quality_verification SET NOT NULL;

ALTER TABLE quality_inspections
    ADD CONSTRAINT ck_quality_inspections_result
        CHECK (result IN ('PENDING', 'PASSED', 'FAILED', 'CONDITIONAL'));

ALTER TABLE quality_inspections
    ADD CONSTRAINT ck_quality_inspections_quantity
        CHECK (quantity_verification IN ('CORRECT', 'INCORRECT', 'REQUIRES_REVIEW'));

ALTER TABLE quality_inspections
    ADD CONSTRAINT ck_quality_inspections_quality
        CHECK (quality_verification IN ('ACCEPTABLE', 'UNACCEPTABLE', 'REQUIRES_REVIEW'));

CREATE INDEX idx_receipt_items_receipt_inspection
    ON goods_receipt_items (goods_receipt_id, inspection_status);
CREATE INDEX idx_quality_inspections_item_date
    ON quality_inspections (goods_receipt_item_id, inspected_at);
