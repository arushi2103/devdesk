CREATE TABLE ai_usage_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    feature_name VARCHAR(100) NOT NULL,
    model VARCHAR(255) NOT NULL,

    user_id UUID,
    organization_id UUID,
    workspace_id UUID,
    message_id UUID,

    input_tokens BIGINT NOT NULL,
    output_tokens BIGINT NOT NULL,
    total_tokens BIGINT NOT NULL,

    response_time_ms BIGINT NOT NULL,
    cost_usd NUMERIC(12, 8) NOT NULL,

    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_ai_usage_logs_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_ai_usage_logs_organization
        FOREIGN KEY (organization_id)
        REFERENCES organizations(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_ai_usage_logs_workspace
        FOREIGN KEY (workspace_id)
        REFERENCES workspaces(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_ai_usage_logs_message
        FOREIGN KEY (message_id)
        REFERENCES messages(id)
        ON DELETE SET NULL,

    CONSTRAINT chk_ai_usage_logs_input_tokens
        CHECK (input_tokens >= 0),

    CONSTRAINT chk_ai_usage_logs_output_tokens
        CHECK (output_tokens >= 0),

    CONSTRAINT chk_ai_usage_logs_total_tokens
        CHECK (
            total_tokens >= 0
            AND total_tokens::NUMERIC =
                input_tokens::NUMERIC + output_tokens::NUMERIC
        ),

    CONSTRAINT chk_ai_usage_logs_response_time
        CHECK (response_time_ms >= 0),

    CONSTRAINT chk_ai_usage_logs_cost
        CHECK (cost_usd >= 0),

    CONSTRAINT chk_ai_usage_logs_metadata_object
        CHECK (jsonb_typeof(metadata) = 'object')
);
