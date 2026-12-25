ALTER TABLE ingestion_jobs
    ADD COLUMN document_version_id UUID;

DO $$
BEGIN
    IF EXISTS (
        SELECT j.id
        FROM ingestion_jobs j
        LEFT JOIN document_versions v
            ON v.document_id = j.document_id
           AND v.version_number = 1
        GROUP BY j.id
        HAVING COUNT(v.id) <> 1
    ) THEN
        RAISE EXCEPTION
            'V10 cannot map every ingestion job to exactly one version 1';
    END IF;
END;
$$;

UPDATE ingestion_jobs j
SET document_version_id = v.id
FROM document_versions v
WHERE v.document_id = j.document_id
  AND v.version_number = 1;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM ingestion_jobs
        WHERE document_version_id IS NULL
    ) THEN
        RAISE EXCEPTION
            'V10 left ingestion jobs without a document version';
    END IF;
END;
$$;

ALTER TABLE ingestion_jobs
    ALTER COLUMN document_version_id SET NOT NULL,
    ADD CONSTRAINT fk_ingestion_jobs_document_version
        FOREIGN KEY (document_version_id)
        REFERENCES document_versions(id)
        ON DELETE RESTRICT;

ALTER TABLE ingestion_jobs
    DROP CONSTRAINT ingestion_jobs_document_id_fkey;

DROP INDEX idx_ingestion_jobs_document_id;

ALTER TABLE ingestion_jobs
    DROP COLUMN document_id;

CREATE INDEX idx_ingestion_jobs_document_version_id
    ON ingestion_jobs(document_version_id);
