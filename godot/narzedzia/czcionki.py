#!/usr/bin/env python3
"""Okraja czcionki zapasowe do znaków z tłumaczeń i ujednolica wysokość wiersza z Sairą, żeby układ się nie przesuwał.
Uruchom po każdej zmianie dane/jezyk_ru.txt lub jezyk_zh.txt: python3 narzedzia/czcionki.py <katalog z oryginałami>
Oryginały (licencja OFL): Russo One, Sofia Sans Semi Condensed ExtraBold, Noto Sans SC Bold i Black."""
import sys,json,pathlib
from fontTools.ttLib import TTFont
from fontTools import subset
from fontTools.ttLib.scaleUpem import scale_upem
K=pathlib.Path(sys.argv[1]); G=pathlib.Path(__file__).resolve().parent.parent/'czcionki'
tx=lambda j: ''.join(json.loads((G.parent/f'dane/jezyk_{j}.txt').read_text(encoding='utf-8')).values())
cyr=''.join(map(chr,range(0x400,0x460)))+'«»№—–…'; zh=''.join(sorted({c for c in tx('zh')+'中文' if ord(c)>0x2e7f}))+'“”·\u200b'
for zr,cel,wz,znaki in [('SofiaSansSemiCondensed_800ExtraBold','cyrylica','SairaSemiCondensed-Bold',cyr),('RussoOne_400Regular','cyrylica_tytul','SairaStencilOne',cyr),('NotoSansSC_700Bold','chinski','SairaSemiCondensed-Bold',zh),('NotoSansSC_900Black','chinski_tytul','SairaStencilOne',zh)]:
    f=TTFont(next(K.rglob(zr+'.ttf'))); w=TTFont(G/f'{wz}.ttf')
    for t in f['cmap'].tables: # Sofia Sans domyślnie ma bułgarskie kształty liter, bierzemy rosyjskie
        for k,v in list(t.cmap.items()):
            if v+'.loclRUS' in f.getGlyphSet(): t.cmap[k]=v+'.loclRUS'
    o=subset.Options(); o.layout_features=['kern','liga','locl','mark']; o.hinting=False; o.name_IDs=['*']; o.notdef_outline=True
    s=subset.Subsetter(o); s.populate(text=znaki); s.subset(f); brak=[c for c in znaki if ord(c) not in f.getBestCmap() and c!='\u200b']
    q=f['head'].unitsPerEm/w['head'].unitsPerEm; a,d=w['hhea'].ascent,w['hhea'].descent; H,O=f['hhea'],f['OS/2']; H.ascent=O.sTypoAscender=round(a*q); H.descent=O.sTypoDescender=round(d*q); H.lineGap=O.sTypoLineGap=0; O.usWinAscent=round(a*q); O.usWinDescent=round(-d*q)
    f.save(G/f'{cel}.ttf'); print(cel,len(f.getBestCmap()),'znaków',(G/f'{cel}.ttf').stat().st_size//1024,'KB','brak:',brak)
