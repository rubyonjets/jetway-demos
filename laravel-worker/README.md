# Laravel SQS worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy a Laravel app and its SQS worker to AWS Lambda. Jetway builds the
FrankenPHP Dockerfile and deploys the same image to both functions. The web
app dispatches a Laravel `ShouldQueue` job using Laravel’s SQS driver.

[Laravel worker guide](https://jetway.run/docs/workers/laravel)

## Deploy and queue a job

Start Docker and select your development AWS profile and region. Create a
private token before deploying. If the file exists, keep its settings and
make sure it contains a `DEMO_TOKEN`.

    export JETWAY_ENV=dev
    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      openssl rand -hex 32 | sed 's/^/DEMO_TOKEN=/' > jetway/env/dev.env
    )
    jetway info
    jetway deploy
    jetway function:list

Set `demo_url` to the Function URL printed by Jetway and send a job.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    sed -n 's/^DEMO_TOKEN=/Authorization: Bearer /p' jetway/env/dev.env |
      curl -fsS -H @- -H 'Content-Type: application/json' \
        --data '{"message":"Hello from Laravel"}' "${demo_url%/}/api/jobs"

The API responds with HTTP 202 and a job ID. Find it on a `job.processed`
line in the worker logs.

    jetway logs --worker --follow

## Verify retries and dead-letter delivery

Send a job with `"failure": "once"`. The first attempt raises an exception.
After the 60-second visibility timeout, look for `job.processed` with the
same job ID on attempt two. Use `"failure": "always"` to send a job that
ends up in the stack’s dead-letter queue after five unsuccessful attempts.
Inspect that queue in the AWS SQS console.

Laravel dispatches and runs the serialized job, including calling its
`handle()` method. The worker wraps the delivered SQS record in a Laravel
job object. A successful response lets Lambda acknowledge the message.
An exception returns a failed HTTP response so SQS redelivers it. The worker
route returns HTTP 404 on the public function.

The demo uses SQS visibility and redrive settings for retry timing and
terminal failures. Laravel’s polling worker, per-job backoff, and
`failed_jobs` database are outside this demo’s job lifecycle.

Stop following the logs and run `jetway delete` with the same AWS profile,
region, and environment to remove the demo and its queues.
