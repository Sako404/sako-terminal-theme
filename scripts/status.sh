#!/usr/bin/env bash
# SAKO Terminal Theme — quick read-only status (no fish or starship started).
# Copyright (C) 2026 Marcin Sakowski. SPDX-License-Identifier: AGPL-3.0-or-later
set -Euo pipefail
SAKO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=../lib/common.sh
. "$SAKO_ROOT/lib/common.sh"
# shellcheck source=../lib/contract.sh
. "$SAKO_ROOT/lib/contract.sh"
# shellcheck source=../lib/detect.sh
. "$SAKO_ROOT/lib/detect.sh"

JSON=0
case ${1-} in
-h | --help)
	cat <<USAGE
Usage: scripts/status.sh [--json]

Shows this copy's version, the installed theme version and where it was
installed from, whether an operation is running, and the number of managed
files and backups. Reads only; changes nothing.
With --json: {contract, version, root, installed, busy, terminals, managed, backups}.
USAGE
	exit 0
	;;
--json)
	JSON=1
	json_enable
	;;
'') ;;
*) usage_error "Unknown option: $1 (see --help)" ;;
esac

installed_field() { sed -n "s/^$1=//p" "$SAKO_STATE_DIR/installed" 2>/dev/null; }
managed=0
[[ -f $SAKO_MANIFEST ]] && managed=$(grep -c '' "$SAKO_MANIFEST" || true)
backups=$(backup_list | grep -c '' || true)
busy=false
lock_busy && busy=true

if ((JSON)); then
	inst=null
	if [[ -f $SAKO_STATE_DIR/installed ]]; then
		inst="{\"version\":$(json_str "$(installed_field version)"),\"date\":$(json_str "$(installed_field date)"),\"source\":$(json_str "$(installed_field source)"),\"commit\":$(json_str "$(installed_field commit)")}"
	fi
	json_emit "{\"contract\":$SAKO_CONTRACT,\"version\":$(json_str "$SAKO_VERSION"),\"root\":$(json_str "$SAKO_ROOT"),\"installed\":$inst,\"busy\":$busy,\"terminals\":$(json_list "${SAKO_SUPPORTED_TERMINALS[@]}"),\"managed\":$managed,\"backups\":$backups}"
	exit 0
fi
say "SAKO Terminal Theme $SAKO_VERSION ($SAKO_ROOT)"
if [[ -f $SAKO_STATE_DIR/installed ]]; then
	info "Installed: $(installed_field version) on $(installed_field date) from $(installed_field source)"
else
	info "Installed: no"
fi
info "Operation running: $busy"
info "Managed entries: $managed, backups: $backups"
