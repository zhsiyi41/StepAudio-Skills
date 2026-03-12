#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT_PATH="$REPO_ROOT/skills/step-tts/scripts/tts.sh"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "[test] speak rejects missing output"
if bash "$SCRIPT_PATH" speak \
  -t "hello" \
  --model step-tts-mini \
  --voice cixingnansheng \
  >"$TMP_DIR/missing-output.stdout" 2>"$TMP_DIR/missing-output.stderr"; then
  echo "Expected missing output validation to fail." >&2
  exit 1
fi
grep -q -- "--output (-o) is required" "$TMP_DIR/missing-output.stderr"

echo "[test] speak rejects mutually exclusive voice labels"
if bash "$SCRIPT_PATH" speak \
  -t "hello" \
  --model step-tts-mini \
  --voice cixingnansheng \
  --emotion 高兴 \
  --style 慢速 \
  -o "$TMP_DIR/out.mp3" \
  >"$TMP_DIR/mutually-exclusive.stdout" 2>"$TMP_DIR/mutually-exclusive.stderr"; then
  echo "Expected mutually exclusive validation to fail." >&2
  exit 1
fi
grep -q "mutually exclusive" "$TMP_DIR/mutually-exclusive.stderr"

echo "[test] speak accepts --print-media-line before API key check"
mkdir -p "$TMP_DIR/home"
if env -u STEPFUN_API_KEY -u STEP_API_KEY HOME="$TMP_DIR/home" \
  bash "$SCRIPT_PATH" speak \
    -t "hello" \
    --model step-tts-mini \
    --voice cixingnansheng \
    --print-media-line \
    -o "$TMP_DIR/out.mp3" \
    >"$TMP_DIR/print-media.stdout" 2>"$TMP_DIR/print-media.stderr"; then
  echo "Expected missing API key validation to fail." >&2
  exit 1
fi
grep -q "STEPFUN_API_KEY is not configured" "$TMP_DIR/print-media.stderr"

echo "[test] clone-voice rejects missing file id"
if bash "$SCRIPT_PATH" clone-voice \
  --model step-tts-mini \
  >"$TMP_DIR/missing-file-id.stdout" 2>"$TMP_DIR/missing-file-id.stderr"; then
  echo "Expected missing file id validation to fail." >&2
  exit 1
fi
grep -q -- "--file-id is required" "$TMP_DIR/missing-file-id.stderr"

echo "TTS validation tests passed."
