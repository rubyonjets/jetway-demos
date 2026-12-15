# Next.js worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Send a demo job to SQS and watch a private Lambda run it. The same app also
runs a scheduled job once a minute.

New to Next.js? Start with [Next.js CRUD](../nextjs-crud/) for a small app
with forms and a database.

## Get oriented

| File | What it does |
| --- | --- |
| [package.json](package.json) | Declares dependencies and scripts, much like a Gemfile plus project commands. `npm ci` installs the versions in `package-lock.json`. |
| [app/page.js](app/page.js) and [app/layout.js](app/layout.js) | Render `/` and its surrounding document. They use JSX, a syntax for writing markup in JavaScript. |
| [app/api/health/route.js](app/api/health/route.js) | Exports `GET` at `/api/health`. The folder sets the URL and the named export sets the HTTP method. |
| [enqueue.mjs](enqueue.mjs) | Runs directly in Node.js and sends a JSON message to SQS. The `.mjs` extension tells Node to use `import` and `export`. |
| [app/jetway/jobs/route.js](app/jetway/jobs/route.js) | Exports `POST` at `/jetway/jobs`. Think of it as the worker controller action. |
| [demo-job.mjs](demo-job.mjs) and [scheduled-jobs.mjs](scheduled-jobs.mjs) | Define the job and map the schedule name to it. |

`await` lets the sender wait for an SQS response and the worker wait for
`perform()` to finish. The worker restores the job from the JSON body.
`JETWAY_WORKER=true` enables the route on the private worker.

## Run a job locally

Use Node.js 24. From this directory, install the dependencies and start
Next.js with the worker route enabled on localhost.

    npm ci
    JETWAY_WORKER=true npm run dev -- --hostname 127.0.0.1

Open [the app](http://127.0.0.1:3000), then send a sample SQS event from
another terminal.

```sh
curl -i http://127.0.0.1:3000/jetway/jobs \
  -H 'content-type: application/json' \
  -d '{"Records":[{"eventSource":"aws:sqs","body":"{\"job_class\":\"DemoJob\",\"job_id\":\"22c64e25-5b35-4355-b6e1-f02694b69012\",\"arguments\":[\"Hello locally\"]}"}]}'
```

Look for HTTP `204` and the job ID in the server logs. This request exercises
the route and job directly. The deploy below adds real SQS delivery.

## Deploy and queue a job

Select your AWS profile and region, start Docker, and run from this directory.

    export JETWAY_ENV=dev
    jetway deploy

Copy `WorkerQueueUrl` from the CloudFormation stack outputs. Set it in
your shell and run the sender using the same AWS profile and region.

    export JETWAY_WORKER_QUEUE_URL='<WorkerQueueUrl>'
    npm ci
    node enqueue.mjs "Hello from SQS"

The sender prints the job ID after SQS accepts the message. Look for
`Worker completed job <job_id>` in the worker logs.

    jetway logs --function worker --follow

## Run a scheduled job

The deployment above uses [jetway.yml](jetway.yml) to send `demo_tick` to the
worker queue every minute. The worker reads the schedule name from the event
and looks it up in [scheduled-jobs.mjs](scheduled-jobs.mjs). Look for
`Scheduled demo_tick at` in the same worker logs.

[Next.js scheduled jobs guide](https://jetway.run/docs/configuration/schedules/nextjs)

## Send from the SQS console

Copy the [example job body](https://jetway.run/docs/workers/nextjs#job-payload).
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

## Add jobs to your own app

[Jetway Jobs for Next.js](https://github.com/rubyonjets/jetway-jobs/tree/main/packages/nextjs)
generates the route, discovers job classes under `app/jobs`, and matches
schedule names to job filenames.
