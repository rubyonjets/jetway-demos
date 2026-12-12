# Rails worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

`LogMessageJob.perform_later` sends a serialized Active Job to Amazon SQS.
The private worker Lambda runs the job and logs its ID. The demo has no
HTTP endpoint for enqueuing jobs.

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

    export AWS_ACTIVE_JOB_SQS_DEFAULT_URL='<WorkerQueueUrl>'
    bundle install
    bundle exec ruby -r ./config/environment -e 'puts LogMessageJob.perform_later("Hello from SQS").job_id'

Look for `Worker completed job <job_id>` in the worker logs.

    jetway logs --worker --follow

## Send from the SQS console

Generate the same serialized job body locally.

    bundle exec ruby -r ./config/environment -r json -e 'puts JSON.generate(LogMessageJob.new("Hello from SQS").serialize)'

Open the queue identified by `WorkerQueueUrl`. Choose **Send and receive
messages**, paste the JSON into **Message body**, then choose **Send message**.
The worker logs the ID from the body.

## Enqueue from the Lambda console

To enqueue through an IAM-authorized Lambda invocation, deploy the optional
sender after the Rails worker stack. The script uses the AWS CLI, Docker
Buildx, Ruby, and `jq`. Use the same AWS profile and region. Pass your worker
stack name if you deployed to a different environment.

    ./enqueue/deploy rails-worker-dev

The script pushes a native Ruby Lambda image to the worker’s ECR repository,
creates a companion CloudFormation stack, and prints the function name.
Open that function’s **Test** tab and use this event.

```json
{"message":"Hello from Lambda"}
```

The [enqueue handler](enqueue/handler.rb) calls
`LogMessageJob.perform_later(message)` and returns a `job_id` after SQS
accepts the message. Match that ID in `jetway logs --worker --follow`.

## Test from the Lambda console

To test the worker handler directly, open the worker function's **Test** tab
and use this event. This invokes the worker with a sample SQS record and skips
the queue. For an end-to-end check, send a message through SQS.

```json
{
  "Records": [
    {
      "eventSource": "aws:sqs",
      "body": "{\"job_class\":\"LogMessageJob\",\"job_id\":\"2b3a5dc1-c78e-45bd-a118-1b4a13b272a2\",\"queue_name\":\"default\",\"arguments\":[\"Hello from Lambda Test\"],\"executions\":0,\"exception_executions\":{}}"
    }
  ]
}
```

The Web Adapter forwards the event to `POST /jetway/jobs` inside the worker.
`Jetway::JobsController#create` calls `ActiveJob::Base.execute` with the
parsed job body. The job logs `Hello from Lambda Test` and the handler returns
HTTP 204.

## Delete the demo

If you deployed the optional sender, delete its companion stack first. Use
the same stack name you passed to `enqueue/deploy`, with `-enqueue` appended.

    aws cloudformation delete-stack --stack-name rails-worker-dev-enqueue
    aws cloudformation wait stack-delete-complete --stack-name rails-worker-dev-enqueue

After checking the worker logs, stop following them and delete the test
stack. This removes both queues and its ECR repository, including the enqueue
image.

    jetway delete
