<?php

use App\Jobs\DemoJob;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\Support\Facades\Bus;
use Illuminate\Support\Str;

if ($argc !== 2 || !getenv('AWS_ACTIVE_JOB_SQS_DEFAULT_URL')) {
    fwrite(STDERR, 'Set AWS_ACTIVE_JOB_SQS_DEFAULT_URL and run php enqueue.php "Hello from SQS"'.PHP_EOL);
    exit(1);
}

$message = trim($argv[1]);
if ($message === '' || mb_strlen($message) > 200) {
    fwrite(STDERR, 'Send a message of 1 to 200 characters'.PHP_EOL);
    exit(1);
}

require __DIR__.'/vendor/autoload.php';
$app = require __DIR__.'/bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

$job = new DemoJob((string) Str::uuid(), $message);
Bus::dispatch($job);
echo $job->jobId.PHP_EOL;
