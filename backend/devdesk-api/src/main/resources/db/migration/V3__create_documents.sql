
CREATE TABLE documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    workspace_id UUID NOT NULL
        REFERENCES workspaces(id)
        ON DELETE CASCADE,

    filename VARCHAR(500) NOT NULL,
    file_path TEXT NOT NULL,
    content_type VARCHAR(100),
    file_size BIGINT,

    status VARCHAR(30) NOT NULL DEFAULT 'UPLOADED',

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_documents_workspace
    ON documents(workspace_id);
