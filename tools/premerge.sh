#!/usr/bin/env bash
# Quick local check before merging: every page parses, every tag is closed, every local link and #anchor exists,
# and no page loads scripts or third-party assets (the site promises no trackers). Needs only python3.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -I - site <<'PY'
import sys, pathlib, re
from html.parser import HTMLParser

VOID = {"area","base","br","col","embed","hr","img","input","link","meta","source","track","wbr",
        "path","rect","circle","line","polyline","polygon"}
root = pathlib.Path(sys.argv[1])
errors = []

class Page(HTMLParser):
    def __init__(self, name):
        super().__init__(convert_charrefs=True)
        self.name, self.stack, self.ids, self.refs = name, [], set(), []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"): self.ids.add(a["id"])
        if tag == "script": errors.append(f"{self.name}: <script> not allowed")
        for key in ("href", "src"):
            v = a.get(key)
            if v is None: continue
            if tag in ("link", "img", "iframe") and re.match(r"^(https?:)?//", v):
                errors.append(f"{self.name}: third-party asset {v}")
            self.refs.append(v)
        if tag not in VOID: self.stack.append((tag, self.getpos()[0]))
    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in VOID: self.stack.pop()
    def handle_endtag(self, tag):
        if tag in VOID: return
        if not self.stack or self.stack[-1][0] != tag:
            errors.append(f"{self.name}:{self.getpos()[0]}: unexpected </{tag}>"); return
        self.stack.pop()

pages = sorted(root.glob("*.html"))
if not (root / "index.html").exists(): errors.append("site/index.html missing")
for f in pages:
    p = Page(f.name); p.feed(f.read_text(encoding="utf-8")); p.close()
    for tag, line in p.stack: errors.append(f"{f.name}:{line}: <{tag}> not closed")
    if 'lang="' not in f.read_text(encoding="utf-8")[:200]: errors.append(f"{f.name}: missing lang")
    for ref in p.refs:
        if re.match(r"^(https?:|mailto:)", ref): continue
        path, _, frag = ref.partition("#")
        if path in ("", "./", "/"): target = root / "index.html" if path else f
        else: target = root / path.lstrip("/")
        if not target.exists(): errors.append(f"{f.name}: broken link {ref}"); continue
        if frag and target.suffix == ".html":
            t = Page(target.name); t.feed(target.read_text(encoding="utf-8"))
            if frag not in t.ids: errors.append(f"{f.name}: missing anchor {ref}")

if errors:
    print("\n".join(errors)); sys.exit(1)
print(f"premerge: {len(pages)} pages OK")
PY
