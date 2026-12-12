import json
import os

from django.http import HttpResponse, JsonResponse
from django.urls import path
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_POST
from django_tasks_sqs.message import TaskMessage

from tasks import demo_job


def index(request):
    return JsonResponse({"message": "Django SQS worker on Jetway"})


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
            if message.task_path != demo_job.module_path:
                return JsonResponse({"error": "Unknown task"}, status=400)
            if len(message.args) != 1 or not isinstance(message.args[0], str) or message.kwargs:
                return JsonResponse({"error": "Expected a message argument"}, status=400)
            tasks.append(message)
    except (KeyError, TypeError, ValueError):
        return JsonResponse({"error": "Expected SQS task records"}, status=400)

    for message in tasks:
        demo_job.call(*message.args, job_id=message.id)
    return HttpResponse(status=204)


urlpatterns = [path("", index)]
if os.environ.get("JETWAY_WORKER") == "true":
    urlpatterns.append(path("jetway/jobs", process_task))
