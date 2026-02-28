# NiFi + PostgreSQL + Superset – Docker Compose Stack

## Architecture

```
┌─────────────────────────────────────────────────┐
│              data_platform  (bridge network)     │
│                                                  │
│  ┌──────────┐    JDBC     ┌──────────────────┐  │
│  │  Apache  │────────────▶│   PostgreSQL 15   │  │
│  │   NiFi   │             │                  │  │
│  │  :8080   │             │  DB: dataplatform │  │
│  └──────────┘             │  DB: superset     │  │
│                           └────────┬─────────┘  │
│  ┌──────────┐   SQLAlchemy         │             │
│  │ Superset │◀────────────────────-┘             │
│  │  :8088   │                                    │
│  └──────────┘                                    │
└─────────────────────────────────────────────────┘
```

## Quick Start

```bash
# 1. Clone / copy this folder, then:
cp .env .env   # already pre-filled – edit passwords before production use

# 2. Build and start all services
docker compose up --build -d

# 3. Check logs
docker compose logs -f
```

## Service URLs

| Service    | URL                         | Default credentials     |
|------------|-----------------------------|-------------------------|
| NiFi       | http://localhost:8080/nifi  | admin / adminpassword123 |
| Superset   | http://localhost:8088       | admin / admin123        |
| PostgreSQL | localhost:5432              | admin / admin123        |

> **Note:** NiFi takes ~60–90 seconds to fully start on first launch.

## Connecting NiFi to PostgreSQL

The PostgreSQL JDBC driver is pre-installed at:
```
/opt/nifi/nifi-current/drivers/postgresql-42.7.3.jar
```

In the NiFi UI, create a **DBCPConnectionPool** controller service:

| Field                     | Value                                                      |
|---------------------------|------------------------------------------------------------|
| Database Connection URL   | `jdbc:postgresql://postgres:5432/dataplatform`             |
| Database Driver Class Name| `org.postgresql.Driver`                                    |
| Database Driver Location  | `/opt/nifi/nifi-current/drivers/postgresql-42.7.3.jar`    |
| Database User             | `admin`                                                    |
| Password                  | `admin123`                                                 |

## Superset Data Source

A **DataPlatform PostgreSQL** database connection is automatically registered
on first startup. You can find it under **Settings → Database Connections**.

## Production Considerations

- Change all passwords in `.env` before deploying
- Generate a strong `SUPERSET_SECRET_KEY` (`openssl rand -base64 42`)
- Add TLS/HTTPS (reverse proxy like nginx or Traefik recommended)
- Replace Superset's `SimpleCache` with Redis for multi-worker setups
- Consider dedicated metadata PostgreSQL instance for Superset

## Useful Commands

```bash
# Stop all services
docker compose down

# Stop and delete all data volumes (full reset)
docker compose down -v

# Rebuild a single service
docker compose up --build -d superset

# Open psql shell
docker exec -it postgres psql -U admin -d dataplatform

# Tail NiFi logs
docker compose logs -f nifi
```
