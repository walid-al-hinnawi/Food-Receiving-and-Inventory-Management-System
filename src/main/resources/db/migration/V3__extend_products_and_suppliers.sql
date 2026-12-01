ALTER TABLE products
    ADD COLUMN default_measurement_unit VARCHAR(16) NOT NULL DEFAULT 'KG';

ALTER TABLE products
    ADD COLUMN category VARCHAR(120);

ALTER TABLE products
    ALTER COLUMN default_measurement_unit DROP DEFAULT;

ALTER TABLE products
    ADD CONSTRAINT ck_products_default_measurement_unit
        CHECK (default_measurement_unit IN ('KG', 'TON', 'GRAM', 'PIECE', 'LITER'));

ALTER TABLE suppliers
    ADD COLUMN address VARCHAR(500) NOT NULL DEFAULT '';

ALTER TABLE suppliers
    ALTER COLUMN address DROP DEFAULT;

ALTER TABLE suppliers
    ADD COLUMN notes VARCHAR(2000);

UPDATE suppliers SET phone = '' WHERE phone IS NULL;

ALTER TABLE suppliers
    ALTER COLUMN phone SET NOT NULL;

UPDATE products SET code = UPPER(code);

ALTER TABLE products
    ADD CONSTRAINT ck_products_code_uppercase CHECK (code = UPPER(code));

CREATE INDEX idx_products_name ON products (name);
CREATE INDEX idx_products_category ON products (category);
CREATE INDEX idx_products_active ON products (active);
CREATE INDEX idx_suppliers_name ON suppliers (name);
CREATE INDEX idx_suppliers_active ON suppliers (active);
