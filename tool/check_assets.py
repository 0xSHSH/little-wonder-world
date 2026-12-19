#!/usr/bin/env python3
"""Lists every audio file the game can use, which are installed under assets/audio/, and writes
docs/VOICE_SCRIPT.md (the exact lines to record). Missing files are NOT errors: the game falls back
to generated sounds + on-screen captions. Run: python3 tool/check_assets.py"""
import re, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
content = (root/'lib/logic/content.dart').read_text()
en = (root/'lib/localization/strings_en.dart').read_text()
syn = (root/'lib/audio/synth.dart').read_text()
S = dict(re.findall(r"'([A-Za-z0-9_]+)':\s*'((?:[^'\\]|\\.)*)'", en))
animals = re.findall(r"AnimalInfo\('(\w+)', ArtId\.\w+(?:, likes: '(\w+)')?\)", content)
items = re.findall(r"ColorItem\('(\w+)', ArtId\.\w+, '(\w+)'\)", content)
shapes = re.findall(r"ShapeInfo\('(\w+)'", content)
sfx = re.findall(r"'(\w+)'", re.search(r'sfxNames = \[(.*?)\]', syn, re.S).group(1))
notes = [int(x) for x in re.search(r'pentatonic = <int>\[(.*?)\]', content).group(1).split(',')]
chars = ['milo','luna','pip','bobo']; moods = ['neutral','happy','surprised']
def T(tk, **a):
    t = S[tk]
    for k, v in a.items(): t = t.replace('{%s}' % k, S[v])
    return t
voice = []
for a, likes in animals:
    voice += [(f'find_{a}', T('findPrompt', a=f'animal_{a}')), (f'yes_{a}', T('yesAnimal', a=f'animal_{a}'))]
for i, c in items:
    voice += [(f'color_{i}', T('colorPrompt', item=f'item_{i}', color=f'color_{c}')), (f'coloryes_{i}', T('colorYes', item=f'item_{i}', color=f'color_{c}'))]
for s in shapes:
    voice += [(f'shape_{s}', T('shapePrompt', shape=f'shape_{s}')), (f'shapeyes_{s}', T('shapeYes', shape=f'shape_{s}'))]
for n in range(1, 11):
    voice += [(f'num_{n}', S[f'num_{n}'].capitalize()), (f'countdone_{n}', T('countDone', n=f'num_{n}'))]
for a, likes in animals:
    if likes: voice += [(f'feed_{a}', T('feedPrompt', animal=f'animal_{a}')), (f'feedyes_{a}_{likes}', T('feedYes', animal=f'animal_{a}', food=f'food_{likes}'))]
for k, tk in [('feed_no','feedNo'),('great','great'),('wow','wow'),('try_another','tryAnother'),('memory','memoryPrompt'),('memory_match','memoryMatch'),('build','buildPrompt'),('build_done','buildDone'),('music','musicPrompt'),('session_done','sessionDone')]:
    voice.append((k, S[tk]))
A = root/'assets/audio'
rows = [('voice/en/%s.mp3' % k, t) for k, t in voice]
extra = [('sfx/%s.mp3' % n, 'sound effect') for n in sfx] + [('notes/%d.mp3' % m, 'piano-like note') for m in notes] \
      + [('char/%s_%s.mp3' % (c, m), 'wordless character voice') for c in chars for m in moods] + [('music/theme.mp3', 'background loop (optional)')]
have = lambda p: (A/p).exists()
print(f'voice lines: {len(rows)} ({sum(have(p) for p,_ in rows)} installed) | sfx/notes/characters/music: {len(extra)} ({sum(have(p) for p,_ in extra)} installed)')
md = ['# Voice script (English)', '', 'Record each line as a short, warm, calm clip. Save as MP3 at the path shown (assets/audio/...). Missing files are fine: the game shows the caption and plays a soft sound instead.', '',
      '| File | Say | Installed |', '|---|---|---|'] + [f'| `{p}` | {t} | {"yes" if have(p) else "no"} |' for p, t in rows]
md += ['', '## Optional sound files (the game generates these itself when absent)', '', '| File | Purpose | Installed |', '|---|---|---|'] + [f'| `{p}` | {t} | {"yes" if have(p) else "no"} |' for p, t in extra]
(root/'docs/VOICE_SCRIPT.md').write_text('\n'.join(md) + '\n')
