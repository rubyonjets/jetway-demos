import { SendMessageCommand, SQSClient } from "@aws-sdk/client-sqs";
import { DemoJob } from "./demo-job.mjs";

const queueUrl = process.env.AWS_ACTIVE_JOB_SQS_DEFAULT_URL;
if (process.argv.length !== 3 || !queueUrl) {
  console.error('Set AWS_ACTIVE_JOB_SQS_DEFAULT_URL and run node enqueue.mjs "Hello from SQS"');
  process.exit(1);
}

const job = new DemoJob(process.argv[2]);
const sqs = new SQSClient({});
await sqs.send(new SendMessageCommand({
  QueueUrl: queueUrl,
  MessageBody: JSON.stringify(job.serialize()),
}));
console.log(job.jobId);
