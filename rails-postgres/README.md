# Rails with PostgreSQL

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

The Procfile starts Rails with `RAILS_ENV=production` and `RACK_ENV=production`.
Use `JETWAY_ENV=dev` or `JETWAY_ENV=prod` to choose the deployment.

Deploy a Rails web app and SQS worker to AWS Lambda using the same image.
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
      RAILS_ENV=production RACK_ENV=production bin/rails db:migrate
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

## Send a completion email

To try Action Mailer on the worker, add these settings to the same ignored
`jetway/env/dev.env` file. Use your existing SMTP relay and an inbox you
control. The base demo runs with `DEMO_EMAIL_TO` unset.

| Variable | Value |
| --- | --- |
| `DEMO_EMAIL_TO` | The inbox that should receive completion messages |
| `SMTP_FROM` | A sender address authorized by your relay |
| `SMTP_ADDRESS` | Your relay's SMTP hostname |
| `SMTP_PORT` | `587` for STARTTLS, or `465` for implicit TLS |
| `SMTP_USERNAME` | Your relay's SMTP username |
| `SMTP_PASSWORD` | Your relay's SMTP password |

With a migrated local development database, run the same job from source.

    (
      set -a
      . ./jetway/env/dev.env
      set +a
      DATABASE_URL= RAILS_ENV=development bin/rails runner \
        'ProcessDemoRunJob.perform_now(DemoRun.create!.id)'
    )

For AWS, rerun `JETWAY_ENV=dev jetway deploy` and queue another run. The same
worker sends the email and marks the record `processed` after the relay
accepts it. Check the recipient inbox for the message with the run ID.
To turn completion email off, comment out `DEMO_EMAIL_TO` and deploy again.
[Rails SMTP configuration](https://guides.rubyonrails.org/action_mailer_basics.html#action-mailer-configuration-for-gmail)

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
