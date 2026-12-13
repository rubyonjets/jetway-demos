<?php

return [
    'default' => 'sqs',
    'connections' => [
        'sqs' => [
            'driver' => 'sqs',
            'queue' => env('JETWAY_WORKER_QUEUE_URL'),
            'region' => env('AWS_REGION'),
        ],
    ],
];
