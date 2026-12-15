import { enqueue } from "jetway-jobs";

const message = process.argv[2] ?? "Hello from SQS";
const jobId = await enqueue("demo", [message]);
console.log(`Queued job ${jobId}`);
