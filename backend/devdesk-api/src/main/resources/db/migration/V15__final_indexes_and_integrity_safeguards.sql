CREATE INDEX idx_organizations_created_by_user_id
    ON organizations (created_by_user_id);

CREATE INDEX idx_organization_members_added_by_user_id
    ON organization_members (added_by_user_id);

CREATE INDEX idx_workspace_members_added_by_user_id
    ON workspace_members (added_by_user_id)
    WHERE added_by_user_id IS NOT NULL;

CREATE INDEX idx_documents_created_by_user_id
    ON documents (created_by_user_id)
    WHERE created_by_user_id IS NOT NULL;

CREATE INDEX idx_document_versions_uploaded_by
    ON document_versions (uploaded_by)
    WHERE uploaded_by IS NOT NULL;

CREATE INDEX idx_conversations_user_updated_at
    ON conversations (user_id, updated_at DESC, id DESC);

CREATE INDEX idx_ai_usage_logs_organization_created_at
    ON ai_usage_logs (organization_id, created_at)
    WHERE organization_id IS NOT NULL;

CREATE INDEX idx_ai_usage_logs_workspace_created_at
    ON ai_usage_logs (workspace_id, created_at)
    WHERE workspace_id IS NOT NULL;

CREATE INDEX idx_ai_usage_logs_user_created_at
    ON ai_usage_logs (user_id, created_at)
    WHERE user_id IS NOT NULL;

CREATE INDEX idx_ai_usage_logs_created_at
    ON ai_usage_logs (created_at);

CREATE INDEX idx_ai_usage_logs_message_id
    ON ai_usage_logs (message_id)
    WHERE message_id IS NOT NULL;

ALTER TABLE document_chunks
    ADD CONSTRAINT chk_document_chunks_metadata_object
    CHECK (jsonb_typeof(metadata) = 'object');
