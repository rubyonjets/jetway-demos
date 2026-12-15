# Next.js CRUD demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Create, list, update, and delete tasks. Next.js renders the page, and
PostgreSQL saves the tasks between requests and restarts.

## Run it locally

Use Node.js 24 and Docker Compose. From this directory, start PostgreSQL,
copy the local connection settings, and run Next.js.

    docker compose up -d --wait
    cp -n .env.example .env.local
    npm ci
    npm run dev

Open [the task list](http://localhost:3000). Add a task, edit its title, mark
it complete, then delete it. Refresh after saving to see that PostgreSQL
holds the current state.

## Follow one click through the code

1. [app/page.js](app/page.js) renders `/`. The page is an async Server
   Component, so it calls `listTasks()` on the server and renders the HTML
   with JSX. `await connection()` keeps the database query at request time.
2. The **Add task** form uses `action={create}`. [app/actions.js](app/actions.js)
   starts with `"use server"`, so Next.js sends the form data to the server
   function. Think of it as the create action in a Rails controller.
3. [lib/tasks.js](lib/tasks.js) uses a PostgreSQL connection pool and
   parameterized SQL. That is where listing, inserting, updating, and
   deleting happen. [db/schema.sql](db/schema.sql) creates the table when
   the local database first starts.
4. The action calls `revalidatePath("/")` after saving. Next.js renders the
   list again with the new state. The **Save** and **Delete** forms use the
   same flow.

[app/layout.js](app/layout.js) gives every page its document shell.
[app/api/health/route.js](app/api/health/route.js) shows a second routing
convention. It exports `GET`, checks PostgreSQL, and returns JSON at
`/api/health`. The forms use Server Actions because the browser only needs
to submit data and update this page.

## Deploy with Jetway

Use a PostgreSQL database that the deployed Lambda can reach and apply
`db/schema.sql` to it. Run `jetway init:env`, then set `DATABASE_URL` in
`jetway/env/dev.env` for the `dev` environment or use Parameter Store.

    jetway init:env

After saving the connection settings, deploy and open the printed URL.

    JETWAY_ENV=dev jetway deploy

[Runtime variables](https://jetway.run/docs/configuration/runtime-variables)

Stop the local database when you’re done with `docker compose down`.

Continue with the [Next.js worker demo](../nextjs-worker/) to follow a job
through an HTTP route and a background worker.
