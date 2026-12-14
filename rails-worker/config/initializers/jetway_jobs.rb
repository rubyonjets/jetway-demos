Rails.application.config.x.jetway.job_classes = %w[DemoJob]
Rails.application.config.x.jetway.schedule_handlers = -> { ScheduledJobs::HANDLERS }
