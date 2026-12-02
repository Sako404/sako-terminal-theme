<p align="center">
  <img src="docs/images/banner.png" alt="SAKO Terminal Theme. Build • Automate • Solve. Prompt Fish + Starship dla terminali Linuksa." width="100%">
</p>

<p align="center">
  <a href="https://github.com/Sako404/sako-terminal-theme/releases/latest"><img alt="Najnowsze wydanie" src="https://img.shields.io/github/v/release/Sako404/sako-terminal-theme?label=release&color=00A6C8"></a>
  <a href="https://github.com/Sako404/sako-terminal-theme/actions/workflows/test.yml"><img alt="Testy" src="https://github.com/Sako404/sako-terminal-theme/actions/workflows/test.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="Licencja: AGPL-3.0-or-later" src="https://img.shields.io/badge/licence-AGPL--3.0--or--later-0D567A"></a>
  <a href="docs/supported-systems.md"><img alt="CachyOS, Arch, Debian, Ubuntu, Fedora" src="https://img.shields.io/badge/Linux-CachyOS%20%C2%B7%20Arch%20%C2%B7%20Debian%20%C2%B7%20Ubuntu%20%C2%B7%20Fedora-0D567A"></a>
</p>

<p align="center">
  Trzywierszowy prompt <b>Fish + Starship</b> w kolorystyce SAKO oraz jeden
  przenośny instalator, który konfiguruje go na CachyOS, Arch, Debianie,
  Ubuntu, Mincie i Fedorze.<br>
  <b>One theme. One installer. Multiple Linux environments.</b>
</p>

<p align="center">
  <a href="#szybki-start"><b>Szybki start</b></a> ·
  <a href="https://github.com/Sako404/sako-terminal-theme/releases/latest">Wydania</a> ·
  <a href="docs/installation.md">Dokumentacja</a> ·
  <a href="README.md">English README</a>
</p>

![KDE Konsole z promptem SAKO w repozytorium git: linia brandingu z zegarem, segmenty użytkownika i katalogu, gałąź git ze statusem oraz linia wpisywania](docs/images/prompt.png)

## Szybki start

```bash
git clone https://github.com/Sako404/sako-terminal-theme.git
cd sako-terminal-theme
./install.sh
```

Instalator pokazuje plan (brakujące pakiety, pliki do utworzenia lub
podmiany), pyta raz, robi kopię wszystkiego, co zmienia, wdraża motyw
i sprawdza go w nowym procesie Fish. Można go uruchamiać wielokrotnie:
zmienia tylko to, co jest nieaktualne.

Brak gita na świeżym systemie? Instalacja
[z archiwum wydania z SHA256SUMS](docs/installation.md#without-git).

## Prompt

```text
https://marcinsakowski.com | Build • Automate • Solve | 18:57:44   ← linia brandingu z bieżącą godziną
 demo  …/sako-demo   main[!?]                                  ← użytkownik, katalog, gałąź git i jej status
❯                                                                  ← wpisywanie
```

- **Trzy linie**, segmenty Powerline i ikony Nerd Fonts rysowane przez
  Starship; wyglądają tak samo w każdym terminalu z czcionką Nerd Font,
  także przez SSH i w TTY.
- **Paleta SAKO**: granat, cyjan, łupkowy szary i czytelny kolor
  autosugestii; `scripts/doctor.sh` sprawdza kontrast każdej pary według WCAG.
- **Jeden plik do personalizacji** sloganu, kolorów i czcionki:
  `~/.config/sako-terminal-theme/local.conf` ([personalizacja](docs/customisation.md)).

Wygląd jest przygotowany dla **Fish + Starship**. Instalator można uruchomić
z dowolnej powłoki (bash, zsh, fish), ale nie zmienia promptu Basha ani Zsh.

## Terminale

![KDE Konsole, Alacritty i Kitty obok siebie, wszystkie z promptem SAKO; w Alacritty scripts/doctor.sh zgłasza, że wszystkie testy przeszły](docs/images/terminals.png)

| Emulator | Co ustawia integracja |
|---|---|
| **KDE Konsole** | schemat kolorów SAKO i czcionkę, jeśli obecna nie jest Nerd Fontem |
| **Kitty** | `sako-theme.conf` dołączony w `kitty.conf` |
| **Alacritty** (≥ 0.14) | `sako-theme.toml` importowany w `alacritty.toml` |
| **WezTerm** | `colors/SAKO.toml` |

Integracje ustawiają tylko tło, 16 kolorów ANSI i czcionkę emulatora, żeby
prompt był na właściwej palecie. Bez `--terminal` emulator jest wykrywany
z drzewa procesów; nieznany dostaje tylko Core theme. Co i gdzie jest
przetestowane: [obsługiwane systemy i terminale](docs/supported-systems.md).

## Obsługiwane systemy

| Dystrybucja | Status |
|---|---|
| CachyOS, Arch Linux | przetestowane |
| Debian 12 i 13, Ubuntu 22.04 i 24.04 | przetestowane (kontenery) |
| Fedora (najnowsza) | przetestowane (kontener) |
| EndeavourOS, Manjaro, Linux Mint | powinny działać |
| Inne | Core theme, jeśli fish i starship są już zainstalowane |

## Instalator

| Zadanie | Komenda |
|---|---|
| Instalacja (plan, jedno pytanie) | `./install.sh` |
| Tylko plan, bez zmian | `./install.sh --dry-run` |
| Tylko prompt, bez zmian w emulatorze | `./install.sh --core-only` |
| Wybór terminali | `./install.sh --terminal konsole\|kitty\|alacritty\|wezterm` (można powtarzać) |
| Nigdy nie instaluj ani nie pobieraj programów | `./install.sh --deps=check` |
| Diagnostyka | `scripts/doctor.sh` |
| Aktualizacja | `./update.sh` |
| Lista / przywrócenie backupu | `scripts/restore.sh --list`, `scripts/restore.sh <ID>` |
| Ręczny backup | `scripts/backup.sh` |
| Odinstalowanie | `./uninstall.sh` |
| Fish jako powłoka logowania (opcjonalnie) | `scripts/set-default-shell.sh` |

Pozostałe opcje: `--yes`, `--font`, `--no-font`, `--no-deps`, `--force`,
`--help`.

## Bezpieczeństwo

* Każdy zmieniany plik trafia najpierw do backupu (`~/.local/state/sako-terminal-theme/backups`).
* Pliki edytowane przez Ciebie po instalacji nie są nadpisywane bez `--force`.
* `config.fish`, aliasy, funkcje i pozostałe kolory Fish zostają nietknięte.
* Bez `curl | bash`. Pakiety pochodzą z oficjalnych repozytoriów; jedyne
  pobierania (Starship / Nerd Font, gdy repozytorium ich nie ma) to przypięte
  wydania sprawdzane sumami SHA-256 zapisanymi w `lib/deps.sh`.
* Powłoka logowania nigdy nie jest zmieniana automatycznie. Bez telemetrii i usług w tle.

## Współpraca z SAKO OS Theme

[SAKO OS Theme](https://github.com/Sako404/sako-os-theme) i jego aplikacja
SAKO Theme Manager mogą zainstalować, przywrócić i usunąć ten motyw za
Ciebie. Korzystają z tego instalatora przez **kontrakt integracji v1**:
każdy skrypt ma wyjście `--json`, odcisk planu sprawdzany przez
`--expect-plan`, stałe kody wyjścia i blokadę
([docs/integration.md](docs/integration.md), plik `contract.json`).
Instalator, jego backupy i transakcje pozostają częścią tego projektu.

## Dokumentacja (po angielsku)

* [Instalacja, aktualizacja, przywracanie, odinstalowanie](docs/installation.md)
* [Personalizacja](docs/customisation.md)
* [Obsługiwane systemy i terminale](docs/supported-systems.md)
* [Rozwiązywanie problemów](docs/troubleshooting.md)
* [Kontrakt integracji v1 (`--json`) dla innych programów](docs/integration.md)

Błędy i pomysły: [GitHub Issues](https://github.com/Sako404/sako-terminal-theme/issues).

## Licencja i autorzy

[AGPL-3.0-or-later](LICENSE) © Marcin Sakowski — <https://marcinsakowski.com>

Zrzuty ekranu wykonano z wydaniem 1.1.0 na testowej maszynie wirtualnej
(konto testowe). Baner i zrzuty pokazują logo SAKO na licencji
[LicenseRef-SAKO-Brand](https://github.com/Sako404/sako-os-theme/blob/main/LICENSES/LicenseRef-SAKO-Brand.txt)
oraz tapetę SAKO z projektu SAKO OS Theme (CC BY-SA 4.0).
