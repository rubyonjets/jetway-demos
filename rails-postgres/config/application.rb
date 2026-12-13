require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "action_mailer/railtie"
require "active_job/railtie"
require "active_record/railtie"

module RailsPostgres
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = Rails.env.production?
    config.logger = ActiveSupport::Logger.new($stdout)
    config.log_level = :info

    if ENV["DEMO_EMAIL_TO"].present?
      smtp_port = Integer(ENV.fetch("SMTP_PORT", "587"))
      config.action_mailer.delivery_method = :smtp
      config.action_mailer.smtp_settings = {
        address: ENV.fetch("SMTP_ADDRESS"),
        port: smtp_port,
        user_name: ENV.fetch("SMTP_USERNAME"),
        password: ENV.fetch("SMTP_PASSWORD"),
        authentication: :plain,
        enable_starttls: smtp_port != 465,
        tls: smtp_port == 465,
        openssl_verify_mode: "peer",
        open_timeout: 5,
        read_timeout: 5
      }
    end

    if (queue_url = ENV["JETWAY_WORKER_QUEUE_URL"].presence)
      require "aws-activejob-sqs"
      Aws::ActiveJob::SQS.configure do |sqs|
        sqs.queues = {default: {url: queue_url}}
      end
      config.active_job.queue_adapter = :sqs
    end
  end
end
