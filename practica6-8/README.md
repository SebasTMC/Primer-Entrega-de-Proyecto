# Practices 6, 7 & 8 — Normalization, Relational Algebra & Containerized Verification

## Quick Start (Single Command)

From the `practica6-8/` directory on a clean machine with Docker installed, run:

~~~bash
cp .env.example .env
docker compose up --build --exit-code-from runner runner
~~~

*(On Windows PowerShell: `Copy-Item .env.example .env` followed by `docker compose up --build --exit-code-from runner runner`.)*

### Expected Output
1. PostgreSQL 16 (`primaria_db`) starts and automatically runs all numbered migrations (`01` through `05`) to create and populate the normalized 18-table schema.
2. The `runner` container waits for the database healthcheck, executes all 13 SQL queries in `consultas/` in order (printing each domain question, its relational algebra expression, and the resulting table), and finishes with exit code `0`.
3. `relax/exportar-grupo.py` automatically regenerates `relax/grupo.txt` from the live PostgreSQL instance preserving referential integrity.
4. Data persists across container restarts via the named Docker volume `primaria_pgdata`.

## Repository Structure

* `normalizacion.md` — Informal design guidelines, functional dependencies ($F$), attribute closures, minimal cover ($F_c$), and 1NF–BCNF verification.
* `almacen-y-formas-normales.md` — Normal forms analysis of the assigned project's dimensional data warehouse.
* `algebra.md` — Relational algebra expressions, RelaX evidence, and verified SQL equivalents for the 13 project queries and 3 assigned-project queries.
* `migraciones/` — Numbered PostgreSQL schema and data migrations (`01` to `05`).
* `consultas/` — 13 automated SQL scripts covering selection, projection, set operations, Cartesian product, joins, aggregation/grouping, and division.
* `relax/` — Automated RelaX group exporter (`exportar-grupo.py`) and generated dataset (`grupo.txt`).
* `integrantes/` — Individual signed work per team member.
* `evidencias/` — RelaX query trees and result screenshots.
* `compose.yaml` & `.env.example` — Container orchestration with non-production test credentials.

## Clean-Environment Verification Log

- **Verified by:** Bryan David Encarnación Lorenzana
- **Date:** 2026-11-24
- **Commit hash:** `be8e281`
- **Result:** Passed (exit code 0, 18 tables created, 13 queries executed, and `grupo.txt` generated successfully)                                                                                                                                                
## Generative AI Disclosure

Generative AI tools (Gemini) were used as a technical assistant to draft boilerplate scripts (`exportar-grupo.py`, `run_all.py`, Docker Compose runner setup) and structure Markdown documentation templates. All functional dependencies, business rules, SQL queries, and database results were reviewed, executed, and verified directly by the team against PostgreSQL and RelaX.

## Database Connection Architecture (Cloud vs. Local)

The project backend (`Proyecto_Primaria/backend/app.py`) implements a decoupled database connection strategy using environment variables. For security reasons, no production credentials are stored in the GitHub repository; the exact same codebase automatically switches between **Neon PostgreSQL (Production)** and **Docker Compose (Local Development)** depending on the runtime environment.

```mermaid
flowchart TD
    GH["GitHub Repository<br/>Proyecto_Primaria/backend/app.py<br/>(Source code without credentials)"]

    GH -->|"Cloud Deployment"| RenderAPI
    GH -->|"Local Build (Dockerfile)"| DockerAPI

    subgraph Cloud ["Production Environment (Cloud)"]
        Frontend["Web Frontend<br/>(index, alumnos, padres)"] -->|"HTTPS Requests /api/*"| RenderAPI["Flask + Gunicorn API on Render<br/>app.py (Lines 14-17)<br/>Reads os.getenv('DATABASE_URL')"]
        RenderEnv["Render Dashboard → Environment<br/>Private Variable: DATABASE_URL"] -.->|"Injected at runtime"| RenderAPI
        RenderAPI -->|"psycopg2.connect (SSL)"| NeonDB[("Neon PostgreSQL<br/>*.aws.neon.tech")]
    end

    subgraph Local ["Development Environment (Local Docker)"]
        ComposeEnv["practica6-8/compose.yaml + .env<br/>DB_HOST=db, DB_PORT=5432"] -.->|"Injects local variables"| DockerAPI["Container: primaria_api (:5000)<br/>app.py (Lines 18-25)<br/>Fallback without DATABASE_URL"]
        DockerAPI -->|"Docker internal network (:5432)"| DockerDB[("Container: primaria_db<br/>PostgreSQL 16 (5435:5432)")]
        RunAll["practica6-8/scripts/run_all.py<br/>Practices 6-8 Automated SQL Runner"] -->|"Docker internal network (:5432)"| DockerDB
        Admin["pgAdmin 4 / psql<br/>(Local Machine)"] -->|"localhost:5435"| DockerDB
    end
```

### Connection Flow Summary

| Environment | Configuration Source | Responsible Code | Database Target |
| :--- | :--- | :--- | :--- |
| **Production (Cloud)** | Render **Environment** tab (`DATABASE_URL`) | `Proyecto_Primaria/backend/app.py` (lines 14–17) | **Neon PostgreSQL** (`*.aws.neon.tech`) |
| **Development (Docker API)** | `practica6-8/compose.yaml` & local `.env` (gitignored) | `Proyecto_Primaria/backend/app.py` (lines 18–25) | `primaria_db` container (internal port `5432`) |
| **SQL Practices Runner** | `DB_HOST`, `DB_PORT`, `DB_NAME` Docker variables | `practica6-8/scripts/run_all.py` (lines 28–34) | `primaria_db` container (internal port `5432`) |
| **Local Administration** | Port mapping in `compose.yaml` (`5435:5432`) | `pgAdmin 4` / `psql` CLI | `localhost:5435` → `primaria_db` |

### Why is the Neon connection string not stored in GitHub?
1. **Security:** Prevents public exposure of production usernames, passwords, and database endpoints in the Git history.
2. **Portability:** Allows the exact same `app.py` file to run seamlessly in both local development (Docker) and cloud production (Render + Neon) without modifying the source code.

