#!/usr/bin/env bash
# Runs an `fvm flutter` command with build-time secrets pulled from Infisical.
#
#   scripts/flutter_with_secrets.sh run -d <device>
#   scripts/flutter_with_secrets.sh build ipa --release
#   INFISICAL_ENV=prod scripts/flutter_with_secrets.sh build appbundle
#
# Needs the Infisical CLI, signed in (`infisical login`) and linked to the
# project once (`infisical init`, which writes .infisical.json).
# GEMINI_API_KEY is read from Infisical; the Appwrite values fall back to the
# public project defaults when Infisical does not define them.
set -euo pipefail

if ! command -v infisical >/dev/null 2>&1; then
  echo "Infisical CLI not found. Install it with:" >&2
  echo "  brew install infisical/get-cli/infisical" >&2
  exit 1
fi

cd "$(dirname "$0")/.."

# The defines go through a private temp file instead of the command line,
# so the key does not show up in process listings or shell history.
exec infisical run --env="${INFISICAL_ENV:-dev}" --silent -- bash -c '
  set -euo pipefail
  : "${GEMINI_API_KEY:?GEMINI_API_KEY is missing from Infisical}"
  umask 077
  defines="$(mktemp -t flutter-defines).json"
  trap "rm -f \"$defines\"" EXIT
  python3 -c "import json, os, sys; json.dump({
    \"GEMINI_API_KEY\": os.environ[\"GEMINI_API_KEY\"],
    \"APPWRITE_URL\": os.environ.get(\"APPWRITE_URL\", \"https://fra.cloud.appwrite.io/v1\"),
    \"APPWRITE_PROJECT_ID\": os.environ.get(\"APPWRITE_PROJECT_ID\", \"6b10448c000435bfc01e\"),
    \"APPWRITE_DB_ID\": os.environ.get(\"APPWRITE_DB_ID\", \"6b1048b80005928fe0de\"),
  }, open(sys.argv[1], \"w\"))" "$defines"
  fvm flutter "$@" --dart-define-from-file="$defines"
' flutter-with-secrets "$@"
