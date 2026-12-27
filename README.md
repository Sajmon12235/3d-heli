# 3D Heli

Gra „Pustynny Apache” na Androida: śmigłowiec w rzucie izometrycznym 3D, start z pokładu śmigłowcowca na morzu, fale pojazdów na lądzie, działko, rakiety i flary. Działa bez internetu, zawsze w poziomie.

## Instalacja

Na telefonie z Androidem 8.0 lub nowszym pobierz [3d-heli.apk](https://github.com/Sajmon12235/3d-heli/releases/download/apk/3d-heli.apk), otwórz plik i zezwól na instalację z tego źródła.

Każda wersja zbudowana na GitHubie ma nowy klucz testowy. Przed instalacją nowszej odinstaluj starą (rekord przepadnie).

## Sterowanie

| | Telefon | Klawiatura i mysz |
|---|---|---|
| Lot | lewy kciuk | WASD lub strzałki |
| Działko | czerwony przycisk | lewy przycisk myszy |
| Rakieta | przycisk rakiety | spacja lub prawy przycisk |
| Flary | przycisk Flary | F lub E |
| Pauza | przycisk pauzy lub Wstecz | P |

## Kod

- `app/src/main/assets/index.html`: cała gra (Three.js 0.160)
- `app/src/main/java/pl/sajmon/heli3d/MainActivity.java`: okno aplikacji na Androida
- `.github/workflows/apk.yml`: buduje APK po każdej zmianie w `main`

Budowanie u siebie: otwórz folder w Android Studio albo uruchom `./gradlew assembleDebug`.

Biblioteka Three.js ma licencję MIT, a kroje Saira licencję OFL (pliki licencji są w `assets`).
