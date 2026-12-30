# Heli Attack 2 (próba w Unity)

Próbna wersja gry przepisana z JavaScriptu na C# i Unity 2022.3 LTS. To osobna aplikacja (`pl.sajmon.heliattack2`), więc instaluje się obok Heli Attack i nie rusza jej zapisów.

**Co jest:** cała plansza Desert Impact, okręt, pięć śmigłowców, wrogowie z radarami i wyrzutniami, ratowanie jeńców, skrzynki, paliwo, flary, siedem celów, prawdziwe cienie, światło wybuchów, dźwięk.

**Czego jeszcze nie ma:** twierdzy i majora (ostatnim celem jest ciężki czołg), pozostałych trzech misji, zapisów, punktów na śmigłowce, muzyki, ataku rakietowego z okrętu i aktualizacji w grze.

## Jak zbudować APK na GitHubie

Potrzebne jest darmowe konto Unity i raz komputer.

1. Na komputerze zainstaluj [Unity Hub](https://unity.com/download) i zaloguj się.
2. Wejdź w Preferences, Licenses, Add i wybierz darmową licencję Personal.
3. Znajdź plik `Unity_lic.ulf`: w Windows jest w `C:\ProgramData\Unity\`, w macOS w `/Library/Application Support/Unity/`.
4. W tym repozytorium otwórz Settings, Secrets and variables, Actions i dodaj trzy sekrety: `UNITY_LICENSE` (cała treść pliku), `UNITY_EMAIL` i `UNITY_PASSWORD`. Nie wpisuj ich nigdzie indziej.
5. W zakładce Actions otwórz ostatnie uruchomienie „Heli Attack 2 (Unity)” i wybierz Re-run all jobs.

Gotowy plik pojawi się w wydaniu `heli-attack-2`.

## Jak otworzyć na komputerze

W Unity Hub dodaj folder `unity` (edytor 2022.3.62f3 z modułem Android) i naciśnij Play. Scena powstaje z kodu. Sterowanie: WASD, mysz celuje i strzela, spacja to lekkie rakiety, Q ciężkie, F flary. Menu „Heli Attack, Zbuduj APK” robi plik APK.

## Budowa projektu

- `Assets/Scripts/Sim` – zasady gry bez Unity: lot, broń, wrogowie, cele.
- `Assets/Scripts/View` – grafika, efekty, dźwięk, ekran, dotyk.
- `Assets/Resources/models.bytes` i `desert.txt` – modele i plansza przeniesione z Heli Attack.
- `testy` – automat, który gra misję bez grafiki: `dotnet run --project unity/testy`.
