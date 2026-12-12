import json
import os
from secrets import compare_digest

from django.http import HttpResponse, JsonResponse
from django.urls import path
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_POST
from django_tasks_sqs.message import TaskMessage

from tasks import RetryOnce, log_message


def index(request):
    return JsonResponse({"message": "Django SQS worker on Jetway"})


@csrf_exempt
@require_POST
def enqueue(request):
    token = os.environ.get("DEMO_TOKEN")
    authorization = request.headers.get("Authorization", "")
    if not token or not compare_digest(authorization.encode(), f"Bearer {token}".encode()):
        return HttpResponse(status=401)

    try:
        payload = json.loads(request.body)
    except ValueError:
        return JsonResponse({"error": "Expected JSON"}, status=400)

    message = payload.get("message") if isinstance(payload, dict) else None
    if not isinstance(message, str) or not 1 <= len(message.strip()) <= 200:
        return JsonResponse({"error": "Send a message of 1 to 200 characters"}, status=422)

    result = log_message.enqueue(message.strip(), payload.get("retryOnce") is True)
    return JsonResponse({"jobId": result.id}, status=202)


@csrf_exempt
@require_POST
def process_task(request):
    try:
        records = json.loads(request.body)["Records"]
        if not isinstance(records, list) or not records:
            raise ValueError

        tasks = []
        for record in records:
            if record["eventSource"] != "aws:sqs":
                raise ValueError
            message = TaskMessage.from_json(record["body"])
            if message.task_path != log_message.module_path:
                return JsonResponse({"error": "Unknown task"}, status=400)
            attempt = int(record["attributes"]["ApproximateReceiveCount"])
            tasks.append((message, attempt))
    except (KeyError, TypeError, ValueError):
        return JsonResponse({"error": "Expected SQS task records"}, status=400)

    try:
        for message, attempt in tasks:
            log_message.call(*message.args, job_id=message.id, attempt=attempt, **message.kwargs)
    except RetryOnce:
        return HttpResponse(status=503)
    return HttpResponse(status=204)


urlpatterns = [path("", index), path("api/jobs", enqueue)]
if os.environ.get("JETWAY_WORKER") == "true":
    urlpatterns.append(path("_jetway/jobs", process_task))
