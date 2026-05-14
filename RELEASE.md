# Genelet Release Process

This project currently publishes GitHub source releases. It does not include
`Makefile.PL`, `Build.PL`, `META.*`, or `MANIFEST` files for a CPAN upload.

## Version

Current release version: `1.00`

## Prerequisites

Install dependencies from `cpanfile`:

```bash
cpanm --cpanfile cpanfile --installdeps .
cpanm DBD::Pg DBD::mysql
```

## Validate

Start from a clean worktree:

```bash
git status --short
```

Run the default SQLite suite:

```bash
prove -I. -r Genelet/Test
```

Run the PostgreSQL database tests:

```bash
docker compose -f docker-compose.test.yml up -d postgres
GENELET_TEST_DSN='dbi:Pg:dbname=genelet_test;host=127.0.0.1;port=55432' \
GENELET_TEST_USER=genelet \
GENELET_TEST_PASS=genelet \
prove -I. Genelet/Test/DBI.t Genelet/Test/Crud.t Genelet/Test/Model.t
docker compose -f docker-compose.test.yml down
```

Run the MySQL database tests:

```bash
docker compose -f docker-compose.test.yml up -d mysql
GENELET_TEST_DSN='dbi:mysql:database=genelet_test;host=127.0.0.1;port=53306' \
GENELET_TEST_USER=genelet \
GENELET_TEST_PASS=genelet \
prove -I. Genelet/Test/DBI.t Genelet/Test/Crud.t Genelet/Test/Model.t
docker compose -f docker-compose.test.yml down
```

Check release documentation for stale claims:

```bash
rg -n 'MIT License|no `cpanfile`' README.md TESTING.md Changes cpanfile
rg -n 'Makefile.PL|META|MANIFEST|1.00|LGPL|GENELET_TEST_DSN' README.md TESTING.md RELEASE.md Changes cpanfile
```

## Tag and Archive

After validation passes, tag the release and build the source archive:

```bash
git tag -a v1.00 -m "Genelet 1.00"
git archive --format=tar.gz --prefix=genelet-1.00/ -o genelet-1.00.tar.gz v1.00
```
