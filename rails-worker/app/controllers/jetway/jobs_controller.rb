module Jetway
  class JobsController < ActionController::API
    def create
      payload = job_payload
      return head :unprocessable_entity unless payload&.fetch("job_class", nil) == "LogMessageJob"

      ActiveJob::Base.execute(payload)
      head :no_content
    end

    private

    def job_payload
      event = JSON.parse(request.raw_post)
      records = event["Records"] if event.is_a?(Hash)
      return unless records.is_a?(Array) && records.one?

      record = records.first
      return unless record.is_a?(Hash) && record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

      payload = JSON.parse(record["body"])
      payload if payload.is_a?(Hash)
    rescue JSON::ParserError
      nil
    end
  end
end
