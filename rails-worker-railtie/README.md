# Rails worker with an optional Railtie

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Compare two ways to run a Rails worker on AWS Lambda. This app and
[rails-worker](../rails-worker) both use `aws-activejob-sqs` for
`perform_later`. They run the same job with the same CloudFormation resources.
The difference is who writes the receiving code.

[Rails worker guide](https://jetway.run/docs/workers/rails)

| App setup | Plain Rails | With the Railtie |
| --- | --- | --- |
| Queue adapter | `:sqs` | `:sqs` |
| Worker route | `/jetway/jobs`, configured in the app | `/jetway/jobs`, mounted by the Railtie |
| SQS event parsing | Controller method | Rack endpoint in the local gem |
| Allowed jobs | Controller checks the class name | App lists job names in configuration |

## What the app adds

[Gemfile](Gemfile) includes the unpublished helper by path so the buildpack
can bundle the entire demo from this directory.

```ruby
gem "aws-activejob-sqs", "~> 1.2"
gem "jetway-rails", path: "gems/jetway-rails"
```

[config/application.rb](config/application.rb) loads the helper and lists
the jobs the worker may run. Jetway supplies the queue URL on deployment.

```ruby
config.jetway.worker_jobs = %w[LogMessageJob]

if (queue_url = ENV["JETWAY_WORKER_QUEUE_URL"].presence)
  require "aws-activejob-sqs"
  Aws::ActiveJob::SQS.configure do |sqs|
    sqs.queues = {default: {url: queue_url}}
  end
  config.active_job.queue_adapter = :sqs
end
```

The [Railtie](gems/jetway-rails/lib/jetway-rails.rb) registers
`POST /jetway/jobs` only when `JETWAY_WORKER=true`. The web Lambda has no
such route. The [endpoint](gems/jetway-rails/lib/jetway/worker_endpoint.rb)
checks the job name in each SQS record before Rails resolves it, then calls
`ActiveJob::Base.execute` for each job. It returns 204 on success and 422 for an
invalid event or unlisted job. An unhandled job error produces a 500. SQS
can redeliver failed jobs, so make jobs safe to run more than once.

## What a custom adapter would change

[examples/jets_job_adapter.rb](examples/jets_job_adapter.rb) shows a small
Jets 6–style sender. The demo leaves it unloaded. To try it locally, replace
the body of the queue URL condition in config/application.rb.

```ruby
require_relative "../examples/jets_job_adapter"
config.active_job.queue_adapter = :jets_job
```

The sample supports one standard queue and delays up to 15 minutes. It uses
the SQS SDK installed with the AWS gem. A standalone adapter would need its
own SDK dependency, queue mapping, FIFO rules, bulk enqueue behavior and
Rails compatibility tests. The worker endpoint stays the same either way.

## Try the demo

    bundle install
    jetway template:render
    jetway build

Review the deployment templates in `.jetway/templates/`.
Follow the [deployment and job check](../rails-worker/README.md#deploy-and-queue-a-job)
from **this directory**. The default stack is `rails-worker-railtie-dev`.
Use its queue URL and worker function for the console examples.
