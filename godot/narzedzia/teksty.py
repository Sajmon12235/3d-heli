#!/usr/bin/env python3
"""Zbiera wszystkie polskie teksty gry i sprawdza tłumaczenia w dane/jezyk_*.txt: braki, nieużywane klucze, zgodność %d i %s.
python3 narzedzia/teksty.py [lista]"""
import re,json,sys,pathlib
G=pathlib.Path(__file__).resolve().parent.parent; T={}
POMIJ=re.compile(r'^(res:|user:|https?:|[a-z0-9_./%*-]*$|[A-Z]?[a-z]+/|\[|#|KEY|--|shader|presents$|View$|Bearer|Cache|Linux|Heli Attack|\+?%|x%d|OK$|stara|cors|heli-)')
def dodaj(t,skad): T.setdefault(t.replace('\\n','\n'),skad)
for p in ['zasady','ekran','widok','aktualizacja','sklep']:
    for n,l in enumerate((G/f'skrypty/{p}.gd').read_text(encoding='utf-8').split('\n'),1):
        l=re.sub(r'(^|\s)#(?![0-9a-fA-F]{3}).*$','',l) if not re.search(r'"[^"]*#[^"]*"',l) else re.sub(r'\s# [^"]*$','',l)
        for t in re.findall(r'"((?:[^"\\]|\\.)*)"',l):
            if re.search(r'[A-Za-zżźćńółęąśŻŹĆĄŚĘŁÓŃ]',re.sub(r'%%|%0?\d*[dsf]','',t)) and not POMIJ.match(t): dodaj(t,f'{p}:{n}')
        for t in re.findall(r'tr\("((?:[^"\\]|\\.)*)"\)',l): dodaj(t,f'{p}:{n}')
for i in range(4):
    for l in (G/f'dane/plansza{i}.txt').read_text(encoding='utf-8').split('\n'):
        q=l.split(' ')
        if q[0] in('haslo','opis'): dodaj(l[len(q[0])+1:],f'plansza{i}')
        if q[0]=='cel': dodaj(' '.join(q[3:]),f'plansza{i}')
for l in (G/'dane/wspolne.txt').read_text(encoding='utf-8').split('\n'):
    q=l.split(' ')
    if q[0] in('kind','item'): dodaj(q[2].replace('_',' '),'wspolne')
    if q[0]=='craft':
        dodaj(q[29].replace('_',' '),'wspolne')
        if q[28]!='-': dodaj('Zdobądź '+q[28].replace('_',' '),'wspolne')
for l in (G/'dane/pomoc.txt').read_text(encoding='utf-8').strip().split('\n'): dodaj(l,'pomoc')
WYJ=set((G/'narzedzia/teksty_pomin.txt').read_text(encoding='utf-8').split('\n')) if (G/'narzedzia/teksty_pomin.txt').exists() else set()
T={k.replace('\\"','"'):v for k,v in T.items() if k not in WYJ and re.search(r'[A-Za-zżźćńółęąś]',re.sub(r'\[[^\]]*\]|%0?\d*[ds]','',k))}
if len(sys.argv)>1: [print(json.dumps(k,ensure_ascii=False),v) for k,v in T.items()]; sys.exit()
zle=0; F=lambda s: re.findall(r'%0?\d*[ds]|%%',s)
for j in ['en','de','fr','es','ru','zh']:
    D=json.loads((G/f'dane/jezyk_{j}.txt').read_text(encoding='utf-8'))
    for k in T:
        if k not in D: print(j,'BRAK',repr(k),T[k]); zle+=1
    for k,v in D.items():
        if k not in T: print(j,'zbędny',repr(k)); zle+=1
        elif F(k)!=F(v): print(j,'INNE %',repr(k),repr(v)); zle+=1
        elif not v.strip(): print(j,'pusty',repr(k)); zle+=1
print('teksty:',len(T),'błędy:',zle); sys.exit(zle>0)
