ALTER TABLE goods_receipts
    ADD COLUMN notes VARCHAR(2000);

ALTER TABLE goods_receipts
    ALTER COLUMN supplier_id DROP NOT NULL;

UPDATE goods_receipts
SET status = 'DRAFT'
WHERE status NOT IN ('DRAFT', 'PENDING_INSPECTION', 'APPROVED', 'REJECTED', 'CANCELLED');

ALTER TABLE goods_receipt_items
    ADD COLUMN inspection_status VARCHAR(24) NOT NULL DEFAULT 'PENDING';

ALTER TABLE goods_receipt_items
    ALTER COLUMN inspection_status DROP DEFAULT;

ALTER TABLE goods_receipts
    ADD CONSTRAINT ck_goods_receipts_status
        CHECK (status IN ('DRAFT', 'PENDING_INSPECTION', 'APPROVED', 'REJECTED', 'CANCELLED'));

ALTER TABLE goods_receipt_items
    ADD CONSTRAINT ck_receipt_items_inspection_status
        CHECK (inspection_status IN ('PENDING', 'APPROVED', 'REJECTED'));

ALTER TABLE goods_receipt_items
    ADD CONSTRAINT ck_receipt_items_measurement_unit
        CHECK (measurement_unit IN ('KG', 'TON', 'GRAM', 'PIECE', 'LITER'));

CREATE TABLE receipt_number_counter (
    id INTEGER PRIMARY KEY,
    counter_year INTEGER NOT NULL,
    last_value BIGINT NOT NULL,
    CONSTRAINT ck_receipt_number_counter_id CHECK (id = 1),
    CONSTRAINT ck_receipt_number_counter_value CHECK (last_value >= 0)
);

INSERT INTO receipt_number_counter (id, counter_year, last_value)
VALUES (1, EXTRACT(YEAR FROM CURRENT_TIMESTAMP), 0);

CREATE INDEX idx_goods_receipts_status ON goods_receipts (status);
CREATE INDEX idx_receipt_items_inspection_status ON goods_receipt_items (inspection_status);
