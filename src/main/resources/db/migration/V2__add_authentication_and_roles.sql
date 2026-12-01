ALTER TABLE app_users
    ADD COLUMN password_hash VARCHAR(100);

INSERT INTO roles (id, name, description, created_at, updated_at)
SELECT '00000000-0000-0000-0000-000000000001', 'ADMIN', 'Full system administration access', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE name = 'ADMIN');

INSERT INTO roles (id, name, description, created_at, updated_at)
SELECT '00000000-0000-0000-0000-000000000002', 'RECEIVER', 'Goods receiving access', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE name = 'RECEIVER');

INSERT INTO roles (id, name, description, created_at, updated_at)
SELECT '00000000-0000-0000-0000-000000000003', 'QUALITY_INSPECTOR', 'Quality inspection access', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE name = 'QUALITY_INSPECTOR');

INSERT INTO roles (id, name, description, created_at, updated_at)
SELECT '00000000-0000-0000-0000-000000000004', 'VIEWER', 'Read-only data access', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM roles WHERE name = 'VIEWER');

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL,
    token_hash VARCHAR(64) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    revoked_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL,
    CONSTRAINT uk_refresh_tokens_token_hash UNIQUE (token_hash),
    CONSTRAINT fk_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES app_users (id) ON DELETE CASCADE
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens (user_id);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens (expires_at);
