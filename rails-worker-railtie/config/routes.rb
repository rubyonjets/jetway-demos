Rails.application.routes.draw do
  root "demo#show"
  post "jobs", to: "demo#enqueue"
end
