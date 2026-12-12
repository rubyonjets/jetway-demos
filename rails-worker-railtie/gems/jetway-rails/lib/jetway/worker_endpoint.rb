require "json"

module Jetway
  class WorkerEndpoint
    def initialize(jobs)
      @jobs = jobs
    end

    def call(env)
      payloads = parse_event(env.fetch("rack.input").read)
      return [422, {}, []] unless payloads

      # Let an unhandled job exception fail the invocation for SQS redelivery.
      payloads.each { |payload| ActiveJob::Base.execute(payload) }
      [204, {}, []]
    end

    private

    def parse_event(body)
      event = JSON.parse(body)
      records = event["Records"] if event.is_a?(Hash)
      return unless records.is_a?(Array) && records.any?

      records.map do |record|
        break unless record.is_a?(Hash) && record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

        payload = JSON.parse(record["body"])
        break unless payload.is_a?(Hash) && @jobs.include?(payload["job_class"])

        payload
      end
    rescue JSON::ParserError
      nil
    end
  end
end
