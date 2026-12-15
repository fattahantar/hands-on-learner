#!/usr/bin/env python3
"""Build ui/content.json from the learning repository's Markdown files.

Only these files are included, so the dashboard never exposes anything else:
  README.md, docs/*.md, infra/README.md, examples/*/README.md, tests/README.md
Optional ui/services.json lists local endpoints to show in the Services panel.
"""
import json
import re
from pathlib import Path

UI_DIR = Path(__file__).resolve().parent
ROOT = UI_DIR.parent


def title_of(text: str, fallback: str) -> str:
    match = re.search(r"^#\s+(.+)$", text, re.MULTILINE)
    return match.group(1).strip() if match else fallback


def page(path: Path, group: str) -> dict:
    text = path.read_text(encoding="utf-8")
    rel = path.relative_to(ROOT).as_posix()
    return {"path": rel, "group": group, "title": title_of(text, rel), "markdown": text}


def main() -> None:
    pages = []
    candidates = [(ROOT / "README.md", "Start here")]
    candidates += [(p, "Docs") for p in sorted((ROOT / "docs").glob("*.md"))]
    candidates += [(ROOT / "infra" / "README.md", "Environment")]
    candidates += [(p, "Labs") for p in sorted(ROOT.glob("examples/*/README.md"))]
    candidates += [(ROOT / "tests" / "README.md", "Tests")]

    for path, group in candidates:
        if path.is_file():
            pages.append(page(path, group))

    services = []
    services_file = UI_DIR / "services.json"
    if services_file.is_file():
        services = json.loads(services_file.read_text(encoding="utf-8"))

    out = UI_DIR / "content.json"
    out.write_text(json.dumps({"pages": pages, "services": services}, indent=2), encoding="utf-8")
    print(f"Wrote {out} with {len(pages)} pages and {len(services)} services.")


if __name__ == "__main__":
    main()
