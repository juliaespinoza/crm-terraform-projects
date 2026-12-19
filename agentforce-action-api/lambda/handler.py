"""Returns the few order fields an Agentforce agent needs to answer a customer."""
import json
import os
import re

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
PUBLIC_FIELDS = ("orderNumber", "status", "carrier", "expectedDate")


def reply(code, body):
    return {
        "statusCode": code,
        "headers": {"content-type": "application/json"},
        "body": json.dumps(body),
    }


def handler(event, context):
    number = (event.get("pathParameters") or {}).get("orderNumber", "")
    if not re.fullmatch(r"\d{4,10}", number):
        return reply(400, {"message": "Order number must be 4 to 10 digits."})

    item = table.get_item(Key={"orderNumber": number}).get("Item")
    if not item:
        return reply(404, {"message": "Order not found."})

    # Internal fields such as margin or notes never leave this function.
    return reply(200, {k: str(item[k]) for k in PUBLIC_FIELDS if k in item})
