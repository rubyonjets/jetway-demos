# Deploy http4s to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Serve a Scala route with http4s and the Ember server.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t http4s-demo .
    docker run --rm -p 127.0.0.1:8080:8080 http4s-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from http4s!` in the text response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetway](https://jetway.run/docs#install) and check
your development AWS account and region before deploying.

    jetway info
    jetway deploy

Open the printed URL. Change the greeting in `src/main/scala/example/Main.scala`
and run `jetway deploy` again. Run `jetway delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/http4s)
