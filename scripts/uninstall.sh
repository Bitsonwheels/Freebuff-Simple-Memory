#!/bin/sh
set -eu

GORTEX_BIN="gortex"
GORTEX_CASK="gortex"
GORTEX_TAP="zzet/tap"
MARKER_BEGIN="# >>> gortex installer >>>"
MARKER_END="# <<< gortex installer <<<"

if [ -t 1 ] && command -v tput >/dev/null 2>&1 && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
	C_BOLD="$(tput bold)"
	C_RED="$(tput setaf 1)"
	C_GREEN="$(tput setaf 2)"
	C_YELLOW="$(tput setaf 3)"
	C_BLUE="$(tput setaf 4)"
	C_RESET="$(tput sgr0)"
else
	C_BOLD=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_RESET=""
fi

info() { printf '%s==>%s %s\n' "${C_BLUE}${C_BOLD}" "${C_RESET}" "$1"; }
ok()   { printf '%s ok%s  %s\n' "${C_GREEN}${C_BOLD}" "${C_RESET}" "$1"; }
warn() { printf '%s  !%s  %s\n' "${C_YELLOW}${C_BOLD}" "${C_RESET}" "$1" >&2; }
die()  { printf '%s  x%s  %s\n' "${C_RED}${C_BOLD}" "${C_RESET}" "$1" >&2; exit 1; }

usage() {
	cat <<'EOF'
Usage: uninstall.sh [-y|--yes]

Removes Gortex from this machine:
  - user-wide agent config, daemon, service unit and ~/.gortex data
    (via: gortex uninstall --global --purge)
  - the Homebrew cask when installed with brew
  - the PATH block written by scripts/install.sh from shell rc files
  - the binary and .previous backup when installed by scripts/install.sh

Options:
  -y, --yes   skip the gortex uninstall confirmation wizard
EOF
}

yes_flag=""
for arg in "$@"; do
	case "$arg" in
		-y|--yes) yes_flag="--yes" ;;
		-h|--help) usage; exit 0 ;;
		*) die "unknown argument: $arg (try --help)" ;;
	esac
done

bin_dir="${GORTEX_INSTALL_DIR:-$HOME/.local/bin}"

gortex_bin="$(command -v "$GORTEX_BIN" 2>/dev/null || true)"
if [ -z "$gortex_bin" ] && [ -x "$bin_dir/$GORTEX_BIN" ]; then
	gortex_bin="$bin_dir/$GORTEX_BIN"
fi

purged=0
if [ -n "$gortex_bin" ]; then
	info "running $GORTEX_BIN uninstall --global --purge"
	if "$gortex_bin" uninstall --global --purge ${yes_flag:+"$yes_flag"}; then
		purged=1
		ok "gortex user config and runtime removed"
	else
		warn "gortex uninstall failed; rerun manually: $gortex_bin uninstall --global --purge --yes"
	fi
else
	warn "$GORTEX_BIN binary not found; skipping machine-level purge"
fi

# Homebrew installs own the binary as a cask; remove it through brew.
if command -v brew >/dev/null 2>&1; then
	if brew list --cask "$GORTEX_CASK" >/dev/null 2>&1; then
		info "uninstalling Homebrew cask $GORTEX_CASK"
		if brew uninstall --cask "$GORTEX_CASK"; then
			ok "removed Homebrew cask $GORTEX_CASK"
		else
			warn "brew uninstall --cask $GORTEX_CASK failed"
		fi
		if brew tap | grep -qx "$GORTEX_TAP"; then
			info "tap $GORTEX_TAP kept; remove with: brew untap $GORTEX_TAP"
		fi
	fi
fi

remove_path_blocks() {
	rc_list="$HOME/.bashrc
$HOME/.bash_profile
$HOME/.zshrc
${ZDOTDIR:-$HOME}/.zshrc
$HOME/.config/fish/config.fish
$HOME/.profile"
	old_ifs="$IFS"
	IFS='
'
	for rc in $rc_list; do
		[ -n "$rc" ] || continue
		[ -f "$rc" ] || continue
		grep -qF "$MARKER_BEGIN" "$rc" 2>/dev/null || continue
		tmp="$(mktemp "${TMPDIR:-/tmp}/gortex-rc.XXXXXX" 2>/dev/null)" || { warn "cannot create temp file for $rc"; continue; }
		if awk -v b="$MARKER_BEGIN" -v e="$MARKER_END" '
			$0 == b { inblock = 1; next }
			inblock && $0 == e { inblock = 0; next }
			inblock { next }
			{ print }
		' "$rc" > "$tmp"; then
			cat "$tmp" > "$rc"
			ok "removed PATH block from $(printf '%s' "$rc" | sed "s|^$HOME|~|")"
		else
			warn "failed to clean $rc"
		fi
		rm -f "$tmp"
	done
	IFS="$old_ifs"
}

remove_path_blocks

# gortex uninstall --purge removes installer-script binaries itself. Clean up
# leftovers when it did not run (missing or stale binary) or succeeded.
if [ "$purged" -eq 1 ] || [ -z "$gortex_bin" ]; then
	for f in "$bin_dir/$GORTEX_BIN" "$bin_dir/$GORTEX_BIN.previous"; do
		if [ -e "$f" ] || [ -L "$f" ]; then
			if rm -f "$f"; then
				ok "removed $f"
			else
				warn "could not remove $f"
			fi
		fi
	done
fi

if command -v "$GORTEX_BIN" >/dev/null 2>&1; then
	warn "$GORTEX_BIN still present at $(command -v "$GORTEX_BIN")"
fi
if [ -e "$HOME/.gortex" ]; then
	warn "$HOME/.gortex still present; run 'gortex uninstall --global --purge --yes' to remove it"
fi

printf '\nOpen a new shell so the removed PATH entry is gone.\n\n'
