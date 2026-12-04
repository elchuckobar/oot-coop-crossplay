#!/bin/sh
# Asks which save this OOT Co-op session plays on, before the game starts (the game mounts its save at start):
# the solo save, or a co-op save of its own, one per friend for example. Prints two lines for the launcher: the
# save folder (empty: the solo save, nxnative's own) and the co-op save's name. Exit 1: cancelled, start nothing.
#
# A co-op save is a folder save-coop-<name> beside nxnative's save, so the pipeline cache next to it is shared and
# crossplay/backup-saves-mac.sh copies it too. nxnative takes another save folder from DM_SAVE in the launch
# environment (its dm/mac/launcher.c); the launcher that calls this sets it.
set -eu

title=0400486024DEC000
root="$HOME/Library/Application Support/nxnative/$title"
last="$HOME/Library/Application Support/OOT Co-op/last-save"
solo="Solo (wie im normalen Zelda)"
new="Neuer Co-op-Spielstand…"

list_script='on run argv
  set chosen to item 1 of argv
  set entries to rest of argv
  tell me to activate
  set picked to choose from list entries with title "OOT Co-op" with prompt "Mit welchem Spielstand spielen?" default items {chosen} OK button name "Spielen" cancel button name "Abbrechen"
  if picked is false then error number -128
  return item 1 of picked
end run'
name_script='on run argv
  tell me to activate
  set answer to display dialog (item 1 of argv) default answer "" with title "OOT Co-op" buttons {"Abbrechen", "Kopie vom Solo-Stand", "Leer beginnen"} default button "Leer beginnen" cancel button "Abbrechen"
  return (button returned of answer) & linefeed & (text returned of answer)
end run'

# nxnative keeps <save>-backups, <save>.work, <save>.users and <save>_device beside a save folder. A name holds none
# of the characters those endings start with, and no slash, so a folder save-coop-<name> is always a save.
valid() {
  case "$1" in ''|*[-._/]*) return 1 ;; esac
}

saves() {
  for dir in "$root"/save-coop-*; do
    [ -d "$dir" ] || continue
    name=${dir##*/save-coop-}
    if valid "$name"; then printf 'Co-op: %s\n' "$name"; fi
  done
}

set -- "$solo"
found=$(saves)   # before set -f: saves lists the folders with a pattern
old_ifs=$IFS
IFS='
'
set -f
for item in $found; do set -- "$@" "$item"; done
set +f
IFS=$old_ifs
set -- "$@" "$new"

# The choice of last time is selected: Return starts with it.
chosen=$solo
if [ -f "$last" ]; then
  before=$(cat "$last")
  for item in "$@"; do [ "$item" != "$before" ] || chosen=$before; done
fi
picked=$(osascript -e "$list_script" "$chosen" "$@") || exit 1

case "$picked" in
  "$solo")
    name= ;;
  "$new")
    prompt="Name für den neuen Co-op-Spielstand, zum Beispiel der deines Freundes:"
    while :; do
      answer=$(osascript -e "$name_script" "$prompt") || exit 1
      button=$(printf '%s\n' "$answer" | sed -n 1p)
      name=$(printf '%s\n' "$answer" | sed -n 2p | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
      if valid "$name"; then break; fi
      prompt="Der Name darf nicht leer sein und kein - . _ / enthalten. Name für den neuen Co-op-Spielstand:"
    done
    # A save of that name is kept as it is: nothing is ever copied over a save.
    if [ ! -d "$root/save-coop-$name" ] && [ "$button" = "Kopie vom Solo-Stand" ] && [ -d "$root/save" ]; then
      cp -Rc "$root/save" "$root/save-coop-$name"
    fi ;;
  *)
    name=${picked#Co-op: } ;;
esac

mkdir -p "$(dirname "$last")"
if [ -z "$name" ]; then
  printf '%s\n' "$solo" > "$last"
  printf '\n\n'
else
  mkdir -p "$root/save-coop-$name"
  printf 'Co-op: %s\n' "$name" > "$last"
  printf '%s\n%s\n' "$root/save-coop-$name" "$name"
fi
