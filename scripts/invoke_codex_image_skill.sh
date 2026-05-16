#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <request-file> [workdir]" >&2
  exit 2
fi

REQUEST_FILE="$1"
WORKDIR="${2:-$(pwd)}"

if [[ ! -f "$REQUEST_FILE" ]]; then
  echo "Request file not found: $REQUEST_FILE" >&2
  exit 2
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
REQUEST_TEXT="$(cat "$REQUEST_FILE")"

PROMPT="Use \$chatgpt-web-image at ${SKILL_DIR} to complete this image-generation request.

Rules:
- Use ChatGPT web image generation, not image APIs, unless the request explicitly opts into an API.
- If the request does not specify style or quality, default to professional advanced image quality.
- Preserve output paths, manifests, and QA/provenance records requested below.

Request:
${REQUEST_TEXT}"

exec codex exec \
  -m gpt-5.5 \
  -c 'model_reasoning_effort="xhigh"' \
  -C "$WORKDIR" \
  --skip-git-repo-check \
  "$PROMPT"
