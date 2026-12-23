#!/usr/bin/env python3
"""Build ui/content.json from the learning repository's Markdown files.

Only these Markdown files are included, so the dashboard never exposes anything else:
  README.md, docs/*.md, infra/README.md, examples/*/README.md, tests/README.md
Optional ui/services.json lists local endpoints to show in the Services panel.

Files that those pages link to (for example [router-values.yaml](router-values.yaml))
are embedded as read-only text so the dashboard can show them. Only files that are
linked, have an allowed extension, are small and live inside the repository are included.
"""
import json
import re
from pathlib import Path
from urllib.parse import unquote

UI_DIR = Path(__file__).resolve().parent
ROOT = UI_DIR.parent

# Lab folders are named <level letter><two digits>_<slug>, for example B01_hello or I02_scaling.
LEVELS = {"B": "Beginner", "I": "Intermediate", "E": "Expert"}
LAB_DIR = re.compile(r"^([BIE])(\d{2})_")

# Linked files shown in the dashboard.
FILE_EXTENSIONS = {
    ".yaml", ".yml", ".sh", ".bash", ".py", ".json", ".toml", ".txt", ".conf", ".cfg", ".ini",
    ".properties", ".xml", ".sql", ".tf", ".hcl", ".js", ".ts", ".go", ".java", ".example",
}
MAX_FILE_BYTES = 100_000
SKIP_DIRS = {".git", ".venv", "vendor", "node_modules", "ui"}
FENCE = re.compile(r"^(```|~~~).*?^\1", re.MULTILINE | re.DOTALL)
LINK = re.compile(r"\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")


def lab_order(path: Path) -> tuple:
    """Sort Beginner labs first, then Intermediate, then Expert, each by number."""
    match = LAB_DIR.match(path.parent.name)
    if not match:
        return (3, 0, path.parent.name)
    return ("BIE".index(match.group(1)), int(match.group(2)), path.parent.name)


def title_of(text: str, fallback: str) -> str:
    match = re.search(r"^#\s+(.+)$", text, re.MULTILINE)
    return match.group(1).strip() if match else fallback


def page(path: Path, group: str) -> dict:
    text = path.read_text(encoding="utf-8")
    rel = path.relative_to(ROOT).as_posix()
    entry = {"path": rel, "group": group, "title": title_of(text, rel), "markdown": text}
    if group == "Labs":
        match = LAB_DIR.match(path.parent.name)
        if match:
            entry["level"] = LEVELS[match.group(1)]
    return entry


def linked_file(page_path: Path, target: str):
    """Return the resolved path of a linked file that may be shown, otherwise None."""
    if re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*:", target) or target.startswith(("#", "/")):
        return None
    target = unquote(target.split("#", 1)[0])
    if not target:
        return None
    root = ROOT.resolve()
    try:
        resolved = (page_path.parent / target).resolve()
        rel = resolved.relative_to(root)
    except (ValueError, OSError):
        return None
    if not resolved.is_file() or SKIP_DIRS.intersection(rel.parts[:-1]):
        return None
    name = resolved.name
    if name == ".env" or (name.startswith(".env.") and not name.endswith(".example")):
        return None  # real environment files can hold secrets
    if resolved.suffix.lower() not in FILE_EXTENSIONS:
        return None
    if resolved.stat().st_size > MAX_FILE_BYTES:
        return None
    return resolved


def linked_files(pages: list) -> list:
    found = {}
    for entry in pages:
        text = FENCE.sub("", entry["markdown"])
        for target in LINK.findall(text):
            resolved = linked_file(ROOT / entry["path"], target)
            if resolved is None:
                continue
            rel = resolved.relative_to(ROOT.resolve()).as_posix()
            if rel in found or any(p["path"] == rel for p in pages):
                continue
            try:
                found[rel] = resolved.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
    return [{"path": rel, "text": text} for rel, text in sorted(found.items())]


def main() -> None:
    pages = []
    candidates = [(ROOT / "README.md", "Start here")]
    candidates += [(p, "Docs") for p in sorted((ROOT / "docs").glob("*.md"))]
    candidates += [(ROOT / "infra" / "README.md", "Environment")]
    candidates += [(p, "Labs") for p in sorted(ROOT.glob("examples/*/README.md"), key=lab_order)]
    candidates += [(ROOT / "tests" / "README.md", "Tests")]

    for path, group in candidates:
        if path.is_file():
            pages.append(page(path, group))

    files = linked_files(pages)

    services = []
    services_file = UI_DIR / "services.json"
    if services_file.is_file():
        services = json.loads(services_file.read_text(encoding="utf-8"))

    out = UI_DIR / "content.json"
    out.write_text(json.dumps({"pages": pages, "files": files, "services": services}, indent=2), encoding="utf-8")
    print(f"Wrote {out} with {len(pages)} pages, {len(files)} linked files and {len(services)} services.")


if __name__ == "__main__":
    main()
