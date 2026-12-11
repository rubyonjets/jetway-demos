class DemoRunMailer < ActionMailer::Base
  def completed(run)
    mail(
      from: ENV.fetch("SMTP_FROM"),
      to: ENV.fetch("DEMO_EMAIL_TO"),
      subject: "Jetway demo run #{run.id} processed",
      body: "The Rails worker processed Jetway demo run #{run.id}.",
      content_type: "text/plain"
    )
  end
end
