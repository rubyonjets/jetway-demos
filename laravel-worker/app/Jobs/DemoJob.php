<?php

namespace App\Jobs;

use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Log;

final class DemoJob implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly string $jobId,
        public readonly string $message,
    ) {}

    public function handle(): void
    {
        Log::info("Worker completed job {$this->jobId}: ".json_encode($this->message, JSON_THROW_ON_ERROR));
    }
}
