CREATE TABLE document_chunks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    document_id UUID NOT NULL
        REFERENCES documents(id) ON DELETE CASCADE,

    chunk_index INTEGER NOT NULL,
    content TEXT NOT NULL,

    page_number INTEGER,

    embedding vector(1536),

    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_document_chunk_index
        UNIQUE (document_id, chunk_index),

    CONSTRAINT chk_chunk_index
        CHECK (chunk_index >= 0)
);

CREATE INDEX idx_document_chunks_document_id
    ON document_chunks(document_id);