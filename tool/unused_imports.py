#!/usr/bin/env python3
import re, pathlib
root = pathlib.Path(__file__).resolve().parent.parent; lib = root/'lib'
defs = {}
for f in lib.rglob('*.dart'):
    for m in re.finditer(r'^(?:abstract\s+)?(?:class|enum|mixin|typedef|extension)\s+([A-Za-z]\w*)|^(?:const|final)\s+(?:[\w<>?, ]+?\s+)?([a-z]\w*)\s*=|^[A-Z][\w<>?, ]*\s+([a-z]\w*)\(|^(?:void|bool|int|double|String)\s+([a-z]\w*)\(', f.read_text(), re.M):
        for g in m.groups():
            if g: defs.setdefault(f.resolve(), set()).add(g)
for f in sorted(list(lib.rglob('*.dart'))+list((root/'test').rglob('*.dart'))):
    raw = f.read_text()
    for imp in re.findall(r"^import\s+'((?:\.\./|\./|package:little_wonder_world/)[^']+)'(?!\s+show)", raw, re.M):
        t = (lib/imp.split('/',1)[1]) if imp.startswith('package:') else (f.parent/imp)
        t = t.resolve()
        body = re.sub(r"^import.*$", '', raw, flags=re.M)
        if not any(re.search(r'\b'+re.escape(n)+r'\b', body) for n in defs.get(t, ())):
            print(f'{f.relative_to(root)}: unused import {imp}')
