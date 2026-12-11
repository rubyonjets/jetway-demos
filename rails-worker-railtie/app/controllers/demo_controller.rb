class DemoController < ActionController::API
  def show
    render json: {app: "Rails worker Railtie demo", queue_configured: ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?}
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
end
