# BinaMarket Partial Backend (Sprint 1)

Lightweight Flask API serving the material catalogue and receiving placed orders.

> **Note:** Storage is currently **in-memory** (`ORDERS`, `CLIENT_REF_TO_REMOTE_ID`) and resets on server restart.
> `TODO`: Replace in-memory storage with PostgreSQL before final submission.

## Run Locally

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate
# Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

The server binds to `0.0.0.0` on `PORT` (defaults to `5000`).

### Optional API Key
Set `API_KEY` in the environment to require `X-API-Key` on all routes except `/` and `/health`. If `API_KEY` is unset/empty, auth is disabled.

## Deploy on Render

1. Push `backend/` to your Git repository.
2. Create a new **Web Service** on Render pointing to the `backend` root directory.
3. **Build Command:** `pip install -r requirements.txt`
4. **Start Command:** `gunicorn app:app` (also defined in `Procfile`).
5. Optional: add environment variable `API_KEY`.

### Wake the server before a demo
Open `/health` once (free tier sleeps ~50 s).

## Endpoints & Sample `curl` Commands

- `GET /` and `GET /health`
  ```bash
  curl http://127.0.0.1:5000/health
  ```
- `GET /catalogue`
  ```bash
  curl http://127.0.0.1:5000/catalogue
  ```
- `POST /orders`
  ```bash
  curl -X POST http://127.0.0.1:5000/orders \
    -H "Content-Type: application/json" \
    -d '{"client_ref":"local-1","project_name":"Villa Boumerdès","wilaya_code":35,"delivery_method":"direct","delivery_fee":24000,"payment_method":"cash","address":"Lot B-14","total":29000,"items":[{"product_remote_id":"p1","quantity":4,"unit_price":1250}]}'
  ```
- `GET /orders`
  ```bash
  curl http://127.0.0.1:5000/orders
  ```
