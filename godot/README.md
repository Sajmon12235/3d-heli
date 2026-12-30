# Heli Attack 2 (próba w Godocie)

Próbna wersja gry w silniku Godot 4.7, napisana w GDScript. To osobna aplikacja (`pl.sajmon.heliattack2`), więc instaluje się obok Heli Attack i nie rusza jej zapisów.

**Co jest:** cała plansza Desert Impact, okręt, pięć śmigłowców, wrogowie z radarami i wyrzutniami, ratowanie jeńców, skrzynki, paliwo, flary, siedem celów, cienie, światło wybuchów, dźwięk i muzyka z Heli Attack.

**Czego jeszcze nie ma:** twierdzy i majora (ostatnim celem jest ciężki czołg), pozostałych trzech misji, zapisów, odblokowywania śmigłowców, ataku rakietowego z okrętu i aktualizacji w grze.

## APK

Każda zmiana na gałęzi `godot` sama buduje plik APK w wydaniu `heli-attack-2`. Android 8.0 lub nowszy, telefon 64-bitowy. Nie potrzeba konta ani licencji.

## Na komputerze

Pobierz [Godot 4.7](https://godotengine.org/download), zaimportuj folder `godot` i naciśnij F5. Sterowanie: WASD, Ctrl strzela, spacja to lekkie rakiety, Q ciężkie, F flary. Mysz działa jak palec.

## Budowa projektu

- `skrypty/zasady.gd` – zasady gry bez grafiki, `widok.gd` – scena, `ekran.gd` – panel, menu i dotyk, `efekty.gd` i `shadery/` – wybuchy, dym, woda.
- `modele/` i `dane/plansza.txt` – modele i plansza przeniesione z Heli Attack.
- `testy/automat.gd` – automat gra misję: `godot --headless --path godot -s testy/automat.gd`.
- `testy/zdjecia.tscn` – gra przez chwilę dotykiem i zapisuje zdjęcia ekranu.
