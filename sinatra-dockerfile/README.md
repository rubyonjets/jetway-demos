# Sinatra with a custom Dockerfile

<p>
  <a href="https://jetway.run/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://img.boltops.com/tools/jetway/brand/jetway-mark.png">
      <img alt="" src="https://img.boltops.com/tools/jetway/brand/jetway-mark-light.png" width="20" height="20" align="middle">
    </picture>
    <strong>Jetway example</strong>
  </a>
  · AWS Lambda
</p>

Jetway builds the Sinatra demo using `docker/Dockerfile`, selected by
`build.dockerfile` in `jetway.yml`. The app uses the name
`sinatra-dockerfile`.

## Try it locally

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-sinatra-dockerfile:latest

From another terminal, run `curl -fsS http://127.0.0.1:8080/`. The Dockerfile
sets the greeting to `Hello from Sinatra built with a custom Dockerfile!`.

## Deploy to Lambda

    jetway deploy

Open the printed URL to see the same greeting.
[Jetway Dockerfile guide](https://jetway.run/docs/configuration/build#dockerfile)
