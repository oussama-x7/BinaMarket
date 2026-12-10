import os
from functools import wraps
from flask import Flask, jsonify, request

app = Flask(__name__)

# NOTE: All data below is stored in memory and resets on server restart.
# TODO: Replace in-memory storage with PostgreSQL before final submission.

CATALOGUE_VERSION = 9

SUPPLIERS = [
    {
        "remote_id": "sup-1",
        "name": "Matériaux Mitidja & Fils",
        "wilaya_code": 9,
        "phone": None,
        "rating": None,
        "is_verified": 1,
    },
    {
        "remote_id": "sup-2",
        "name": " Centrale Boumerdès",
        "wilaya_code": 35,
        "phone": None,
        "rating": None,
        "is_verified": 1,
    },
    {
        "remote_id": "sup-3",
        "name": "Comptoir Métallurgique El-Harrach",
        "wilaya_code": 16,
        "phone": None,
        "rating": None,
        "is_verified": 1,
    },
    {
        "remote_id": "sup-4",
        "name": "Carrières du Sahel",
        "wilaya_code": 42,
        "phone": None,
        "rating": None,
        "is_verified": 1,
    },
]

PRODUCTS = [
    {
        "remote_id": "p1",
        "supplier_remote_id": "sup-1",
        "name": "CPJ 42.5 Cement – Chlef",
        "category": "cement",
        "unit": "bag",
        "price": 2000.0,
        "stock": 4000,
        "image_url": None,
        "spec_badge": "50 kg",
        "norm_badge": "NA Norm",
        "updated_label": "Updated 2 days ago",
        "delivery_label": "Delivery available",
        "has_delivery": 1,
    },
    {
        "remote_id": "p7",
        "supplier_remote_id": "sup-1",
        "name": "CPJ 50.2 Cement – Mila",
        "category": "cement",
        "unit": "bag",
        "price": 1200.0,
        "stock": 423,
        "image_url": None,
        "spec_badge": "50 kg",
        "norm_badge": "NA Norm",
        "updated_label": "Updated 2 min ago",
        "delivery_label": "Delivery unavailable",
        "has_delivery":0,
    },
    {
        "remote_id": "p2",
        "supplier_remote_id": "sup-2",
        "name": "Red Clay Bricks (8 holes)",
        "category": "bricks",
        "unit": "pc",
        "price": 75.0,
        "stock": 8000,
        "image_url": None,
        "spec_badge": "20x10x6.5",
        "norm_badge": "Boumerdès",
        "updated_label": "Updated yesterday",
        "delivery_label": "Delivery available",
        "has_delivery": 1,
    },
    {
        "remote_id": "p3",
        "supplier_remote_id": "sup-3",
        "name": "FeE500 HA Steel Rebar (12m)",
        "category": "steel",
        "unit": "tonne",
        "price": 90000.0,
        "stock": 100,
        "image_url": None,
        "spec_badge": "Ø12mm",
        "norm_badge": "TOSYALI",
        "updated_label": "Updated 1h ago",
        "delivery_label": "Delivery available",
        "has_delivery": 1,
    },
    {
        "remote_id": "p4",
        "supplier_remote_id": "sup-4",
        "name": "Washed River Sand 0/4",
        "category": "cement",
        "unit": "m³",
        "price": 2800.0,
        "stock": 200,
        "image_url": None,
        "spec_badge": "0/4 washed",
        "norm_badge": "Quarry",
        "updated_label": "Updated 3 currently",
        "delivery_label": "Site pickup only",
        "has_delivery": 1,
    },
]

ORDERS = []
CLIENT_REF_TO_REMOTE_ID = {}


def require_api_key(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        expected_key = os.environ.get("API_KEY", "").strip()
        if expected_key:
            provided_key = request.headers.get("X-API-Key", "")
            if provided_key != expected_key:
                return jsonify({"ok": False, "error": "Unauthorized"}), 401
        return fn(*args, **kwargs)

    return wrapper


@app.get("/")
@app.get("/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.get("/catalogue")
@require_api_key
def get_catalogue():
    return (
        jsonify(
            {
                "version": CATALOGUE_VERSION,
                "suppliers": SUPPLIERS,
                "products": PRODUCTS,
            }
        ),
        200,
    )


@app.post("/orders")
@require_api_key
def create_order():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"ok": False, "error": "Invalid JSON body"}), 400

    client_ref = data.get("client_ref")
    if client_ref is not None:
        if not isinstance(client_ref, str) or not client_ref.strip():
            return jsonify({"ok": False, "error": "client_ref must be a non-empty string"}), 400
        client_ref = client_ref.strip()
        if client_ref in CLIENT_REF_TO_REMOTE_ID:
            return (
                jsonify(
                    {
                        "ok": True,
                        "remote_id": CLIENT_REF_TO_REMOTE_ID[client_ref],
                    }
                ),
                200,
            )

    project_name = data.get("project_name")
    if not isinstance(project_name, str) or not project_name.strip():
        return jsonify({"ok": False, "error": "project_name is required"}), 400

    wilaya_code = data.get("wilaya_code")
    if (
        isinstance(wilaya_code, bool)
        or not isinstance(wilaya_code, int)
        or wilaya_code < 1
        or wilaya_code > 69
    ):
        return jsonify({"ok": False, "error": "wilaya_code must be an integer between 1 and 69"}), 400

    delivery_method = data.get("delivery_method")
    if delivery_method not in ("direct", "pickup"):
        return jsonify({"ok": False, "error": "delivery_method must be 'direct' or 'pickup'"}), 400

    delivery_fee = data.get("delivery_fee", 0.0)
    if isinstance(delivery_fee, bool) or not isinstance(delivery_fee, (int, float)) or delivery_fee < 0:
        return jsonify({"ok": False, "error": "delivery_fee must be a non-negative number"}), 400

    payment_method = data.get("payment_method")
    if payment_method is not None and payment_method not in ("edahabia", "cib", "cash"):
        return jsonify({"ok": False, "error": "Invalid payment_method"}), 400

    address = data.get("address")
    if address is not None and not isinstance(address, str):
        return jsonify({"ok": False, "error": "address must be a string or null"}), 400

    items = data.get("items")
    if not isinstance(items, list) or len(items) == 0:
        return jsonify({"ok": False, "error": "items must be a non-empty list"}), 400

    items_sum = 0.0
    for idx, item in enumerate(items):
        if not isinstance(item, dict):
            return jsonify({"ok": False, "error": f"items[{idx}] must be an object"}), 400
        product_remote_id = item.get("product_remote_id")
        if not isinstance(product_remote_id, str) or not product_remote_id.strip():
            return jsonify({"ok": False, "error": f"items[{idx}].product_remote_id is required"}), 400
        quantity = item.get("quantity")
        if isinstance(quantity, bool) or not isinstance(quantity, (int, float)) or quantity <= 0:
            return jsonify({"ok": False, "error": f"items[{idx}].quantity must be > 0"}), 400
        unit_price = item.get("unit_price")
        if isinstance(unit_price, bool) or not isinstance(unit_price, (int, float)) or unit_price < 0:
            return jsonify({"ok": False, "error": f"items[{idx}].unit_price must be >= 0"}), 400
        items_sum += float(quantity) * float(unit_price)

    total = data.get("total")
    if isinstance(total, bool) or not isinstance(total, (int, float)):
        return jsonify({"ok": False, "error": "total must be a number"}), 400

    expected_total = items_sum + float(delivery_fee)
    if abs(float(total) - expected_total) > 0.01:
        return (
            jsonify(
                {
                    "ok": False,
                    "error": f"total ({total}) does not match items + delivery_fee ({expected_total})",
                }
            ),
            400,
        )

    remote_id = f"ord-{len(ORDERS) + 1}"
    order_record = {
        "remote_id": remote_id,
        "client_ref": client_ref,
        "project_name": project_name.strip(),
        "wilaya_code": wilaya_code,
        "delivery_method": delivery_method,
        "delivery_fee": float(delivery_fee),
        "payment_method": payment_method,
        "address": address,
        "total": float(total),
        "items": items,
    }
    ORDERS.append(order_record)
    if client_ref is not None:
        CLIENT_REF_TO_REMOTE_ID[client_ref] = remote_id

    return jsonify({"ok": True, "remote_id": remote_id}), 201


@app.get("/orders")
@require_api_key
def get_orders():
    return jsonify({"orders": ORDERS}), 200


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "5000"))
    app.run(host="0.0.0.0", port=port)
