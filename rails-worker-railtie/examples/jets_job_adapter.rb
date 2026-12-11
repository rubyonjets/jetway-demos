# Comparison only. One standard SQS queue, using the Jets 6 adapter interface.
require "active_job"
require "aws-sdk-sqs"
require "json"

module ActiveJob::QueueAdapters
  class JetsJobAdapter
    def initialize(client: Aws::SQS::Client.new)
      @client = client
    end

    def enqueue(job)
      send_job(job)
    end

    def enqueue_at(job, timestamp)
      delay = [(timestamp - Time.now.to_f).ceil, 0].max
      raise ArgumentError, "SQS delays cannot exceed 15 minutes" if delay > 900

      send_job(job, delay_seconds: delay)
    end

    private

    def send_job(job, **options)
      raise ArgumentError, "Only the default queue is configured" unless job.queue_name == "default"

      response = @client.send_message(
        queue_url: ENV.fetch("AWS_ACTIVE_JOB_SQS_DEFAULT_URL"),
        message_body: JSON.generate(job.serialize),
        **options
      )
      job.provider_job_id = response.message_id
    end
  end
end
