# Sinatra Demo

This is a small Rack app for trying Ruby buildpack detection. Run `jetway build`
from this directory to build it with Pack.

## Test the Jetway image locally

Start Docker and run these commands from this directory:

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-sinatra:latest

In a second terminal, check the response:

    curl --fail --silent --show-error http://127.0.0.1:8080/

Expect `Hello from Sinatra on Jetway!`. Stop the container with Ctrl-C in the first
terminal. This checks that the image still starts and serves the app through
the Buildpacks `web` process. A deploy to Lambda checks the adapter's
invocation path.

## Run from source

    bundle install
    bundle exec rackup

Open `http://localhost:9292/` to see `Hello from Sinatra on Jetway!`.
