#!/bin/bash
set -e

# Refresh src/data/*.ts from the live API before building, so a deploy never ships
# a stale hero/ability/item list. SKIP_STATIC=1 skips it (offline, or deploying a
# known-good tree without picking up whatever the API says right now).
if [ "${SKIP_STATIC:-0}" != "1" ]; then
    # WINDRUN_UA gets past Cloudflare. It is deliberately not in the repo.
    ENV_FILE="${WINDRUN_ENV_FILE:-$HOME/.windrun-deploy.env}"
    [ -f "${ENV_FILE}" ] && . "${ENV_FILE}"
    if [ -z "${WINDRUN_UA:-}" ]; then
        echo "error: WINDRUN_UA not set (looked in ${ENV_FILE})" >&2
        echo "       set it there, or re-run with SKIP_STATIC=1" >&2
        exit 1
    fi
    export WINDRUN_UA
    npm run update-static
    if ! git diff --quiet -- src/data; then
        echo
        echo "WARNING: static data changed and is not committed:"
        git diff --stat -- src/data
        echo
    fi
fi

npm run build
scp -r dist connect.datdota.com:/var/www/windrun/
