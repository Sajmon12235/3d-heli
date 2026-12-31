# Heli Attack

Gra na Androida: śmigłowiec w rzucie izometrycznym 3D startuje z okrętu i wykonuje misje na pustyni, w dżungli, w mieście i na lotnisku. Silnik Godot 4.7, kod w GDScript. Gra studia SG-Tech.

**Pobierz:** [heli-attack-2.apk](https://github.com/Sajmon12235/3d-heli/releases/download/heli-attack-2/heli-attack-2.apk) (Android 8.0 lub nowszy, telefon 64-bitowy). Nową wersję instaluje się na starszej, zapisy zostają. Gra sama sprawdza aktualizacje i pokazuje listę zmian.

Nazwa pliku, wydania i pakietu (`pl.sajmon.heliattack2`) zostaje z czasu, gdy gra nazywała się Heli Attack 2: od nich zależą aktualizacje i zapisy w telefonach.

Cztery misje z bossami (Twierdza, Kolos, Behemot, obrona samolotu), tryb fal, kampania z trzema zapisami, odblokowywanie śmigłowców, atak rakietowy z okrętu, mapa, opcje i aktualizacje w grze.

## Wydanie

Każda zmiana w `main` buduje w wydaniu `heli-attack-2` plik APK oraz paczkę aktualizacji (Android 8.0 lub nowszy, telefon 64-bitowy).

1. Podnieś `dane/wersja.txt`: `kod nazwa powłoka`. Powłokę podnieś tylko wtedy, gdy zmieniły się `modele/`, ustawienia projektu albo doszła nowa `class_name`: wtedy gra prosi o pobranie całego APK.
2. Dopisz linię `nazwa: opis zmian` w `narzedzia/zmiany.txt`. Gra pokaże ją przed aktualizacją. To samo po angielsku dopisz w `narzedzia/zmiany_en.txt`: zobaczą to gracze w pozostałych językach.

Gałęzi `godot` nie usuwaj: jej pamięć podręczna w Actions trzyma klucz podpisu APK, a bez niego nowej wersji nie da się zainstalować na starszej.

## Na komputerze

Pobierz [Godot 4.7](https://godotengine.org/download), zaimportuj folder `godot` i naciśnij F5. WASD, Ctrl strzela, spacja to lekkie rakiety, Q ciężkie, F flary, R atak rakietowy, M mapa, V widok. Mysz działa jak palec.

## Budowa projektu

- `skrypty/start.gd` podmienia pliki gry na pobraną aktualizację, `aktualizacja.gd` ją pobiera.
- `skrypty/zasady.gd` to zasady gry bez grafiki, `widok.gd` scena, `ekran.gd` panel, menu i dotyk, `profil.gd` zapisy i opcje, `efekty.gd` i `shadery/` wybuchy, dym, woda.
- `modele/`, `ekran/`, `dane/` to modele, grafika i plansze przeniesione z wersji 9.9 w Three.js.
- `grafika/` to modele zrobione już w Godocie.  Rakietę balistyczną robi `narzedzia/rakieta.gd`, łódź podwodną i torpedę `narzedzia/lodz.gd`, F-35 i wieżyczkę z liną `narzedzia/f35.gd`, Behemota `narzedzia/behemot.gd`, a dźwięki wybuchów `narzedzia/wybuchy.py`. Budują je `narzedzia/samolot.gd`, `smiglowce.gd`, `comanche.gd`, `blackhawk.gd`, `littlebird.gd`, `okret.gd` i `wrogowie.gd` na wspólnych klockach z `bryly.gd`.
- Plansze: `narzedzia/uklad.json` to dokładny układ obiektów z wersji 9.9. `narzedzia/teren.py` robi z niego `dane/swiat<n>.txt`, cienie i szum, `teren.gd` podłoże, `swiat.gd` drzewa, skały i zabudowę, a `budowle.gd` budowle wroga. Wzory (cegła, dachówka, piasek, woda) liczą `shadery/teren.gdshader` i `shadery/bryla.gdshader`.
- `testy/automat.gd` gra wszystkie misje bez grafiki: `godot --headless --path godot -s testy/automat.gd`.
- `testy/zdjecia.tscn` przechodzi ekrany i bossów, zapisując zdjęcia, `testy/dotyk.tscn` sprawdza dwa palce naraz.
- `testy/podglad.tscn` pokazuje modele z bliska: na końcu polecenia dopisz `samolot`, `smiglowce`, `okret` albo `wrogowie`.

## Języki

Gra jest po polsku, angielsku, niemiecku, francusku, hiszpańsku, rosyjsku i chińsku. Domyślnie bierze język systemu (nieznany zastępuje angielski), a wybór jest w Opcjach. Kluczem jest polski tekst w kodzie, tłumaczenia leżą w `dane/jezyk_<kod>.txt`.

- Po zmianie lub dodaniu tekstu uruchom `python3 narzedzia/teksty.py`. Pokaże brakujące i zbędne tłumaczenia.
- Po zmianie tekstów chińskich lub rosyjskich uruchom `python3 narzedzia/czcionki.py <katalog z czcionkami>`, bo czcionki zawierają tylko używane znaki.

## Sklep Play i płatności

Ta część istnieje tylko na gałęzi `sklep` i czeka na konto w Konsoli Play. Nowości z `main` dołącza się przez `git merge main`. Plik AAB zbuduje się dopiero po połączeniu tej gałęzi z `main` i `godot`, bo klucz podpisu widzi tylko gałąź `godot`. Ostatni gotowy plik leży w wydaniu `sklep-play`.

Są dwa wydania z tego samego kodu. APK z GitHuba ma wszystko odblokowane i aktualizuje się samo. Wersja do Sklepu Play (zestaw eksportu `Sklep`, pakiet `pl.sgtech.heliattack`) ma za darmo pierwszą misję, Fale i dwa śmigłowce, reszta wymaga zakupu, a aktualizuje ją tylko Sklep.

- Zakup obsługuje `skrypty/sklep.gd`. Produkt w Konsoli Play musi mieć identyfikator `pelna_wersja` (jednorazowy). Bez zakupu można zdobyć tylko dwa pierwsze śmigłowce. Liczbę darmowych misji ustawia stała `DARMOWE`, śmigłowców `SMIGLOWCE`, a cenę podaje Konsola.
- Plik AAB buduje `.github/workflows/sklep.yml` przy każdej zmianie na gałęzi `godot`. Leży w wydaniu `sklep-play`.
- Test zakupu z udawanym Sklepem: `godot --headless --path godot -s testy/sklep.gd`. Wygląd na komputerze: uruchom grę z `-- --sklep`.

## Starsze wersje

Ostatnia wersja w Three.js (9.9) jest w historii `main` pod commitem `e8e3969`, a wersja 1.2 sprzed kampanii w gałęzi `oryginalna`. Kroje Saira mają licencję OFL (pliki w `godot/czcionki`).
