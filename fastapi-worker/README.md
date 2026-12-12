# FastAPI SQS worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy one FastAPI image to two AWS Lambda functions. The web function sends
a job to SQS with Boto3. The worker validates the SQS event and job with
Pydantic, then logs its job ID. Jetway builds the image with Buildpacks.

[FastAPI worker guide](https://jetway.run/docs/workers/fastapi)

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
        --data '{"message":"Hello from FastAPI"}' "${demo_url%/}/api/jobs"

The API responds with HTTP 202 and a job ID. Find it on a `job.processed`
line in the worker logs.

    jetway logs --worker --follow

## Verify a retry

Send another job with `"retryOnce": true`. The worker responds with HTTP 503
on the first delivery. After the 90-second SQS visibility timeout, it logs
`job.processed` with the same ID on the second attempt.

Jetway sets `AWS_ACTIVE_JOB_SQS_DEFAULT_URL` for the sender. The Lambda Web
Adapter forwards SQS events to `/_jetway/jobs` on the worker. That route
requires `JETWAY_WORKER=true` and returns HTTP 404 on the public function.

Stop following the logs and run `jetway delete` with the same AWS profile,
region, and environment to remove the demo and its queues.
