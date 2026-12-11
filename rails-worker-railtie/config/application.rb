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

    if ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?
      require "aws-activejob-sqs"
      config.active_job.queue_adapter = :sqs
    end
  end
end
