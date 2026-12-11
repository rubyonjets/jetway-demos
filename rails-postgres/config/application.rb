require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "active_job/railtie"
require "active_record/railtie"

module RailsPostgres
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = Rails.env.production?
    config.logger = ActiveSupport::Logger.new($stdout)
    config.log_level = :info

    ENV["PGSSLROOTCERT"] ||= File.expand_path("certs/rds-us-west-2-bundle.pem", __dir__)

    if ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?
      require "aws-activejob-sqs"
      config.active_job.queue_adapter = :sqs
    end
  end
end
