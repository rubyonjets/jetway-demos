# Deploy Laravel to AWS Lambda

<a href="https://jetway.run/">
  <img src="https://img.boltops.com/tools/jetway/brand/deploy-with-jetway.png"
       alt="Deploy with Jetway" width="164" height="48">
</a>

Deploy a Laravel JSON route on FrankenPHP. Jetway builds the included Dockerfile.

    jetway deploy

Open the printed URL to see `Hello from Laravel on Jetway!` in the JSON
response. Edit the greeting in `bootstrap/app.php` and deploy again.
Run `jetway delete` when you’re done.

[Deploy walkthrough](https://jetway.run/deploy/laravel) ·
[Laravel with SQS](../laravel-worker/)
