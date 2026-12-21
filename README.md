# Jetway demos

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy these apps to AWS Lambda with [Jetway](https://jetway.run/). Start
Docker, configure your AWS credentials, and
[install Jetway](https://jetway.run/docs#install).

    git clone https://github.com/rubyonjets/jetway-demos.git
    cd jetway-demos/sinatra
    jetway deploy

Open the printed URL. Run `jetway delete` from the same directory with the
same AWS profile and region when you're done.

| What to try | Examples |
| --- | --- |
| Web apps and APIs | [Next.js](nextjs/), [FastAPI](fastapi/), [Rails](rails/), [Django](django/), [Laravel](laravel/), [Sinatra](sinatra/), [Express](express/), [ASP.NET Core](aspnet-core/), [Gin](gin/), [Axum](axum/), [Spring Boot](spring-boot/) |
| More web apps and APIs | [Flask](flask/), [Nuxt](nuxt/), [SvelteKit](sveltekit/), [NestJS](nestjs/), [Hono](hono/), [Phoenix](phoenix/), [Symfony](symfony/), [Slim](slim/), [Javalin](javalin/), [Razor Pages](razor-pages/), [http4s](http4s/), [Actix Web](actix-web/) |
| Custom Dockerfile | [Sinatra](sinatra-dockerfile/) |
| SQS workers | [Rails](rails-worker/), [Next.js handwritten worker](nextjs-worker/), [Next.js with Jetway Jobs](nextjs-worker-jobs/), [FastAPI](fastapi-worker/), [Django](django-worker/), [Laravel](laravel-worker/) |
| Apps with PostgreSQL | [Rails web app and worker](rails-postgres/), [Next.js CRUD](nextjs-crud/) |

[Deploy walkthroughs](https://jetway.run/deploy/) ·
[Worker guides](https://jetway.run/docs/workers)
