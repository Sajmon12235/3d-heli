# Wypisuje wersja.json dla aktualizacji w grze: python3 narzedzia/wydanie.py gra.pck
import hashlib, json, pathlib, sys
g = pathlib.Path(__file__).resolve().parent.parent
kod, nazwa, powloka = (g / 'dane/wersja.txt').read_text().split()
opis = (g / 'narzedzia/zmiany.txt').read_text(encoding='utf-8').strip()
assert f'{nazwa}: ' in opis, f'Brak opisu wersji {nazwa} w narzedzia/zmiany.txt'
print(json.dumps({'kod': int(kod), 'nazwa': nazwa, 'powloka': int(powloka), 'opis': opis, 'suma': hashlib.sha256(pathlib.Path(sys.argv[1]).read_bytes()).hexdigest()}, ensure_ascii=False))
