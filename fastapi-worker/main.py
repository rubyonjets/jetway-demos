import os
from typing import Annotated, Literal

from fastapi import FastAPI, HTTPException, Request, Response
from pydantic import BaseModel, Field, ValidationError

from demo_job import DemoJob

app = FastAPI()


class SqsRecord(BaseModel):
    eventSource: Literal["aws:sqs"]
    body: str


class SqsEvent(BaseModel):
    Records: Annotated[list[SqsRecord], Field(min_length=1)]


@app.get("/")
def index() -> dict[str, str]:
    return {"message": "FastAPI SQS worker on Jetway"}


@app.post("/jetway/jobs", include_in_schema=False)
async def process_job(request: Request) -> Response:
    if os.environ.get("JETWAY_WORKER") != "true":
        raise HTTPException(status_code=404)

    try:
        event = SqsEvent.model_validate_json(await request.body())
        jobs = [DemoJob.model_validate_json(record.body) for record in event.Records]
    except ValidationError:
        raise HTTPException(status_code=400, detail="Expected SQS job records") from None

    for job in jobs:
        job.perform()
    return Response(status_code=204)
