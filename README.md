# Container Notes

Docker homework for the GoIT Neoversity DevOps CI/CD course. The app saves
short notes in PostgreSQL and serves the notes page through Nginx.

## Run locally

From the repository root, with Docker and Docker Compose installed, run:

```sh
docker compose up -d --build
```

Open [http://localhost](http://localhost), save a note, and reload the page.
Docker Compose also accepts the standalone spelling
`docker-compose up -d --build` when installed as `docker-compose`.

## Services

- `web` runs Django in Gunicorn after applying database migrations.
- `db` runs PostgreSQL and keeps notes in the `postgres_data` named volume.
- `nginx` listens on local port 80 and proxies to the `django` network alias
  of the `web` service.

Compose supplies credentials for local development. To override them, add an
untracked `.env` file before the first start with `DJANGO_SECRET_KEY`,
`POSTGRES_DB`, `POSTGRES_USER`, and `POSTGRES_PASSWORD`.

## Verify and stop

```sh
docker compose ps
docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT id, text FROM notes_note;"'
docker compose down
```

Run `docker compose up -d` again to see the same saved notes.
