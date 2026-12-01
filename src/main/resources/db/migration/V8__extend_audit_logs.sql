ALTER TABLE audit_logs
    ADD COLUMN previous_value VARCHAR(4000);

ALTER TABLE audit_logs
    ADD COLUMN new_value VARCHAR(4000);

ALTER TABLE audit_logs
    ADD COLUMN reason VARCHAR(1000);

ALTER TABLE audit_logs
    ADD COLUMN correlation_id VARCHAR(128);

CREATE INDEX idx_audit_logs_action_created_at
    ON audit_logs (action, created_at);
CREATE INDEX idx_audit_logs_entity_type_created_at
    ON audit_logs (entity_type, created_at);
CREATE INDEX idx_audit_logs_correlation_id
    ON audit_logs (correlation_id);
