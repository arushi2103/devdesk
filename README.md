# DevDesk

DevDesk is a multi-tenant engineering knowledge assistant. The repository contains a Spring Boot backend and a Flyway-managed PostgreSQL schema; document processing, retrieval, and AI provider integration are future implementation work.

## Current stack

- Java 21 (project prerequisite)
- Spring Boot and Maven Wrapper
- Locally installed PostgreSQL 17 with pgvector
- Flyway database migrations

The backend Maven build targets Java 21. Use a JDK 21 or newer to build and run it. Maven is not required separately because the backend includes the Maven Wrapper (`mvnw` / `mvnw.cmd`).

## Prerequisites

- JDK 21
- PostgreSQL 17 with pgvector installed and running locally
- Git

DevDesk currently connects to locally installed PostgreSQL. The PostgreSQL service configuration in `infrastructure/docker-compose.yml` is retained for reference but disabled. PostgreSQL must already be running locally before starting the backend.

## Configure the backend

Backend settings are read from environment variables. Copy `backend/devdesk-api/.env.example` to `backend/devdesk-api/.env` and set `DB_PASSWORD` to the password for your local PostgreSQL user. Spring Boot does not automatically load `.env` files, so export the values into your shell before running the application.

From the repository root, run:

```bash
cd backend/devdesk-api

set -a
source .env
set +a

./mvnw spring-boot:run
```

The default connection targets `localhost:5432`, database `devdesk`, and user `devdesk`. The database must exist and be ready for connections. On startup, Flyway applies pending migrations. The API server listens on port `8080` by default.

`infrastructure/.env.example` documents the corresponding PostgreSQL settings for a future infrastructure setup. The Compose PostgreSQL service remains disabled in the current setup.

## Build and tests

From the repository root:

```bash
./backend/devdesk-api/mvnw -f backend/devdesk-api/pom.xml clean package
./backend/devdesk-api/mvnw -f backend/devdesk-api/pom.xml test
```

## Frontend

The `frontend/` directory does not currently contain an application or package manifest, so there are no frontend setup or run commands yet.

## Repository map

```text
backend/devdesk-api/  Spring Boot API, Maven build, and Flyway migrations
infrastructure/       Retained Docker Compose database setup
docs/                 Project blueprint and database design
sample/               Sample project materials
documents/            Project documents
frontend/             Reserved for the separate frontend
```

For architecture and schema details, see [`docs/project-blueprint.md`](docs/project-blueprint.md) and [`docs/database-design.md`](docs/database-design.md).
