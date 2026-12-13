module Jetway
  class JobsController < ActionController::API
    SCHEDULES = {
      "demo_tick" => ->(scheduled_at) { DemoJob.perform_now("Scheduled demo_tick at #{scheduled_at}") }
    }.freeze

    def create
      payloads = job_payloads
      return head :unprocessable_entity unless payloads

      payloads.each do |payload|
        if payload["type"] == "jetway.schedule.v1"
          SCHEDULES.fetch(payload["name"]).call(payload["scheduled_at"])
        else
          ActiveJob::Base.execute(payload)
        end
      end
      head :no_content
    end

    private

    def job_payloads
      event = JSON.parse(request.raw_post)
      records = event["Records"] if event.is_a?(Hash)
      return unless records.is_a?(Array) && records.any?

      records.map do |record|
        break unless record.is_a?(Hash) && record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

        payload = JSON.parse(record["body"])
        break unless payload.is_a?(Hash)
        if payload["type"] == "jetway.schedule.v1"
          break unless SCHEDULES.key?(payload["name"]) && payload["scheduled_at"].is_a?(String)
          Time.iso8601(payload["scheduled_at"])
        else
          break unless payload["job_class"] == "DemoJob"
        end

        payload
      end
    rescue JSON::ParserError, ArgumentError
      nil
    end
  end
end
