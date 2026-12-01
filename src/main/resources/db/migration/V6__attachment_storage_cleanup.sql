CREATE TABLE attachment_storage_operations (
    id UUID PRIMARY KEY,
    object_key VARCHAR(512) NOT NULL,
    operation VARCHAR(32) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_attachment_storage_operations_object_key UNIQUE (object_key),
    CONSTRAINT ck_attachment_storage_operations_operation
        CHECK (operation IN ('UPLOAD_CLEANUP', 'DELETE_OBJECT'))
);

CREATE INDEX idx_attachment_storage_operations_created_at
    ON attachment_storage_operations (created_at);
