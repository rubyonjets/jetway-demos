import json

from django.tasks import task


class RetryOnce(RuntimeError):
    pass


@task
def log_message(message, retry_once=False, *, job_id=None, attempt=1):
    fields = {"jobId": job_id, "attempt": attempt}
    if retry_once and attempt == 1:
        print(json.dumps({"event": "job.retry", **fields}), flush=True)
        raise RetryOnce("Simulated transient failure")

    print(json.dumps({"event": "job.processed", **fields, "message": message}), flush=True)
