# shellcheck shell=bash
# shellcheck disable=SC2034 # globals defined here are used by the scripts that source this file
# SAKO Terminal Theme — machine-readable contract v1 (see docs/integration.md).
#
# With --json every script prints exactly one JSON document on stdout; all
# human text goes to stderr; nothing is interactive. Without --json the
# scripts behave like 1.0.0 (only a concurrent run is now refused, exit 75).

SAKO_CONTRACT=1

# Exit codes (aligned with SAKO OS Theme where they overlap).
EX_OK=0 EX_ERROR=1 EX_RESTORED=2 EX_NOTHING=3 EX_BLOCKED=4 EX_PLAN_CHANGED=5 EX_USAGE=64 EX_BUSY=75

SAKO_JSON=${SAKO_JSON:-0}

# json_enable — call once after option parsing when --json was given:
# fd 3 = the real stdout (the JSON document), stdout → stderr (human text).
json_enable() {
	SAKO_JSON=1
	exec 3>&1 1>&2
	export NO_COLOR=1 SAKO_ASSUME_YES
	_c_b='' _c_r='' _c_red='' _c_grn='' _c_yel='' _c_cyn=''
	# die → one JSON error document with a stable exit code.
	die() {
		err "$*"
		json_error "${SAKO_DIE_STATUS:-error}" "${SAKO_DIE_CODE:-$EX_ERROR}" "$*"
	}
}

# json_str TEXT — a JSON string literal (pure bash, no jq).
json_str() {
	local s=$1 out='' c i code
	s=${s//\\/\\\\}
	s=${s//\"/\\\"}
	s=${s//$'\n'/\\n}
	s=${s//$'\r'/\\r}
	s=${s//$'\t'/\\t}
	if [[ $s == *[[:cntrl:]]* ]]; then
		for ((i = 0; i < ${#s}; i++)); do
			c=${s:i:1}
			if [[ $c == [[:cntrl:]] ]]; then
				printf -v code '\\u%04x' "'$c"
				out+=$code
			else
				out+=$c
			fi
		done
		s=$out
	fi
	printf '"%s"' "$s"
}

# json_list ITEM... — JSON array of strings.
json_list() {
	local first=1 x
	printf '['
	for x in "$@"; do
		((first)) || printf ','
		first=0
		json_str "$x"
	done
	printf ']'
}

# json_join ELEMENT... — comma-joined (for already encoded JSON values).
json_join() {
	local IFS=,
	printf '%s' "$*"
}

# json_emit DOC — print the document on the real stdout (fd 3).
json_emit() { printf '%s\n' "$1" >&3; }

# json_error STATUS CODE MESSAGE — emit an error document and exit.
json_error() {
	json_emit "{\"contract\":$SAKO_CONTRACT,\"status\":$(json_str "$1"),\"error\":$(json_str "$3")$(json_extra)}"
	exit "$2"
}
# Extra fields a script may attach to an error document (e.g. backup_id).
json_extra() {
	[[ -n ${SAKO_CURRENT_BACKUP:-} ]] && printf ',"backup_id":%s' "$(json_str "$SAKO_CURRENT_BACKUP")"
	return 0
}

# usage_error MESSAGE — exit 64 (JSON document in JSON mode).
usage_error() {
	if ((SAKO_JSON)); then
		err "$1"
		json_error usage "$EX_USAGE" "$1"
	fi
	err "$1"
	exit "$EX_USAGE"
}

# --------------------------------------------------------------------------
# Concurrency: one lock for install, update, backup, restore and uninstall.
# A child started by a script that already holds it (update.sh → install.sh)
# inherits the lock through SAKO_LOCK_HELD.
# --------------------------------------------------------------------------
SAKO_LOCK_FILE="$SAKO_STATE_DIR/lock"

lock_busy() { # -> 0 if another process holds the lock (read-only probe)
	[[ -f $SAKO_LOCK_FILE ]] || return 1
	have flock || return 1
	! flock -n "$SAKO_LOCK_FILE" true 2>/dev/null
}

with_lock() {
	[[ ${SAKO_LOCK_HELD:-0} == 1 ]] && return 0
	if ! have flock; then
		((SAKO_JSON)) && json_error error "$EX_ERROR" "flock (util-linux) is required for --json"
		warn "flock not found: running without protection against a parallel run"
		return 0
	fi
	mkdir -p -- "$SAKO_STATE_DIR"
	chmod 700 -- "$SAKO_STATE_DIR"
	exec 9>"$SAKO_LOCK_FILE"
	if ! flock -n 9; then
		if ((SAKO_JSON)); then
			json_error busy "$EX_BUSY" "another SAKO Terminal Theme operation is running"
		fi
		err "Another SAKO Terminal Theme operation is running. Try again when it has finished."
		exit "$EX_BUSY"
	fi
	export SAKO_LOCK_HELD=1
}

# --------------------------------------------------------------------------
# Plan fingerprint: SHA-256 over the version, the selection, the dependency
# decision and every planned operation including the content it would write.
# install.sh --expect-plan FP refuses (exit 5) when the plan is no longer the
# one that was shown.
# --------------------------------------------------------------------------
op_content_digest() { # INDEX -> digest of what the operation writes
	local i=$1
	case ${OP_KIND[$i]} in
	file) sha256_of "${OP_A[$i]}" ;;
	ini) printf '%s\t%s\t%s' "${OP_A[$i]}" "${OP_B[$i]}" "${OP_C[$i]}" | sha256sum | cut -d' ' -f1 ;;
	block) { cat -- "${OP_A[$i]}"; printf '\t%s\t%s' "${OP_B[$i]}" "${OP_C[$i]}"; } | sha256sum | cut -d' ' -f1 ;;
	esac
}

plan_fingerprint() { # VERSION SELECTION DEPS
	local i
	{
		printf 'contract=%s\nversion=%s\nterminals=%s\ndeps=%s\n' "$SAKO_CONTRACT" "$1" "$2" "$3"
		for i in "${!OP_KIND[@]}"; do
			printf '%s\t%s\t%s\t%s\n' "${OP_KIND[$i]}" "${OP_TARGET[$i]}" "${OP_STATUS[$i]}" "$(op_content_digest "$i")"
		done | LC_ALL=C sort
	} | sha256sum | cut -d' ' -f1
}

# JSON array of the planned steps.
plan_steps_json() {
	local i first=1
	printf '['
	for i in "${!OP_KIND[@]}"; do
		((first)) || printf ','
		first=0
		printf '{"kind":%s,"target":%s,"status":%s,"label":%s}' \
			"$(json_str "${OP_KIND[$i]}")" "$(json_str "${OP_TARGET[$i]}")" \
			"$(json_str "${OP_STATUS[$i]}")" "$(json_str "${OP_LABEL[$i]}")"
	done
	printf ']'
}
