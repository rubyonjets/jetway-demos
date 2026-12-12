# FastAPI Demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy a FastAPI app with one JSON endpoint to AWS Lambda. Jetway builds it
from source with Buildpacks. The app’s `Procfile` sets the Uvicorn start command.

For background jobs, see the [FastAPI SQS worker demo](../fastapi-worker/).

## Run the Jetway image locally

From this directory, build the image and start it:

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-fastapi:latest

In a second terminal, check the response:

    curl --fail --silent --show-error http://127.0.0.1:8080/

Expect `{"message":"Hello from FastAPI on Jetway!"}`. Stop the container with
Ctrl-C in the first terminal.

## Deploy to AWS Lambda

Select your development AWS profile and region, then run:

    AWS_PROFILE=dev AWS_REGION=us-west-2 jetway deploy

Open the printed Function URL to see the same JSON response. Run
`jetway delete` with the same profile and region to remove the deployment.
