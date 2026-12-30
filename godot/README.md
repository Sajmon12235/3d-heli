# Heli Attack 2

Heli Attack przeniesiony w całości na silnik Godot 4.7 (GDScript). To osobna aplikacja (`pl.sajmon.heliattack2`): instaluje się obok Heli Attack i nie rusza jej zapisów.

Cztery misje z bossami (Twierdza, Kolos, Behemot, obrona samolotu), tryb fal, kampania z trzema zapisami, odblokowywanie śmigłowców, atak rakietowy z okrętu, mapa, opcje i aktualizacje w grze.

## Wydanie

Każda zmiana na gałęzi `godot` buduje w wydaniu `heli-attack-2` plik APK oraz paczkę aktualizacji (Android 8.0 lub nowszy, telefon 64-bitowy).

1. Podnieś `dane/wersja.txt`: `kod nazwa powłoka`. Powłokę podnieś tylko wtedy, gdy zmieniły się `modele/`, ustawienia projektu albo doszła nowa `class_name`: wtedy gra prosi o pobranie całego APK.
2. Dopisz linię `nazwa: opis zmian` w `narzedzia/zmiany.txt`. Gra pokaże ją przed aktualizacją.

## Na komputerze

Pobierz [Godot 4.7](https://godotengine.org/download), zaimportuj folder `godot` i naciśnij F5. WASD, Ctrl strzela, spacja to lekkie rakiety, Q ciężkie, F flary, R atak rakietowy, M mapa, V widok. Mysz działa jak palec.

## Budowa projektu

- `skrypty/start.gd` podmienia pliki gry na pobraną aktualizację, `aktualizacja.gd` ją pobiera.
- `skrypty/zasady.gd` to zasady gry bez grafiki, `widok.gd` scena, `ekran.gd` panel, menu i dotyk, `profil.gd` zapisy i opcje, `efekty.gd` i `shadery/` wybuchy, dym, woda.
- `modele/`, `ekran/`, `dane/` to modele, grafika i plansze przeniesione z Heli Attack 9.9.
- `testy/automat.gd` gra wszystkie misje bez grafiki: `godot --headless --path godot -s testy/automat.gd`.
- `testy/zdjecia.tscn` przechodzi ekrany i bossów, zapisując zdjęcia, `testy/dotyk.tscn` sprawdza dwa palce naraz.
