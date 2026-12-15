# Learning dashboard

A local, read-only viewer for this repository's Markdown, with Mermaid diagrams, copy buttons for commands, lab progress checkboxes and a live status of local services.

```bash
./ui/fetch-vendor.sh   # one time: download pinned, integrity-checked JS libraries
python3 ui/build.py    # regenerate content.json after you edit any README or doc
python3 ui/serve.py    # prints the http://127.0.0.1:<port> URL
```

## Safety notes

- The server listens on `127.0.0.1` only and serves a fixed list of files.
- Commands are copied to your clipboard. The dashboard never runs them.
- Rendered Markdown is sanitized with DOMPurify. Mermaid runs in `strict` mode.
- Progress checkboxes are stored in your browser's local storage.

## Third-party assets

Downloaded by `fetch-vendor.sh` from the npm registry with a pinned version and a SHA-512 integrity check: Mermaid (MIT), Marked (MIT), DOMPurify (MPL-2.0 or Apache-2.0).

Edit `services.json` to change which local endpoints appear at the top of the page.
