<?php

namespace App\Queue;

use Illuminate\Container\Container;
use Illuminate\Contracts\Queue\Job as JobContract;
use Illuminate\Queue\Jobs\Job;

// Laravel's base job tracks handled/released state in memory.
// The Lambda event source mapping owns acknowledgement and redelivery.
final class DeliveredSqsJob extends Job implements JobContract
{
    public function __construct(Container $container, private readonly array $record, string $queue)
    {
        $this->container = $container;
        $this->connectionName = 'sqs';
        $this->queue = $queue;
    }

    public function getJobId(): string
    {
        return $this->record['messageId'];
    }

    public function getRawBody(): string
    {
        return $this->record['body'];
    }

    public function attempts(): int
    {
        return (int) $this->record['attributes']['ApproximateReceiveCount'];
    }
}
