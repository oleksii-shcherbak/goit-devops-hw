# Container Notes

Container Notes is a small Django app for the GoIT Neoversity DevOps CI/CD
course. It saves short notes in PostgreSQL and serves the notes page through
Nginx.

## Run locally

Install Docker and Docker Compose, and make sure local port 80 is available.
From the repository root, run:

```sh
docker compose up -d --build
```

If your Compose installation uses the standalone command, run
`docker-compose up -d --build` and use `docker-compose` for the commands below.

Open [http://localhost](http://localhost), enter a note, and select **Save
note**. The note should appear under **Saved notes**.

## How it works

- `web` builds the Python 3.13 image, installs dependencies from
  `requirements.txt` into `/opt/venv`, and applies Django migrations before
  starting Gunicorn.
- `db` runs PostgreSQL. The `postgres_data` named volume stores the database
  between container recreations.
- `nginx` listens on local port 80 and uses `nginx/nginx.conf` to proxy requests
  to `django:8000`. The Compose network maps `django` to the `web` service.

Compose supplies defaults for local development. To override them, add an
untracked `.env` file before the first start with `DJANGO_SECRET_KEY`,
`POSTGRES_DB`, `POSTGRES_USER`, and `POSTGRES_PASSWORD`.

## Verify the stack

```sh
docker compose ps
curl -I http://localhost/
docker compose exec web python -m django --version
docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT id, text FROM notes_note;"'
```

Expect an HTTP 200 response from Nginx and your saved note in the PostgreSQL
query results. If a service fails to start, inspect its logs with
`docker compose logs web db nginx`.

## Stop and restart

```sh
docker compose down
docker compose up -d
```

Reload the notes page after restarting. `docker compose down` keeps the
database volume, so your saved note should still appear.
