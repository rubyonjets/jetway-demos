# Deploy Nuxt to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Render a Vue page on the server with Nuxt and Nitro.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t nuxt-demo .
    docker run --rm -p 127.0.0.1:8080:8080 nuxt-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from Nuxt!` in the HTML response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetway](https://jetway.run/docs#install) and check
your development AWS account and region before deploying.

    jetway info
    jetway deploy

Open the printed URL. Change the greeting in `app/app.vue`
and run `jetway deploy` again. Run `jetway delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/nuxt)
