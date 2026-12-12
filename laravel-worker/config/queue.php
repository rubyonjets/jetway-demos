<?php

return [
    'default' => 'sqs',
    'connections' => [
        'sqs' => [
            'driver' => 'sqs',
            'queue' => env('AWS_ACTIVE_JOB_SQS_DEFAULT_URL'),
            'region' => env('AWS_REGION'),
        ],
    ],
];
