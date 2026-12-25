ALTER TABLE document_chunks
    ADD COLUMN document_version_id UUID;

DO $$
BEGIN
    IF EXISTS (
        SELECT c.id
        FROM document_chunks c
        LEFT JOIN document_versions v
            ON v.document_id = c.document_id
           AND v.version_number = 1
        GROUP BY c.id
        HAVING COUNT(v.id) <> 1
    ) THEN
        RAISE EXCEPTION
            'V11 cannot map every document chunk to exactly one version 1';
    END IF;
END;
$$;

UPDATE document_chunks c
SET document_version_id = v.id
FROM document_versions v
WHERE v.document_id = c.document_id
  AND v.version_number = 1;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM document_chunks
        WHERE document_version_id IS NULL
    ) THEN
        RAISE EXCEPTION
            'V11 left document chunks without a document version';
    END IF;
END;
$$;

ALTER TABLE document_chunks
    ALTER COLUMN document_version_id SET NOT NULL,
    ADD CONSTRAINT fk_document_chunks_document_version
        FOREIGN KEY (document_version_id)
        REFERENCES document_versions(id)
        ON DELETE RESTRICT,
    ADD CONSTRAINT uq_document_chunks_version_chunk_index
        UNIQUE (document_version_id, chunk_index);

ALTER TABLE document_chunks
    DROP CONSTRAINT document_chunks_document_id_fkey,
    DROP CONSTRAINT uq_document_chunk_index;

DROP INDEX idx_document_chunks_document_id;

ALTER TABLE document_chunks
    DROP COLUMN document_id;
