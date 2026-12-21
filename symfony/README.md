# Deploy Symfony to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Route a PHP request with Symfony’s FrameworkBundle and MicroKernelTrait.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t symfony-demo .
    docker run --rm -p 127.0.0.1:8080:8080 symfony-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from Symfony!` in the text response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetway](https://jetway.run/docs#install) and check
your development AWS account and region before deploying.

    jetway info
    jetway deploy

Open the printed URL. Change the greeting in `public/index.php`
and run `jetway deploy` again. Run `jetway delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/symfony)
