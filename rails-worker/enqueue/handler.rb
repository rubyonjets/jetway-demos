require "securerandom"

ENV["SECRET_KEY_BASE"] ||= SecureRandom.hex(64)
require_relative "../config/environment"

module EnqueueJob
  def self.call(event:, context:)
    message = event["message"] if event.is_a?(Hash)
    unless message.is_a?(String) && message.present? && message.bytesize <= 200
      raise ArgumentError, "message must be a non-empty string of at most 200 bytes"
    end
    unless ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?
      raise "Set AWS_ACTIVE_JOB_SQS_DEFAULT_URL to the worker queue URL"
    end

    job = LogMessageJob.perform_later(message)
    raise "LogMessageJob could not be enqueued" unless job

    {job_id: job.job_id}
  end
end
