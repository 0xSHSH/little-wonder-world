#!/usr/bin/env python3
"""Applies the child-safety platform config to the files `flutter create` generated.
Idempotent. Review the diff (git diff) after running. Real-template compatibility is UNVERIFIED:
this was written without access to a Flutter SDK."""
import pathlib, plistlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent
ok = True

man = root / 'android/app/src/main/AndroidManifest.xml'
if man.exists():
    s = man.read_text()
    if 'xmlns:tools' not in s:
        s = s.replace('<manifest ', '<manifest xmlns:tools="http://schemas.android.com/tools" ', 1)
    if 'permission.AD_ID' not in s:
        s = s.replace('<application', '<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove"/>\n    <application', 1)
    if 'screenOrientation' not in s:
        s = re.sub(r'<activity\b', '<activity android:screenOrientation="portrait"', s, count=1)
    if 'permission.INTERNET' in s:
        print('WARNING: main AndroidManifest declares INTERNET; the game must work offline, remove it.'); ok = False
    man.write_text(s)
    print('patched', man.relative_to(root))
else:
    print('MISSING', man); ok = False

plist = root / 'ios/Runner/Info.plist'
if plist.exists():
    d = plistlib.loads(plist.read_bytes())
    d['UISupportedInterfaceOrientations'] = ['UIInterfaceOrientationPortrait']
    d['UISupportedInterfaceOrientations~ipad'] = ['UIInterfaceOrientationPortrait', 'UIInterfaceOrientationPortraitUpsideDown']
    d['UIRequiresFullScreen'] = True
    for k in list(d):
        if k.endswith('UsageDescription') or k == 'NSUserTrackingUsageDescription':
            print('WARNING: remove', k); ok = False
    plist.write_bytes(plistlib.dumps(d, fmt=plistlib.FMT_XML))
    print('patched', plist.relative_to(root))
else:
    print('MISSING', plist); ok = False
sys.exit(0 if ok else 1)
