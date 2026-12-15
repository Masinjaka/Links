#!/usr/bin/env bash
set -euo pipefail

flutter_command=(fvm flutter)
if [[ "${1:-}" == "--system-flutter" ]]; then
  flutter_command=(flutter)
  shift
fi

cd "$(dirname "$0")/.."
umask 077
defines_dir="$(mktemp -d "${TMPDIR:-/tmp}/rohy-defines.XXXXXX")"
trap 'rm -f "$defines_dir/defines.json"; rmdir "$defines_dir"' EXIT
defines="$defines_dir/defines.json"

python3 - "$defines" <<'PY'
import json
import os
import sys

defines = {
    "APPWRITE_URL": os.getenv("APPWRITE_URL") or "https://fra.cloud.appwrite.io/v1",
    "APPWRITE_PROJECT_ID": os.getenv("APPWRITE_PROJECT_ID") or "6b10448c000435bfc01e",
    "APPWRITE_DB_ID": os.getenv("APPWRITE_DB_ID") or "6b1048b80005928fe0de",
}
for name in ("APPWRITE_SYNC_TABLE_ID", "GEMINI_API_KEY", "GEMINI_MODEL"):
    if os.getenv(name):
        defines[name] = os.environ[name]

with open(sys.argv[1], "w", encoding="utf-8") as file:
    json.dump(defines, file)
PY

"${flutter_command[@]}" "$@" --dart-define-from-file="$defines"
