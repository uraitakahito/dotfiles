#!/bin/bash
#
# Tests for statusline.sh: run it on an empty payload with a throwaway state
# dir, with and without the notify.sh pause flag, and compare the bytes.
# The ja_JP.UTF-8 locale is where macOS bash 3.2 broke "$VAR🔕"; where that
# locale is missing, the source check below still catches the pattern.
set -u
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_STATE_HOME="$tmp/state" XDG_CACHE_HOME="$tmp/cache" LANG=ja_JP.UTF-8
unset LC_ALL LC_CTYPE
checks=0 failed=0

# expect NAME ACTUAL WANTED
expect() {
  checks=$((checks + 1))
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got [$2], want [$3]"; failed=$((failed + 1)); fi
}
# head_hex N: the first N bytes of statusline.sh's output, as hex.
head_hex() { echo '{}' | bash "$here/statusline.sh" | head -c "$1" | od -An -tx1 | tr -d ' \n'; }

# The 5h icon (U+F252) comes first when nothing is paused.
expect "not paused: the line starts with the 5h icon" "$(head_hex 3)" "ef8992"

mkdir -p "$XDG_STATE_HOME/claude-notify"
touch "$XDG_STATE_HOME/claude-notify/paused"
# ESC[33m, then 🔕 (f0 9f 94 95), a space and 通知停止中.
expect "paused: yellow 🔕 通知停止中 comes first, intact" "$(head_hex 25)" \
  "1b5b33336df09f949520e9809ae79fa5e5819ce6ada2e4b8ad"

# "$NAME" right before a non-ASCII byte: write "${NAME}" instead.
bad=$(LC_ALL=C grep -nE '\$[A-Za-z_][A-Za-z0-9_]*[^ -~]' "$here/statusline.sh" "$here/statusline-usage-refresh.sh" "$here"/hooks/*.sh)
expect "no \$NAME followed by a non-ASCII byte" "$bad" ""

echo "$checks checks, $failed failed"
[ "$failed" -eq 0 ]
