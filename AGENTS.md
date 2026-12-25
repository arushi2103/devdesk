# DevDesk — Repository Instructions

## 1. Project Overview

DevDesk is a RAG (Retrieval-Augmented Generation) Engineering Knowledge Assistant.

The objective is to build a practical, multi-tenant application that allows engineering teams to organize technical documents, process and index their content, and ask questions with answers grounded in retrieved documents and traceable citations.

The project is also a learning project. Explain important technical decisions, architectural trade-offs, and implementation details rather than generating code without explanation.

## 2. Technology Stack

### Backend
- Java 21
- Spring Boot
- Spring MVC / REST APIs
- Spring Data JPA
- Spring Security
- Maven
- Flyway database migrations

### Database and Infrastructure
- PostgreSQL 17
- pgvector extension
- Docker Compose
- Local file storage initially, with an architecture that can support Azure Blob Storage later

### AI and RAG
- Embedding generation
- Document extraction and chunking
- Vector similarity search
- Retrieval-augmented question answering
- Source citations
- AI usage and token tracking

AI provider integration is intentionally deferred until the relevant implementation stage. Do not add Spring AI, OpenAI dependencies, or API-key requirements unless the current task explicitly requires them.

### Frontend
The frontend is maintained separately from the backend. Inspect the existing frontend before proposing or introducing a framework or changing its architecture.

## 3. Repository Structure

The repository is organized approximately as follows:

```text
devdesk/
├── AGENTS.md
├── backend/
│   └── devdesk-api/
├── frontend/
├── infrastructure/
│   └── docker-compose.yml
├── docs/
│   ├── project-blueprint.md
│   └── database-design.md
└── sample-documents/
```

Inspect the actual repository before relying on this structure. Do not assume that planned components have already been implemented.

## 4. Important Database Rules

- PostgreSQL 17 with pgvector is the primary database.
- Flyway is the source of truth for database schema changes.
- The database foundation has been implemented through V1–V15 and contains the 13 approved application tables. This is a verified milestone, not a standing assumption about future database state.
- Never hardcode a current or next Flyway migration version as a standing rule in `AGENTS.md`.
- Project documentation may record verified migration status, but before any database change inspect migration filenames and live Flyway schema history and determine the current and next versions dynamically; documentation is not the source of truth for that decision.
- Never modify a previously applied migration.
- Implement and validate one migration at a time through a new, sequential Flyway migration file.
- Follow the inspect → propose → review → explicit approval → implement → validate workflow for database changes. Do not create or apply a migration before approval. Implement one migration at a time and validate every migration against the target database.
- After each successfully validated migration, update `docs/database-design.md` and `docs/project-blueprint.md` to record verified schema status and distinguish it from application functionality.
- Keep migration implementation and documentation updates in separate commits.
- Project documentation must distinguish implemented database schema and application features from approved or planned functionality. Treat migration files and live schema as the source of truth for database implementation status, and inspect the actual code before claiming application functionality is implemented.
- The approved target architecture contains 13 application tables.
- Read `docs/database-design.md` before making database changes.
- Preserve existing data and schema unless a migration explicitly and safely changes them.
- Never reset the database or delete Docker volumes as a shortcut.
- Do not use destructive SQL without explaining the impact and obtaining approval.

## 5. Architecture and Development Rules

- Follow separation of concerns.
- Keep controllers focused on HTTP handling.
- Put business logic in service classes.
- Use repositories for persistence.
- Use DTOs for API request and response contracts.
- Validate incoming requests.
- Handle errors consistently.
- Keep tenant authorization checks in the appropriate service/security layer.
- Avoid placing business logic in controllers or entities.
- Avoid unnecessary abstractions and premature optimization.
- Keep document processing, retrieval, and AI provider integrations modular.
- Never expose API keys, credentials, or sensitive document content in logs.

## 6. Multi-Tenant Security Rules

DevDesk uses organizations as its top-level tenant boundary.

- A user can belong to multiple organizations.
- Organization roles are OWNER, ADMIN, and MEMBER.
- Organization OWNER and ADMIN users have access to all workspaces in their organization.
- An organization MEMBER requires explicit workspace membership.
- Workspace roles are ADMIN, MEMBER, and VIEWER.
- Workspace membership management is restricted to organization OWNER and ADMIN.
- A workspace must belong to an organization.
- A workspace member must also be a member of that organization.
- Validate tenant access on the backend. Never rely only on frontend restrictions.
- Never allow a user to access another organization's documents, chunks, conversations, or usage data.

The database design and the service-layer authorization rules must remain consistent.

## 7. Coding and Migration Workflow

Before implementing a task:

1. Read the relevant documentation.
2. Inspect the existing source code and repository structure.
3. Inspect related migrations, entities, repositories, services, and tests.
4. For database changes, present a proposal and wait for explicit review and approval before implementation.
5. Identify possible compatibility or data migration risks.

While implementing:

1. Keep changes scoped to the requested task.
2. Follow existing naming and coding conventions.
3. Add or update tests where appropriate.
4. Do not introduce unrelated dependencies or refactor unrelated modules.
5. Do not silently change approved architectural decisions.

After implementing:

1. Run relevant tests.
2. Run the build.
3. Validate database migrations when applicable.
4. Review the generated diff.
5. Summarize files changed, decisions made, and test results.
6. Mention any remaining work or known limitations.

## 8. Learning and Explanation Requirements

I am building this project to strengthen my backend, full-stack, database, and AI engineering skills.

For each meaningful implementation:

- Explain what is being built.
- Explain why the design is needed.
- Explain how the components interact.
- Explain important Spring Boot, Java, SQL, and RAG concepts.
- Explain alternatives and trade-offs where relevant.
- Include practical verification steps.

Avoid overwhelming explanations of unrelated topics. Explain concepts in the context of the current implementation.

## 9. Important Project Constraints

- Do not assume that an OpenAI API key is available.
- Do not make the application dependent on a paid AI API during database and core backend development.
- Do not commit secrets or local environment files.
- Do not modify existing Docker volumes or reset the database.
- Never edit a previously applied migration; add schema changes through the next sequential migration.
- Keep the approved architecture documented in `docs/project-blueprint.md` and `docs/database-design.md`.
- When implementation requirements conflict with documentation, identify the conflict and explain it before changing the design.
