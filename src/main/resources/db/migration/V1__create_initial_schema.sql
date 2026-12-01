CREATE TABLE app_users (
    id UUID PRIMARY KEY,
    email VARCHAR(320) NOT NULL,
    display_name VARCHAR(160) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_app_users_email UNIQUE (email)
);

CREATE TABLE roles (
    id UUID PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    description VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_roles_name UNIQUE (name)
);

CREATE TABLE user_roles (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL,
    role_id UUID NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_user_roles_user_role UNIQUE (user_id, role_id),
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES app_users (id),
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles (id)
);

CREATE TABLE products (
    id UUID PRIMARY KEY,
    code VARCHAR(64) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description VARCHAR(1000),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_products_code UNIQUE (code)
);

CREATE TABLE suppliers (
    id UUID PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    contact_name VARCHAR(160),
    email VARCHAR(320),
    phone VARCHAR(40),
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL
);

CREATE TABLE goods_receipts (
    id UUID PRIMARY KEY,
    receipt_reference VARCHAR(80) NOT NULL,
    supplier_id UUID NOT NULL,
    received_by_user_id UUID NOT NULL,
    received_at TIMESTAMP WITH TIME ZONE NOT NULL,
    status VARCHAR(32) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_goods_receipts_reference UNIQUE (receipt_reference),
    CONSTRAINT fk_goods_receipts_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers (id),
    CONSTRAINT fk_goods_receipts_receiver FOREIGN KEY (received_by_user_id) REFERENCES app_users (id)
);

CREATE TABLE goods_receipt_items (
    id UUID PRIMARY KEY,
    goods_receipt_id UUID NOT NULL,
    product_id UUID NOT NULL,
    weight NUMERIC(12, 3) NOT NULL,
    measurement_unit VARCHAR(24) NOT NULL,
    notes VARCHAR(1000),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT ck_goods_receipt_items_weight_positive CHECK (weight > 0),
    CONSTRAINT fk_receipt_items_receipt FOREIGN KEY (goods_receipt_id) REFERENCES goods_receipts (id),
    CONSTRAINT fk_receipt_items_product FOREIGN KEY (product_id) REFERENCES products (id)
);

CREATE TABLE quality_inspections (
    id UUID PRIMARY KEY,
    goods_receipt_item_id UUID NOT NULL,
    inspected_by_user_id UUID NOT NULL,
    result VARCHAR(32) NOT NULL,
    notes VARCHAR(2000),
    inspected_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT fk_inspections_receipt_item FOREIGN KEY (goods_receipt_item_id) REFERENCES goods_receipt_items (id),
    CONSTRAINT fk_inspections_inspector FOREIGN KEY (inspected_by_user_id) REFERENCES app_users (id)
);

CREATE TABLE attachments (
    id UUID PRIMARY KEY,
    goods_receipt_item_id UUID NOT NULL,
    uploaded_by_user_id UUID NOT NULL,
    object_key VARCHAR(512) NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    content_type VARCHAR(127) NOT NULL,
    size_bytes BIGINT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_attachments_object_key UNIQUE (object_key),
    CONSTRAINT ck_attachments_size_nonnegative CHECK (size_bytes >= 0),
    CONSTRAINT fk_attachments_receipt_item FOREIGN KEY (goods_receipt_item_id) REFERENCES goods_receipt_items (id),
    CONSTRAINT fk_attachments_uploader FOREIGN KEY (uploaded_by_user_id) REFERENCES app_users (id)
);

CREATE TABLE audit_logs (
    id UUID PRIMARY KEY,
    actor_user_id UUID,
    action VARCHAR(120) NOT NULL,
    entity_type VARCHAR(120) NOT NULL,
    entity_id UUID,
    details VARCHAR(4000),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT fk_audit_logs_actor FOREIGN KEY (actor_user_id) REFERENCES app_users (id) ON DELETE SET NULL
);

CREATE INDEX idx_user_roles_user_id ON user_roles (user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles (role_id);
CREATE INDEX idx_goods_receipts_supplier_id ON goods_receipts (supplier_id);
CREATE INDEX idx_goods_receipts_received_by_user_id ON goods_receipts (received_by_user_id);
CREATE INDEX idx_goods_receipts_received_at ON goods_receipts (received_at);
CREATE INDEX idx_receipt_items_receipt_id ON goods_receipt_items (goods_receipt_id);
CREATE INDEX idx_receipt_items_product_id ON goods_receipt_items (product_id);
CREATE INDEX idx_quality_inspections_item_id ON quality_inspections (goods_receipt_item_id);
CREATE INDEX idx_quality_inspections_inspected_by_user_id ON quality_inspections (inspected_by_user_id);
CREATE INDEX idx_attachments_item_id ON attachments (goods_receipt_item_id);
CREATE INDEX idx_audit_logs_actor_user_id ON audit_logs (actor_user_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs (entity_type, entity_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs (created_at);
