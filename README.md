# Heli Attack

Gra na Androida: śmigłowiec w rzucie izometrycznym 3D startuje z okrętu i wykonuje misje na pustyni, w dżungli, w mieście i na lotnisku. Działa bez internetu, zawsze w poziomie.

- **Kampania:** cztery misje przez trzy linie obrony w głąb lądu i z powrotem: „Desert Impact” na pustyni, „Jungle Strike” w dżungli (odblokowuje się po ukończeniu pierwszej; śmigłowce szturmowe wroga i szybkostrzelna artyleria przeciwlotnicza na gąsienicach) i „City Hit” w mieście (po ukończeniu drugiej; wyrzutnie wieloprowadnicowe strzelające salwami rakiet) oraz „Air Force Down” na lotnisku (po ukończeniu trzeciej; osłaniasz kołujący i startujący samolot), z mapą taktyczną, paliwem, ograniczoną amunicją i trzema życiami. Pustynię kończy twierdza z wysuwanymi działami, z której odbijasz majora, a dżunglę Kolos, czterowirnikowa maszyna z podziemnego hangaru z chipem AI na pokładzie. Miasta broni Behemot, czołg na czterech gąsienicach z laserem, wyjeżdżający z hangaru w skale. W każdej linii jest obóz jeńców: za każdego dowiezionego na okręt dostajesz 1000 punktów.
- **Pięć śmigłowców:** Little Bird na początek (lekkie karabiny, 4 lekkie rakiety, nie przebija bunkra ani ciężkiego czołgu), Black Hawk od 20 000 punktów (karabiny po obu stronach, 6 lekkich rakiet, 8 miejsc), Cobra po uratowaniu majora i od 60 000 punktów (mocniejsze karabiny, 8 lekkich i 2 ciężkie rakiety), Apache po zdobyciu chipu AI i od 90 000 (ciężkie działko, 12 lekkich i 4 ciężkie rakiety) i Comanche po zdobyciu dysku z planami i od 130 000 (najlepiej opancerzony, ciężkie działko, 16 lekkich i 8 ciężkich rakiet). Wszystkie latają z tą samą prędkością. Maszynę wybierasz po lądowaniu na okręcie.
- **Obrona okrętu:** „Desert Impact” zaczyna się od ostrzału z plaży. Działka okrętu zestrzeliwują część rakiet, a gracz musi zniszczyć cztery wyrzutnie bronione przez działka przeciwlotnicze, zanim okręt zatonie.
- **Łupy z bossów:** major z twierdzy (Desert Impact), chip AI z Kolosa (Jungle Strike) i dysk z tajnymi planami Comanche'a z Behemota (City Hit) odblokowują kolejne śmigłowce na następną planszę.
- **Punkty:** jedna misja daje najwyżej 60 000 punktów, czyli tyle, ile kosztuje Cobra. Cele w głębi lądu są warte więcej.
- **Atak z okrętu:** za 2000 punktów okręt wystrzeliwuje pięć rakiet w cel wskazany palcem.
- **Zapisy:** trzy miejsca na kampanię, zapis automatyczny albo ręczny, także w środku misji.
- **Fale:** tryb przetrwania na rekord.
- Jeden, normalny poziom trudności. Lobby oraz opcje grafiki, dźwięku i sterowania. Tryb deweloperski w opcjach odblokowuje do testów wszystkie misje i śmigłowce.

Wersja 1.2 sprzed kampanii jest w gałęzi `oryginalna`. Kampania czerpie z zasad klasycznych strzelanek śmigłowcowych z lat 90., a kod, modele i misje są własne.

Gra studia SG-Tech. Logo studia nie jest objęte licencjami bibliotek wymienionych niżej.

## Instalacja

Na telefonie z Androidem 8.0 lub nowszym pobierz [3d-heli.apk](https://github.com/Sajmon12235/3d-heli/releases/download/apk/3d-heli.apk), otwórz plik i zezwól na instalację z tego źródła.

Gra sama sprawdza, czy jest nowa wersja. Gdy jest, przycisk w lobby miga na czerwono. Po stuknięciu widać listę zmian, a aktualizacja rusza po **OK**. Rekord i ustawienia zostają. Internet jest potrzebny tylko do aktualizacji.

Plik APK instaluj ponownie tylko wtedy, gdy gra o to poprosi. Każdy APK ma nowy klucz testowy, więc najpierw trzeba odinstalować stary (rekord przepadnie).

## Sterowanie

| | Telefon | Klawiatura i mysz |
|---|---|---|
| Lot | lewy kciuk | WASD lub strzałki |
| Karabiny lub działko | czerwony przycisk | lewy przycisk myszy |
| Rakiety lekkie | przycisk rakiety | spacja |
| Rakiety ciężkie (Cobra, Apache i Comanche) | przycisk celu | Q lub prawy przycisk |
| Flary | przycisk Flary | F lub E |
| Atak z okrętu | niebieski przycisk, potem palcem cel | R |
| Mapa | przycisk mapy | M |
| Pauza | przycisk pauzy lub Wstecz | P |

## Kod

- `app/src/main/assets/index.html`: cała gra (Three.js 0.160)
- `app/src/main/java/pl/sajmon/heli3d/MainActivity.java`: okno aplikacji na Androida
- `app/src/main/java/pl/sajmon/heli3d/GameFiles.java`: aktualizacja gry
- `.github/workflows/apk.yml`: buduje APK po każdej zmianie w `main`

### Nowa wersja gry

1. Zmień grę w `index.html` i podnieś w niej `GAME.code` oraz `GAME.name`.
2. Uruchom `python3 tools/wersja.py "Co nowego"`.
3. Wyślij zmiany do `main`. Zainstalowane aplikacje zobaczą nową wersję w ciągu kilku minut.

Budowanie u siebie: otwórz folder w Android Studio albo uruchom `./gradlew assembleDebug`.

Biblioteka Three.js ma licencję MIT, a kroje Saira licencję OFL (pliki licencji są w `assets`).
