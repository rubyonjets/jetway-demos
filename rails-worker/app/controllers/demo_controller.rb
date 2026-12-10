class DemoController < ActionController::API
  def show
    render json: {app: "Rails worker demo", queue_configured: ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?}
  end

  def enqueue
    token = ENV["DEMO_TOKEN"]
    return head :unauthorized unless token.present? &&
      ActiveSupport::SecurityUtils.secure_compare(request.authorization.to_s, "Bearer #{token}")
    return head :service_unavailable unless ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?

    message = params[:message]
    return head :unprocessable_entity unless message.is_a?(String) && message.present? && message.bytesize <= 200

    job = LogMessageJob.perform_later(message)
    return head :service_unavailable unless job

    render json: {job_id: job.job_id}, status: :accepted
  end

  def perform
    payload = worker_payload
    return head :unprocessable_entity unless payload&.fetch("job_class", nil) == "LogMessageJob"

    ActiveJob::Base.execute(payload)
    head :no_content
  end

  private

  def worker_payload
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
