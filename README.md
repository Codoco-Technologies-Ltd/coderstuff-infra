# coderstuff-infra

Local stack, deploys and reusable CI for CoderStuff One.

## Start
Needs Docker with Compose v2.

```
docker compose up -d --wait
```

The command returns when every service is healthy. Stop with `docker compose down`; add `-v` to also delete local data.

| Service | From this machine | From another container |
|---|---|---|
| PostgreSQL (migrations, admin) | 127.0.0.1:5432 | postgres:5432 |
| PgBouncer (applications) | 127.0.0.1:6432 | pgbouncer:5432 |
| Redis | 127.0.0.1:6381 | redis:6379 |
| RabbitMQ | 127.0.0.1:5672, UI http://queue.localhost:8088 | rabbitmq:5672 |
| Object storage (S3 API, SeaweedFS) | http://127.0.0.1:8333 | http://storage:8333 |
| Cerbos | http://127.0.0.1:3592 | http://cerbos:3592 |
| Mailpit | SMTP 127.0.0.1:1025, UI http://mail.localhost:8088 | mailpit:1025 |
| Traefik | http://127.0.0.1:8088 | |

Defaults and overrides are in `.env.example`. This stack is for development only.
