class ProcessDemoRunJob < ActiveJob::Base
  def perform(run_id)
    run = DemoRun.find_by(id: run_id)
    return unless run

    run.with_lock do
      next if run.processed_at?

      DemoRunMailer.completed(run).deliver_now if ENV["DEMO_EMAIL_TO"].present?
      run.update!(processed_at: Time.current)
    end
  end
end
