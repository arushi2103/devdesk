CREATE TABLE message_citations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    message_id UUID NOT NULL,
    document_chunk_id UUID NOT NULL,

    citation_index INTEGER NOT NULL,
    score DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_message_citations_message
        FOREIGN KEY (message_id)
        REFERENCES messages(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_message_citations_document_chunk
        FOREIGN KEY (document_chunk_id)
        REFERENCES document_chunks(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_message_citations_message_chunk
        UNIQUE (message_id, document_chunk_id),

    CONSTRAINT uq_message_citations_message_index
        UNIQUE (message_id, citation_index),

    CONSTRAINT chk_message_citations_index
        CHECK (citation_index >= 1),

    CONSTRAINT chk_message_citations_score
        CHECK (score IS NULL OR (score >= 0 AND score <= 1))
);

CREATE INDEX idx_message_citations_document_chunk_id
    ON message_citations(document_chunk_id);
