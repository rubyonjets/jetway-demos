Rails.application.routes.draw do
  root "demo_runs#health"
  resources :runs, controller: "demo_runs", only: [:create, :show]

  if ENV["JETWAY_WORKER"] == "true"
    post "_jetway/jobs", to: "demo_runs#perform"
  end
end
