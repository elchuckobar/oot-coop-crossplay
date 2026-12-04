#!/bin/sh
# Tests crossplay/choose-save-mac.sh without a dialog: a stand-in osascript answers from a list, in a home folder
# of its own. Synthetic files only. Run from anywhere: sh crossplay/choose-save-mac-test.sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/oot-coop-choose.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home"
cat > "$tmp/bin/osascript" <<'FAKE'
#!/bin/sh
# Each call takes the next line of answers: CANCEL exits like a cancelled dialog, a | is a line break.
printf '%s\n' "$*" >> "$FAKE_DIR/calls"
answer=$(sed -n 1p "$FAKE_DIR/answers")
sed 1d "$FAKE_DIR/answers" > "$FAKE_DIR/rest" && mv "$FAKE_DIR/rest" "$FAKE_DIR/answers"
[ "$answer" != CANCEL ] || exit 1
printf '%s\n' "$answer" | tr '|' '\n'
FAKE
chmod +x "$tmp/bin/osascript"
root="$tmp/home/Library/Application Support/nxnative/0400486024DEC000"
mkdir -p "$root/save/slot_00"
echo solo > "$root/save/slot_00/file"
solo="Solo (wie im normalen Zelda)"
new="Neuer Co-op-Spielstand…"

# choose <answer>...: runs the chooser with those dialog answers; its output in $out, its exit code in $code.
choose() {
  : > "$tmp/calls"
  printf '%s\n' "$@" > "$tmp/answers"
  code=0
  out=$(HOME="$tmp/home" FAKE_DIR="$tmp" PATH="$tmp/bin:$PATH" sh "$here/choose-save-mac.sh") || code=$?
}
fail() { echo "FAIL: $*" >&2; exit 1; }
lines() { printf '%s\n%s' "$1" "$2"; }

choose "$solo"
[ "$code" = 0 ] && [ -z "$out" ] || fail "solo: no save folder is named"

choose "$new" "Leer beginnen|Max"
[ "$out" = "$(lines "$root/save-coop-Max" Max)" ] || fail "a new save: its folder and name"
[ -d "$root/save-coop-Max" ] && [ -z "$(ls "$root/save-coop-Max")" ] || fail "a new empty save is an empty folder"

choose "$new" "Kopie vom Solo-Stand| Tom "
[ "$out" = "$(lines "$root/save-coop-Tom" Tom)" ] || fail "the name is trimmed"
[ "$(cat "$root/save-coop-Tom/slot_00/file")" = solo ] || fail "a copy holds the solo save's files"
[ "$(cat "$root/save/slot_00/file")" = solo ] || fail "the solo save is unchanged"

# nxnative's own folders beside a save are not saves, and the choice of last time is selected.
mkdir -p "$root/save-coop-Max-backups" "$root/save-coop-Max.work" "$root/save-coop"
choose "Co-op: Max"
[ "$out" = "$(lines "$root/save-coop-Max" Max)" ] || fail "an existing save is chosen by its name"
grep -q "end run Co-op: Tom $solo Co-op: Max Co-op: Tom $new\$" "$tmp/calls" || fail "the list: $(tail -1 "$tmp/calls")"

choose "$new" "Leer beginnen|a-b" "Leer beginnen| " "Leer beginnen|Anna"
[ "$out" = "$(lines "$root/save-coop-Anna" Anna)" ] || fail "a bad name is asked again"
[ ! -e "$root/save-coop-a-b" ] || fail "a bad name makes no folder"

echo coop > "$root/save-coop-Max/file"
choose "$new" "Kopie vom Solo-Stand|Max"
[ "$(cat "$root/save-coop-Max/file")" = coop ] && [ ! -e "$root/save-coop-Max/slot_00" ] || fail "an existing save is never copied over"

choose CANCEL
[ "$code" = 1 ] && [ -z "$out" ] || fail "cancelled at the list"
choose "$new" CANCEL
[ "$code" = 1 ] && [ -z "$out" ] || fail "cancelled at the name"

choose "$solo"
[ "$(cat "$tmp/home/Library/Application Support/OOT Co-op/last-save")" = "$solo" ] || fail "the last choice is kept"
echo "choose-save-mac: all checks passed"
