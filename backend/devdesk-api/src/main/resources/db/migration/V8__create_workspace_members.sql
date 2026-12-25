CREATE TABLE workspace_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID NOT NULL
        REFERENCES workspaces(id) ON DELETE CASCADE,
    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL,
    added_by_user_id UUID
        REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_workspace_members_workspace_user
        UNIQUE (workspace_id, user_id),

    CONSTRAINT chk_workspace_members_role
        CHECK (role IN ('ADMIN', 'MEMBER', 'VIEWER'))
);

CREATE INDEX idx_workspace_members_user_id
    ON workspace_members(user_id);
