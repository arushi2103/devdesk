# DevDesk — Engineering Knowledge Assistant

**An AI-powered engineering knowledge assistant built using Retrieval-Augmented Generation (RAG).**

DevDesk is a knowledge management and question-answering application designed to help engineering teams access technical information from their internal documentation.

Users will be able to upload technical documents, search their contents using natural language, and ask questions to receive context-aware answers grounded in the uploaded knowledge base, with references to relevant source documents.

The project is being developed as a hands-on exploration of enterprise Java development, AI integration, vector databases, and production-oriented RAG architecture.

## Problem Statement

Engineering knowledge is often distributed across technical documents, architecture specifications, API documentation, troubleshooting guides, and internal knowledge bases.

Finding accurate information requires manually searching through multiple documents, which can be time-consuming and inefficient.

DevDesk aims to solve this problem by providing a centralized, conversational interface for searching and understanding engineering documentation.

## Key Features

Planned capabilities include:

- **Document Management:** Upload and manage PDF and DOCX documents.
- **Document Processing:** Extract text and metadata using Apache Tika.
- **Text Chunking:** Split documents into smaller, contextually meaningful chunks.
- **Embedding Generation:** Convert document chunks into vector embeddings.
- **Vector Storage:** Store embeddings using PostgreSQL and pgvector.
- **Semantic Search:** Retrieve relevant document chunks based on natural-language queries.
- **RAG Pipeline:** Generate answers using retrieved document context and an LLM.
- **Source Citations:** Reference the documents and relevant chunks used to generate answers.
- **Conversation History:** Maintain chat conversations and messages.
- **Workspace Isolation:** Organize documents and knowledge by workspace.

## Technology Stack

| Component | Technology |
|---|---|
| Backend | Java 17+, Spring Boot |
| AI Framework | Spring AI |
| LLM | OpenAI API |
| Embedding Model | text-embedding-3-small |
| Database | PostgreSQL 17 |
| Vector Database Extension | pgvector |
| Document Parsing | Apache Tika |
| Database Migrations | Flyway |
| Frontend | Angular |
| Authentication | Spring Security, JWT |
| Infrastructure | Docker Compose |
| Testing | JUnit, Testcontainers |

## Architecture

DevDesk follows a modular monolith architecture.

The backend is organized into independent functional modules to maintain separation of concerns while keeping deployment and development straightforward.

### High-Level RAG Workflow

1. A user uploads a technical document.
2. The backend stores the document and creates an ingestion job.
3. Apache Tika extracts the document's text.
4. The extracted text is split into smaller chunks.
5. The embedding model generates vector representations of the chunks.
6. The vectors and chunk metadata are stored in PostgreSQL using pgvector.
7. A user submits a natural-language question.
8. The system generates an embedding for the question.
9. Semantic search retrieves the most relevant document chunks.
10. The retrieved context is passed to the LLM.
11. The LLM generates an answer grounded in the retrieved content.
12. The API returns the answer with source references.

## Project Structure

```text
devdesk/
│
├── backend/
│   └── devdesk-api/
│       ├── src/
│       │   ├── main/
│       │   │   ├── java/
│       │   │   └── resources/
│       │   │       └── db/migration/
│       │   └── test/
│       └── pom.xml
│
├── frontend/
│
├── infrastructure/
│   └── docker-compose.yml
│
├── docs/
├── documents/
├── sample/
│
├── .gitignore
└── README.md
```

The project structure and modules will evolve as implementation progresses.

## Database Design

The planned database entities include:

| Entity | Responsibility |
|---|---|
| users | Application users |
| workspaces | Logical knowledge spaces |
| documents | Uploaded document metadata |
| ingestion_jobs | Document processing lifecycle |
| document_chunks | Extracted text chunks and vector embeddings |
| conversations | Chat sessions |
| messages | User questions and AI responses |

Vector embeddings will use PostgreSQL's `vector` data type with pgvector.

## Getting Started

### Prerequisites

- Java 17 or later
- Maven (or the included Maven Wrapper)
- Docker Desktop
- Git
- OpenAI API key

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/devdesk.git
cd devdesk
```

### 2. Start PostgreSQL

```bash
docker compose -f infrastructure/docker-compose.yml up -d
```

### 3. Configure the backend

Configure the PostgreSQL connection and AI credentials using local configuration or environment variables.

Do not commit API keys or other secrets.

### 4. Run the Spring Boot application

```bash
cd backend/devdesk-api
./mvnw spring-boot:run
```

On Windows Command Prompt:

```cmd
mvnw.cmd spring-boot:run
```

Database migrations are managed by Flyway.

## Development Roadmap

| Phase | Scope |
|---|---|
| Phase 1 | Project foundation and database setup |
| Phase 2 | Document upload and text extraction |
| Phase 3 | Chunking and embedding generation |
| Phase 4 | Vector storage and semantic retrieval |
| Phase 5 | RAG pipeline and source citations |
| Phase 6 | Chat history and workspace access |
| Phase 7 | Angular frontend |
| Phase 8 | Testing, evaluation and deployment |

## Engineering Principles

- Modular and maintainable backend architecture.
- Clear separation of business logic and infrastructure.
- Database versioning through Flyway.
- Workspace-scoped data access.
- Secure handling of application credentials.
- Reliable document ingestion and retry handling.
- Testable AI and retrieval components.
- Source-grounded answers rather than unsupported responses.

## Project Status

**Currently under development.**

The initial Spring Boot backend, Docker-based PostgreSQL environment, pgvector extension, and initial database migrations have been set up. Document ingestion, vector retrieval, RAG orchestration, and frontend functionality are planned development milestones.

## Learning Objectives

This project explores:

- Building production-oriented Java and Spring Boot applications.
- Integrating LLMs into backend services.
- Understanding embeddings and vector similarity search.
- Designing and implementing RAG pipelines.
- Working with PostgreSQL and pgvector.
- Implementing document ingestion workflows.
- Building secure REST APIs and modular application architecture.

---

**DevDesk — Making engineering knowledge easier to discover.**