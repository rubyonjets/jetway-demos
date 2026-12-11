# Rails worker demo

Send a message to the web app. It enqueues an Active Job on SQS and returns
a job ID. A separate Lambda reads the message and logs that same ID.
The web app and worker use the same buildpack image.

## Review the AWS resources

    jetway template:render

Open `.jetway/templates/parent.yml` for the deployment stack and
`.jetway/templates/app.yml` for the web Lambda, private worker Lambda, SQS
queue, dead-letter queue, and event source mapping.
`.jetway/templates/parent-bootstrap.yml` contains the initial artifact
bucket and image repository.
`template:render` reads the same dotenv files as `deploy`. When you add
runtime settings, the templates show variable names and parameter references.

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

Find the returned job ID in the worker logs.

    jetway logs --service worker --follow

After you see the job complete, stop following the logs and delete the test
stack. The deployment owns both queues, including any messages left in them.

    jetway delete
