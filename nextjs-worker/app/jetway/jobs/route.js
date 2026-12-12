import { DemoJob } from "../../../demo-job.mjs";

export async function POST(request) {
  if (process.env.JETWAY_WORKER !== "true") {
    return new Response(null, { status: 404 });
  }

  const event = await request.json().catch(() => null);
  const records = event?.Records;
  if (!Array.isArray(records) || records.length === 0) {
    return Response.json({ error: "Expected SQS records" }, { status: 400 });
  }

  let jobs;
  try {
    jobs = records.map((record) => {
      if (record?.eventSource !== "aws:sqs" || typeof record.body !== "string") {
        throw new Error("Expected an SQS record");
      }
      return DemoJob.fromPayload(JSON.parse(record.body));
    });
  } catch {
    return Response.json({ error: "Expected SQS records containing DemoJob payloads" }, { status: 400 });
  }

  for (const job of jobs) job.perform();
  return new Response(null, { status: 204 });
}
