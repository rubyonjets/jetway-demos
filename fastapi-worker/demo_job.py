import json
from typing import Annotated, Literal
from uuid import UUID

from pydantic import BaseModel, StringConstraints


class DemoJob(BaseModel):
    job_class: Literal["DemoJob"]
    job_id: UUID
    arguments: tuple[Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]]

    def perform(self) -> None:
        message, = self.arguments
        print(f"Worker completed job {self.job_id}: {json.dumps(message)}", flush=True)
