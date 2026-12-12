<?php

use App\Jobs\LogMessage;
use App\Queue\DeliveredSqsJob;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Bus;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Validator;

Route::get('/', fn () => ['message' => 'Laravel SQS worker on Jetway']);

Route::post('/api/jobs', function (Request $request) {
    $token = getenv('DEMO_TOKEN');
    abort_unless($token && hash_equals($token, $request->bearerToken() ?? ''), 401);

    $input = $request->validate([
        'message' => ['required', 'string', 'max:200'],
        'failure' => ['sometimes', 'in:none,once,always'],
    ]);

    $jobId = (string) Str::uuid();
    Bus::dispatch(new LogMessage($jobId, $input['message'], $input['failure'] ?? 'none'));

    return response()->json(['jobId' => $jobId], 202);
});

Route::post('/_jetway/jobs', function (Request $request) {
    abort_unless(getenv('JETWAY_WORKER') === 'true', 404);

    $event = Validator::make($request->json()->all(), [
        'Records' => ['required', 'list', 'size:1'],
        'Records.0.eventSource' => ['required', 'in:aws:sqs'],
        'Records.0.messageId' => ['required', 'string'],
        'Records.0.body' => ['required', 'json'],
        'Records.0.attributes.ApproximateReceiveCount' => ['required', 'integer', 'min:1'],
    ])->validate();

    $job = new DeliveredSqsJob(app(), $event['Records'][0], config('queue.connections.sqs.queue'));
    $job->fire();

    abort_if($job->isReleased() || $job->hasFailed(), 503, 'Job did not complete');

    return response()->noContent();
});
