<?php

use App\Jobs\DemoJob;
use App\Queue\DeliveredSqsJob;
use Illuminate\Http\Request;
use Illuminate\Queue\CallQueuedHandler;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Validator;

Route::get('/', fn () => ['message' => 'Laravel SQS worker on Jetway']);

Route::post('/jetway/jobs', function (Request $request) {
    abort_unless(getenv('JETWAY_WORKER') === 'true', 404);

    $event = Validator::make($request->json()->all(), [
        'Records' => ['required', 'list'],
        'Records.*.eventSource' => ['required', 'in:aws:sqs'],
        'Records.*.messageId' => ['required', 'string'],
        'Records.*.body' => ['required', 'json'],
        'Records.*.attributes.ApproximateReceiveCount' => ['required', 'integer', 'min:1'],
    ])->validate();

    foreach ($event['Records'] as $record) {
        $payload = json_decode($record['body'], true);
        abort_unless(
            ($payload['job'] ?? null) === CallQueuedHandler::class.'@call'
                && ($payload['data']['commandName'] ?? null) === DemoJob::class,
            422,
            'Expected a serialized DemoJob',
        );
    }

    $queue = config('queue.connections.sqs.queue');
    foreach ($event['Records'] as $record) {
        $job = new DeliveredSqsJob(app(), $record, $queue);
        $job->fire();

        abort_if($job->isReleased() || $job->hasFailed(), 503, 'Job did not complete');
    }

    return response()->noContent();
});
