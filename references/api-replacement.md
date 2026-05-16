# Replacing Image API Generation

Use this guide when a repository has an image-generation API call but should default to ChatGPT web image generation or local Codex CLI delegation.

## What To Replace

Replace only the fresh bitmap generation boundary, such as:

- `client.images.generate(...)`
- `openai.images.generate(...)`
- requests to `gpt-image-*`, `dall-e-*`, or image-playground endpoints;
- code that writes a prompt and expects a generated PNG/JPEG back.

Keep upstream and downstream stages that add value:

- PDF parsing, OCR, figure extraction, table extraction;
- source-backed prompt/spec construction;
- layout engines, PPTX/HTML/SVG rendering, deterministic charts;
- local QA, resizing, cropping, archiving, and manifest generation.

Do not replace deterministic charts, exact text figures, or source-data plots with a bitmap generator. Render those locally.

## Adapter Shape

Prefer an explicit file boundary:

```text
run_dir/
  prompts/<image-id>.txt
  images/<image-id>.png
  images/<image-id>.json
```

Existing code should write prompt files and then call one of these routes:

```bash
osascript -l JavaScript <skill>/scripts/chatgpt_web_image_batch.jxa <run-dir> <image-id>
```

or delegate to Codex CLI:

```bash
<skill>/scripts/invoke_codex_image_skill.sh <request-file> <repo-or-case-workdir>
```

The adapter should return the expected local image path after verifying the file exists and has metadata. If the generation fails preflight, surface a clear error instead of silently falling back to an API.

## Default Policy To Encode In Repos

- Default provider for fresh generated bitmap assets: `chatgpt_web`.
- API image provider: disabled unless the user explicitly opts in.
- Required model state: ChatGPT web `Pro` with `进阶` / `进阶专业`.
- Output manifest: required for accepted assets.
- Invalid attempts: recorded and excluded from final source paths.

## Minimal Python Boundary Example

```python
from pathlib import Path
import json
import subprocess

def generate_with_chatgpt_web(skill_dir: Path, run_dir: Path, image_id: str, prompt: str) -> Path:
    prompt_dir = run_dir / "prompts"
    image_dir = run_dir / "images"
    prompt_dir.mkdir(parents=True, exist_ok=True)
    image_dir.mkdir(parents=True, exist_ok=True)
    (prompt_dir / f"{image_id}.txt").write_text(prompt, encoding="utf-8")

    subprocess.run(
        [
            "osascript",
            "-l",
            "JavaScript",
            str(skill_dir / "scripts" / "chatgpt_web_image_batch.jxa"),
            str(run_dir),
            image_id,
        ],
        check=True,
    )

    out = image_dir / f"{image_id}.png"
    meta = image_dir / f"{image_id}.json"
    if not out.exists() or not meta.exists():
        raise RuntimeError(f"ChatGPT web generation did not produce {out} and {meta}")
    json.loads(meta.read_text(encoding="utf-8"))
    return out
```

For server-side or CI paths without the user's Chrome session, do not pretend this workflow is available. Queue a local Codex CLI/browser task or require an explicit API-provider override.
