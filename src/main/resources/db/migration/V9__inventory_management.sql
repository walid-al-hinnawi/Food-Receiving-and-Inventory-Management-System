CREATE TABLE warehouses (
    id UUID PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    default_warehouse BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_warehouses_name UNIQUE (name)
);

INSERT INTO warehouses (id, name, active, default_warehouse, created_at, updated_at)
VALUES ('00000000-0000-0000-0000-000000000001', 'Main Warehouse', TRUE, TRUE, NOW(), NOW());

CREATE TABLE warehouse_balances (
    id UUID PRIMARY KEY,
    warehouse_id UUID NOT NULL REFERENCES warehouses (id),
    product_id UUID NOT NULL REFERENCES products (id),
    on_hand NUMERIC(19, 3) NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_warehouse_balance_location_product UNIQUE (warehouse_id, product_id),
    CONSTRAINT ck_warehouse_balance_precision CHECK (on_hand = ROUND(on_hand, 3))
);

CREATE TABLE inventory_movements (
    id UUID PRIMARY KEY,
    warehouse_id UUID NOT NULL REFERENCES warehouses (id),
    counterparty_warehouse_id UUID REFERENCES warehouses (id),
    product_id UUID NOT NULL REFERENCES products (id),
    receipt_id UUID REFERENCES goods_receipts (id),
    receipt_item_id UUID REFERENCES goods_receipt_items (id),
    performed_by_user_id UUID REFERENCES app_users (id),
    movement_type VARCHAR(24) NOT NULL,
    quantity NUMERIC(19, 3) NOT NULL,
    balance_before NUMERIC(19, 3) NOT NULL,
    balance_after NUMERIC(19, 3) NOT NULL,
    reason VARCHAR(500),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    CONSTRAINT uk_inventory_movement_receipt_item UNIQUE (receipt_item_id),
    CONSTRAINT ck_inventory_movement_type CHECK
        (movement_type IN ('RECEIPT', 'ISSUE', 'ADJUSTMENT', 'TRANSFER_IN', 'TRANSFER_OUT')),
    CONSTRAINT ck_inventory_movement_quantity CHECK (quantity <> 0),
    CONSTRAINT ck_inventory_movement_precision CHECK
        (quantity = ROUND(quantity, 3) AND balance_before = ROUND(balance_before, 3)
            AND balance_after = ROUND(balance_after, 3))
);

CREATE INDEX idx_inventory_movements_warehouse_created
    ON inventory_movements (warehouse_id, created_at DESC);
CREATE INDEX idx_inventory_movements_product_created
    ON inventory_movements (product_id, created_at DESC);

INSERT INTO inventory_movements (
    id, warehouse_id, product_id, performed_by_user_id,
    movement_type, quantity, balance_before, balance_after, reason, created_at
)
SELECT
    p.id,
    '00000000-0000-0000-0000-000000000001',
    p.id,
    NULL,
    'ADJUSTMENT',
    SUM(CASE
        WHEN gri.measurement_unit = p.default_measurement_unit THEN gri.weight
        WHEN gri.measurement_unit = 'TON' AND p.default_measurement_unit = 'KG' THEN gri.weight * 1000
        WHEN gri.measurement_unit = 'TON' AND p.default_measurement_unit = 'GRAM' THEN gri.weight * 1000000
        WHEN gri.measurement_unit = 'KG' AND p.default_measurement_unit = 'TON' THEN gri.weight / 1000
        WHEN gri.measurement_unit = 'KG' AND p.default_measurement_unit = 'GRAM' THEN gri.weight * 1000
        WHEN gri.measurement_unit = 'GRAM' AND p.default_measurement_unit = 'TON' THEN gri.weight / 1000000
        WHEN gri.measurement_unit = 'GRAM' AND p.default_measurement_unit = 'KG' THEN gri.weight / 1000
        ELSE gri.weight
    END)::NUMERIC(19, 3),
    0,
    SUM(CASE
        WHEN gri.measurement_unit = p.default_measurement_unit THEN gri.weight
        WHEN gri.measurement_unit = 'TON' AND p.default_measurement_unit = 'KG' THEN gri.weight * 1000
        WHEN gri.measurement_unit = 'TON' AND p.default_measurement_unit = 'GRAM' THEN gri.weight * 1000000
        WHEN gri.measurement_unit = 'KG' AND p.default_measurement_unit = 'TON' THEN gri.weight / 1000
        WHEN gri.measurement_unit = 'KG' AND p.default_measurement_unit = 'GRAM' THEN gri.weight * 1000
        WHEN gri.measurement_unit = 'GRAM' AND p.default_measurement_unit = 'TON' THEN gri.weight / 1000000
        WHEN gri.measurement_unit = 'GRAM' AND p.default_measurement_unit = 'KG' THEN gri.weight / 1000
        ELSE gri.weight
    END)::NUMERIC(19, 3),
    'Opening stock migrated from approved receipts',
    NOW()
FROM goods_receipts gr
JOIN goods_receipt_items gri ON gri.goods_receipt_id = gr.id
JOIN products p ON p.id = gri.product_id
WHERE gr.status = 'APPROVED'
GROUP BY p.id;

INSERT INTO warehouse_balances (id, warehouse_id, product_id, on_hand, created_at, updated_at)
SELECT id, warehouse_id, product_id, balance_after, NOW(), NOW()
FROM inventory_movements
WHERE movement_type = 'ADJUSTMENT'
  AND reason = 'Opening stock migrated from approved receipts';
