Rails.application.routes.draw do
  root "demo#show"
  post "jobs", to: "demo#enqueue"

  if ENV["JETWAY_WORKER"] == "true"
    post "_jetway/jobs", to: "demo#perform"
  end
end
