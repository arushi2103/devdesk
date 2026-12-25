DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM documents
        WHERE status NOT IN ('UPLOADED', 'PROCESSING', 'READY', 'FAILED')
    ) THEN
        RAISE EXCEPTION
            'V9 found document statuses that do not map to document version statuses';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM documents
        WHERE file_size < 0
    ) THEN
        RAISE EXCEPTION
            'V9 found negative document file sizes';
    END IF;
END;
$$;

CREATE TABLE document_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    document_id UUID NOT NULL
        REFERENCES documents(id) ON DELETE CASCADE,
    version_number INTEGER NOT NULL,
    original_filename VARCHAR(500) NOT NULL,
    storage_key TEXT NOT NULL,
    storage_provider VARCHAR(30) NOT NULL,
    content_type VARCHAR(100),
    file_size BIGINT,
    checksum_sha256 VARCHAR(64),
    status VARCHAR(30) NOT NULL,
    uploaded_by UUID
        REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT uq_document_versions_document_version
        UNIQUE (document_id, version_number),

    CONSTRAINT chk_document_versions_version_number
        CHECK (version_number > 0),

    CONSTRAINT chk_document_versions_file_size
        CHECK (file_size >= 0),

    CONSTRAINT chk_document_versions_checksum_sha256
        CHECK (
            checksum_sha256 IS NULL
            OR checksum_sha256 ~ '^[0-9A-Fa-f]{64}$'
        ),

    CONSTRAINT chk_document_versions_storage_provider
        CHECK (storage_provider IN ('LOCAL', 'AZURE_BLOB')),

    CONSTRAINT chk_document_versions_status
        CHECK (status IN ('UPLOADED', 'PROCESSING', 'READY', 'FAILED'))
);

INSERT INTO document_versions (
    document_id,
    version_number,
    original_filename,
    storage_key,
    storage_provider,
    content_type,
    file_size,
    checksum_sha256,
    status,
    uploaded_by,
    created_at,
    updated_at
)
SELECT
    id,
    1,
    filename,
    file_path,
    'LOCAL',
    content_type,
    file_size,
    NULL,
    status,
    NULL,
    created_at,
    created_at
FROM documents;

ALTER TABLE documents
    RENAME COLUMN filename TO title;

ALTER TABLE documents
    ADD COLUMN description TEXT,
    ADD COLUMN created_by_user_id UUID
        REFERENCES users(id) ON DELETE SET NULL,
    ADD COLUMN updated_at TIMESTAMPTZ;

UPDATE documents
SET updated_at = created_at
WHERE updated_at IS NULL;

ALTER TABLE documents
    ALTER COLUMN updated_at SET DEFAULT NOW(),
    ALTER COLUMN updated_at SET NOT NULL;

ALTER TABLE documents
    DROP COLUMN file_path,
    DROP COLUMN content_type,
    DROP COLUMN file_size,
    DROP COLUMN status;
