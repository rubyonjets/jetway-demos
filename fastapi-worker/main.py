import json
import os
from secrets import compare_digest
from typing import Annotated, Literal
from uuid import UUID, uuid4

import boto3
from fastapi import FastAPI, Header, HTTPException, Request, Response
from pydantic import BaseModel, Field, StringConstraints, ValidationError

app = FastAPI()


class JobInput(BaseModel):
    message: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]
    retryOnce: bool = False


class Job(JobInput):
    jobId: UUID


class SqsAttributes(BaseModel):
    ApproximateReceiveCount: Annotated[int, Field(ge=1)]


class SqsRecord(BaseModel):
    eventSource: Literal["aws:sqs"]
    body: str
    attributes: SqsAttributes


class SqsEvent(BaseModel):
    Records: Annotated[list[SqsRecord], Field(min_length=1)]


@app.get("/")
def index() -> dict[str, str]:
    return {"message": "FastAPI SQS worker on Jetway"}


@app.post("/api/jobs", status_code=202)
def enqueue(
    payload: JobInput, authorization: Annotated[str, Header()] = ""
) -> dict[str, UUID]:
    token = os.environ.get("DEMO_TOKEN")
    if not token or not compare_digest(authorization.encode(), f"Bearer {token}".encode()):
        raise HTTPException(status_code=401, detail="Unauthorized")

    job = Job(jobId=uuid4(), **payload.model_dump())
    boto3.client("sqs").send_message(
        QueueUrl=os.environ["AWS_ACTIVE_JOB_SQS_DEFAULT_URL"],
        MessageBody=job.model_dump_json(),
    )
    return {"jobId": job.jobId}


@app.post("/_jetway/jobs", include_in_schema=False)
async def process_job(request: Request) -> Response:
    if os.environ.get("JETWAY_WORKER") != "true":
        raise HTTPException(status_code=404)

    try:
        event = SqsEvent.model_validate_json(await request.body())
        jobs = [
            (Job.model_validate_json(record.body), record.attributes.ApproximateReceiveCount)
            for record in event.Records
        ]
    except ValidationError:
        raise HTTPException(status_code=400, detail="Expected SQS job records") from None

    for job, attempt in jobs:
        log = {"jobId": str(job.jobId), "attempt": attempt}
        if job.retryOnce and attempt == 1:
            print(json.dumps({"event": "job.retry", **log}), flush=True)
            raise HTTPException(status_code=503, detail="Simulated transient failure")

        print(json.dumps({"event": "job.processed", **log, "message": job.message}), flush=True)
    return Response(status_code=204)
