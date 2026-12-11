class ProcessDemoRunJob < ActiveJob::Base
  def perform(run_id)
    now = Time.current
    DemoRun.where(id: run_id, processed_at: nil).update_all(processed_at: now, updated_at: now)
  end
end
