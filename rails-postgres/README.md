# Rails with PostgreSQL

Deploy a Rails web app and SQS worker to Lambda using the same image.
The web app creates a pending run in PostgreSQL. The worker updates it when
it reads the job from SQS.

## Configure and deploy

Use a PostgreSQL database and login for this example. The login owns the
demo tables and runs the migrations. For Amazon RDS in Oregon, the bundled
RDS CA supports a connection URL with `sslmode=verify-full`.

    bundle install
    jetway init:env

Set the following values in the ignored `jetway/env/dev.env` file.

| Variable | Value |
| --- | --- |
| `DATABASE_URL` | PostgreSQL connection URL |
| `SECRET_KEY_BASE` | Generate with `openssl rand -hex 64` |
| `DEMO_TOKEN` | Generate with `openssl rand -hex 32` |

Use single quotes around literal values. Run the migration from a machine
that can reach the database, then deploy with the AWS profile and region
you selected.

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
