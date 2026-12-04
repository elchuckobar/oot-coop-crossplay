# Ocarina of Time Remake – Co-op auf dem Mac (nxnative)

Für Chuck. Du spielst mit nxnative, dein Kumpel auf Windows mit dem Fritchii-Kit aus diesem Repo. Beide Seiten kommen aus demselben Code (Squadala!, Netzwerkprotokoll 16).

## Einmalig einrichten
Voraussetzungen: Apple-Silicon-Mac, eine **funktionierende nxnative-App** des Spiels (einmal allein starten, um das zu prüfen) und deine Spieldaten (Version 1.1.1) als `.nup` oder entpackten RomFS-Ordner.

1. Falls noch nicht da:
   ```sh
   xcode-select --install
   brew install cmake python gh
   gh auth login        # das Repo ist privat
   ```
2. Repo holen und Setup starten:
   ```sh
   mkdir -p ~/Projects && cd ~/Projects
   gh repo clone elchuckobar/oot-coop-crossplay
   cd oot-coop-crossplay
   sh crossplay/setup-mac.sh
   ```
3. Das Skript fragt nach zwei Pfaden: einfach die **nxnative-App** und danach die **.nup** ins Terminal-Fenster ziehen, jeweils Enter.
4. Es baut den Puppet-Pack aus deinen Spieldaten, kompiliert die Co-op-Bibliotheken und legt **„OOT Co-op“** in `~/Applications` an.

Eigenes Icon (optional): Lege eine `AppIcon.icns` nach `~/Library/Application Support/OOT Co-op Setup/`. `setup-mac.sh` setzt sie bei jedem Lauf in den Launcher ein. Die Datei bleibt auf deinem Mac und gehört nicht ins Repo.

## Spielstände sichern (vor jedem Co-op!)
Wenn du hostest, läuft der Co-op über **deinen geladenen Spielstand**: Alles, was ihr gemeinsam macht, wird dort gespeichert. Deshalb vorher sichern:

```sh
cd ~/Projects/oot-coop-crossplay && sh crossplay/backup-saves-mac.sh
```

Das kopiert den nxnative-Ordner des Spiels (`~/Library/Application Support/nxnative/0400486024DEC000`, Einstellungen und Spielstände, ohne den Shader-Cache `pso_archive`) nach `~/Documents/OoT Spielstand-Backups/<Datum_Uhrzeit>/`. Es wird nur kopiert, nichts verschoben oder gelöscht. Anderes Ziel, z. B. ein USB-Stick: `sh crossplay/backup-saves-mac.sh "/Volumes/Stick/OoT Backups"`.

`setup-mac.sh` macht beim Einrichten automatisch ein erstes Backup.

**Getrennt spielen (Solo und Co-op):** Vor dem Co-op sichern, dann im Spiel einen **neuen** Spielstand für den Co-op anlegen. Zurück zum Solo-Spiel: Spiel beenden und den Ordner `save` aus dem Solo-Backup nach `~/Library/Application Support/nxnative/0400486024DEC000/` zurückkopieren (vorher den aktuellen Stand ebenfalls sichern, dann ist auch der Co-op-Stand nicht weg).

> Die Spielstände liegen im Unterordner `save`. `save.work` ist nxnatives Arbeitskopie (wird bei jedem Start neu aus `save` angelegt), `save-backups` seine eigene Kopie des Stands bei jedem Spielstart. Fehlt der Spiel-Ordner bei dir, meldet das Skript es.

## Hosten im gleichen WLAN
1. **OOT Co-op** im Finder öffnen (`~/Applications`).
2. Menüleiste: **Multiplayer → Host LAN**, dann **Copy invite**.
3. Die Zeile (Adresse und Passwort) privat an deinen Kumpel schicken. Er fügt sie in `Join.bat` ein.

macOS fragt beim ersten Hosten nach **Zugriff auf das lokale Netzwerk**: erlauben.

Das Fenster merkt sich deinen Nickname und das Raum-Passwort: Bleibt das Passwortfeld beim Hosten leer, gilt wieder das vom letzten Mal. Eine einmal verschickte Tailscale-Einladung bleibt so gültig.

## Hosten übers Internet
Zwei Wege, beide im selben Fenster:

**A) Tailscale (empfohlen, klappt fast immer):**
1. Einmalig: Tailscale auf deinem Mac und seinem PC installieren (tailscale.com/download), beide anmelden. Entweder er meldet sich in deinem Tailnet an, oder du teilst ihm deinen Mac (Tailscale-Admin → Machines → dein Mac → Share).
2. **Host LAN** (oder **Host online**) starten. Im Statustext steht eine Zeile `Tailscale: 100.x.y.z:27510`.
3. **Copy Tailscale invite** drücken und die Zeile schicken. Er fügt sie in `Join.bat` ein.

**B) Host online (ohne VPN):**
1. **Host online** drücken. Der Mac bittet deinen Router per UPnP, den Port zu öffnen, und erzeugt einen **Einladungscode** (steht im Statustext).
2. **Copy invite** kopiert den Code. Er fügt ihn in `Join.bat` ein.
3. Klappt nicht bei jedem Anschluss: Bei DS-Lite/CGNAT (häufig bei Vodafone-Kabel und manchen Glasfaser-Anschlüssen) oder ohne UPnP am Router bleibt nur Weg A. Steht im Status „Invite code: none“, ebenfalls Weg A nehmen.

## Beitreten (falls er hostet)
**Multiplayer → Join**, seine Zeile (Adresse und Passwort) ins Adressfeld einfügen oder Adresse, Port und Passwort einzeln eingeben. Laut Mac-Fork kann ein Beitritt vom Finder aus bei „Connecting“ hängen; dann lieber du hosten.

**Freunde merken:** Unter **Saved hosts** einen Namen eintragen und **Save** drücken (oder direkt **Join**): Adresse, Port und Passwort sind dann unter diesem Namen gesichert. Beim nächsten Mal den Namen in der Liste wählen und **Join** drücken. **Remove** löscht den gewählten Eintrag. Gespeichert wird in `~/Library/Preferences/org.ootcoop.mac.plist`, Passwörter als Klartext.

## Aktualisieren
Nur zusammen mit deinem Kumpel (er braucht dann ein neues Kit aus diesem Repo):
```sh
cd ~/Projects/oot-coop-crossplay && git pull && sh crossplay/setup-mac.sh
```

## Log
`~/Library/Logs/nxnative/0400486024DEC000.log` – vor dem Teilen Adressen, Namen und Passwörter entfernen.
