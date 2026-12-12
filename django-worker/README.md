# Django SQS worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy one Django image to two AWS Lambda functions. The web function uses
Django's Tasks API and `django-tasks-sqs` to queue a task. The worker runs the
one task Lambda delivers. Jetway builds the image with Buildpacks.

[Django worker guide](https://jetway.run/docs/workers/django)

## Deploy and queue a task

Start Docker and select your development AWS profile and region. Create a
private demo token and Django key. If the file exists, keep its settings and
make sure it contains both variables.

    export JETWAY_ENV=dev
    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      {
        openssl rand -hex 32 | sed 's/^/DEMO_TOKEN=/'
        openssl rand -hex 32 | sed 's/^/DJANGO_SECRET_KEY=/'
      } > jetway/env/dev.env
    )
    jetway info
    jetway deploy
    jetway function:list

Set `demo_url` to the Function URL printed by Jetway and send a task.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    sed -n 's/^DEMO_TOKEN=/Authorization: Bearer /p' jetway/env/dev.env |
      curl -fsS -H @- -H 'Content-Type: application/json' \
        --data '{"message":"Hello from Django"}' "${demo_url%/}/api/jobs"

The API responds with HTTP 202 and the Django task ID. Find it on a
`job.processed` line in the worker logs.

    jetway logs --worker --follow

Send another task with `"retryOnce": true` to see HTTP 503 on the first attempt.
After the 90-second SQS visibility timeout, the worker logs `job.processed`
with the same task ID on attempt two.

The worker route runs the delivered task through Django's task API. Lambda
acknowledges successful invocations, and SQS handles redelivery. The route
is mounted only on the worker.

Stop following the logs and run `jetway delete` with the same AWS profile,
region, and environment to remove the demo and its queues.
