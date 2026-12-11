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
Pass `--env-file` to `template:render` to include the environment parameter
definitions in the review. The rendered files contain their names only.

## Deploy and queue a job

Use a Jetway CLI build that supports `worker.enabled`. Select your AWS
profile and region, start Docker, and run these commands from this directory.
The temporary file supplies the same environment to the web app and worker.

    demo_env=$(mktemp)
    ruby -rjson -rsecurerandom -e 'puts({SECRET_KEY_BASE: SecureRandom.hex(64), DEMO_TOKEN: SecureRandom.hex(32)}.to_json)' > "$demo_env"
    jetway info
    jetway deploy --env-file "$demo_env"

Set `demo_url` to the HTTPS URL printed by Jetway. The authorization header
is read from the temporary file without printing the token.

    demo_url=https://your-function-url.lambda-url.us-west-2.on.aws
    ruby -rjson -e 'puts "Authorization: Bearer #{JSON.parse(File.read(ARGV[0])).fetch("DEMO_TOKEN")}"' "$demo_env" |
      curl -fsS -H @- -H 'Content-Type: application/json' --data '{"message":"Hello from the queue"}' "${demo_url%/}/jobs"

Find the returned job ID in the worker logs.

    jetway logs --worker --follow

After you see the job complete, stop following the logs and delete the test
stack. The deployment owns both queues, including any messages left in them.

    jetway delete
    unlink "$demo_env"
