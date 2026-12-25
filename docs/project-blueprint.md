# DevDesk — Project Blueprint

## 1. Project Overview

**DevDesk** is a Retrieval-Augmented Generation (RAG) Engineering Knowledge Assistant designed to help engineering teams organize, search, and understand technical knowledge stored in documents.

Engineering teams work with multiple forms of technical knowledge:

- Architecture and system design documents
- API specifications
- Technical documentation
- Database design documents
- Engineering decisions
- Troubleshooting guides
- Project documentation

This knowledge is often distributed across files and repositories, making it difficult to find relevant information quickly.

DevDesk aims to make this knowledge searchable through natural-language questions, while grounding answers in relevant source documents and providing citations.

## 2. Project Goals

The primary goals are:

1. Build a multi-tenant knowledge management platform.
2. Allow organizations to create and manage workspaces.
3. Allow users to upload and manage technical documents.
4. Maintain document version history.
5. Extract and split document content into searchable chunks.
6. Generate embeddings and store them using PostgreSQL with pgvector.
7. Retrieve relevant document chunks for user questions.
8. Generate answers grounded in retrieved context.
9. Display source citations for generated answers.
10. Track AI usage, token consumption, response time, and cost.

The project should be developed incrementally, with a working backend and database foundation before introducing external AI dependencies.

## 3. Core Product Concepts

### 3.1 Users

Users are global application identities.

A user can belong to multiple organizations and access different workspaces based on their organization and workspace memberships.

### 3.2 Organizations

An organization is the top-level tenant boundary.

Each organization can have multiple users and multiple workspaces.

Organization roles:

- OWNER
- ADMIN
- MEMBER

Multiple OWNER users are allowed. Every active organization must retain at least one OWNER.

### 3.3 Workspaces

A workspace is a logical area for organizing engineering knowledge within an organization.

Examples:

- Backend Engineering
- Platform Architecture
- Payment Service
- Internal Developer Documentation

A workspace belongs to exactly one organization.

Workspace roles:

- ADMIN
- MEMBER
- VIEWER

Organization OWNER and ADMIN users automatically have access to all workspaces in their organization. Regular organization members require explicit workspace membership.

### 3.4 Documents

A document represents a logical knowledge resource within a workspace.

A document can have multiple uploaded versions.

For example:

```text
Payment Service API Specification
    ├── Version 1
    ├── Version 2
    └── Version 3
```

A new upload creates a new version. A filename alone does not determine whether an upload is an update.

### 3.5 Conversations

Users can ask questions within a workspace.

Conversation visibility is private to its creator. A user can access or continue their own conversation only while they retain the necessary workspace and organization access.

### 3.6 Citations

Generated answers should reference the exact document chunks used to construct the answer. V13 provides the `message_citations` table for storing those chunk references against assistant messages.

A citation must identify the source chunk, rather than simply pointing to a logical document.

This preserves traceability even when a document receives a new version.

## 4. High-Level Architecture

The target system consists of the following components:

```text
                    DevDesk
                       |
              Frontend Application
                       |
                Spring Boot API
                       |
          +------------+-------------+
          |            |             |
       Security     Workspace      Document
       and Access   Management     Management
          |            |             |
          +------------+-------------+
                       |
                PostgreSQL 17
                       |
                    pgvector
                       |
        +--------------+--------------+
        |                             |
   Document Ingestion             Retrieval
        |                             |
   File Extraction              Similarity Search
        |                             |
   Text Chunking                      |
        |                             |
   Embedding Generation               |
        |                             |
        +-------------+---------------+
                      |
                 AI Response
                      |
                  Citations
```

This is the intended architecture. It is not a claim that every component has already been implemented.

## 5. RAG Processing Workflow

The document ingestion and question-answering workflows are the core of DevDesk.

### 5.1 Document Ingestion

The intended workflow is:

1. A user uploads a document to a workspace.
2. The API validates the request and the user's workspace access.
3. The original file is stored.
4. A document version is created.
5. An ingestion job is created.
6. The ingestion process extracts text from the file.
7. The extracted text is divided into smaller chunks.
8. Embeddings are generated for the chunks.
9. The chunks, metadata, and embeddings are stored in PostgreSQL.
10. The document version is marked READY after successful processing.

The ingestion workflow must retain version history and record failed processing attempts.

### 5.2 Question Answering

The intended workflow is:

1. A user submits a question inside a workspace.
2. The API authenticates the user and validates workspace access.
3. A conversation and user message are created or updated.
4. The question is converted into an embedding.
5. Relevant document chunks are retrieved from the same authorized workspace.
6. The retrieved content is supplied as context to the AI model.
7. The model generates an answer.
8. The assistant message and its citations are stored.
9. AI usage information is recorded.

The system must not retrieve documents from other organizations or unauthorized workspaces.

### 5.3 Retrieval and Citations

Retrieval should identify relevant document chunks, not merely documents.

Each assistant response can contain multiple citations. Every citation points to an exact chunk belonging to a particular document version.

This allows users to trace an answer to the information that was actually retrieved.

V13 implements the database relationship through `message_citations`. The retrieval engine, AI answer generation, citation selection, and Spring Boot authorization services are not implemented by this schema change.

## 6. Planned Application Modules

The backend should be developed around clear functional modules:

| Module | Responsibility |
|---|---|
| Authentication | User identity and authentication |
| Organization | Organization creation and management |
| Membership | Organization and workspace memberships |
| Workspace | Workspace management and authorization |
| Document | Logical document management |
| Document Version | File versions and storage metadata |
| Ingestion | Processing jobs, extraction, and chunking |
| Retrieval | Search and context retrieval |
| Conversation | Conversation and message management |
| Citation | Source references for AI responses |
| AI Integration | Embeddings and answer generation |
| Usage Tracking | Token, cost, and response-time tracking |

Module boundaries should evolve based on the actual codebase. Avoid introducing unnecessary microservices for the initial implementation.

## 7. Technology Stack

| Layer | Technology |
|---|---|
| Backend language | Java 21 |
| Backend framework | Spring Boot |
| API | REST |
| Persistence | Spring Data JPA |
| Database | PostgreSQL 17 |
| Vector storage | pgvector |
| Schema management | Flyway |
| Build tool | Maven |
| Containerization | Docker |
| Local orchestration | Docker Compose |
| File storage | Local storage initially |
| Future cloud storage | Azure Blob Storage |
| AI | Embedding and LLM provider integration, deferred to a later phase |

The frontend framework and deployment architecture should be confirmed from the existing repository before implementation decisions are made.

## 8. Repository Structure

```text
devdesk/
├── AGENTS.md
├── backend/
│   └── devdesk-api/
│       ├── src/
│       │   ├── main/
│       │   │   ├── java/
│       │   │   └── resources/
│       │   │       └── db/migration/
│       │   └── test/
│       └── pom.xml
├── frontend/
├── infrastructure/
│   └── docker-compose.yml
├── docs/
│   ├── project-blueprint.md
│   └── database-design.md
└── sample-documents/
```

This is the intended organization. Inspect the repository before creating or moving files.

## 9. Current Implementation Status

### Database milestone: foundation complete

DevDesk database foundation:

- 15 successful Flyway migrations (V1–V15), validated against PostgreSQL 17.12.
- 13 application tables.
- PostgreSQL 17 and pgvector.
- 44 indexes, including primary-key, unique, and Flyway indexes.
- Application data currently empty.
- Ready for the next phase of backend application development.

Indexes and safeguards are implemented schema structures. Since the application tables are empty and retrieval queries do not yet exist, index creation is not evidence of a measured performance optimization. Vector indexing is deferred until retrieval queries and performance testing exist.

The database foundation is complete, but application-layer features are not necessarily implemented. Database structures below must not be read as evidence that their associated services, APIs, workers, or provider integrations exist.

### Verified implementation status

- Git repository initialized and hosted on GitHub.
- Backend Spring Boot application created.
- PostgreSQL 17 running through Docker Compose.
- pgvector extension installed.
- Flyway configured.
- Database migrations V1–V15 successfully implemented and validated against PostgreSQL 17.12.
- The implemented schema contains all 13 application tables in the approved target architecture:
  - users
  - organizations
  - organization_members
  - workspaces
  - workspace_members
  - documents
  - document_versions
  - ingestion_jobs
  - document_chunks
  - conversations
  - messages
  - message_citations
  - ai_usage_logs
- V12 created the conversation and message database structures. Conversation privacy and organization/workspace authorization still require backend enforcement; they are not implemented by V12.
- V13 created the message citation database structure. Assistant-only citation validation, same-workspace citation validation, and organization/workspace authorization remain backend responsibilities and are not implemented.
- Logical documents and uploaded document versions are represented separately. Ingestion jobs and chunks reference document versions.
- The following database work is complete: database foundation; multi-tenant database architecture; document versioning; version-aware ingestion and chunk relationships; conversations and messages; message citation structures; AI usage tracking structures; final database indexes and integrity safeguards.
- Authentication and authorization services, organization/workspace APIs, document upload and file storage, document extraction and ingestion workers, embedding generation, vector retrieval, RAG question answering, AI provider integration, and token and cost collection are not marked complete by the database migrations. Confirm each against application code before claiming implementation.
- The backend application has been started successfully.
- The RAG retrieval engine and AI answer generation have not yet been implemented.

AI provider integration has been deferred. The core database and backend architecture should be established before adding external AI API dependencies.

Codex must inspect the actual repository and database before assuming this status is unchanged.

## 10. Implementation Roadmap

### Phase 1 — Database foundation and core schema

Status: Complete.

- Backend project setup
- PostgreSQL and Docker Compose
- pgvector installation
- Flyway setup
- V1–V5: Initial database foundation

### Phase 2 — Multi-Tenant Database Architecture

Status: Complete.

- V6–V8: Multi-tenant architecture

### Phase 3 — Document Versioning

Status: Complete.

- V9–V11: Document versioning and ingestion foundation

### Phase 4 — Conversations and Citations

Status: Complete.

- V12: Conversations and messages (complete)
- V13: Message citations (complete)

### Phase 5 — AI usage tracking and database safeguards

Status: Complete (database structures only).

- V14: AI usage logs (implemented and validated; table only)
- V15: Final database indexes, metadata integrity constraint, and safeguards (implemented and validated)

The database roadmap is complete through V15. The application roadmap below remains future work and must be verified against code as it is delivered.

### Phase 6 — Backend application features

Status: Planned / not established by database migrations.

- Authentication and authorization services
- Organization and workspace APIs
- Document upload, file storage, and version management
- Ingestion job services and workers
- Document extraction and chunking
- Conversation and message APIs
- Citation validation and access checks

### Phase 7 — RAG implementation and usage collection

Status: Planned / not established by database migrations.

- AI provider integration
- Embedding generation
- Vector similarity search
- Context construction
- LLM response generation
- Citation generation and validation
- Token and cost collection, application usage reporting

### Phase 8 — Frontend and product integration

Status: Planned.

- Workspace management UI
- Document management UI
- Chat interface
- Citation display
- Usage information

## 11. MVP Acceptance Criteria

The initial usable version of DevDesk should support:

1. User authentication.
2. Organization creation and membership management.
3. Workspace creation and access control.
4. Document upload and version history.
5. Document ingestion and chunk storage.
6. Semantic search within an authorized workspace.
7. Question answering grounded in retrieved documents.
8. Citations linking answers to their source chunks.
9. AI usage tracking.
10. Tenant isolation across all relevant APIs and data access.

## 12. Development Principles

- Build incrementally.
- Keep the backend modular.
- Prefer maintainable and understandable solutions.
- Protect tenant boundaries at the backend.
- Preserve document and ingestion history.
- Use database migrations for schema changes.
- Test critical business rules.
- Add AI integrations only when the foundation is ready.
- Document important architecture decisions as the project evolves.
