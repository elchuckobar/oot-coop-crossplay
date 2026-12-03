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

## Hosten (empfohlen)
1. **OOT Co-op** im Finder öffnen (`~/Applications`).
2. Menüleiste: **Multiplayer → Host LAN**, dann **Copy invite**.
3. Die Einladung privat an deinen Kumpel schicken. Er fügt sie in `Join.bat` ein.
4. Falls die Einladung bei ihm nicht klappt: gib ihm deine IP (Systemeinstellungen → WLAN → Details) plus Port `27510` und das Passwort.

macOS fragt beim ersten Hosten nach **Zugriff auf das lokale Netzwerk**: erlauben.

## Beitreten (falls er hostet)
**Multiplayer → Join**, Adresse, Port und Passwort eingeben oder seine Einladung ins Adressfeld einfügen. Laut Mac-Fork kann ein Beitritt vom Finder aus bei „Connecting“ hängen; dann lieber du hosten.

## Aktualisieren
Nur zusammen mit deinem Kumpel (er braucht dann ein neues Kit aus diesem Repo):
```sh
cd ~/Projects/oot-coop-crossplay && git pull && sh crossplay/setup-mac.sh
```

## Später über das Internet
Tailscale auf beiden Geräten, dann hostest du wie oben und er nutzt deine `100.x.x.x`-Adresse.

## Log
`~/Library/Logs/nxnative/0400486024DEC000.log` – vor dem Teilen Adressen, Namen und Passwörter entfernen.
