# Next.js SQS worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy one Next.js App Router image to two AWS Lambda functions. The web
function sends a message to SQS and returns a job ID. The worker function logs
the message with that same ID.

[Next.js worker guide](https://jetway.run/docs/workers/nextjs)

## Deploy and queue a job

Start Docker and select your development AWS profile and region. From this
directory, create the demo's private token and deploy. If the file already
exists, keep its settings and make sure it contains a `DEMO_TOKEN`.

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

Set `demo_url` to the Function URL printed by Jetway. The command pipes the
authorization header directly to curl.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    sed -n 's/^DEMO_TOKEN=/Authorization: Bearer /p' jetway/env/dev.env |
      curl -fsS -H @- -H 'Content-Type: application/json' \
        --data '{"message":"Hello from Next.js"}' "${demo_url%/}/api/jobs"

The API returns HTTP 202 and a `jobId`. Find that ID on a `job.processed`
line in the worker logs.

    jetway logs --worker --follow

## Watch SQS retry

Submit another message with `"retryOnce": true`.

    sed -n 's/^DEMO_TOKEN=/Authorization: Bearer /p' jetway/env/dev.env |
      curl -fsS -H @- -H 'Content-Type: application/json' \
        --data '{"message":"Retry this job","retryOnce":true}' "${demo_url%/}/api/jobs"

The worker returns HTTP 503 on the first delivery. After the three-minute SQS
visibility timeout, look for `job.retry` followed by `job.processed` with the
same ID and an incremented attempt count.

## How it works

- `app/api/jobs/route.js` sends the message with the AWS SDK, using the
  queue URL Jetway sets in `AWS_ACTIVE_JOB_SQS_DEFAULT_URL`.
- `app/%5Fjetway/jobs/route.js` receives the SQS event through the Lambda Web
  Adapter at `/_jetway/jobs`. The encoded folder name makes the leading
  underscore routable in Next.js. The handler requires `JETWAY_WORKER=true`,
  which Jetway sets on the worker Lambda.

Stop following the logs and run `jetway delete` with the same AWS profile,
region, and environment to remove the demo and its queues.
