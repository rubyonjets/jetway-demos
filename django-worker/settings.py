import os

SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]
ALLOWED_HOSTS = [".on.aws", "localhost", "127.0.0.1"]
ROOT_URLCONF = "urls"
MIDDLEWARE = [
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
]

TASKS = {
    "default": {
        "BACKEND": "django_tasks_sqs.SQSBackend",
        "OPTIONS": {
            "queue_urls": {"default": os.environ["JETWAY_WORKER_QUEUE_URL"]},
        },
    },
}
