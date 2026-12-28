#!/bin/sh
# Build step of the demo image: seed the world, then run 12 days so every panel has history.
set -e
initdb -D /seed/pg -A trust >/dev/null
pg_ctl -D /seed/pg -o "-k /tmp -c listen_addresses=''" -w start >/dev/null
export API_SELF_BASE_URL=http://127.0.0.1:8000/api
uvicorn api.main:app --port 8000 --log-level warning &
python - <<'PY'
import time, httpx
c = httpx.Client(base_url="http://127.0.0.1:8000/api", timeout=120)
for _ in range(60):
    try:
        c.get("/health"); break
    except httpx.TransportError:
        time.sleep(0.5)
c.post("/sim/reset", json={}).raise_for_status()
c.post("/sim/step", json={"days": 12}).raise_for_status()
PY
kill %1 2>/dev/null || kill $!
pg_ctl -D /seed/pg -m fast -w stop >/dev/null
