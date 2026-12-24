#!/bin/sh
set -eu

DATA_DIR="${FREEBUFF_MEMORY_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/freebuff-simple-memory}"
BIN_DIR="${FREEBUFF_MEMORY_BIN:-$HOME/.local/bin}"
VERIFY_CMD="$BIN_DIR/freebuff-memory-verify"

MARK_BEGIN="<!-- >>> freebuff-simple-memory >>> -->"
MARK_END="<!-- <<< freebuff-simple-memory <<< -->"
VERIFY_MARKER="# managed by Freebuff-Simple-Memory"

ok()   { printf 'ok  %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

tmp=""
work_tmp=""
cleanup() {
	[ -z "$tmp" ] || rm -rf "$tmp"
	[ -z "$work_tmp" ] || rm -f "$work_tmp"
}
trap cleanup 0 1 2 15

# Replace a file atomically and keep the mode of an existing target.
replace_file() {
	replace_src=$1
	replace_dst=$2
	links=0
	while [ -L "$replace_dst" ]; do
		links=$((links + 1))
		[ "$links" -le 40 ] || return 1
		link_target=$(readlink -- "$replace_dst") || return 1
		case "$link_target" in
			/*) replace_dst=$link_target ;;
			*) replace_dst=$(dirname -- "$replace_dst")/$link_target ;;
		esac
	done
	if { [ -e "$replace_dst" ] || [ -L "$replace_dst" ]; } && [ ! -f "$replace_dst" ]; then
		return 1
	fi
	work_tmp=$(mktemp "$(dirname -- "$replace_dst")/.freebuff-memory.XXXXXX") || return 1
	if [ -f "$replace_dst" ]; then
		cp -p "$replace_dst" "$work_tmp" || { rm -f "$work_tmp"; work_tmp=""; return 1; }
	else
		cp -p "$replace_src" "$work_tmp" || { rm -f "$work_tmp"; work_tmp=""; return 1; }
	fi
	cat "$replace_src" > "$work_tmp" || { rm -f "$work_tmp"; work_tmp=""; return 1; }
	mv -f "$work_tmp" "$replace_dst" || { rm -f "$work_tmp"; work_tmp=""; return 1; }
	work_tmp=""
	return 0
}

usage() {
	cat <<'EOF'
Usage: uninstall.sh [OPTIONS] [PROJECT_DIR]

Removes the local Freebuff-Simple-Memory installation:
  - the managed AGENTS.md section in every project recorded by install.sh
  - the managed AGENTS.md section in PROJECT_DIR when given
  - the installed reference files, SKILL.md and project list
  - the freebuff-memory-verify command

Memory entries in the MCP store and an account-wide skill uploaded under
Settings > Skills are not touched. Remove them in the app if needed.

Options:
  --project DIR   also clean DIR/AGENTS.md
  -h, --help      show this help

Environment:
  FREEBUFF_MEMORY_HOME   installation directory
  FREEBUFF_MEMORY_BIN    directory containing freebuff-memory-verify
  XDG_DATA_HOME          used when FREEBUFF_MEMORY_HOME is not set
EOF
}

project=""
project_set=0
while [ "$#" -gt 0 ]; do
	case "$1" in
		-h|--help)
			usage
			exit 0
			;;
		--project)
			[ "$#" -ge 2 ] || die "--project needs a directory"
			[ "$project_set" -eq 0 ] || die "only one project directory is allowed"
			project=$2
			project_set=1
			shift 2
			;;
		-*)
			die "unknown option: $1 (try --help)"
			;;
		*)
			[ "$project_set" -eq 0 ] || die "only one project directory is allowed"
			project=$1
			project_set=1
			shift
			;;
	esac
done

if [ "$project_set" -eq 1 ]; then
	[ -n "$project" ] || die "project directory must not be empty"
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/freebuff-memory-uninstall.XXXXXX")

: > "$tmp/projects"
if [ -f "$DATA_DIR/projects" ]; then
	cat "$DATA_DIR/projects" > "$tmp/projects"
fi
if [ "$project_set" -eq 1 ]; then
	if [ -d "$project" ]; then
		(CDPATH= cd -- "$project" && pwd -P) >> "$tmp/projects"
	else
		warn "project directory does not exist: $project"
	fi
fi
sort -u "$tmp/projects" > "$tmp/projects.sorted"

failed=0
while IFS= read -r recorded_project; do
	[ -n "$recorded_project" ] || continue
	[ -d "$recorded_project" ] || continue
	agents_file="$recorded_project/AGENTS.md"
	[ -f "$agents_file" ] || continue
	if [ ! -r "$agents_file" ]; then
		warn "cannot read $agents_file; left unchanged"
		failed=1
		continue
	fi
	grep -qxF "$MARK_BEGIN" "$agents_file" || continue
	if ! grep -qxF "$MARK_END" "$agents_file"; then
		warn "incomplete managed block in $agents_file; left unchanged"
		continue
	fi
	if [ ! -w "$agents_file" ]; then
		warn "cannot update $agents_file; left unchanged"
		failed=1
		continue
	fi
	if ! awk -v begin="$MARK_BEGIN" -v end="$MARK_END" '
		$0 == begin { inside = 1; next }
		inside && $0 == end { inside = 0; next }
		inside { next }
		{ print }
	' "$agents_file" > "$tmp/agents.new"; then
		warn "cannot read $agents_file; left unchanged"
		failed=1
		continue
	fi
	if [ -s "$tmp/agents.new" ] || [ -L "$agents_file" ]; then
		if ! replace_file "$tmp/agents.new" "$agents_file"; then
			warn "cannot update $agents_file; left unchanged"
			failed=1
			continue
		fi
		ok "removed managed memory section from $agents_file"
	elif ! rm -f "$agents_file"; then
		warn "cannot remove $agents_file"
		failed=1
	else
		ok "removed $agents_file"
	fi
done < "$tmp/projects.sorted"

for managed in bootstrap.md memory-guide.md agents-md.md SKILL.md projects; do
	if ! rm -f "$DATA_DIR/$managed"; then
		warn "cannot remove $DATA_DIR/$managed"
		failed=1
	fi
done

if [ -d "$DATA_DIR" ]; then
	if rmdir "$DATA_DIR" 2>/dev/null; then
		ok "removed $DATA_DIR"
	else
		warn "kept $DATA_DIR because it contains files not managed by this installer"
	fi
fi

if [ -e "$VERIFY_CMD" ] || [ -L "$VERIFY_CMD" ]; then
	if [ -f "$VERIFY_CMD" ] && grep -qF "$VERIFY_MARKER" "$VERIFY_CMD"; then
		if rm -f "$VERIFY_CMD"; then
			ok "removed $VERIFY_CMD"
		else
			warn "cannot remove $VERIFY_CMD"
			failed=1
		fi
	else
		warn "kept $VERIFY_CMD because it is not managed by this installer"
	fi
fi

if [ "$failed" -eq 0 ]; then
	printf '\nLocal installation removed.\n\n'
else
	printf '\nerror: some managed files could not be updated or removed.\n\n' >&2
fi

cat <<'EOF'
Not removed automatically:
  - memory entries in the MCP store (bootstrap, preferences, project facts)
  - an account-wide memory-bootstrap skill uploaded under Settings > Skills
Remove those in the app if you no longer need them.
EOF
exit "$failed"
