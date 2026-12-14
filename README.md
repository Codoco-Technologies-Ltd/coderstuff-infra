# coderstuff-infra

Local stack, deploys and reusable CI for CoderStuff One.

## Deploy
`deploy/deploy.sh` builds core-api, migrates the central database, then every company's database, and starts the new
version. It exits 1 when a company failed and prints which. Migrations wait at most 10 seconds for a lock.
Local stack only for now.

## Start
Needs Docker with Compose v2.

```
docker compose up -d --wait
```

The command returns when every service is healthy. The first time, ClamAV downloads its virus signatures, which takes a
few minutes. It needs about 1.5 GB of memory. Stop with `docker compose down`; add `-v` to also delete local data.

| Service | From this machine | From another container |
|---|---|---|
| PostgreSQL (migrations, admin) | 127.0.0.1:5432 | postgres:5432 |
| PgBouncer (applications) | 127.0.0.1:6432 | pgbouncer:5432 |
| Redis | 127.0.0.1:6381 | redis:6379 |
| RabbitMQ | 127.0.0.1:5672, UI http://queue.localhost:8088 | rabbitmq:5672 |
| Object storage (S3 API, SeaweedFS) | http://127.0.0.1:8333 | http://storage:8333 |
| ClamAV (virus scanning) | 127.0.0.1:3310 | clamav:3310 |
| Cerbos | http://127.0.0.1:3592 | http://cerbos:3592 |
| Mailpit | SMTP 127.0.0.1:1025, UI http://mail.localhost:8088 | mailpit:1025 |
| Traefik | http://127.0.0.1:8088 | |
| Grafana (traces, logs, metrics) | http://grafana.localhost:8088 | OTLP, containers only: http://observability:4318 |

Traefik sends a trace and request metrics for everything it proxies, and services add their own spans to the same trace.
Grafana signs everyone in as admin, so it is reachable only through Traefik, which checks the host name.

Defaults and overrides are in `.env.example`. This stack is for development only.

## Reusable CI
Call these from another repository's workflow, for example
`uses: Codoco-Technologies-Ltd/coderstuff-infra/.github/workflows/node-ci.yml@main`.
This repository's Actions settings must allow access from the organisation's repositories.

| Workflow | Does | The project provides |
|---|---|---|
| `node-ci.yml` | install, dependency audit, lint, types, tests, build | `package-lock.json`, scripts `lint`, `typecheck`, `test`, `build` |
| `php-ci.yml` | install, dependency audit, lint, types, tests | `composer.lock`, scripts `lint`, `types`, `test`; inputs `php-version`, `extensions`, `postgres-image`, `redis-image` |
| `secret-scan.yml` | scans Git history for secrets | |
| `image.yml` | builds the container image, without publishing | a `Dockerfile` |

`sample/` is the smallest PHP project that passes; `coderstuff-shared-ts` is the Node example.
