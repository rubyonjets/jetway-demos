module Jetway
  class JobsController < ActionController::API
    def create
      payloads = job_payloads
      return head :unprocessable_entity unless payloads

      payloads.each { |payload| ActiveJob::Base.execute(payload) }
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
        break unless payload.is_a?(Hash) && payload["job_class"] == "DemoJob"

        payload
      end
    rescue JSON::ParserError
      nil
    end
  end
end
