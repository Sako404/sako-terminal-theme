#!/usr/bin/env bash
# SAKO Terminal Theme — updater. Never runs in the background, never uses
# `git reset --hard`, never touches local edits in the project checkout.
# Copyright (C) 2026 Marcin Sakowski. SPDX-License-Identifier: AGPL-3.0-or-later
set -Eeuo pipefail

SAKO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=lib/common.sh
. "$SAKO_ROOT/lib/common.sh"
# shellcheck source=lib/contract.sh
. "$SAKO_ROOT/lib/contract.sh"

usage() {
	cat <<EOF
SAKO Terminal Theme $SAKO_VERSION — update

Usage: ./update.sh [options] [-- install options]

  1. checks the project checkout for local changes (stops if there are any),
  2. fetches the remote and fast-forwards (no merges, no resets),
  3. re-runs install.sh, which backs up and updates the managed files and
     keeps your local.conf and files you edited,
  4. if installing fails, moves the checkout back to the previous commit.

Options:
  -h, --help       Show this help
  -n, --check      Only report whether an update is available
  -y, --yes        Pass --yes to install.sh
      --reapply    Re-run install.sh even if there is no new version
      --json       Machine-readable report (contract v1); only with --check:
                   {contract, status, mode, installed, version, behind, ahead}
Anything after -- is passed to install.sh (e.g. -- --terminal kitty).
EOF
}

CHECK_ONLY=0 REAPPLY=0 INSTALL_ARGS=() JSON=0
for a in "$@"; do [[ $a == --json ]] && JSON=1 && json_enable && break; done
while (($#)); do
	case $1 in
	-h | --help) usage && exit 0 ;;
	-n | --check) CHECK_ONLY=1 ;;
	-y | --yes) INSTALL_ARGS+=(--yes) ;;
	--reapply) REAPPLY=1 ;;
	--json) ;;
	--)
		shift
		INSTALL_ARGS+=("$@")
		break
		;;
	*) ((JSON)) && usage_error "Unknown option: $1"; die "Unknown option: $1 (see --help)" ;;
	esac
	shift
done
((JSON && !CHECK_ONLY)) && usage_error "--json is only available with --check; install a release with install.sh --json"

say "${_c_b}SAKO Terminal Theme — update${_c_r}"
installed=$(sed -n 's/^version=//p' "$SAKO_STATE_DIR/installed" 2>/dev/null || true)
info "Project checkout: $SAKO_ROOT (version $SAKO_VERSION)"
info "Installed theme:  ${installed:-not installed}"

update_json() { # STATUS MODE BEHIND AHEAD
	json_emit "{\"contract\":$SAKO_CONTRACT,\"status\":\"$1\",\"mode\":\"$2\",\"version\":$(json_str "$SAKO_VERSION"),\"installed\":$(json_str "${installed:-}"),\"behind\":$3,\"ahead\":$4}"
	exit 0
}
if ! have git || ! git -C "$SAKO_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
	if [[ $SAKO_ROOT == /usr/* ]]; then
		info "This copy was installed by your package manager; it is updated by the package manager."
		((JSON)) && update_json package-managed package 0 0
	else
		warn "This copy is not a git checkout, so it cannot update itself."
		info "Download the latest release (see docs/installation.md), unpack it and run ./install.sh from there."
		((JSON)) && update_json not-a-checkout archive 0 0
	fi
	exit 1
fi
((CHECK_ONLY)) || with_lock

g() { git -C "$SAKO_ROOT" "$@"; }

if [[ -n $(g status --porcelain) ]]; then
	g status --short >&2
	die "The project checkout has local changes (above). Commit or stash them first — personal settings belong in ${SAKO_LOCAL_CONF/#$HOME/\~}, not in the repository."
fi
branch=$(g symbolic-ref --quiet --short HEAD) || die "The checkout is on a detached HEAD; switch to a branch (git switch main) first."
upstream=$(g rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || die "Branch '$branch' has no upstream to update from."

step "Checking $upstream"
g fetch --quiet --tags "${upstream%%/*}" || die "git fetch failed (no internet access?). Nothing was changed."
read -r ahead behind < <(g rev-list --left-right --count "HEAD...@{u}")
if ((ahead > 0 && behind > 0)); then
	die "Your branch and $upstream have diverged ($ahead local, $behind remote commits). Resolve that manually; nothing was changed."
elif ((ahead > 0)); then
	warn "Your branch is $ahead commit(s) ahead of $upstream; nothing to pull."
fi
if ((behind == 0)); then
	ok "Already up to date ($(g rev-parse --short HEAD))."
	((JSON)) && update_json up-to-date git 0 "$ahead"
	((CHECK_ONLY)) && exit 0
	if ((REAPPLY == 0)); then
		[[ $installed == "$SAKO_VERSION" ]] && exit 0
		info "Installed theme differs from the checkout — re-applying."
	fi
else
	info "$behind new commit(s):"
	g log --oneline "HEAD..@{u}" | sed 's/^/      /'
	((JSON)) && update_json update-available git "$behind" "$ahead"
	((CHECK_ONLY)) && exit 0
	prev=$(g rev-parse HEAD)
	g merge --ff-only --quiet "@{u}" || die "Fast-forward failed; nothing was changed."
	ok "Updated $(g rev-parse --short "$prev") → $(g rev-parse --short HEAD) (version $(tr -d '[:space:]' <"$SAKO_ROOT/VERSION"))"
fi

step "Applying the updated theme"
if ! "$SAKO_ROOT/install.sh" "${INSTALL_ARGS[@]}"; then
	if [[ -n ${prev:-} ]]; then
		err "install.sh failed — moving the checkout back to $(g rev-parse --short "$prev")."
		g reset --keep "$prev" && ok "Checkout restored. Your terminal configuration was rolled back by install.sh or left unchanged."
	fi
	exit 1
fi
