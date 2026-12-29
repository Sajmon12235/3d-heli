#!/usr/bin/env python3
"""Zapisuje numer wersji i sumy kontrolne w version.json, z którego korzysta aktualizacja w aplikacji.

python3 tools/wersja.py "Co nowego"   przygotowuje nową wersję
python3 tools/wersja.py --sprawdz     sprawdza zgodność (używa tego GitHub)
"""
import hashlib, json, pathlib, re, sys

A = pathlib.Path(__file__).resolve().parent.parent / 'app/src/main/assets'
OUT = A / 'version.json'
# Tylko pliki, które różnią się od tych w APK. three.min.js jest w każdym APK, więc telefon nie musi go pobierać.
# Gdy podmienisz three.min.js, dopisz go tutaj.
FILES = ['index.html']

code, name = re.search(r"GAME=\{code:(\d+),name:'([^']+)'\}", (A / 'index.html').read_text('utf-8')).groups()
sums = {f: hashlib.sha256((A / f).read_bytes()).hexdigest() for f in FILES}
old = json.loads(OUT.read_text('utf-8')) if OUT.exists() else {}

if sys.argv[1:] == ['--sprawdz']:
    if (old.get('code'), old.get('name'), old.get('files')) != (int(code), name, sums):
        sys.exit('version.json jest nieaktualny. Uruchom: python3 tools/wersja.py "Co nowego"')
else:
    if old.get('files') not in (None, sums) and old['code'] >= int(code):
        sys.exit(f"Pliki gry się zmieniły. Podnieś numer GAME.code w index.html powyżej {old['code']}.")
    # Historia ostatnich zmian. Gra pokazuje z niej tylko wersje nowsze od zainstalowanej.
    log = [x.split(': ', 1) for x in old.get('notes', '').split('\n') if re.match(r'\d+(\.\d+)+: ', x)]
    text = ' '.join(sys.argv[1:]) or dict(log).get(name, '')
    log = [[name, text]] + [e for e in log if e[0] != name][:7]
    new = {'code': int(code), 'name': name, 'shell': old.get('shell', 1),
           'notes': '\n'.join(f'{v}: {x}' for v, x in log), 'files': sums}
    OUT.write_text(json.dumps(new, ensure_ascii=False, indent=2) + '\n', 'utf-8')
    print('Wersja', name, 'gotowa')
