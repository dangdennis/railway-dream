# Railway Dream

A small [Dream](https://github.com/camlworks/dream) server with a static HTML
home page and a PostgreSQL todo API. The project pins OCaml **5.5.2** and
Dream **2.0.0**. Dream manages the connection pool, Caqti runs parameterized
queries, and Yojson handles JSON.

## Run with Docker Compose

From the repository root, run:

```sh
docker compose up --build
```

Open [localhost:8080](http://localhost:8080). Compose waits for PostgreSQL 16
to become healthy before starting the app. The app creates the `todos` table
if missing and exits if setup fails. Stop with `docker compose down`. The
named volume keeps your data between runs.

## Develop locally

Install [opam](https://ocaml.org/install), initialize it with `opam init` if
needed, and install Make and Docker Compose. On Linux you need development
headers for libev, OpenSSL, GMP and libpq, plus pkg-config. On macOS, make
sure `pg_config` is on your PATH.

```sh
git clone https://github.com/dangdennis/railway-dream.git
cd railway-dream
opam update
opam switch create . ocaml-base-compiler.5.5.2 --no-install
make install
make build
make test
docker compose up -d --wait db
make start
```

Use `make dev` for watch mode. The Makefile runs Dune through `opam exec`
in the local switch. Tests exercise routing and input validation without a
database. To switch from the full Compose stack to a native server, stop
the app container with `docker compose stop app` first.

| Variable | Default for native development |
| --- | --- |
| `PORT` | `8080` (also used for invalid ports) |
| `DATABASE_URL` | `postgresql://postgres:postgres@localhost:55432/postgres` |

The default credentials are for the local Compose database only. To use an
existing database, set `DATABASE_URL` before starting the app and skip the
Compose database command. The database must already exist.

## Try the API

```sh
curl -i http://localhost:8080/todos
curl -i -H 'Content-Type: application/json' \
  -d '{"title":"Try Dream"}' http://localhost:8080/todos
# Replace 1 with the id returned by POST.
curl -i -X DELETE http://localhost:8080/todos/1
```

- `GET /todos` returns an array ordered by ID.
- `POST /todos` requires a nonblank string title and returns `201` with
  the new todo, for example `{"id":1,"title":"Try Dream","completed":false}`.
- `DELETE /todos/:id` returns `204` with an empty body, including when the
  ID is already absent. Invalid IDs and invalid create requests return `400`.

## Deploy to Railway

The sample API has no authentication. Anyone with access can list, create
and delete todos. Add access controls before storing private data.

1. Add a [PostgreSQL service](https://docs.railway.com/guides/postgresql)
   to your Railway project.
2. Add the GitHub repository as an app service. Railway detects the root
   [Dockerfile](https://docs.railway.com/guides/dockerfiles), which builds
   the executable and runs the tests.
3. In the app service, set `DATABASE_URL` to `${{Postgres.DATABASE_URL}}`,
   replacing `Postgres` with the database service name. Railway supplies
   `PORT`. The server binds to `0.0.0.0`.
4. Deploy and generate a domain under Networking. Check `/` for the home
   page and `/todos` for database access.

## Update dependencies

Edit `dune-project` and run `opam exec -- dune build app.opam` to regenerate
`app.opam`. Commit both files. When upgrading OCaml, also update the Docker
builder tag and digest and the local switch command. Run `make install`,
`make test` and `docker compose build app` after changing dependencies.
