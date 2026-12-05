"""Unit test for the visitor counter, using a fake DynamoDB table (no AWS needed).

Run from 01-portfolio-website/:  python -m unittest discover -s src
"""
import json
import os
import sys
import unittest
from unittest import mock

os.environ.setdefault("TABLE_NAME", "test-table")
os.environ.setdefault("AWS_DEFAULT_REGION", "ap-south-1")
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "visitor_counter"))


class FakeTable:
    def __init__(self):
        self.visits = 0

    def update_item(self, **kwargs):
        self.visits += kwargs["ExpressionAttributeValues"][":one"]
        return {"Attributes": {"visits": self.visits}}


class CounterTest(unittest.TestCase):
    def test_increments_and_returns_json(self):
        with mock.patch("boto3.resource"):
            import app
        app.TABLE = FakeTable()
        first = app.handler({}, None)
        second = app.handler({}, None)
        self.assertEqual(first["statusCode"], 200)
        self.assertEqual(json.loads(first["body"]), {"visits": 1})
        self.assertEqual(json.loads(second["body"]), {"visits": 2})
        self.assertEqual(second["headers"]["Cache-Control"], "no-store")


if __name__ == "__main__":
    unittest.main()
