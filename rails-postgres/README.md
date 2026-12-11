# Rails with PostgreSQL

Deploy a Rails web app and SQS worker to Lambda using the same image.
The web app creates a pending run in PostgreSQL. The worker updates it when
it reads the job from SQS.

## Configure the app

Use a PostgreSQL database and login for this example. The login owns the
demo tables and runs the migrations. Use your provider's connection URL
and TLS settings.

    bundle install
    jetway init:env

Set the following values in the ignored `jetway/env/dev.env` file.

| Variable | Value |
| --- | --- |
| `DATABASE_URL` | PostgreSQL connection URL |
| `SECRET_KEY_BASE` | Generate with `openssl rand -hex 64` |
| `DEMO_TOKEN` | Generate with `openssl rand -hex 32` |

Use single quotes around literal values.

For a quick RDS demo, add `sslmode=require` if your URL has no TLS mode.
This requires an encrypted connection. To verify the server hostname, see
[Verify the database server](#verify-the-database-server).

## Migrate and deploy

Run the migration from a machine that can reach the database, then deploy
with the AWS profile and region you selected.

    (
      set -a
      . ./jetway/env/dev.env
      set +a
      RAILS_ENV=production bin/rails db:migrate
    )
    JETWAY_ENV=dev jetway info
    JETWAY_ENV=dev jetway deploy

Jetway provisions a web Lambda, a private worker Lambda, an SQS queue and a
dead-letter queue. Both functions receive the database URL from
`jetway/env/dev.env`.

## Queue a run

Set `demo_url` to the URL returned by Jetway. The authorization header is
piped to curl from the private settings.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    (
      . ./jetway/env/dev.env
      printf 'Authorization: Bearer %s\n' "$DEMO_TOKEN" |
        curl -fsS -H @- -X POST "${demo_url%/}/runs"
    )

The response includes the run ID. Use it to check the run after the worker
consumes the job.

    run_id=1
    (
      . ./jetway/env/dev.env
      printf 'Authorization: Bearer %s\n' "$DEMO_TOKEN" |
        curl -fsS -H @- "${demo_url%/}/runs/$run_id"
    )

## Verify the database server

For Amazon RDS in a commercial AWS Region, use the bundled CA certificates
and `verify-full` to check the server hostname.

    ?sslmode=verify-full&sslrootcert=config/certs/rds-global-bundle.pem

Use `&` to append options to an existing query string and replace any
existing `sslmode` or `sslrootcert` value. Run migrations from the demo
directory so the relative certificate path works locally and in the image.
For another provider, use its CA and pass the path with `sslrootcert`, or
use `sslrootcert=system` if its CA is trusted by the system and your
PostgreSQL client supports it.
[AWS RDS certificate bundles](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.SSL.html) ·
[PostgreSQL connection options](https://www.postgresql.org/docs/18/libpq-connect.html)

## What You Get

A Rails request creates a record, SQS delivers the job, and the worker marks
that record `processed` in PostgreSQL. A duplicate delivery keeps the
original completion timestamp.
