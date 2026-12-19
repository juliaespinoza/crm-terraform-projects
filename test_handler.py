import json
import os
import sys
import unittest
from unittest.mock import MagicMock

os.environ["TABLE_NAME"] = "test"
sys.modules["boto3"] = MagicMock()
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "lambda"))
import handler as h  # noqa: E402


def call(number):
    return h.handler({"pathParameters": {"orderNumber": number}}, None)


class HandlerTest(unittest.TestCase):
    def setUp(self):
        h.table = MagicMock()

    def test_bad_number(self):
        self.assertEqual(call("abc")["statusCode"], 400)
        h.table.get_item.assert_not_called()

    def test_missing_order(self):
        h.table.get_item.return_value = {}
        self.assertEqual(call("10482")["statusCode"], 404)

    def test_internal_fields_are_removed(self):
        h.table.get_item.return_value = {
            "Item": {"orderNumber": "10482", "status": "Shipped", "margin": 41}
        }
        body = json.loads(call("10482")["body"])
        self.assertEqual(body, {"orderNumber": "10482", "status": "Shipped"})


if __name__ == "__main__":
    unittest.main()
