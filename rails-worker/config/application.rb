require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "active_job/railtie"
require "jetway-jobs"

module RailsWorkerDemo
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = false
    config.logger = ActiveSupport::Logger.new($stdout)
    if (queue_urls = ENV["JETWAY_WORKER_QUEUE_URLS"].presence)
      queue_urls = JSON.parse(queue_urls)
    elsif (queue_url = ENV["JETWAY_WORKER_QUEUE_URL"].presence)
      queue_urls = {"default" => queue_url}
    end
    if queue_urls
      require "aws-activejob-sqs"
      Aws::ActiveJob::SQS.configure do |sqs|
        sqs.queues = queue_urls.transform_keys(&:to_sym).transform_values { |url| {url: url} }
      end
      config.active_job.queue_adapter = :sqs
    end
  end
end
