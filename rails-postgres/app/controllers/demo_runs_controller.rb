class DemoRunsController < ActionController::API
  before_action :require_demo_token, only: [:create, :show]

  def health
    render json: {app: "rails-postgres", status: "ok"}
  end

  def create
    return head :service_unavailable unless ENV["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"].present?

    run = DemoRun.create!
    job = ProcessDemoRunJob.perform_later(run.id)
    return head :service_unavailable unless job

    render json: run_status(run), status: :accepted
  end

  def show
    run = DemoRun.find_by(id: params[:id])
    return head :not_found unless run

    render json: run_status(run)
  end

  def perform
    event = JSON.parse(request.raw_post)
    records = event["Records"] if event.is_a?(Hash)
    return head :unprocessable_entity unless records.is_a?(Array) && records.one?

    record = records.first
    return head :unprocessable_entity unless record.is_a?(Hash) &&
      record["eventSource"] == "aws:sqs" && record["body"].is_a?(String)

    payload = JSON.parse(record["body"])
    return head :unprocessable_entity unless payload.is_a?(Hash) &&
      payload["job_class"] == "ProcessDemoRunJob"

    ActiveJob::Base.execute(payload)
    head :no_content
  rescue JSON::ParserError
    head :unprocessable_entity
  end

  private

  def require_demo_token
    token = ENV["DEMO_TOKEN"]
    return if token.present? &&
      ActiveSupport::SecurityUtils.secure_compare(request.authorization.to_s, "Bearer #{token}")

    head :unauthorized
  end

  def run_status(run)
    {id: run.id, status: run.processed_at ? "processed" : "pending", processed_at: run.processed_at}
  end
end
