#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
EXT_DIR="$REPO_ROOT/extension"
OUTPUT_FILE="${OUTPUT_FILE:-$REPO_ROOT/gmail-auto-dark-mode.crx}"
OP_KEY_ITEM="${OP_KEY_ITEM:-CWS Verified CRX Key - gmail-auto-dark-mode}"
OP_VAULT="${OP_VAULT:-}"
CHROME_BIN="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"

if ! command -v op >/dev/null 2>&1; then
  echo "Error: 1Password CLI ('op') not found in PATH." >&2
  exit 1
fi

if [[ ! -x "$CHROME_BIN" ]]; then
  echo "Error: Chrome binary not found or not executable at: $CHROME_BIN" >&2
  exit 1
fi

TMP_KEY="$(mktemp)"
TMP_PROFILE="$(mktemp -d)"
trap 'rm -rf "$TMP_KEY" "$TMP_PROFILE"' EXIT
chmod 600 "$TMP_KEY"

op_args=(document get "$OP_KEY_ITEM" --out-file "$TMP_KEY" --force)
if [[ -n "$OP_VAULT" ]]; then
  op_args+=(--vault "$OP_VAULT")
fi

op "${op_args[@]}"

rm -f "$REPO_ROOT/extension.crx"

"$CHROME_BIN" \
  --user-data-dir="$TMP_PROFILE" \
  --pack-extension="$EXT_DIR" \
  --pack-extension-key="$TMP_KEY"

if [[ ! -f "$REPO_ROOT/extension.crx" ]]; then
  echo "Error: Chrome did not produce $REPO_ROOT/extension.crx" >&2
  exit 1
fi

mv "$REPO_ROOT/extension.crx" "$OUTPUT_FILE"
echo "Generated: $OUTPUT_FILE"
