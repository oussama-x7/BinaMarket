import os
import unittest

import app as backend_app


class BackendApiTests(unittest.TestCase):
    def setUp(self):
        backend_app.ORDERS.clear()
        backend_app.CLIENT_REF_TO_REMOTE_ID.clear()
        os.environ.pop("API_KEY", None)
        self.client = backend_app.app.test_client()

    def test_root_and_health(self):
        for path in ("/", "/health"):
            res = self.client.get(path)
            self.assertEqual(res.status_code, 200)
            self.assertEqual(res.get_json(), {"status": "ok"})

    def test_catalogue_contains_4_suppliers_and_4_products(self):
        res = self.client.get("/catalogue")
        self.assertEqual(res.status_code, 200)
        body = res.get_json()
        self.assertEqual(body["version"], backend_app.CATALOGUE_VERSION)
        self.assertEqual(len(body["suppliers"]), 4)
        self.assertEqual(len(body["products"]), 4)
        sand = next(p for p in body["products"] if p["remote_id"] == "p4")
        self.assertEqual(sand["category"], "cement")
        self.assertEqual(sand["has_delivery"], 0)

    def test_post_order_is_idempotent_on_client_ref(self):
        payload = {
            "client_ref": "local-42",
            "project_name": "Villa Boumerdès",
            "wilaya_code": 35,
            "delivery_method": "direct",
            "delivery_fee": 24000.0,
            "payment_method": "cash",
            "address": "Lot B-14",
            "total": 29000.0,
            "items": [
                {"product_remote_id": "p1", "quantity": 4, "unit_price": 1250.0}
            ],
        }
        first = self.client.post("/orders", json=payload)
        self.assertEqual(first.status_code, 201)
        first_json = first.get_json()
        self.assertTrue(first_json["ok"])
        remote_id = first_json["remote_id"]

        second = self.client.post("/orders", json=payload)
        self.assertEqual(second.status_code, 200)
        second_json = second.get_json()
        self.assertTrue(second_json["ok"])
        self.assertEqual(second_json["remote_id"], remote_id)

        orders_res = self.client.get("/orders")
        self.assertEqual(orders_res.status_code, 200)
        self.assertEqual(len(orders_res.get_json()["orders"]), 1)

    def test_post_order_validation_rejects_invalid_bodies(self):
        base = {
            "client_ref": "local-99",
            "project_name": "Villa",
            "wilaya_code": 35,
            "delivery_method": "direct",
            "delivery_fee": 24000.0,
            "payment_method": None,
            "address": None,
            "total": 29000.0,
            "items": [
                {"product_remote_id": "p1", "quantity": 4, "unit_price": 1250.0}
            ],
        }

        # Empty items
        bad_items = {**base, "items": []}
        self.assertEqual(self.client.post("/orders", json=bad_items).status_code, 400)

        # Invalid wilaya
        bad_wilaya = {**base, "wilaya_code": 70}
        self.assertEqual(self.client.post("/orders", json=bad_wilaya).status_code, 400)

        # Invalid delivery_method
        bad_method = {**base, "delivery_method": "drone"}
        self.assertEqual(self.client.post("/orders", json=bad_method).status_code, 400)

        # Mismatched total
        bad_total = {**base, "total": 99999.0}
        self.assertEqual(self.client.post("/orders", json=bad_total).status_code, 400)

    def test_optional_api_key_protects_routes_except_health(self):
        os.environ["API_KEY"] = "secret-key"
        try:
            self.assertEqual(self.client.get("/health").status_code, 200)
            self.assertEqual(self.client.get("/catalogue").status_code, 401)
            self.assertEqual(
                self.client.get(
                    "/catalogue", headers={"X-API-Key": "secret-key"}
                ).status_code,
                200,
            )
        finally:
            os.environ.pop("API_KEY", None)


if __name__ == "__main__":
    unittest.main()
