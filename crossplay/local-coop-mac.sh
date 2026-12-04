#!/bin/sh
# Local co-op on one Mac: starts "OOT Co-op" twice, side by side. Each game takes one controller and reads it
# whichever window is active (nxnative/probe/local_seat.mm). Player 1 plays as from the launcher and hosts;
# player 2 has a folder of its own (save, shader cache, co-op name), no sound, and joins 127.0.0.1.
set -eu
launcher="$HOME/Applications/OOT Co-op.app"
root="$HOME/Library/Application Support/nxnative/0400486024DEC000"
state="$HOME/Library/Application Support/OOT Co-op"
if [ ! -d "$launcher" ] || [ ! -d "$root/save" ] || [ ! -d "$state/mods" ]; then
  echo "Zuerst crossplay/setup-mac.sh ausführen und das Spiel einmal über OOT Co-op starten." >&2
  exit 2
fi
# Two games on one save would overwrite each other's progress.
if pgrep -x dmhost >/dev/null; then
  echo "Es läuft schon ein Spiel. Bitte zuerst beenden." >&2
  exit 2
fi

two="$root/player2"
if [ ! -d "$two/save" ]; then
  echo "Lege den Ordner für Spieler 2 an: eine Kopie deines Solo-Stands und des Shader-Caches."
  mkdir -p "$two"
  # -c clones on APFS: the 1.5 GB cache takes no space until it changes.
  cp -Rc "$root/save" "$two/save"
  if [ -d "$root/pso_archive" ]; then cp -Rc "$root/pso_archive" "$two/pso_archive"; fi
  if [ -f "$root/pso_user.tsv" ]; then cp -c "$root/pso_user.tsv" "$two/pso_user.tsv"; fi
fi
mkdir -p "$two/temp" "$state/player2"
cp -R "$state/mods" "$state/player2/"

# Both games: no settings window, a window instead of full screen, no pause in the background, and only
# GameController's controllers (nxnative's own HID readers would hand a game the other player's controller too).
# Two games share one GPU: at full size each fell to 20 to 45 fps on an M5 Pro (60 alone); half the render
# size, in windows half as wide, held 30 to 60.
set -- --env DM_LAUNCHER=0 --env DM_FULLSCREEN=0 --env DM_FOCUS_KEEP=1 --env DM_RENDER_SCALE=0.5 \
  --env DM_HID_PADS=0 --env DM_GIP_PADS=0 --env DM_XUSB=0
open -n "$launcher" "$@" --env COOP_NXNATIVE_PAD=1
# Player 2: nxnative has one cloud save a title, so this save stays off it; two games' music at once is noise.
open -n "$launcher" "$@" --env COOP_NXNATIVE_PAD=2 --env "COOP_NXNATIVE_STATE=$state/player2" \
  --env "DM_SAVE=$two/save" --env DM_SAVE_SYNC=0 --env "DM_TEMP=$two/temp" --env DM_AUDIO_MUTE=1

cat <<'TEXT'
Zwei Spielfenster starten: links Spieler 1, rechts Spieler 2 (ohne Ton).
Jedes Fenster nimmt einen Controller. Ohne zweiten Controller spielt Spieler 2 mit der Tastatur,
solange sein Fenster das aktive ist.

1. In beiden Fenstern einen Spielstand laden.
2. Linkes Fenster anklicken, Cmd+Shift+M, "Host LAN".
3. Rechtes Fenster anklicken, Cmd+Shift+M, "Join" (127.0.0.1 und das Passwort stehen schon drin).
TEXT
