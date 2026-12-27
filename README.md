# DevDesk

DevDesk is a multi-tenant engineering knowledge assistant. The repository currently contains a Spring Boot backend and a Docker Compose PostgreSQL environment. The database schema is managed by Flyway; document processing, retrieval, and AI provider integration are future implementation work.

## Current stack

- Java 21 (project prerequisite)
- Spring Boot and Maven Wrapper
- PostgreSQL 17 with pgvector, started with Docker Compose
- Flyway database migrations

The backend Maven build targets Java 21. Use a JDK 21 or newer to build and run it; a newer JDK can compile the project for Java 21 compatibility.

## Prerequisites

- JDK 21
- Docker Desktop with Docker Compose
- Git

Maven is not required as a separate install because the backend includes the Maven Wrapper (`mvnw` / `mvnw.cmd`). The wrapper may need network access on its first run to download Maven and dependencies.

## Start the database

From the repository root:

```bash
docker compose -f infrastructure/docker-compose.yml up -d
```

Compose starts PostgreSQL 17 with pgvector. For local development, the configured connection is:

| Setting | Value |
|---|---|
| Host / port | `localhost:5432` |
| Database | `devdesk` |
| Username | `devdesk` |
| Password | `devdesk_local` |

These are local development credentials defined in the Compose file. Do not reuse them for a deployed environment. The database container uses the named `devdesk_postgres_data` volume, so stopping the container preserves its data.

Check container status with:

```bash
docker compose -f infrastructure/docker-compose.yml ps
```

Stop the database while retaining its data with:

```bash
docker compose -f infrastructure/docker-compose.yml down
```

## Build and run the backend

From the repository root, use the wrapper for your operating system.

PowerShell:

```powershell
.\backend\devdesk-api\mvnw.cmd -f backend/devdesk-api/pom.xml clean package
.\backend\devdesk-api\mvnw.cmd -f backend/devdesk-api/pom.xml spring-boot:run
```

macOS or Linux:

```bash
./backend/devdesk-api/mvnw -f backend/devdesk-api/pom.xml clean package
./backend/devdesk-api/mvnw -f backend/devdesk-api/pom.xml spring-boot:run
```

The application reads the local PostgreSQL connection from `backend/devdesk-api/src/main/resources/application.yml`. On startup, Flyway applies any pending migrations. The API server listens on port `8080`.

To stop the application, press `Ctrl+C` in the terminal running it.

## Run tests

PowerShell:

```powershell
.\backend\devdesk-api\mvnw.cmd -f backend/devdesk-api/pom.xml test
```

macOS or Linux:

```bash
./backend/devdesk-api/mvnw -f backend/devdesk-api/pom.xml test
```

## Frontend

The `frontend/` directory does not currently contain an application or package manifest, so there are no frontend setup or run commands yet.

## Repository map

```text
backend/devdesk-api/  Spring Boot API, Maven build, and Flyway migrations
infrastructure/       Docker Compose database setup
docs/                 Project blueprint and database design
sample/               Sample project materials
documents/            Project documents
frontend/             Reserved for the separate frontend
```

For architecture and schema details, see [`docs/project-blueprint.md`](docs/project-blueprint.md) and [`docs/database-design.md`](docs/database-design.md).
