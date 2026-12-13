# Django worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Send a demo job directly to SQS. The private worker Lambda runs the job
and logs its ID. The sender uses Django’s Tasks API and the `django-tasks-sqs` backend.

[Django worker guide](https://jetway.run/docs/workers/django)

## Deploy and queue a job

Select your AWS profile and region, start Docker, and run from this directory.

Set `DJANGO_SECRET_KEY` in `jetway/env/dev.env` before deploying. Keep any
existing settings. To create a new file, run these commands.

    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      python -c 'from secrets import token_hex; print(f"DJANGO_SECRET_KEY={token_hex(32)}")' > jetway/env/dev.env
    )

    export JETWAY_ENV=dev
    jetway deploy

Copy `WorkerQueueUrl` from the CloudFormation stack outputs. Set it in
your shell and run the sender using the same AWS profile and region.

    export JETWAY_WORKER_QUEUE_URL='<WorkerQueueUrl>'
    python -m venv "$HOME/.venvs/jetway-django-worker"
    . "$HOME/.venvs/jetway-django-worker/bin/activate"
    python -m pip install -r requirements.txt
    python enqueue.py "Hello from SQS"

The sender prints the job ID after SQS accepts the message. Look for
`Worker completed job <job_id>` in the worker logs.

    jetway logs --function worker --follow

## Send from the SQS console

Copy the [example job body](https://jetway.run/docs/workers/django#job-payload).
Open the queue identified by `WorkerQueueUrl`, choose **Send and receive
messages**, and paste the JSON into **Message body**. The worker logs the ID
from the body.

## Test from the Lambda console

To test the worker directly, save the example job body as `demo-job.json`
and wrap it in a sample SQS event.

    jq -n --rawfile body demo-job.json '{Records: [{eventSource: "aws:sqs", messageId: "demo-message", attributes: {ApproximateReceiveCount: "1"}, body: $body}]}'

Paste the output into the worker function’s **Test** tab. The Lambda Web
Adapter sends the event to `POST /jetway/jobs` inside the worker. Check
the worker log for the job ID. To exercise SQS delivery, use the sender
above.

## Delete the demo

Stop following the logs and delete the test stack with the same AWS
profile, region, and environment.

    jetway delete
