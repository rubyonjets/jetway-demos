# Sinatra with a custom Dockerfile

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Sinatra runs with `APP_ENV=production` and `RACK_ENV=production` on AWS.
Use `JETWAY_ENV=dev` or `JETWAY_ENV=prod` to choose the deployment.

Build this Sinatra app from a custom Dockerfile and deploy it to AWS Lambda.
The `build.dockerfile` setting in `jetway.yml` points to `docker/Dockerfile`.
Jetway uses `sinatra-dockerfile` as the app name.

## Try it locally

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-sinatra-dockerfile:latest

From another terminal, run `curl -fsS http://127.0.0.1:8080/`. The Dockerfile
sets the greeting to `Hello from Sinatra built with a custom Dockerfile!`.

## Deploy to Lambda

    jetway deploy

Open the printed URL to see the same greeting. Run `jetway delete` with
the same AWS profile and region when you’re done.
[Jetway Dockerfile guide](https://jetway.run/docs/configuration/build#dockerfile)
