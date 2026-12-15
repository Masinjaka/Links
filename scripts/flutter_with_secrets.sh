#!/usr/bin/env bash
# Runs an `fvm flutter` command with build-time secrets pulled from Infisical.
#
#   scripts/flutter_with_secrets.sh run -d <device>
#   scripts/flutter_with_secrets.sh build ipa --release
#   INFISICAL_ENV=prod scripts/flutter_with_secrets.sh build appbundle
#
# Needs the Infisical CLI, signed in (`infisical login`) and linked to the
# project once (`infisical init`, which writes .infisical.json).
set -euo pipefail

if ! command -v infisical >/dev/null 2>&1; then
  echo "Infisical CLI not found. Install it with:" >&2
  echo "  brew install infisical/get-cli/infisical" >&2
  exit 1
fi

cd "$(dirname "$0")/.."

exec infisical run --env="${INFISICAL_ENV:-dev}" --silent -- bash -c '
  set -euo pipefail
  : "${GEMINI_API_KEY:?GEMINI_API_KEY is missing from Infisical}"
  exec bash scripts/flutter_with_defines.sh "$@"
' flutter-with-secrets "$@"
