# Sinatra Demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Sinatra runs with `APP_ENV=production` and `RACK_ENV=production` on AWS.
Use `JETWAY_ENV=dev` or `JETWAY_ENV=prod` to choose the deployment.

Deploy a small Sinatra app to AWS Lambda. Jetway builds the Rack app from
source with Buildpacks.
See [Sinatra with a custom Dockerfile](../sinatra-dockerfile/) for the
Dockerfile example.

## Test the Jetway image locally

Start Docker and run these commands from this directory:

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-sinatra:latest

In a second terminal, check the response:

    curl --fail --silent --show-error http://127.0.0.1:8080/

Expect `Hello from Sinatra on Jetway!`. Stop the container with Ctrl-C in the
first terminal. Run `jetway deploy` and open the printed URL to check the
same response on Lambda. Run `jetway delete` when you’re done.

## Run from source

    bundle install
    bundle exec rackup

Open `http://localhost:9292/` to see `Hello from Sinatra on Jetway!`.
