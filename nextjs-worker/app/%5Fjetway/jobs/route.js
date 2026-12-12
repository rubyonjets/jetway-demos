export async function POST(request) {
  if (process.env.JETWAY_WORKER !== "true") {
    return new Response(null, { status: 404 });
  }

  const event = await request.json().catch(() => null);
  const [record] = Array.isArray(event?.Records) ? event.Records : [];
  if (event?.Records?.length !== 1 || record?.eventSource !== "aws:sqs") {
    return Response.json({ error: "Expected one SQS record" }, { status: 400 });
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

  const attempt = Number(record.attributes?.ApproximateReceiveCount);
  if (job.retryOnce && attempt === 1) {
    console.log(JSON.stringify({ event: "job.retry", jobId: job.jobId, attempt }));
    return Response.json({ error: "Simulated transient failure" }, { status: 503 });
  }

  console.log(JSON.stringify({ event: "job.processed", jobId: job.jobId, attempt, message: job.message }));
  return new Response(null, { status: 204 });
}
