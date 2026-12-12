import argparse
import os
from uuid import uuid4

import boto3

from demo_job import DemoJob


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Enqueue a DemoJob on SQS")
    parser.add_argument("message")
    args = parser.parse_args()

    job = DemoJob(job_class="DemoJob", job_id=uuid4(), arguments=(args.message,))
    boto3.client("sqs").send_message(
        QueueUrl=os.environ["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"],
        MessageBody=job.model_dump_json(),
    )
    print(job.job_id)
