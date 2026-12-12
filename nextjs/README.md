# Next.js Demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy a Next.js App Router demo to AWS Lambda. It serves a server-rendered
page, a JSON route handler, and a static asset. Jetway builds it from source
with Buildpacks.

For background jobs, see the [Next.js SQS worker demo](../nextjs-worker/).

## Run the Jetway image locally

From this directory, build the image and start it:

    jetway build
    docker run --rm -p 127.0.0.1:8080:8080 jetway-nextjs:latest

In another terminal, check the page, JSON response, and static asset:

    curl --fail --show-error http://127.0.0.1:8080/
    curl --fail --show-error http://127.0.0.1:8080/api/health
    curl --fail --show-error http://127.0.0.1:8080/jetway.txt

## Deploy to AWS Lambda

Select your development AWS profile and region, then run:

    AWS_PROFILE=dev AWS_REGION=us-west-2 jetway deploy

Open the printed Function URL and check the same three paths. Change the
heading in `app/page.js`, run `jetway deploy` again, and check the update.
Run `jetway delete` with the same profile and region to remove the demo.

## Run from source

    npm ci
    npm run dev

Open `http://localhost:3000/`.
