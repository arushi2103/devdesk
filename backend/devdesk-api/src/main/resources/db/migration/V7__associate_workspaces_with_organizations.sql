DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM workspaces) THEN
        RAISE EXCEPTION
            'V7 cannot migrate existing workspaces without explicit organization and slug mappings';
    END IF;
END;
$$;

ALTER TABLE workspaces
    RENAME COLUMN owner_id TO created_by_user_id;

ALTER TABLE workspaces
    ADD COLUMN organization_id UUID NOT NULL,
    ADD COLUMN slug VARCHAR(100) NOT NULL,
    ADD COLUMN updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

ALTER TABLE workspaces
    DROP CONSTRAINT workspaces_owner_id_fkey,
    ADD CONSTRAINT fk_workspaces_created_by_user
        FOREIGN KEY (created_by_user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,
    ADD CONSTRAINT fk_workspaces_organization
        FOREIGN KEY (organization_id)
        REFERENCES organizations(id)
        ON DELETE RESTRICT,
    ADD CONSTRAINT uq_workspaces_organization_slug
        UNIQUE (organization_id, slug);

ALTER INDEX idx_workspaces_owner
    RENAME TO idx_workspaces_created_by_user_id;
