# Next.js worker with Jetway Jobs

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Send a job through SQS and watch a scheduled job run each minute.
The [handwritten Next.js worker](../nextjs-worker/) runs the same examples.

| What to compare | Handwritten worker | With Jetway Jobs |
| --- | --- | --- |
| Worker route | [route.js](../nextjs-worker/app/jetway/jobs/route.js) validates and dispatches messages | [next.config.mjs](next.config.mjs) enables route generation |
| Queued job | [demo-job.mjs](../nextjs-worker/demo-job.mjs) serializes and restores the job | [app/jobs/demo.js](app/jobs/demo.js) defines the job's `perform` method |
| Scheduled job | [scheduled-jobs.mjs](../nextjs-worker/scheduled-jobs.mjs) maps the schedule to a job | [jetway.yml](jetway.yml) names the schedule `demo_tick`, matching [app/jobs/demo_tick.js](app/jobs/demo_tick.js) |
| Sender | [enqueue.mjs](../nextjs-worker/enqueue.mjs) uses the AWS SDK | [enqueue.mjs](enqueue.mjs) calls the package's `enqueue` |

## Deploy and try both jobs

Use Node.js 24 for the terminal sender. Start Docker and select your AWS
profile and region. From the `jetway-demos` checkout, run

    cd nextjs-worker-jobs
    export JETWAY_ENV=dev
    jetway deploy

This creates the `nextjs-worker-jobs-dev` stack with the default app name.
Open the printed URL to see the web app. Copy `WorkerQueueUrl` from the
stack's **Outputs** in CloudFormation and pass it to the terminal sender.

    npm ci
    export JETWAY_WORKER_QUEUE_URL='<WorkerQueueUrl>'
    node enqueue.mjs "Hello from SQS"
    jetway logs --function worker --follow

Look for `Worker completed job` with the printed ID and
`Scheduled demo_tick at` within the next minute. When you're finished,
stop following the logs and delete the test stack using the same shell.

    jetway delete

## Use Jetway Jobs in your own app

Install [Jetway Jobs from npm](https://www.npmjs.com/package/jetway-jobs).

    npm install jetway-jobs

Wrap your Next.js configuration with `withJetwayJobs` as shown in
[next.config.mjs](next.config.mjs). Both `next dev` and `next build` discover
jobs in `app/jobs` and generate the worker route. See the
[Next.js package guide](https://github.com/rubyonjets/jetway-jobs/tree/main/packages/nextjs)
for setup and local testing.
