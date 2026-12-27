# DevDesk — Database Design Specification

## 1. Overview

DevDesk uses PostgreSQL 17 as its primary relational database and pgvector for vector storage.

The database supports:

- Multi-tenant organizations
- Organization and workspace memberships
- Document management and version history
- Document ingestion and chunk storage
- RAG conversations and messages
- Message citations
- AI usage tracking

The approved target architecture contains **13 application tables**, excluding Flyway's internal schema history table.

All schema changes must be implemented through Flyway migrations.

## 2. Existing Database State

Flyway migrations V1–V15 have been successfully implemented and validated against PostgreSQL 17.12. The implemented schema contains all 13 approved application tables. The live database has 44 indexes, counting application-table indexes and Flyway's two history indexes. Application data is currently empty. Database tables do not imply that corresponding application services or integrations have been implemented.

| Migration | Purpose |
|---|---|
| V1 | Enable pgvector |
| V2 | Create users and workspaces |
| V3 | Create documents |
| V4 | Create ingestion jobs |
| V5 | Create document chunks |
| V6 | Create organizations and organization members |
| V7 | Associate workspaces with organizations and introduce workspace-level metadata |
| V8 | Create workspace members |
| V9 | Create document versions and migrate file metadata from documents |
| V10 | Associate ingestion jobs with document versions |
| V11 | Associate document chunks with document versions |
| V12 | Create conversations and messages |
| V13 | Create message citations |
| V14 | Create AI usage logs |
| V15 | Add final indexes and integrity safeguards |

The 13 currently implemented application tables are:

1. users
2. organizations
3. organization_members
4. workspaces
5. workspace_members
6. documents
7. document_versions
8. ingestion_jobs
9. document_chunks
10. conversations
11. messages
12. message_citations
13. ai_usage_logs

Flyway also maintains `flyway_schema_history`, which is not an application table.

### Important migration rule

Do not modify any previously applied migration.

Before database work, inspect the migration files and live Flyway schema history to determine the current and next versions dynamically. Implement one migration at a time, using a new sequential migration file only after the proposal has been reviewed and explicitly approved.

Do not reset the database or delete Docker volumes to implement the new design.

## 3. Target Database Tables

The target schema contains the following 13 application tables:

| # | Table | Responsibility |
|---:|---|---|
| 1 | users | Global user identities |
| 2 | organizations | Top-level tenant entities |
| 3 | organization_members | Organization membership and roles |
| 4 | workspaces | Knowledge areas within organizations |
| 5 | workspace_members | Explicit workspace membership |
| 6 | documents | Logical documents |
| 7 | document_versions | Uploaded versions of documents |
| 8 | ingestion_jobs | Document processing jobs |
| 9 | document_chunks | Extracted and indexed document chunks |
| 10 | conversations | Private user conversations |
| 11 | messages | User and assistant messages |
| 12 | message_citations | Source chunks referenced by assistant messages |
| 13 | ai_usage_logs | AI token, cost, and performance tracking |

## 4. Entity Relationships

```text
users
  |
  +---------- organization_members ---------- organizations
  |                                             |
  |                                             |
  |                                         workspaces
  |                                             |
  |                                      workspace_members
  |                                             |
  |                                         documents
  |                                             |
  |                                      document_versions
  |                                        /          \
  |                                       /            \
  |                              ingestion_jobs    document_chunks
  |                                                       |
  |                                                       |
  +---------------- conversations                         |
                         |                                 |
                      messages ----------------------------+
                         |
                  message_citations
                         |
                  document_chunks

users / organizations / workspaces / messages
                         |
                   ai_usage_logs
```

The relationships above are conceptual. The approved target architecture contains 13 application tables, all implemented by V1–V15. Exact implemented foreign keys and deletion actions are defined by V1–V14; V15 adds indexes and a check constraint without changing foreign-key deletion behavior.

### 4.1 Implemented foreign-key deletion behavior (V1–V14)

The current schema uses these deletion actions:

- Organization creator, organization membership, workspace organization, and workspace creator references use `RESTRICT`. In particular, `organization_members.user_id` and `organization_members.added_by_user_id` are both `NOT NULL` and use `ON DELETE RESTRICT` (V6). This is the implemented behavior; the earlier intended nullable/`ON DELETE SET NULL` design for these two references was not implemented.
- Workspace membership rows cascade when their workspace or user is deleted; `added_by_user_id` is set to `NULL` when that user is deleted.
- Documents cascade when their workspace is deleted; their `created_by_user_id` is set to `NULL` when that user is deleted.
- Document versions cascade when their logical document is deleted; their `uploaded_by` is set to `NULL` when that user is deleted.
- Ingestion jobs and document chunks reference document versions with `RESTRICT`, preventing a version from being deleted while those records remain.
- `conversations.workspace_id` references workspaces with `RESTRICT`.
- `conversations.user_id` references users with `RESTRICT`.
- Messages cascade when their conversation is deleted through `messages.conversation_id ON DELETE CASCADE`.
- Message citations cascade when their message is deleted through `message_citations.message_id ON DELETE CASCADE`.
- Cited document chunks cannot be deleted while referenced because `message_citations.document_chunk_id` uses `ON DELETE RESTRICT`.

These are the deletion actions present in the implemented migrations. They do not by themselves implement every retention preference described in Section 12. Workspace membership rows and documents currently cascade from workspace deletion, but conversations reference workspaces with `RESTRICT`. Document versions cascade from logical documents, while ingestion jobs and chunks protect versions through `RESTRICT`; citations further protect cited chunks. These restrictions can block permanent deletion even when a parent relationship uses `CASCADE`. The database behavior is not a complete application-level archival or deletion workflow. Application-layer retention behavior remains unresolved and must account for these relationships.

## 5. User and Organization Model

### 5.1 users

Users are global identities, not organization-specific records.

A user can belong to multiple organizations.

The existing users table is retained.

Existing known fields include:

- id
- email
- password_hash
- created_at

Email must remain unique.

Do not add an organization_id column to users. The many-to-many relationship is represented through organization_members.

### 5.2 organizations

An organization represents a tenant.

Expected fields:

- id — UUID primary key
- name
- slug
- created_by_user_id
- created_at
- updated_at

Constraints:

- slug must be globally unique.
- created_by_user_id references users.
- Deleting the creating user must not automatically delete the organization.

### 5.3 organization_members

Connects users to organizations.

Expected fields:

- id — UUID primary key
- organization_id
- user_id
- role
- added_by_user_id
- created_at

Organization roles:

- OWNER
- ADMIN
- MEMBER

Constraints:

- Unique organization_id and user_id combination.
- Role must be one of the defined values.
- A user can belong to multiple organizations.
- An organization can contain multiple owners.
- At least one OWNER must remain in every active organization.

The last rule must be enforced through transactional application logic. A normal row-level CHECK constraint cannot guarantee that an organization always has another owner after a membership change.

## 6. Workspace Model

### 6.1 workspaces

A workspace belongs to exactly one organization.

Expected target fields:

- id — UUID primary key
- organization_id
- name
- slug
- description
- created_by_user_id
- created_at
- updated_at

Important decisions:

- Rename the existing `owner_id` concept to `created_by_user_id`.
- Workspace creation and ownership are separate concepts.
- A workspace must have an organization.
- Workspace slug must be unique within its organization.
- Organization deletion should not silently delete business history.

### 6.2 workspace_members

Represents explicit workspace access.

Expected fields:

- id — UUID primary key
- workspace_id
- user_id
- role
- added_by_user_id
- created_at

Workspace roles:

- ADMIN
- MEMBER
- VIEWER

Constraints and rules:

- Unique workspace_id and user_id combination.
- A workspace member must first be an organization member.
- Only organization OWNER and ADMIN users can manage workspace memberships.
- Workspace ADMIN does not independently receive permission to manage workspace memberships.

### 6.3 Access Control Rules

| Organization role | Workspace access |
|---|---|
| OWNER | All workspaces in the organization |
| ADMIN | All workspaces in the organization |
| MEMBER | Only explicitly assigned workspaces |

Workspace roles determine permissions for users who require explicit workspace membership.

Authorization must be validated in the Spring Boot backend. Do not rely on frontend restrictions or workspace IDs supplied by the client.

PostgreSQL Row-Level Security is deferred for the initial implementation. Tenant isolation will be implemented through backend security and service-layer authorization.

## 7. Document Model

### 7.1 documents

A document represents a logical knowledge resource in a workspace.

Expected target fields:

- id — UUID primary key
- workspace_id
- title
- description
- created_by_user_id
- created_at
- updated_at

The document is independent of a particular uploaded file version.

### 7.2 document_versions

Each upload creates a new version of a logical document.

Expected fields:

- id — UUID primary key
- document_id
- version_number
- original_filename
- storage_key
- storage_provider
- content_type
- file_size
- checksum_sha256
- status
- uploaded_by
- created_at
- updated_at

Storage providers:

- LOCAL
- AZURE_BLOB

Version statuses:

- UPLOADED
- PROCESSING
- READY
- FAILED

Constraints and rules:

- Unique document_id and version_number combination.
- version_number must be greater than zero.
- A new upload creates a new version.
- Filename alone must not identify whether an upload is an update.
- Identical file content may be uploaded more than once.
- checksum_sha256 can support duplicate detection and integrity checks, but must not prevent valid repeated uploads.
- The latest usable version is the highest version_number among READY versions.

Document versioning must preserve older uploads and their associated ingestion history.

## 8. Document Ingestion Model

### 8.1 ingestion_jobs

Represents processing jobs for a specific document version.

The target relationship is:

```text
document_versions
        |
        +---- ingestion_jobs
```

A document version can have multiple ingestion jobs or processing attempts.

The job should track:

- id
- document_version_id
- status
- error_message
- retry_count
- created_at
- updated_at

Job statuses:

- PENDING
- PROCESSING
- COMPLETED
- FAILED

Rules:

- A job must reference a document version.
- retry_count must be non-negative.
- Job history should be retained.
- Failed processing must not silently remove previously successful document versions.

### 8.2 document_chunks

Contains extracted and chunked document content.

The target relationship is:

```text
document_versions
        |
        +---- document_chunks
```

Expected fields:

- id — UUID primary key
- document_version_id
- chunk_index
- content
- page_number
- embedding
- metadata
- created_at

Constraints:

- chunk_index must be non-negative.
- Unique document_version_id and chunk_index combination.
- Each chunk belongs to a specific document version.
- Metadata is stored using JSONB.
- `chk_document_chunks_metadata_object` (V15) requires `jsonb_typeof(metadata) = 'object'`; each chunk's metadata value must be a JSON object. Arrays, scalars, and JSON `null` are rejected.
- The embedding column uses pgvector.

The current embedding dimension is planned as 1536, compatible with the intended `text-embedding-3-small` embedding model.

Embeddings may remain nullable until embedding generation is implemented.

Do not create a vector index prematurely. Add the appropriate index after retrieval strategy and query behavior have been implemented and measured.

## 9. Conversation and Message Model

### 9.1 conversations

A conversation belongs to exactly one workspace and one user. A user can have multiple conversations. V12 implements:

- `id` - UUID primary key, generated by `gen_random_uuid()`
- `workspace_id` - required UUID foreign key to `workspaces(id)`, `ON DELETE RESTRICT`
- `user_id` - required UUID foreign key to `users(id)`, `ON DELETE RESTRICT`
- `title` - required `VARCHAR(255)`
- `created_at` - required `TIMESTAMPTZ`, default `NOW()`
- `updated_at` - required `TIMESTAMPTZ`, default `NOW()`; subsequent updates are application-managed

Visibility rules:

- Conversations are private to their creator.
- Only the creator can view, continue, or delete their conversation.
- The creator must still have valid access to the associated organization and workspace.
- V12 creates the database structure only. Creator privacy and current organization/workspace access must be enforced by the backend; Java authorization code has not yet been implemented.

### 9.2 messages

V12 stores individual conversation messages with:

- `id` - UUID primary key, generated by `gen_random_uuid()`
- `conversation_id` - required UUID foreign key to `conversations(id)`, `ON DELETE CASCADE`
- `role` - required `VARCHAR(20)` constrained to `USER` or `ASSISTANT`
- `content` - required `TEXT`
- `created_at` - required `TIMESTAMPTZ`, default `NOW()`

A conversation can contain multiple messages. Deleting a conversation deletes its messages through the message foreign-key cascade. The initial schema does not allow SYSTEM messages.

## 10. Message Citations

### 10.1 message_citations

Stores the document chunks referenced by an assistant message.

V13 implements these fields:

- `id` — UUID primary key, generated by `gen_random_uuid()`
- `message_id` — required UUID foreign key to `messages(id)`
- `document_chunk_id` — required UUID foreign key to `document_chunks(id)`
- `citation_index` — required INTEGER, 1-based
- `score` — nullable DOUBLE PRECISION
- `created_at` — required TIMESTAMPTZ, default `NOW()`

Database-enforced constraints and behavior:

- `message_id` references `messages` with `ON DELETE CASCADE`.
- `document_chunk_id` references `document_chunks` with `ON DELETE RESTRICT`.
- Unique `(message_id, document_chunk_id)` prevents citing the same chunk more than once per message.
- Unique `(message_id, citation_index)` prevents duplicate citation positions per message. Citation indexes may have gaps.
- `citation_index >= 1`.
- `score IS NULL OR score BETWEEN 0 AND 1`.
- An index on `document_chunk_id` supports lookup by cited chunk.

`score` is an optional normalized relevance score. It is not necessarily a probability and is not a raw vector similarity or distance value.

Application responsibilities, not enforced by V13:

- Only `ASSISTANT` messages may receive citations.
- A cited chunk must belong to the same workspace as the conversation containing the message.
- Organization and workspace authorization must be validated.

These application-level checks are required but are not yet implemented by V13. V13 stores exact chunk references; it does not implement retrieval, citation selection, or answer generation.

## 11. AI Usage Tracking

### 11.1 ai_usage_logs

V14 creates the usage-log table for AI usage and performance reporting. This is database support only; AI provider integration and application usage collection are not implemented by this migration.

Implemented fields and types:

- `id` — UUID primary key, generated by `gen_random_uuid()`
- `feature_name` — required `VARCHAR(100)`
- `model` — required `VARCHAR(255)`
- `user_id`, `organization_id`, `workspace_id`, `message_id` — nullable UUID foreign keys
- `input_tokens`, `output_tokens`, `total_tokens`, `response_time_ms` — required `BIGINT`
- `cost_usd` — required `NUMERIC(12,8)`
- `metadata` — required `JSONB`, default `'{}'::jsonb`
- `created_at` — required `TIMESTAMPTZ`, default `NOW()`

Database-enforced rules and retention behavior:

- Input, output, and total token counts must be non-negative; `total_tokens` must equal `input_tokens + output_tokens`.
- `response_time_ms` and `cost_usd` must be non-negative.
- `metadata` must contain a JSON object.
- All four association foreign keys use `ON DELETE SET NULL`. Deleting a referenced user, message, organization, or workspace therefore nulls the association and retains the usage log, subject to other existing foreign-key restrictions that may prevent deletion of the parent row.

Never store API keys, credentials, or sensitive document content in usage logs.

The application must validate that the recorded organization, workspace, user, and message relationships are consistent. Usage collection and tenant authorization remain application responsibilities.

## 12. Data Retention and Deletion Strategy

Prefer deactivation or soft deletion for organizations, workspaces, and documents when business history must be retained.

Avoid cascading permanent deletion of important history.

Preferred behavior:

- Organization and workspace history should be preserved.
- User deactivation or anonymization should be considered before permanent deletion.
- Conversations may be deleted permanently with their messages and citations when explicitly requested.
- AI usage logs should be retained independently where appropriate.
- Document versions, chunks, and ingestion history should remain while required for history and citations.
- Permanent document deletion must also include appropriate physical file-storage cleanup.

Exact soft-delete or archival fields should be finalized before the relevant migrations are written.

## 13. Migration Plan

The approved migration sequence and current status are:

| Migration | Scope | Status |
|---|---|---|
| V1–V15 | Database foundation, multi-tenant architecture, document versioning and ingestion relationships, conversations, citations, AI usage-log table, final indexes, and integrity safeguards | Implemented and validated |

### Migration requirements

- Never modify any previously applied migration.
- Do not reset PostgreSQL or remove Docker volumes.
- Inspect migration filenames and live Flyway history before database work; do not hardcode current or next versions.
- Propose each database change and wait for explicit review and approval before implementation.
- Implement one migration at a time.
- Apply migrations sequentially.
- Inspect the current schema before each migration.
- Verify table counts and foreign keys after migration.
- Verify Flyway schema history after each migration.
- Avoid destructive changes unless explicitly justified and approved.
- Consider existing data when adding NOT NULL constraints or changing foreign keys.

The verified database currently contains no application rows in any of the 13 application tables. Migrations must still be designed carefully and must not rely on destructive shortcuts.

## 14. Indexing Strategy

The implemented schema includes indexes for common relationships and access patterns. V15 added these 11 indexes (definitions verified in PostgreSQL 17.12):

| Index | Definition |
|---|---|
| `idx_organizations_created_by_user_id` | `organizations (created_by_user_id)` |
| `idx_organization_members_added_by_user_id` | `organization_members (added_by_user_id)` |
| `idx_workspace_members_added_by_user_id` | `workspace_members (added_by_user_id) WHERE added_by_user_id IS NOT NULL` |
| `idx_documents_created_by_user_id` | `documents (created_by_user_id) WHERE created_by_user_id IS NOT NULL` |
| `idx_document_versions_uploaded_by` | `document_versions (uploaded_by) WHERE uploaded_by IS NOT NULL` |
| `idx_conversations_user_updated_at` | `conversations (user_id, updated_at DESC, id DESC)` |
| `idx_ai_usage_logs_organization_created_at` | `ai_usage_logs (organization_id, created_at) WHERE organization_id IS NOT NULL` |
| `idx_ai_usage_logs_workspace_created_at` | `ai_usage_logs (workspace_id, created_at) WHERE workspace_id IS NOT NULL` |
| `idx_ai_usage_logs_user_created_at` | `ai_usage_logs (user_id, created_at) WHERE user_id IS NOT NULL` |
| `idx_ai_usage_logs_created_at` | `ai_usage_logs (created_at)` |
| `idx_ai_usage_logs_message_id` | `ai_usage_logs (message_id) WHERE message_id IS NOT NULL` |

The live index inventory contains 44 indexes in total: 42 on application tables and two on `flyway_schema_history`, including primary-key and unique indexes. Index creation on the currently empty tables establishes schema structures; it does not demonstrate a performance improvement. Vector indexing remains deferred until retrieval queries exist and performance testing establishes an appropriate index and operator strategy.

Expected areas include:

- Organization membership lookup by user.
- Workspace lookup by organization.
- Workspace membership lookup by user and workspace.
- Documents lookup by workspace.
- Document versions lookup by document and version number.
- Ingestion jobs lookup by document version and status.
- Document chunks lookup by document version.
- Conversations lookup by workspace and creator.
- Messages lookup by conversation.
- Citations lookup by message and chunk.
- AI usage lookup by organization, workspace, user, and time.

Add indexes based on real query requirements. Avoid unnecessary indexes that make writes more expensive.

Vector indexes should be added when retrieval implementation and performance testing establish the appropriate approach.

## 15. Implementation and Validation Checklist

Before a migration:

- [ ] Inspect the existing database schema.
- [ ] Inspect all related Flyway migrations.
- [ ] Confirm the migration version and filename.
- [ ] Review the SQL and its constraints.
- [ ] Identify any data migration or compatibility risks.

After a migration:

- [ ] Application starts successfully.
- [ ] Flyway reports the migration as successful.
- [ ] Expected tables and columns exist.
- [ ] Foreign keys and unique constraints are correct.
- [ ] Check constraints work as expected.
- [ ] Indexes are present.
- [ ] Existing records are preserved.
- [ ] Relevant tests pass.

## 16. Design Status

This document records both the approved target database design and the implemented schema. All 13 application tables and all 15 Flyway migrations are implemented and validated. Backend authorization for private conversations, assistant-only citation validation, same-workspace citation validation, AI provider integration, and usage collection are not implemented by these database migrations; the schema supplies database structures and constraints only. Existing retention-policy discrepancies and foreign-key restrictions described in Section 4.1 remain unresolved and must be considered by any future deletion workflow.

Determine the next migration version dynamically from migration files and live Flyway history before database work.
