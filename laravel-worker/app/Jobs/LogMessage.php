<?php

namespace App\Jobs;

use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;
use RuntimeException;

final class LogMessage implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly string $jobId,
        public readonly string $message,
        public readonly string $failure = 'none',
    ) {}

    public function handle(): void
    {
        $attempt = $this->attempts();
        $context = ['jobId' => $this->jobId, 'attempt' => $attempt];

        if ($this->failure === 'always' || ($this->failure === 'once' && $attempt === 1)) {
            Log::info('job.retry', $context);
            throw new RuntimeException('Simulated job failure');
        }

        Log::info('job.processed', [...$context, 'message' => $this->message]);
    }
}
