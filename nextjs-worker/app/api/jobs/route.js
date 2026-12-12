import { randomUUID, timingSafeEqual } from "node:crypto";
import { SendMessageCommand, SQSClient } from "@aws-sdk/client-sqs";

const sqs = new SQSClient({});

export async function POST(request) {
  const token = process.env.DEMO_TOKEN;
  const authorization = Buffer.from(request.headers.get("authorization") ?? "");
  const expected = Buffer.from(`Bearer ${token}`);
  if (!token || authorization.length !== expected.length || !timingSafeEqual(authorization, expected)) {
    return Response.json({ error: "Unauthorized" }, { status: 401 });
  }

  const input = await request.json().catch(() => null);
  const message = typeof input?.message === "string" ? input.message.trim() : "";
  if (!message || message.length > 200) {
    return Response.json({ error: "Send a message of 1 to 200 characters" }, { status: 400 });
  }

  const jobId = randomUUID();
  await sqs.send(new SendMessageCommand({
    QueueUrl: process.env.AWS_ACTIVE_JOB_SQS_DEFAULT_URL,
    MessageBody: JSON.stringify({ jobId, message, retryOnce: input.retryOnce === true }),
  }));
  return Response.json({ jobId }, { status: 202 });
}
