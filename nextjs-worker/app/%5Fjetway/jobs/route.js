export async function POST(request) {
  if (process.env.JETWAY_WORKER !== "true") {
    return new Response(null, { status: 404 });
  }

  const event = await request.json().catch(() => null);
  const records = event?.Records;
  if (!Array.isArray(records) || records.length === 0) {
    return Response.json({ error: "Expected SQS records" }, { status: 400 });
  }

  const jobs = [];
  for (const record of records) {
    if (record?.eventSource !== "aws:sqs" || typeof record.body !== "string") {
      return Response.json({ error: "Expected SQS records" }, { status: 400 });
    }

    let job;
    try {
      job = JSON.parse(record.body);
    } catch {
      return Response.json({ error: "Invalid job JSON" }, { status: 400 });
    }
    if (typeof job?.jobId !== "string" || typeof job.message !== "string") {
      return Response.json({ error: "Expected a job ID and message" }, { status: 400 });
    }

    jobs.push({ job, attempt: Number(record.attributes?.ApproximateReceiveCount) });
  }

  for (const { job, attempt } of jobs) {
    if (job.retryOnce && attempt === 1) {
      console.log(JSON.stringify({ event: "job.retry", jobId: job.jobId, attempt }));
      return Response.json({ error: "Simulated transient failure" }, { status: 503 });
    }

    console.log(JSON.stringify({ event: "job.processed", jobId: job.jobId, attempt, message: job.message }));
  }
  return new Response(null, { status: 204 });
}
