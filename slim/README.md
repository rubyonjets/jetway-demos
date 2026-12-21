# Deploy Slim to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Serve a PHP route with Slim and a PSR-7 response.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t slim-demo .
    docker run --rm -p 127.0.0.1:8080:8080 slim-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from Slim!` in the text response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetway](https://jetway.run/docs#install) and check
your development AWS account and region before deploying.

    jetway info
    jetway deploy

Open the printed URL. Change the greeting in `public/index.php`
and run `jetway deploy` again. Run `jetway delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/slim)
