#!/usr/bin/env bash
set -euo pipefail

OPTIONS="/data/options.json"

if [ -f "$OPTIONS" ] && [ -n "${SUPERVISOR_TOKEN:-}" ]; then
    echo "[run.sh] Add-on mode — reading options"
    eval "$(python -c "
import json, shlex
opts = json.load(open('$OPTIONS'))
mapping = {
    'admin_username': 'ADMIN_USERNAME',
    'admin_password': 'ADMIN_PASSWORD',
    'app_name': 'APP_NAME',
    'contact_message': 'CONTACT_MESSAGE',
    'brand_bg': 'BRAND_BG',
    'brand_primary': 'BRAND_PRIMARY',
    'brand_secondary': 'BRAND_SECONDARY',
    'brand_accent': 'BRAND_ACCENT',
    'brand_surface': 'BRAND_SURFACE',
    'brand_text': 'BRAND_TEXT',
    'brand_dark_bg': 'BRAND_DARK_BG',
    'brand_dark_surface': 'BRAND_DARK_SURFACE',
    'brand_dark_text': 'BRAND_DARK_TEXT',
    'guest_url': 'GUEST_URL',
    'timezone': 'TIMEZONE',
    'local_network_cidrs': 'LOCAL_NETWORK_CIDRS',
    'trusted_proxies': 'TRUSTED_PROXIES',
    'api_enabled': 'API_ENABLED',
    'api_token': 'API_TOKEN',
}
for key, env in mapping.items():
    val = opts.get(key, '')
    if val:
        print(f'export {env}={shlex.quote(str(val))}')
")"

    export HA_BASE_URL="http://supervisor/core"
    export HA_TOKEN="${SUPERVISOR_TOKEN}"
    export DB_PATH="/data/db.sqlite"
else
    echo "[run.sh] Standalone mode — using environment variables"
fi

# Uvicorn logs the full request URL, including guest slugs and access codes.
# HomePass records guest activity separately in the database.
UVICORN_ARGS=(main:app --host 0.0.0.0 --port "${PORT:-5880}" --workers 1 --no-access-log)
if [ -n "${SUPERVISOR_TOKEN:-}" ]; then
    # Ingress is recognised by the socket peer being the Supervisor, so uvicorn
    # must not rewrite the peer from X-Forwarded-For (it would for a loopback
    # connection). app/client_ip.py reads that header itself.
    UVICORN_ARGS+=(--no-proxy-headers)
fi
exec python -m uvicorn "${UVICORN_ARGS[@]}"
