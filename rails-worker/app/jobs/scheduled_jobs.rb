module ScheduledJobs
  HANDLERS = {
    "demo_tick" => ->(scheduled_at) { DemoJob.perform_now("Scheduled demo_tick at #{scheduled_at}") }
  }.freeze
end
