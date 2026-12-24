#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
ROOT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd -P)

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
Usage: install.sh [OPTIONS] [PROJECT_DIR]

Installs the Freebuff-Simple-Memory toolkit for the current user:
  - reference files and an upload-ready SKILL.md under
    ${XDG_DATA_HOME:-~/.local/share}/freebuff-simple-memory
  - the freebuff-memory-verify command in ~/.local/bin

With a project directory, the memory section is also added to
PROJECT_DIR/AGENTS.md between managed markers. Running the script again
replaces the managed section instead of adding a duplicate.

The script does not write to the memory store. Add the bootstrap and
preferences entries as described in docs/quickstart.md.

Options:
  --project DIR   also update DIR/AGENTS.md
  -h, --help      show this help

Environment:
  FREEBUFF_MEMORY_HOME   installation directory
  FREEBUFF_MEMORY_BIN    directory for freebuff-memory-verify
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
	[ -d "$project" ] || die "project directory does not exist: $project"
	project=$(CDPATH= cd -- "$project" && pwd -P)
	[ -w "$project" ] || die "project directory is not writable: $project"
	agents_file="$project/AGENTS.md"
	if [ -e "$agents_file" ] || [ -L "$agents_file" ]; then
		[ -f "$agents_file" ] || die "$agents_file is not a regular file"
		[ -r "$agents_file" ] || die "$agents_file is not readable"
		[ -w "$agents_file" ] || die "$agents_file is not writable"
	fi
fi

for source in \
	skill/memory-bootstrap.md \
	bootstrap/bootstrap.md \
	guide/memory-guide.md \
	agents-md/memory.md \
	scripts/verify-backup.py
do
	[ -f "$ROOT_DIR/$source" ] || die "missing project file: $ROOT_DIR/$source"
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/freebuff-memory-install.XXXXXX")

# Build an upload-ready skill from the single source in skill/memory-bootstrap.md.
awk '
	/^\*\*Description\*\* field/ { capture = 1; next }
	capture && /^> / { sub(/^> /, ""); print; exit }
' "$ROOT_DIR/skill/memory-bootstrap.md" > "$tmp/description"
[ -s "$tmp/description" ] || die "could not read the skill description"

awk '
	/^```markdown$/ { if (!inside) { inside = 1; next } }
	inside && /^```$/ { exit }
	inside { print }
' "$ROOT_DIR/skill/memory-bootstrap.md" > "$tmp/instructions"
[ -s "$tmp/instructions" ] || die "could not read the skill instructions"

mkdir "$tmp/stage"
{
	printf '%s\n' '---' 'name: memory-bootstrap' 'description: >-'
	sed 's/^/  /' "$tmp/description"
	printf '%s\n' 'license: MIT' '---' '' '<!-- managed by Freebuff-Simple-Memory installer -->' ''
	cat "$tmp/instructions"
} > "$tmp/stage/SKILL.md"
cp "$ROOT_DIR/bootstrap/bootstrap.md" "$tmp/stage/bootstrap.md"
cp "$ROOT_DIR/guide/memory-guide.md" "$tmp/stage/memory-guide.md"
cp "$ROOT_DIR/agents-md/memory.md" "$tmp/stage/agents-md.md"
{
	printf '%s\n' '#!/usr/bin/env python3' "$VERIFY_MARKER"
	tail -n +2 "$ROOT_DIR/scripts/verify-backup.py"
} > "$tmp/stage/freebuff-memory-verify"
chmod 755 "$tmp/stage/freebuff-memory-verify"

if [ "$project_set" -eq 1 ]; then
	awk '
		/^```markdown$/ { if (!inside) { inside = 1; next } }
		inside && /^```$/ { exit }
		inside { print }
	' "$ROOT_DIR/agents-md/memory.md" > "$tmp/section"
	[ -s "$tmp/section" ] || die "could not read the AGENTS.md section"

	{
		printf '%s\n\n' "$MARK_BEGIN"
		cat "$tmp/section"
		printf '\n%s\n' "$MARK_END"
	} > "$tmp/block"

	if [ -f "$agents_file" ] && grep -qxF "$MARK_BEGIN" "$agents_file"; then
		grep -qxF "$MARK_END" "$agents_file" || die "incomplete managed block in $agents_file; repair or remove it first"
		awk -v begin="$MARK_BEGIN" -v end="$MARK_END" -v block="$tmp/block" '
			$0 == begin {
				if (!replaced) {
					while ((getline line < block) > 0) print line
					close(block)
					replaced = 1
				}
				inside = 1
				next
			}
			inside && $0 == end { inside = 0; next }
			inside { next }
			{ print }
		' "$agents_file" > "$tmp/agents.new"
	elif [ -f "$agents_file" ]; then
		cat "$agents_file" > "$tmp/agents.new"
		if [ -s "$tmp/agents.new" ] && [ "$(tail -c 1 "$tmp/agents.new" | wc -l)" -eq 0 ]; then
			printf '\n' >> "$tmp/agents.new"
		fi
		cat "$tmp/block" >> "$tmp/agents.new"
	else
		cat "$tmp/block" > "$tmp/agents.new"
	fi
fi

if [ -L "$VERIFY_CMD" ] || { [ -e "$VERIFY_CMD" ] && ! grep -qF "$VERIFY_MARKER" "$VERIFY_CMD" 2>/dev/null; }; then
	die "$VERIFY_CMD already exists and is not managed by this installer"
fi

mkdir -p "$DATA_DIR" "$BIN_DIR"

replace_file "$tmp/stage/SKILL.md" "$DATA_DIR/SKILL.md" || die "could not write $DATA_DIR/SKILL.md"
replace_file "$tmp/stage/bootstrap.md" "$DATA_DIR/bootstrap.md" || die "could not write $DATA_DIR/bootstrap.md"
replace_file "$tmp/stage/memory-guide.md" "$DATA_DIR/memory-guide.md" || die "could not write $DATA_DIR/memory-guide.md"
replace_file "$tmp/stage/agents-md.md" "$DATA_DIR/agents-md.md" || die "could not write $DATA_DIR/agents-md.md"
replace_file "$tmp/stage/freebuff-memory-verify" "$VERIFY_CMD" || die "could not write $VERIFY_CMD"

ok "installed toolkit in $DATA_DIR"
ok "prepared upload-ready skill: $DATA_DIR/SKILL.md"
ok "installed backup check: $VERIFY_CMD"

if [ "$project_set" -eq 1 ]; then
	projects_file="$DATA_DIR/projects"
	if [ ! -f "$projects_file" ] || ! grep -qxF "$project" "$projects_file"; then
		if [ -f "$projects_file" ]; then
			cat "$projects_file" > "$tmp/projects.new"
		else
			: > "$tmp/projects.new"
		fi
		printf '%s\n' "$project" >> "$tmp/projects.new"
		replace_file "$tmp/projects.new" "$projects_file" || die "could not update $projects_file"
	fi
	replace_file "$tmp/agents.new" "$agents_file" || die "could not update $agents_file"
	ok "updated $agents_file"
fi

case ":${PATH:-}:" in
	*":$BIN_DIR:"*) ;;
	*) warn "$BIN_DIR is not in PATH; add it to use freebuff-memory-verify directly" ;;
esac

cat <<EOF

Next steps:
  1. Upload $DATA_DIR/SKILL.md as an account-wide skill under Settings > Skills.
  2. Store the bootstrap entry from $DATA_DIR/bootstrap.md in topic _bootstrap.
  3. Store your preferences in topic preferences (or vorlieben in a German store).
  4. For backups, use: freebuff-memory-verify --old OLD.md --new NEW.md
EOF
