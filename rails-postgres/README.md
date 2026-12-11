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

### TLS and CA certificates

Use the TLS options from your database provider in `DATABASE_URL`. For
Amazon RDS in a commercial AWS Region, add these options to the URL to
verify the server hostname with the bundled AWS CA certificates.

    ?sslmode=verify-full&sslrootcert=config/certs/rds-global-bundle.pem

Use `&` to append options to an existing query string. Replace any existing
`sslmode` or `sslrootcert` value for this RDS setup. Run the local migration from the demo directory so the relative certificate
path works locally and in the built image. For a provider that supplies
its own CA, place that certificate under `config/certs/` and reference its
path with `sslrootcert`. For a provider that uses a CA trusted by the
system, a libpq client with system trust support can use
`sslmode=verify-full&sslrootcert=system`.
[AWS RDS certificate bundles](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/UsingWithRDS.SSL.html) ·
[PostgreSQL connection options](https://www.postgresql.org/docs/18/libpq-connect.html)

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

## What You Get

A Rails request creates a record, SQS delivers the job, and the worker marks
that record `processed` in PostgreSQL. A duplicate delivery keeps the
original completion timestamp.
