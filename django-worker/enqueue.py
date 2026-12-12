import argparse
import os
from secrets import token_hex

import django


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Enqueue the demo job on SQS")
    parser.add_argument("message")
    message = parser.parse_args().message.strip()
    if not 1 <= len(message) <= 200:
        parser.error("Send a message of 1 to 200 characters")

    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "settings")
    os.environ.setdefault("DJANGO_SECRET_KEY", token_hex(32))
    django.setup()

    from tasks import demo_job

    print(demo_job.enqueue(message).id)
