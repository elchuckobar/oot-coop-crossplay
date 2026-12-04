#!/bin/sh
# Sets up Squadala! co-op for the nxnative Mac build, from this checkout, in one run:
# checks the tools, builds the puppet pack from your own game data, builds the co-op
# libraries and installs the "OOT Co-op" launcher in ~/Applications.
#
#   sh crossplay/setup-mac.sh "/path/to/your nxnative game.app" "/path/to/your/game.nup"
#
# Without arguments it asks for both paths (you can drag the files into the Terminal window).
# The second path may also be an extracted RomFS folder. Nothing from the game leaves your Mac.
# Optional: an AppIcon.icns in ~/Library/Application Support/OOT Co-op Setup becomes the launcher's icon.
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo"

say() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nFehler: %s\n' "$*" >&2; exit 1; }
unquote() { printf '%s' "$1" | sed -e "s/^[\"']//" -e "s/[\"']\$//" -e 's/[[:space:]]*$//' -e 's/\\ / /g'; }

say "Prüfe den Mac"
[ "$(uname -s)" = Darwin ] || fail "Das Skript läuft nur auf macOS."
[ "$(uname -m)" = arm64 ] || fail "Nur Apple Silicon (M1 oder neuer) wird unterstützt."
xcode-select -p >/dev/null 2>&1 || fail "Xcode Command Line Tools fehlen: xcode-select --install ausführen, danach dieses Skript erneut starten."
command -v cmake >/dev/null 2>&1 || fail "CMake fehlt: brew install cmake (oder von cmake.org installieren)."
command -v python3 >/dev/null 2>&1 || fail "Python 3 fehlt: brew install python."
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' || fail "Python 3.10 oder neuer wird gebraucht: brew install python."

app=${1:-}
src=${2:-}
if [ -z "$app" ]; then
  printf 'Pfad zu deiner nxnative-Spiel-App (.app hier ins Fenster ziehen, dann Enter): '
  IFS= read -r app
fi
if [ -z "$src" ]; then
  printf 'Pfad zu deinen Spieldaten (.nup oder RomFS-Ordner hier ins Fenster ziehen, dann Enter): '
  IFS= read -r src
fi
app=$(unquote "$app")
src=$(unquote "$src")
[ -f "$app/Contents/Info.plist" ] || fail "Das ist keine App: $app"
[ -e "$src" ] || fail "Spieldaten nicht gefunden: $src"

work="$HOME/Library/Application Support/OOT Co-op Setup"
venv="$work/pack-env"
puppet="$work/puppet"
mkdir -p "$work"

say "Sichere deine bisherigen Spielstände (nur Kopie, nichts wird verschoben)"
sh "$repo/crossplay/backup-saves-mac.sh" || echo "Kein Backup gemacht (siehe oben). Weiter mit dem Setup."

say "Python-Umgebung für den Puppet-Pack"
[ -x "$venv/bin/python" ] || python3 -m venv "$venv"
"$venv/bin/python" -m pip install --quiet --upgrade pip
"$venv/bin/python" -m pip install --quiet zstandard

say "Baue den Puppet-Pack aus deinen eigenen Spieldaten (kann ein paar Minuten dauern)"
"$venv/bin/python" -m tools.puppet_pack.build --romfs "$src" --mod-dir "$puppet" --no-hud --look-slots 0

say "Baue die Co-op-Bibliotheken und installiere den Launcher"
sh nxnative/network/install-menu.sh "$app" "$puppet/romfs"

# install-menu.sh builds the launcher anew on every run, so an icon of your own is put back here. The image stays on this Mac.
icon="$work/AppIcon.icns"
launcher="$HOME/Applications/OOT Co-op.app"
if [ -f "$icon" ]; then
  say "Setze dein eigenes Icon ein"
  /usr/libexec/PlistBuddy -c 'Add :CFBundleIconFile string AppIcon' "$launcher/Contents/Info.plist" &&
    cp "$icon" "$launcher/Contents/Resources/AppIcon.icns" &&
    /usr/bin/codesign --force --sign - "$launcher" && touch "$launcher" ||
    echo "Das Icon konnte nicht gesetzt werden. Der Launcher funktioniert trotzdem."
fi

say "Fertig"
grep -n 'kProtocolVersion = ' coop/protocol/include/coop/protocol/messages.hpp | sed 's/.*= /Netzwerkprotokoll: /; s/;//'
echo "Stand: $(git rev-parse --short HEAD 2>/dev/null || echo unbekannt) – dein Kumpel braucht das Windows-Kit vom selben Stand."
echo "Starte jetzt \"OOT Co-op\" (liegt in ~/Applications) und wähle in der Menüleiste Multiplayer → Host LAN."
open "$HOME/Applications/OOT Co-op.app" || true
