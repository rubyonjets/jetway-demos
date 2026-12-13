module Jetway
  class JobsController < ActionController::API
    def create
      jobs = jobs_to_run
      return head :unprocessable_entity unless jobs

      jobs.each(&:call)
      head :no_content
    end

    private

    def jobs_to_run
      event = JSON.parse(request.raw_post)
      records = event["Records"] if event.is_a?(Hash)
      return unless records.is_a?(Array) && records.any?

      records.map do |record|
        break unless record.is_a?(Hash) && record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

        job = job_to_run(JSON.parse(record["body"]))
        break unless job
        job
      end
    rescue JSON::ParserError, ArgumentError
      nil
    end

    def job_to_run(payload)
      return unless payload.is_a?(Hash)

      if payload["type"] == "jetway.schedule.v1"
        handler = ScheduledJobs::HANDLERS[payload["name"]]
        scheduled_at = payload["scheduled_at"]
        return unless handler && scheduled_at.is_a?(String)

        Time.iso8601(scheduled_at)
        -> { handler.call(scheduled_at) }
      elsif payload["job_class"] == "DemoJob"
        -> { ActiveJob::Base.execute(payload) }
      end
    end
  end
end
