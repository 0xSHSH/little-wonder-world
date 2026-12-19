#!/usr/bin/env python3
"""Static audit (no Dart SDK needed): import resolution, missing-import detection for project symbols,
bracket balance, localization keys used in code, emoji in UI code, risky num/int clamp use.
This is a lint, NOT a compiler. Run `flutter analyze` and `flutter test` for the real checks."""
import re, sys, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
lib = root / 'lib'; test = root / 'test'
files = sorted(list(lib.rglob('*.dart')) + list(test.rglob('*.dart')))
problems = []
def strip(src):
    out=[]; i=0; n=len(src)
    while i<n:
        c=src[i]
        if src.startswith('//',i):
            while i<n and src[i]!='\n': i+=1
        elif src.startswith('/*',i):
            j=src.find('*/',i+2); i = n if j<0 else j+2
        elif c in '\'"':
            q=c; triple = src.startswith(q*3,i)
            if triple: end=q*3; i+=3
            else: end=q; i+=1
            while i<n and not src.startswith(end,i):
                if src[i]=='\\': i+=1
                i+=1
            i+=len(end); out.append('""')
        else:
            out.append(c); i+=1
    return ''.join(out)
defs={}
pat = re.compile(r'^(?:abstract\s+|final\s+|base\s+|mixin\s+)*(?:class|enum|mixin|typedef|extension)\s+([A-Za-z_]\w*)|^(?:const\s+|final\s+)?(?:[A-Za-z_<>?, ]+\s+)?([a-z_]\w*)\s*(?:=|\()', re.M)
for f in lib.rglob('*.dart'):
    src = strip(f.read_text())
    for m in re.finditer(r'^(?:abstract\s+)?(?:class|enum|mixin|typedef)\s+([A-Za-z]\w*)', src, re.M):
        defs.setdefault(m.group(1), f)
    for m in re.finditer(r'^(?:const|final)\s+(?:[\w<>?, ]+?\s+)?([a-z]\w*)\s*=', src, re.M):
        defs.setdefault(m.group(1), f)
    for m in re.finditer(r'^(?:[A-Z][\w<>?, ]*|void|bool|int|double|String)\s+([a-z]\w*)\s*\(', src, re.M):
        defs.setdefault(m.group(1), f)
def resolve(f, imp):
    if imp.startswith('package:little_wonder_world/'): return lib / imp.split('/',1)[1]
    if imp.startswith(('package:','dart:')): return None
    return (f.parent / imp).resolve()
for f in files:
    raw = f.read_text(); src = strip(raw)
    imps = re.findall(r"^import\s+'([^']+)'", raw, re.M)
    resolved=set()
    for i in imps:
        r = resolve(f,i)
        if r is None: continue
        if not r.exists(): problems.append(f'{f.relative_to(root)}: import not found: {i}')
        else: resolved.add(r.resolve())
    # bracket balance
    stack=[]; pairs={')':'(',']':'[','}':'{'}
    for ch in src:
        if ch in '([{': stack.append(ch)
        elif ch in ')]}':
            if not stack or stack.pop()!=pairs[ch]: problems.append(f'{f.relative_to(root)}: unbalanced {ch}'); break
    else:
        if stack: problems.append(f'{f.relative_to(root)}: unclosed {stack[-1]}')
    # missing imports of project symbols
    if f.is_relative_to(lib) or f.is_relative_to(test):
        own = {k for k,v in defs.items() if v.resolve()==f.resolve()}
        for sym, dfile in defs.items():
            if sym in own or dfile.resolve() in resolved: continue
            if len(sym)<4 or sym=='main': continue
            if re.search(r'(?<![\w.$\'])'+re.escape(sym)+r'(?![\w])', src):
                # ignore common false positives (named params / fields with same name)
                if re.match(r'^[a-z]', sym) and not re.search(r'(?<![\w.])'+re.escape(sym)+r'\s*\(', src): continue
                problems.append(f'{f.relative_to(root)}: uses {sym} (defined in {dfile.relative_to(root)}) without importing it')
    # risky clamp
    for ln,line in enumerate(raw.splitlines(),1):
        if '.clamp(' in line and '.round()' not in line and not re.search(r'\.clamp\([^)]*\)\.(toInt|toDouble)\(\)', line):
            problems.append(f'{f.relative_to(root)}:{ln}: clamp() returns num; add toInt()/toDouble() if assigned to int/double: {line.strip()[:70]}')
# every enum value must be handled by exhaustive switches
art=(lib/'art/art.dart').read_text()
ids=re.search(r'enum ArtId \{(.*?)\}',art,re.S).group(1)
ids=[x.strip() for x in re.sub(r'\s+',' ',ids).split(',') if x.strip()]
for i in ids:
    if f'case ArtId.{i}: {{' not in art: problems.append(f'art.dart: no drawing case for ArtId.{i}')
# localization keys used in code
en = (lib/'localization/strings_en.dart').read_text()
keys = set(re.findall(r"'([A-Za-z0-9_]+)'\s*:", en))
for f in lib.rglob('*.dart'):
    if f.name=='strings_en.dart': continue
    for m in re.finditer(r"\bs\('([A-Za-z0-9_]+)'|Strings\.t\([^,]+,\s*'([A-Za-z0-9_]+)'", f.read_text()):
        k = m.group(1) or m.group(2)
        if k not in keys: problems.append(f'{f.relative_to(root)}: missing localization key {k}')
# emoji in code
emo = re.compile('[\U0001F300-\U0001FAFF\u2600-\u27BF]')
for f in lib.rglob('*.dart'):
    for ln,line in enumerate(f.read_text().splitlines(),1):
        if emo.search(line): problems.append(f'{f.relative_to(root)}:{ln}: emoji in source (UI must not depend on emoji)')
print(f'{len(files)} files checked, {len(problems)} problem(s)')
for p in problems: print(' -', p)
sys.exit(1 if problems else 0)
