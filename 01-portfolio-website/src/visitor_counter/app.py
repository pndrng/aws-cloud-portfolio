"""Visitor counter: atomically adds 1 to a DynamoDB item and returns the new total.

Invoked by API Gateway (HTTP API, payload v2) on POST /api/visits.
"""
import json
import os

import boto3

TABLE = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    # ADD is atomic, so concurrent visits never overwrite each other.
    result = TABLE.update_item(
        Key={"id": "site"},
        UpdateExpression="ADD visits :one",
        ExpressionAttributeValues={":one": 1},
        ReturnValues="UPDATED_NEW",
    )
    visits = int(result["Attributes"]["visits"])
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json", "Cache-Control": "no-store"},
        "body": json.dumps({"visits": visits}),
    }
