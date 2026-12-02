<p align="center">
  <img src="docs/images/banner.png" alt="SAKO Terminal Theme. Build • Automate • Solve. Fish + Starship prompt for Linux terminals." width="100%">
</p>

<p align="center">
  <a href="https://github.com/Sako404/sako-terminal-theme/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/Sako404/sako-terminal-theme?label=release&color=00A6C8"></a>
  <a href="https://github.com/Sako404/sako-terminal-theme/actions/workflows/test.yml"><img alt="Tests" src="https://github.com/Sako404/sako-terminal-theme/actions/workflows/test.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="Licence: AGPL-3.0-or-later" src="https://img.shields.io/badge/licence-AGPL--3.0--or--later-0D567A"></a>
  <a href="docs/supported-systems.md"><img alt="CachyOS, Arch, Debian, Ubuntu, Fedora" src="https://img.shields.io/badge/Linux-CachyOS%20%C2%B7%20Arch%20%C2%B7%20Debian%20%C2%B7%20Ubuntu%20%C2%B7%20Fedora-0D567A"></a>
</p>

<p align="center">
  A three-line <b>Fish + Starship</b> prompt in the SAKO colours, and one
  portable installer that sets it up on CachyOS, Arch, Debian, Ubuntu, Mint
  and Fedora.<br>
  <b>One theme. One installer. Multiple Linux environments.</b>
</p>

<p align="center">
  <a href="#quick-start"><b>Quick start</b></a> ·
  <a href="https://github.com/Sako404/sako-terminal-theme/releases/latest">Releases</a> ·
  <a href="docs/installation.md">Documentation</a> ·
  <a href="README.pl.md">Polski README</a>
</p>

![KDE Konsole with the SAKO prompt in a git repository: the branding line with the clock, user and folder segments, the git branch with its status, and the input line](docs/images/prompt.png)

## Quick start

```bash
git clone https://github.com/Sako404/sako-terminal-theme.git
cd sako-terminal-theme
./install.sh
```

The installer shows a plan (missing packages, files it will create or
replace), asks once, backs up everything it touches, applies the theme and
then verifies it in a fresh Fish process. Run it again at any time: it only
changes what is out of date.

No git on a brand-new machine? Install from a
[release archive with SHA256SUMS](docs/installation.md#without-git).

## The prompt

```text
https://marcinsakowski.com | Build • Automate • Solve | 18:57:44   ← branding line with the live clock
 demo  …/sako-demo   main[!?]                                  ← user, folder, git branch and status
❯                                                                  ← input
```

- **Three lines**, Powerline segments and Nerd Font icons, drawn by
  Starship; the same in every terminal that has a Nerd Font, over SSH and
  in a TTY.
- **SAKO palette**: navy, cyan, slate and a readable autosuggestion colour,
  every pair checked against WCAG contrast by `scripts/doctor.sh`.
- **One file to personalise** the slogan, colours or font:
  `~/.config/sako-terminal-theme/local.conf` ([customisation](docs/customisation.md)).

The theme targets **Fish + Starship**. The installer runs from any shell
(bash, zsh, fish) but does not theme Bash or Zsh prompts.

## Terminals

![KDE Konsole, Alacritty and Kitty side by side, all with the SAKO prompt; Alacritty shows scripts/doctor.sh reporting that all checks passed](docs/images/terminals.png)

| Emulator | What the integration sets |
|---|---|
| **KDE Konsole** | SAKO colour scheme, and the font if yours is not a Nerd Font |
| **Kitty** | `sako-theme.conf` included from `kitty.conf` |
| **Alacritty** (≥ 0.14) | `sako-theme.toml` imported from `alacritty.toml` |
| **WezTerm** | `colors/SAKO.toml` |

Integrations only set the emulator's background, 16 ANSI colours and font,
so the prompt sits on the intended palette. Without `--terminal`, the
emulator is detected from the process tree; an unknown one gets the core
theme only. What is tested where:
[supported systems and terminals](docs/supported-systems.md).

## Supported systems

| Distribution | Status |
|---|---|
| CachyOS, Arch Linux | tested |
| Debian 12 and 13, Ubuntu 22.04 and 24.04 | tested (containers) |
| Fedora (latest) | tested (container) |
| EndeavourOS, Manjaro, Linux Mint | expected to work |
| Others | core theme, when fish and starship are already installed |

## Installer

| Task | Command |
|---|---|
| Install (plan, one question) | `./install.sh` |
| Show the plan only | `./install.sh --dry-run` |
| Prompt only, no emulator changes | `./install.sh --core-only` |
| Choose terminals | `./install.sh --terminal konsole\|kitty\|alacritty\|wezterm` (repeatable) |
| Never install or download programs | `./install.sh --deps=check` |
| Diagnose | `scripts/doctor.sh` |
| Update | `./update.sh` |
| List / restore backups | `scripts/restore.sh --list`, `scripts/restore.sh <ID>` |
| Manual backup | `scripts/backup.sh` |
| Uninstall | `./uninstall.sh` |
| Make Fish the login shell (optional) | `scripts/set-default-shell.sh` |

Other options: `--yes`, `--font`, `--no-font`, `--no-deps`, `--force`,
`--help`.

## Safety

* Every changed file is backed up first (`~/.local/state/sako-terminal-theme/backups`).
* Files you edited after installing are never overwritten without `--force`.
* Your `config.fish`, aliases, functions and other Fish colours are not touched.
* No `curl | bash`. Packages come from the official repositories; the only
  downloads (Starship / Nerd Font when a repository lacks them) are pinned
  releases checked against SHA-256 sums stored in `lib/deps.sh`.
* The login shell is never changed automatically. No telemetry, no background services.

## Works with SAKO OS Theme

[SAKO OS Theme](https://github.com/Sako404/sako-os-theme) and its app,
SAKO Theme Manager, can install, restore and remove this theme for you.
They drive this installer through **integration contract v1**: every
script has `--json` output, a plan fingerprint that `--expect-plan`
checks, stable exit codes and a lock
([docs/integration.md](docs/integration.md), discovery file
`contract.json`). The installer, its backups and its transactions stay
this project's own.

## Documentation

* [Installation, update, restore, uninstall](docs/installation.md)
* [Customisation](docs/customisation.md)
* [Supported systems and terminals](docs/supported-systems.md)
* [Troubleshooting](docs/troubleshooting.md)
* [Integration contract v1 (`--json`) for other programs](docs/integration.md)

Bugs and ideas: [GitHub Issues](https://github.com/Sako404/sako-terminal-theme/issues).

## Licence and credits

[AGPL-3.0-or-later](LICENSE) © Marcin Sakowski — <https://marcinsakowski.com>

Screenshots were taken with release 1.1.0 in a test virtual machine
(test account). The banner and screenshots show the SAKO logo, licensed
under [LicenseRef-SAKO-Brand](https://github.com/Sako404/sako-os-theme/blob/main/LICENSES/LicenseRef-SAKO-Brand.txt),
and the SAKO circuit wallpaper of SAKO OS Theme (CC BY-SA 4.0).
