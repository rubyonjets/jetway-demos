require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "active_job/railtie"
require "jetway-rails"

module RailsWorkerRailtieDemo
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = false
    config.logger = ActiveSupport::Logger.new($stdout)
    config.jetway.worker_jobs = %w[LogMessageJob]

    if (queue_url = ENV["JETWAY_WORKER_QUEUE_URL"].presence)
      require "aws-activejob-sqs"
      Aws::ActiveJob::SQS.configure do |sqs|
        sqs.queues = {default: {url: queue_url}}
      end
      config.active_job.queue_adapter = :sqs
    end
  end
end
