# Rails worker demo

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Send an authenticated `POST /jobs` request. Rails enqueues an Active Job on
SQS and returns `202 Accepted` with a `job_id`. Lambda polls SQS and invokes
the private worker. The Lambda Web Adapter forwards the event to
`POST /_jetway/jobs`, where Rails runs `LogMessageJob` and logs the same job
ID. The web app and worker use the same buildpack image.

[Rails worker guide](https://jetway.run/docs/workers/rails)

## Review the AWS resources

    jetway template:render

Review the templates in `.jetway/templates/` for the web and worker
functions, queues, and runtime variable names.

## Deploy and queue a job

Select your AWS profile and region, start Docker, and run these commands
from this directory. The private dotenv file supplies the same settings to
the web app and worker. If `jetway/env/dev.env` already exists, keep its
settings and add any missing variables there.

    export JETWAY_ENV=dev
    install -d -m 700 jetway/env
    (
      umask 077
      set -C
      ruby -rsecurerandom -e 'puts "SECRET_KEY_BASE=#{SecureRandom.hex(64)}", "DEMO_TOKEN=#{SecureRandom.hex(32)}"' > jetway/env/dev.env
    )
    jetway info
    jetway deploy

Set `demo_url` to the HTTPS URL printed by Jetway. Pipe the authorization
header directly from the dotenv file to curl.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    ruby -lne 'key, value = $_.split("=", 2); puts "Authorization: Bearer #{value}" if key == "DEMO_TOKEN"' jetway/env/dev.env |
      curl -fsS -H @- -H 'Content-Type: application/json' --data '{"message":"Hello from the queue"}' "${demo_url%/}/jobs"

Look for `Worker completed job <job_id>` in the worker logs.

    jetway logs --worker --follow

After you see the job complete, stop following the logs and delete the test
stack. Deleting the stack removes both queues and any messages left in them.

    jetway delete
