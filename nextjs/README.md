# Next.js Demo

This App Router demo serves a server-rendered page, a JSON route handler, and
a static asset. Jetway builds the image with Heroku's Node.js buildpack using
the app's `package.json` scripts.

[Jetway project site](https://jetway.run/)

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
heading in `app/page.js` and deploy again to see it update at the same URL.
Run `jetway delete` with the same profile and region to remove the demo.

## Run from source

    npm ci
    npm run dev

Open `http://localhost:3000/`.
