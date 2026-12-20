# Rails worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

The Procfile starts Rails with `RAILS_ENV=production` and `RACK_ENV=production`.
Use `JETWAY_ENV=dev` or `JETWAY_ENV=prod` to choose the deployment.

`DemoJob.perform_later` sends a serialized Active Job to Amazon SQS.
The demo deploys `default` and `urgent` queues, each with a private worker
Lambda that runs the job and logs its ID.

[The Rails app configuration](config/application.rb) maps Active Job queues
to the URLs in `JETWAY_WORKER_QUEUE_URLS`. The
[Jetway Jobs engine](https://github.com/rubyonjets/jetway-jobs) receives worker
events at `/jetway/jobs` and discovers `DemoJob` in `app/jobs` automatically.

[Rails worker guide](https://jetway.run/docs/workers/rails)

## Deploy the demo

Select your AWS profile and region, start Docker, and run these commands
from this directory. Jetway defaults to `dev`. If the selected dotenv file
already exists, keep its settings and add `SECRET_KEY_BASE` if it is missing.

    env_file="jetway/env/${JETWAY_ENV:-dev}.env"
    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      ruby -rsecurerandom -e 'puts "SECRET_KEY_BASE=#{SecureRandom.hex(64)}"' > "$env_file"
    )
    jetway deploy

## Run the multiple-queue demo

Both queues come from [jetway.yml](jetway.yml). Copy the JSON value of
`WorkerQueueUrls` from your stack’s CloudFormation outputs. Using the same AWS
profile and region, send a job to each queue and look for each job ID in the
corresponding worker’s logs.

    export JETWAY_WORKER_QUEUE_URLS='<WorkerQueueUrls>'
    bundle install
    bundle exec ruby -r ./config/environment -e 'puts DemoJob.perform_later("Hello from default").job_id'
    bundle exec ruby -r ./config/environment -e 'puts DemoJob.set(queue: :urgent).perform_later("Hello from urgent").job_id'
    jetway logs --function worker:default
    jetway logs --function worker:urgent

## Run a scheduled job

The [base configuration](jetway.yml) schedules `demo` every minute.
The same deployment used above runs `DemoJob` for both regular queue messages
and scheduled events. The scheduled job logs `Worker completed job` with an
ISO 8601 timestamp as its argument.

    jetway logs --function worker:default --follow

To turn off the schedule, remove the `schedules` block and redeploy.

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
skips the queue. For an end-to-end batch test, set `worker.queues.default.batch_size` to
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
