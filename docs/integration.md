# Integration contract v1

For programs that drive SAKO Terminal Theme on the user's behalf (for
example SAKO Theme Manager). Humans keep using the scripts as before:
without `--json` they behave like 1.0.0, except that a second operation
running at the same time is refused (exit 75), a dry run also prints the
plan fingerprint, and `scripts/restore.sh` accepts `--dry-run`.

## Discovery

`contract.json` in the project root is static data, never executed:

```json
{"contract": 1, "name": "sako-terminal-theme", "commands": ["status", "plan", "install", "verify", "backups", "restore", "uninstall", "backup", "update-check"]}
```

The installed copy records itself in
`$XDG_STATE_HOME/sako-terminal-theme/installed` (`version=`, `commit=`,
`source=` the directory the theme was installed from, `date=`). A caller
finds the scripts through `source=` and checks `contract.json` there; it
needs neither a git checkout nor network access. After `uninstall.sh` the
record is gone and `$XDG_STATE_HOME/sako-terminal-theme/last-source`
(`source=`, `version=`) still names that folder, so its backups can be
restored from there.

## Rules

* `--json`: exactly one JSON document on stdout, every human message on
  stderr, nothing interactive. Every document has `"contract": 1`.
* Errors are documents too: `{"contract": 1, "status": "...", "error": "..."}`
  (`status` is `usage`, `busy`, `error` or `not-found`; a `backup_id` is
  added when changes were already backed up).
* `install.sh --json` needs `--terminal NAME…` or `--core-only` (no
  process-tree guess), implies `--deps=check` and never installs or
  downloads programs; `--deps=install` is a usage error with `--json`.
* Applying needs `--yes` and `--expect-plan FINGERPRINT` from a previous
  `--dry-run --json`; a different plan is refused with exit 5 and nothing
  changes. The fingerprint covers the version, the selection, the
  dependency decision and every planned operation including the content it
  would write.
* One lock (`flock` on `$XDG_STATE_HOME/sako-terminal-theme/lock`) is held by
  install, update, backup, restore and uninstall; a busy lock gives exit 75.
* Backup ids match `^[0-9A-Za-z._-]+$`; terminals are one of konsole,
  kitty, alacritty, wezterm; unknown options are usage errors.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | done |
| 1 | error (document has `error`) |
| 2 | failed and restored to the previous state |
| 3 | nothing to do (`--json` only; text mode keeps 0) |
| 4 | blocked (a required program is missing) |
| 5 | plan changed since it was shown |
| 64 | usage error |
| 75 | another operation is running |

## Commands

| Command | Call | Document |
|---|---|---|
| status | `scripts/status.sh --json` | `{contract, version, root, installed: {version, date, source, commit} \| null, busy, terminals[], managed, backups}` |
| plan | `install.sh --json --dry-run (--core-only \| --terminal T…)` | `{contract, status: planned \| blocked, version, terminals[], deps{decision, missing[], would_install[]}, steps[{kind, target, status, label}], pending, problems[], busy, fingerprint}` |
| install | `install.sh --json --yes --expect-plan FP (same selection)` | `{contract, status: installed \| nothing-to-do, version, terminals[], backup_id, verify[{id, ok, detail}], fingerprint}`; on verification failure `{status: failed-restored \| failed-restore-incomplete, backup_id, verify[], error}`; on a changed plan the plan document with `status: plan-changed` |
| verify | `scripts/doctor.sh --json` | `{contract, ok, version, installed, busy, checks[{id, level: ok \| warn \| fail, detail}]}` |
| backups | `scripts/restore.sh --json --list` | `{contract, backups[{id, date, reason, version, files}]}` |
| restore preview | `scripts/restore.sh --json --dry-run ID` | `{contract, id, files[{path, action: restore \| remove \| none}]}` |
| restore | `scripts/restore.sh --json --yes ID` | `{contract, status: restored \| restore-incomplete, id, restored[], errors[], pre_restore_backup}` |
| uninstall preview | `uninstall.sh --json --dry-run` | `{contract, status: planned, files[{path, action}], kept[], errors[]}` |
| uninstall | `uninstall.sh --json --yes` | `{contract, status: uninstalled \| nothing-to-do, backup_id, files[], kept[], errors[]}` |
| backup | `scripts/backup.sh --json [REASON]` | `{contract, status: created, backup_id, files[{path, state}]}` |
| update-check | `update.sh --json --check` | `{contract, status: up-to-date \| update-available \| not-a-checkout \| package-managed, mode: git \| archive \| package, version, installed, behind, ahead}` |

`update.sh` applies updates only for a git checkout and only in text mode;
a release archive is updated by installing the newer release, a package by
the package manager.

Step `status` values in a plan: `create`, `update`, `replace`, `set`,
`unchanged`, `skip-modified` (a file you edited; left alone without
`--force`). Missing dependency names: `fish`, `starship` (required, block),
`nerd-font` (reported; icons show as boxes until one is installed).
