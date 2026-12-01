#!/usr/bin/env bash
# SAKO Terminal Theme — list and restore backups.
# Copyright (C) 2026 Marcin Sakowski. SPDX-License-Identifier: AGPL-3.0-or-later
set -Eeuo pipefail
SAKO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck source=../lib/common.sh
. "$SAKO_ROOT/lib/common.sh"
# shellcheck source=../lib/contract.sh
. "$SAKO_ROOT/lib/contract.sh"

usage() {
	cat <<USAGE
Usage: scripts/restore.sh [--list | --latest | --show ID | ID] [--yes]

  (no argument)  list backups and ask which one to restore
  --list         list backups (newest last)
  --show ID      show the files in a backup
  --latest       restore the newest backup
  ID             restore that backup
  -y, --yes      do not ask for confirmation
  -n, --dry-run  with ID: show what restoring would do; change nothing
      --json     machine-readable (contract v1): --list, --dry-run ID, --yes ID

Every file in the backup is put back exactly as it was (content, mode);
files that did not exist at backup time are removed. A "pre-restore"
backup is taken first, so a restore can itself be undone.
USAGE
}

SAKO_ASSUME_YES=0 ID='' MODE=pick JSON=0 DRY_RUN=0
for a in "$@"; do [[ $a == --json ]] && JSON=1 && json_enable && break; done
while (($#)); do
	case $1 in
	-h | --help) usage && exit 0 ;;
	-y | --yes) SAKO_ASSUME_YES=1 ;;
	-n | --dry-run) DRY_RUN=1 ;;
	--json) ;;
	--list) MODE=list ;;
	--latest) MODE=latest ;;
	--show)
		MODE=show
		ID=${2-}
		shift
		;;
	-*) ((JSON)) && usage_error "Unknown option: $1"; die "Unknown option: $1" ;;
	*) MODE=id ID=$1 ;;
	esac
	shift
done
export SAKO_ASSUME_YES

valid_id() { [[ $1 =~ ^[0-9A-Za-z._-]+$ ]]; }
if ((JSON)); then
	case $MODE in
	list)
		items=()
		while IFS=$'\t' read -r id date n reason; do
			[[ -n $id ]] || continue
			ver=$(sed -n 's/^version=//p' "$SAKO_BACKUP_DIR/$id/info" 2>/dev/null)
			items+=("{\"id\":$(json_str "$id"),\"date\":$(json_str "$date"),\"reason\":$(json_str "$reason"),\"version\":$(json_str "$ver"),\"files\":${n%% *}}")
		done < <(backup_list)
		json_emit "{\"contract\":$SAKO_CONTRACT,\"backups\":[$(json_join "${items[@]}")]}"
		exit 0
		;;
	id) ;;
	*) usage_error "--json needs --list, or a backup ID with --dry-run or --yes" ;;
	esac
	valid_id "$ID" || usage_error "Invalid backup id '$ID'"
	[[ -f $SAKO_BACKUP_DIR/$ID/backup.tsv ]] || json_error not-found "$EX_ERROR" "Backup '$ID' not found"
	if ((DRY_RUN)); then
		files=()
		while IFS=$'\t' read -r path state _ _; do
			if [[ $state == present ]]; then action=restore
			elif [[ -e $path || -L $path ]]; then action=remove
			else action=none; fi
			files+=("{\"path\":$(json_str "$path"),\"action\":\"$action\"}")
		done <"$SAKO_BACKUP_DIR/$ID/backup.tsv"
		json_emit "{\"contract\":$SAKO_CONTRACT,\"id\":$(json_str "$ID"),\"files\":[$(json_join "${files[@]}")]}"
		exit 0
	fi
	[[ $SAKO_ASSUME_YES == 1 ]] || usage_error "--json restores only with --yes (or use --dry-run)"
	with_lock
	status=restored code=0
	backup_restore "$ID" || { status=restore-incomplete code=$EX_ERROR; }
	json_emit "{\"contract\":$SAKO_CONTRACT,\"status\":\"$status\",\"id\":$(json_str "$ID"),\"restored\":$(json_list "${RESTORED_PATHS[@]}"),\"errors\":$(json_list "${RESTORE_ERRORS[@]}"),\"pre_restore_backup\":$(json_str "$PRE_RESTORE_ID")}"
	exit "$code"
fi

mapfile -t rows < <(backup_list)
if ((${#rows[@]} == 0)); then
	info "No backups in ${SAKO_BACKUP_DIR/#$HOME/\~}"
	exit 0
fi
print_rows() {
	local i
	for i in "${!rows[@]}"; do
		IFS=$'\t' read -r id date n reason <<<"${rows[$i]}"
		printf '  %2d) %-20s %-26s %-9s %s\n' "$((i + 1))" "$id" "$date" "$n" "$reason"
	done
}
show() {
	local f=$SAKO_BACKUP_DIR/$1/backup.tsv
	[[ -f $f ]] || die "Backup '$1' not found"
	awk -F'\t' '{ printf "    %-8s %s\n", $2, $1 }' "$f"
}

case $MODE in
list)
	print_rows
	exit 0
	;;
show)
	show "$ID"
	exit 0
	;;
latest) IFS=$'\t' read -r ID _ <<<"${rows[-1]}" ;;
pick)
	print_rows
	if [[ $SAKO_ASSUME_YES == 1 || ! -t 0 ]]; then
		info "Choose one: scripts/restore.sh <ID>"
		exit 0
	fi
	read -r -p "Restore which backup (number, empty to cancel)? " n
	[[ $n =~ ^[0-9]+$ && $n -ge 1 && $n -le ${#rows[@]} ]] || die "Cancelled."
	IFS=$'\t' read -r ID _ <<<"${rows[$((n - 1))]}"
	;;
esac

valid_id "$ID" || die "Invalid backup id '$ID'"
step "Backup $ID"
show "$ID"
if ((DRY_RUN)); then
	info "Dry run: nothing was changed."
	exit 0
fi
with_lock
confirm "Restore these files to the state of backup $ID?" || die "Cancelled. Nothing was changed."
if backup_restore "$ID"; then
	ok "Restore complete and verified (checksums match). Open a new terminal to see it."
else
	die "Restore finished with errors (see above)."
fi
