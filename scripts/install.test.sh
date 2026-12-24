#!/bin/sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/freebuff-memory-test.XXXXXX")
trap 'chmod -R u+rw "$tmp" 2>/dev/null || true; rm -rf "$tmp"' 0 1 2 15

home="$tmp/home"
project="$home/my project"
data="$home/.local/share/freebuff-simple-memory"
verify="$home/.local/bin/freebuff-memory-verify"
mkdir -p "$project" "$home/.local/bin"

cat > "$project/AGENTS.md" <<'EOF'
# Project rules

Keep this line exactly as it is.
EOF
cp "$project/AGENTS.md" "$tmp/AGENTS.original"

run_install() {
	install_project=${1:-$project}
	HOME="$home" XDG_DATA_HOME="$home/.local/share" PATH="/usr/bin:/bin" \
		sh "$here/install.sh" --project "$install_project" >/dev/null
}

run_uninstall() {
	HOME="$home" XDG_DATA_HOME="$home/.local/share" PATH="/usr/bin:/bin" \
		sh "$here/uninstall.sh" "$@" >/dev/null
}

run_install

[ -f "$data/SKILL.md" ] || { echo "FAIL: SKILL.md missing"; exit 1; }
[ -f "$data/bootstrap.md" ] || { echo "FAIL: bootstrap.md missing"; exit 1; }
[ -f "$data/memory-guide.md" ] || { echo "FAIL: memory-guide.md missing"; exit 1; }
[ -f "$data/agents-md.md" ] || { echo "FAIL: agents-md.md missing"; exit 1; }
[ -x "$verify" ] || { echo "FAIL: verify command missing or not executable"; exit 1; }
[ "$(sed -n '1p' "$data/SKILL.md")" = "---" ] || { echo "FAIL: SKILL.md frontmatter missing"; exit 1; }
grep -q '^name: memory-bootstrap$' "$data/SKILL.md" || { echo "FAIL: skill name missing"; exit 1; }
grep -q '^description: >-$' "$data/SKILL.md" || { echo "FAIL: description missing"; exit 1; }
grep -q '^# Memory: read and maintain the bootstrap$' "$data/SKILL.md" || { echo "FAIL: skill instructions missing"; exit 1; }
python3 "$verify" --self-test >/dev/null || { echo "FAIL: verify command self-test failed"; exit 1; }

grep -q '^<!-- >>> freebuff-simple-memory >>> -->$' "$project/AGENTS.md" || { echo "FAIL: AGENTS marker missing"; exit 1; }
grep -q '^## 💾 Memory (MCP `memory`)$' "$project/AGENTS.md" || { echo "FAIL: memory section missing"; exit 1; }
grep -q '^Keep this line exactly as it is\.$' "$project/AGENTS.md" || { echo "FAIL: existing AGENTS content lost"; exit 1; }

cp "$project/AGENTS.md" "$tmp/AGENTS.installed"
run_install
cmp -s "$tmp/AGENTS.installed" "$project/AGENTS.md" || { echo "FAIL: install is not idempotent"; exit 1; }

run_uninstall
cmp -s "$tmp/AGENTS.original" "$project/AGENTS.md" || { echo "FAIL: AGENTS.md was not restored"; exit 1; }
[ ! -e "$data" ] || { echo "FAIL: data directory remains"; exit 1; }
[ ! -e "$verify" ] || { echo "FAIL: verify command remains"; exit 1; }

run_uninstall
[ -d "$project" ] || { echo "FAIL: project directory removed"; exit 1; }
[ -f "$project/AGENTS.md" ] || { echo "FAIL: unmanaged AGENTS.md removed"; exit 1; }

invalid_project="$tmp/invalid project"
mkdir -p "$invalid_project"
cat > "$invalid_project/AGENTS.md" <<'EOF'
# Invalid project

<!-- >>> freebuff-simple-memory >>> -->
incomplete block
EOF
cp "$invalid_project/AGENTS.md" "$tmp/AGENTS.invalid"
if run_install "$invalid_project" >/dev/null 2>&1; then
	echo "FAIL: incomplete managed block was accepted"; exit 1
fi
cmp -s "$tmp/AGENTS.invalid" "$invalid_project/AGENTS.md" || { echo "FAIL: invalid AGENTS.md was changed"; exit 1; }
[ ! -e "$data" ] || { echo "FAIL: data installed after invalid AGENTS.md"; exit 1; }
[ ! -e "$verify" ] || { echo "FAIL: verify command installed after invalid AGENTS.md"; exit 1; }

readonly_project="$tmp/readonly project"
mkdir -p "$readonly_project"
printf '# Read-only project\n' > "$readonly_project/AGENTS.md"
cp "$readonly_project/AGENTS.md" "$tmp/AGENTS.readonly"
chmod 444 "$readonly_project/AGENTS.md"
if run_install "$readonly_project" >/dev/null 2>&1; then
	echo "FAIL: read-only AGENTS.md was accepted"; exit 1
fi
cmp -s "$tmp/AGENTS.readonly" "$readonly_project/AGENTS.md" || { echo "FAIL: read-only AGENTS.md was changed"; exit 1; }
[ ! -e "$data" ] || { echo "FAIL: data installed for read-only AGENTS.md"; exit 1; }
[ ! -e "$verify" ] || { echo "FAIL: verify command installed for read-only AGENTS.md"; exit 1; }
chmod 644 "$readonly_project/AGENTS.md"

ok_project="$tmp/partial-ok"
blocked_project="$tmp/partial-blocked"
mkdir -p "$ok_project" "$blocked_project"
printf '# Ok project\n' > "$ok_project/AGENTS.md"
printf '# Blocked project\n' > "$blocked_project/AGENTS.md"
cp "$ok_project/AGENTS.md" "$tmp/AGENTS.ok.original"
cp "$blocked_project/AGENTS.md" "$tmp/AGENTS.blocked.original"
run_install "$ok_project"
run_install "$blocked_project"
cp "$blocked_project/AGENTS.md" "$tmp/AGENTS.blocked.installed"
chmod 444 "$blocked_project/AGENTS.md"
if run_uninstall >/dev/null 2>&1; then
	echo "FAIL: uninstall reported success with a read-only AGENTS.md"; exit 1
fi
cmp -s "$tmp/AGENTS.blocked.installed" "$blocked_project/AGENTS.md" || { echo "FAIL: blocked AGENTS.md was changed"; exit 1; }
cmp -s "$tmp/AGENTS.ok.original" "$ok_project/AGENTS.md" || { echo "FAIL: other project was not cleaned after a partial failure"; exit 1; }
[ ! -e "$data" ] || { echo "FAIL: data directory remains after partial failure"; exit 1; }
[ ! -e "$verify" ] || { echo "FAIL: verify command remains after partial failure"; exit 1; }
chmod 644 "$blocked_project/AGENTS.md"
run_uninstall --project "$blocked_project" >/dev/null 2>&1
cmp -s "$tmp/AGENTS.blocked.original" "$blocked_project/AGENTS.md" || { echo "FAIL: blocked AGENTS.md was not restored on retry"; exit 1; }

symlink_project="$tmp/symlink-project"
symlink_target="$tmp/symlink-target.md"
mkdir -p "$symlink_project"
printf '# Shared rules\n' > "$symlink_target"
cp "$symlink_target" "$tmp/AGENTS.symlink.original"
ln -s ../symlink-target.md "$symlink_project/AGENTS.md"
run_install "$symlink_project"
[ -L "$symlink_project/AGENTS.md" ] || { echo "FAIL: install replaced symlinked AGENTS.md"; exit 1; }
[ "$(readlink "$symlink_project/AGENTS.md")" = "../symlink-target.md" ] || { echo "FAIL: install changed symlink target path"; exit 1; }
grep -q '^## 💾 Memory (MCP `memory`)$' "$symlink_target" || { echo "FAIL: install did not update symlink target"; exit 1; }
grep -q '^# Shared rules$' "$symlink_target" || { echo "FAIL: symlink target content lost"; exit 1; }
run_uninstall
[ -L "$symlink_project/AGENTS.md" ] || { echo "FAIL: uninstall replaced symlinked AGENTS.md"; exit 1; }
[ "$(readlink "$symlink_project/AGENTS.md")" = "../symlink-target.md" ] || { echo "FAIL: uninstall changed symlink target path"; exit 1; }
cmp -s "$tmp/AGENTS.symlink.original" "$symlink_target" || { echo "FAIL: uninstall did not restore symlink target"; exit 1; }
[ ! -e "$data" ] || { echo "FAIL: data directory remains after symlink test"; exit 1; }
[ ! -e "$verify" ] || { echo "FAIL: verify command remains after symlink test"; exit 1; }

echo "ok"
