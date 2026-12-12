import json

from django.tasks import task


@task
def demo_job(message, *, job_id=None):
    print(f"Worker completed job {job_id}: {json.dumps(message)}", flush=True)
