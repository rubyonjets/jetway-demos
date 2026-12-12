Rails.application.routes.draw do
  root to: ->(_env) { [200, {"content-type" => "text/plain"}, ["Rails worker demo"]] }

  if ENV["JETWAY_WORKER"] == "true"
    post "jetway/jobs", to: "jetway/jobs#create"
  end
end
