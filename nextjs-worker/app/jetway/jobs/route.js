import { DemoJob } from "../../../demo-job.mjs";
import { scheduledJobs } from "../../../scheduled-jobs.mjs";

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
      const payload = JSON.parse(record.body);
      if (payload?.type === "jetway.schedule.v1") {
        const run = scheduledJobs.get(payload.name);
        const scheduledAt = payload.scheduled_at;
        if (!run || typeof scheduledAt !== "string" || !Number.isFinite(Date.parse(scheduledAt))) {
          throw new Error("Invalid schedule");
        }
        return () => run(scheduledAt);
      }

      const job = DemoJob.fromPayload(payload);
      return () => job.perform();
    });
  } catch {
    return Response.json({ error: "Expected SQS records containing jobs or schedules" }, { status: 400 });
  }

  for (const run of jobs) await run();
  return new Response(null, { status: 204 });
}
