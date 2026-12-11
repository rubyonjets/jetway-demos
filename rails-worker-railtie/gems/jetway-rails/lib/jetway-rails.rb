require "rails/railtie"
require "active_job"
require_relative "jetway/worker_endpoint"

module Jetway
  class Railtie < Rails::Railtie
    config.jetway = ActiveSupport::OrderedOptions.new

    initializer "jetway.worker" do |app|
      next unless ENV["JETWAY_WORKER"] == "true"

      jobs = app.config.jetway.worker_jobs
      unless jobs.is_a?(Array) && jobs.any? && jobs.all? { |name| name.is_a?(String) && name.present? }
        raise "Set config.jetway.worker_jobs to an array of job names"
      end

      endpoint = WorkerEndpoint.new(jobs)
      app.routes.prepend do
        post "_jetway/jobs", to: endpoint
      end
    end
  end
end
