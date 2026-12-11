class LogMessageJob < ActiveJob::Base
  def perform(message)
    Rails.logger.info("Worker completed job #{job_id}: #{message.inspect}")
  end
end
