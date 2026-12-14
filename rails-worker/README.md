# Rails worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

`DemoJob.perform_later` sends a serialized Active Job to Amazon SQS.
The private worker Lambda runs the job and logs its ID. The demo has no
HTTP endpoint for enqueuing jobs.

[The Rails app configuration](config/application.rb) maps the Active Job
`default` queue to `JETWAY_WORKER_QUEUE_URL`. The
[Jetway Jobs engine](https://github.com/rubyonjets/jetway-jobs) receives worker
events at `/jetway/jobs` and discovers `DemoJob` in `app/jobs`. The
[initializer](config/initializers/jetway_jobs.rb) registers the schedule bindings.

[Rails worker guide](https://jetway.run/docs/workers/rails)

## Deploy and queue a job

Select your AWS profile and region, start Docker, and run these commands
from this directory. If `jetway/env/dev.env` already exists, keep its
settings and add `SECRET_KEY_BASE` if it is missing.

    export JETWAY_ENV=dev
    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      ruby -rsecurerandom -e 'puts "SECRET_KEY_BASE=#{SecureRandom.hex(64)}"' > jetway/env/dev.env
    )
    jetway deploy

Copy `WorkerQueueUrl` from the CloudFormation stack outputs. Set it in your
shell, then enqueue from Ruby using the same AWS profile and region.

    export JETWAY_WORKER_QUEUE_URL='<WorkerQueueUrl>'
    bundle install
    bundle exec ruby -r ./config/environment -e 'puts DemoJob.perform_later("Hello from SQS").job_id'

Look for `Worker completed job <job_id>` in the worker logs.

    jetway logs --function worker --follow

## Run the multiple-queue demo

The [queues overlay](jetway/queues.yml) adds `urgent` alongside `default`.
The same `DemoJob` and worker route handle both. Set `SECRET_KEY_BASE` in
`jetway/env/queues.env` using the same steps as for dev.

    JETWAY_ENV=queues jetway deploy
    JETWAY_ENV=queues jetway function:list

Copy the JSON value of `WorkerQueueUrls` from the CloudFormation outputs.
Send the same job to both queues, then look for the matching job ID in each
worker’s logs.

    export JETWAY_WORKER_QUEUE_URLS='<WorkerQueueUrls>'
    bundle install
    bundle exec ruby -r ./config/environment -e 'puts DemoJob.perform_later("Hello from default").job_id'
    bundle exec ruby -r ./config/environment -e 'puts DemoJob.set(queue: :urgent).perform_later("Hello from urgent").job_id'
    JETWAY_ENV=queues jetway logs --function worker:default
    JETWAY_ENV=queues jetway logs --function worker:urgent

Delete the test environment when finished.

    JETWAY_ENV=queues jetway delete

## Run a scheduled job

The [scheduler overlay](jetway/scheduler.yml) sends `demo_tick` to the worker
queue every minute. [The job binding](app/jobs/scheduled_jobs.rb) runs
`DemoJob` and logs `Scheduled demo_tick at` with the intended time.

Set `SECRET_KEY_BASE` in `jetway/env/scheduler.env` using the same steps as
for dev, then deploy the scheduler environment.

    JETWAY_ENV=scheduler jetway deploy
    JETWAY_ENV=scheduler jetway logs --function worker --follow

Stop following the logs and delete the test environment when finished.

    JETWAY_ENV=scheduler jetway delete

[Rails scheduled jobs guide](https://jetway.run/docs/configuration/schedules/rails)

## Send from the SQS console

Generate the same serialized job body locally.

    bundle exec ruby -r ./config/environment -r json -e 'puts JSON.generate(DemoJob.new("Hello from SQS").serialize)'

The body contains `job_class`, `job_id`, `arguments`, and other Active Job
metadata. The worker parses each record’s JSON body into the hash that
`ActiveJob::Base.execute` receives.
[Example payload](https://jetway.run/docs/workers/rails#job-payload)

Open the queue identified by `WorkerQueueUrl`. Choose **Send and receive
messages**, paste the JSON into **Message body**, then choose **Send message**.
The worker logs the ID from the body.

## Test from the Lambda console

To test the worker handler directly, open the worker function's **Test** tab
and use this event. This invokes the worker with two sample SQS records and
skips the queue. For an end-to-end batch test, set `worker.batch_size` to
2 in `jetway.yml`, deploy, and send jobs through SQS. Lambda can deliver up
to two records per invocation.

```json
{
  "Records": [
    {
      "eventSource": "aws:sqs",
      "body": "{\"job_class\":\"DemoJob\",\"job_id\":\"2b3a5dc1-c78e-45bd-a118-1b4a13b272a2\",\"queue_name\":\"default\",\"arguments\":[\"First job from Lambda Test\"],\"executions\":0,\"exception_executions\":{}}"
    },
    {
      "eventSource": "aws:sqs",
      "body": "{\"job_class\":\"DemoJob\",\"job_id\":\"d1c5df14-57a8-459f-9fcb-51bd62e9aee0\",\"queue_name\":\"default\",\"arguments\":[\"Second job from Lambda Test\"],\"executions\":0,\"exception_executions\":{}}"
    }
  ]
}
```

The Web Adapter forwards the event to `POST /jetway/jobs` inside the worker.
`Jetway::JobsController#create` passes each record’s original `DemoJob`
payload to `ActiveJob::Base.execute`.
Look for both job IDs in the worker logs. The handler returns HTTP 204 once
both jobs succeed. If a job fails during SQS delivery, the entire batch can
be retried.

## Delete the demo

After checking the worker logs, stop following them and delete the test
stack. This removes both queues and the stack’s ECR repository.

    jetway delete
