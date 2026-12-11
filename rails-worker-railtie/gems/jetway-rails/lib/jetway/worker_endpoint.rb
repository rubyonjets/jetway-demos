require "json"

module Jetway
  class WorkerEndpoint
    def initialize(jobs)
      @jobs = jobs
    end

    def call(env)
      payload = parse_event(env.fetch("rack.input").read)
      return [422, {}, []] unless payload && @jobs.include?(payload["job_class"])

      # Let an unhandled job exception fail the invocation for SQS redelivery.
      ActiveJob::Base.execute(payload)
      [204, {}, []]
    end

    private

    def parse_event(body)
      event = JSON.parse(body)
      records = event["Records"] if event.is_a?(Hash)
      return unless records.is_a?(Array) && records.length == 1

      record = records.first
      return unless record.is_a?(Hash) && record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

      payload = JSON.parse(record["body"])
      payload if payload.is_a?(Hash)
    rescue JSON::ParserError
      nil
    end
  end
end
