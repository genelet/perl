# Testing Genelet

Run commands from the repository root.

## Default SQLite Tests

The default suite uses temporary SQLite databases and does not require any test
database environment variables:

```bash
cpanm Test::More Test::Class DBD::SQLite
prove -I. -r Genelet/Test
```

## Docker PostgreSQL Tests

Install the PostgreSQL driver, start the Docker service, and point the
DBI/Crud/Model tests at it with `GENELET_TEST_DSN`:

```bash
cpanm DBD::Pg
docker compose -f docker-compose.test.yml up -d postgres
GENELET_TEST_DSN='dbi:Pg:dbname=genelet_test;host=127.0.0.1;port=55432' \
GENELET_TEST_USER=genelet \
GENELET_TEST_PASS=genelet \
prove -I. Genelet/Test/DBI.t Genelet/Test/Crud.t Genelet/Test/Model.t
```

## Docker MySQL Tests

Install the MySQL driver, start the Docker service, and use the matching DSN:

```bash
cpanm DBD::mysql
docker compose -f docker-compose.test.yml up -d mysql
GENELET_TEST_DSN='dbi:mysql:database=genelet_test;host=127.0.0.1;port=53306' \
GENELET_TEST_USER=genelet \
GENELET_TEST_PASS=genelet \
prove -I. Genelet/Test/DBI.t Genelet/Test/Crud.t Genelet/Test/Model.t
```

## Environment Variables

The optional DB-backed runs read these variables:

| Variable | Description |
| --- | --- |
| `GENELET_TEST_DSN` | DBI DSN. Leave unset for default SQLite tests. |
| `GENELET_TEST_USER` | Database user for PostgreSQL or MySQL. |
| `GENELET_TEST_PASS` | Database password for PostgreSQL or MySQL. |

The Docker services in `docker-compose.test.yml` use:

| Service | DSN | User | Password |
| --- | --- | --- | --- |
| `postgres` | `dbi:Pg:dbname=genelet_test;host=127.0.0.1;port=55432` | `genelet` | `genelet` |
| `mysql` | `dbi:mysql:database=genelet_test;host=127.0.0.1;port=53306` | `genelet` | `genelet` |

## Cleanup

Stop and remove the test database containers when you are done:

```bash
docker compose -f docker-compose.test.yml down
```
