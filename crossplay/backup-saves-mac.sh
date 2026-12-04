#!/bin/sh
# Copies the nxnative data of Ocarina of Time (settings and saves) to a dated backup folder.
# Only copies: nothing is moved or deleted. Run it before every co-op session.
#
#   sh crossplay/backup-saves-mac.sh            # backup to ~/Documents/OoT Spielstand-Backups
#   sh crossplay/backup-saves-mac.sh /Volumes/Stick/Backups   # or to another folder
set -eu

title=0400486024DEC000
src="$HOME/Library/Application Support/nxnative/$title"
dest_root=${1:-"$HOME/Documents/OoT Spielstand-Backups"}

if [ ! -d "$src" ]; then
  echo "Kein nxnative-Ordner für das Spiel gefunden: $src"
  echo "Spiel einmal starten und speichern, oder den Ordner im Finder suchen (Gehe zu → Gehe zum Ordner)."
  exit 1
fi

if pgrep -fiq "nxnative|OOT Co-op"; then
  echo "Hinweis: Das Spiel scheint noch zu laufen. Für ein sauberes Backup erst beenden und dann erneut starten."
fi

stamp=$(date +%Y-%m-%d_%H-%M-%S)
dest="$dest_root/$stamp"
mkdir -p "$dest"
# pso_archive is nxnative's pipeline cache (1.5 GB here, rebuilt on demand) and temp is scratch; the saves are in save
rsync -a --exclude pso_archive --exclude temp "$src" "$dest/"
size=$(du -sh "$dest" | cut -f1)
echo "Backup fertig: $dest ($size)"
echo "Wiederherstellen: Spiel beenden, dann den Ordner save aus $dest/$title nach"
echo "  $src/"
echo "kopieren und den vorhandenen ersetzen."
