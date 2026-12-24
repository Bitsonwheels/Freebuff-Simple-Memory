#!/bin/sh
set -eu

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/gortex-uninstall-test.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/home/.local/bin" "$tmp/bin"
cat > "$tmp/bin/gortex" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$GORTEX_TEST_LOG"
exit 0
EOF
chmod +x "$tmp/bin/gortex"
touch "$tmp/home/.local/bin/gortex" "$tmp/home/.local/bin/gortex.previous"
cat > "$tmp/home/.zshrc" <<'EOF'
export FOO=bar
# >>> gortex installer >>>
export PATH="/home/u/.local/bin:$PATH"
# <<< gortex installer <<<
alias ll='ls -la'
EOF

GORTEX_TEST_LOG="$tmp/log" HOME="$tmp/home" ZDOTDIR="$tmp/home" \
	PATH="$tmp/bin:/usr/bin:/bin" sh "$here/uninstall.sh" --yes >/dev/null

[ "$(cat "$tmp/log")" = "uninstall --global --purge --yes" ] || { echo "FAIL: gortex args: $(cat "$tmp/log")"; exit 1; }
grep -q 'export FOO=bar' "$tmp/home/.zshrc" || { echo "FAIL: lost rc content"; exit 1; }
grep -q "alias ll" "$tmp/home/.zshrc" || { echo "FAIL: lost rc content"; exit 1; }
! grep -q 'gortex' "$tmp/home/.zshrc" || { echo "FAIL: PATH block remains"; exit 1; }
[ ! -e "$tmp/home/.local/bin/gortex" ] || { echo "FAIL: binary remains"; exit 1; }
[ ! -e "$tmp/home/.local/bin/gortex.previous" ] || { echo "FAIL: backup remains"; exit 1; }
echo "ok"
