# Deploy Rails to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

The Procfile starts Rails with `RAILS_ENV=production` and `RACK_ENV=production`.
Use `JETWAY_ENV=dev` or `JETWAY_ENV=prod` to choose the deployment.

Deploy a stateless Rails app with one HTTP endpoint.

    jetway deploy

Open the printed URL to see `Hello from Rails on Jetway!`. Edit the greeting
in `config.ru` and deploy again. Run `jetway delete` when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/rails) ·
[Rails with PostgreSQL](../rails-postgres/) · [Rails with SQS](../rails-worker/)
