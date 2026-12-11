# Next.js on ECS with the Jetway preview

Deploy this Next.js App Router demo to Amazon ECS on Fargate. The app serves
a rendered page, a JSON health endpoint, and a static file. Jetway builds
the image using the Node.js buildpack.

[Archived ECS quickstart](https://github.com/rubyonjets/jetway-portal/blob/2f77ab605c3b74c2525a26511cd0bdf2e0f233a4/app/views/pages/ecs_quickstart.html.erb) ·
[Lambda example](../nextjs)

This example requires the ECS-capable Jetway preview. Current Jetway builds
deploy to Lambda. The ECS workflow is the starting point for Jetcrew.

## Deploy to ECS

Install Jetway, start Docker, and choose a development AWS profile and region.
From this directory, copy the example network configuration.

    cp jetway/dev.yml.example jetway/dev.yml

Edit `jetway/dev.yml` to select an existing VPC and public subnets in at
least two Availability Zones. Replace the sample names with your AWS `Name`
tags. To use HTTPS, set `web.domain` to a hostname in an existing public
Route 53 hosted zone in the same AWS account.

    export AWS_PROFILE=dev
    export AWS_REGION=us-west-2
    jetway deploy

Use the URL Jetway prints to open `/`, `/api/health`, and `/jetway.txt`.
Change the heading in `app/page.js` and run `jetway deploy` again to see the
change at the same URL. When you’re done, run `jetway delete` with the same
profile and region. With the default `dev` environment, the stack is named
`nextjs-ecs-dev`.

## Run from source

    npm ci
    npm run dev

Open `http://localhost:3000/`.
