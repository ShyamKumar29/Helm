#!/bin/sh
# Only /tmp is writable at runtime on Vercel, so run Postgres on a copy of the seeded data.
set -e
cp -r /seed/pg /tmp/pg && chmod 700 /tmp/pg
pg_ctl -D /tmp/pg -l /tmp/pg.log -o "-k /tmp -c listen_addresses='' -c fsync=off" -w start >/dev/null
export API_SELF_BASE_URL="http://127.0.0.1:$PORT/api"
export HELM_API_BASE_URL="$API_SELF_BASE_URL"
exec uvicorn api.main:app --host 0.0.0.0 --port "$PORT"
