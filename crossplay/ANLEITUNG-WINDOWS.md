# Ocarina of Time Remake – Co-op mit Chuck (Windows, Fritchii-Emulator)

Für dich und deinen Claude. Du spielst auf Windows im Fritchii-Emulator (läuft auch auf GTX-10-Karten), Chuck auf dem Mac mit nxnative. Beide nutzen denselben Co-op-Code (Squadala!, Netzwerkprotokoll 16) aus dem Repo `elchuckobar/oot-coop-crossplay`.

> **Hinweis an Claude:** Die ausführliche Original-Doku zum Kit liegt im Kit als `SETUP.md`, `PLAY-LAN.md`, `PLAY-ONLINE.md` (aus `docs/setup-emulator.md` usw. im Repo). Bei Abweichungen gilt das Kit. **Nicht** das offizielle Squadala-Release von daurosk herunterladen und **nicht** updaten: das hat ein anderes Protokoll und verbindet sich nicht mit Chucks Mac. Keine Spieldateien, Keys oder Firmware irgendwo hochladen oder weitergeben.

---

## Was du brauchst
- Windows 10/11, 64-bit, Grafikkarte mit Vulkan (GTX 10 geht, ist aber langsamer)
- 16 GB RAM
- **Deine eigene Kopie** des Spiels (Switch 2, Version 1.1.1, Build `e0f3ccfaf50065ae`), am besten als `.nup`
- **Deine eigenen** Keys (`prod.keys`, `title.keys`) und die Firmware deiner Konsole. Die sind nicht im Kit und werden nie dabei sein.

## 1. Kit herunterladen
1. Chuck schickt dir das Kit als ZIP (`oot-coop-crossplay-….zip`), oder du lädst es bei GitHub unter **Actions → „Windows kit (Fritchii co-op)“ → neuester grüner Lauf → Artifacts → oot-coop-windows-kit** herunter (nur mit Zugriff auf das Repo).
2. In einen **kurzen Ordner** entpacken, z. B. `C:\oot-coop`. Lange Pfade machen den Puppet-Pack kaputt.
3. Windows SmartScreen meckert evtl.: **Weitere Informationen → Trotzdem ausführen** (die Programme sind nicht signiert).

## 2. Keys, Firmware, Spielstände
Der Emulator im Kit ist portabel und speichert alles in `emulator\user\`.

- **Du hast schon Fritchii/Lichii/Eden mit dem Spiel?** Dann **kopieren** (nicht verschieben):
  - deinen `keys`-Ordner nach `emulator\user\keys`
  - deinen `nand`-Ordner nach `emulator\user\nand`
  - Zu finden unter `%APPDATA%\eden` (in die Explorer-Adresszeile einfügen) oder bei einer portablen Installation im `user`-Ordner neben der exe.
- **Sonst:** Keys nach `emulator\user\keys\` legen, Emulator einmal starten (Schritt 3), dann **Tools → Install Firmware** und **File → Install Files to NAND** für Firmware und Spiel-Update.

## 3. Erster Start
1. `Join.bat` doppelklicken. Als Adresse vorerst `127.0.0.1`, dazu einen Spielernamen (1–16 Zeichen, anders als Chucks).
2. Der Emulator öffnet sich. Den Ordner mit deinem Spiel zur Spieleliste hinzufügen (Doppelklick auf die leere Liste) und das Spiel einmal starten.
3. Beim ersten Start kann **„Preparing shaders“** kommen: durchlaufen lassen, danach ruckelt es deutlich weniger.
4. Fragt die Windows-Firewall nach `lichii.exe` oder `coop_server.exe`: **Private Netzwerke** anhaken, **Zugriff zulassen**.
5. Fehlt `MSVCP140.dll` / `VCRUNTIME140.dll`: Microsoft Visual C++ 2015–2022 Redistributable (x64) installieren.
6. Emulator schließen.

### Einstellungen für die GTX 10
Im Emulator unter **Emulation → Configure**:
- Graphics: Resolution **1x**, DLSS **aus**; falls es **Mesh Shaders** gibt: **Automatic** oder **Compute**, nicht Native
- System: Memory Layout **12GB DRAM**
- Advanced: ASTC Recompression **BC1** (4–6 GB VRAM) bzw. **BC3** (8 GB)

## 4. Puppet-Pack (einmal)
Damit Chuck bei dir als Link erscheint.
1. `make-puppet-pack.cmd` doppelklicken.
2. Es sucht deine `.nup` in der Spieleliste. Fragt es danach: die `.nup` ins Fenster ziehen, Enter.
3. Ca. eine Minute warten, bis es fertig ist.

(Bei `.nsp`/`.xci` statt `.nup`: siehe `SETUP.md` im Kit, Abschnitt „Dump RomFS“.)

## 5. Mit Chuck spielen
Chuck hostet auf dem Mac und schickt dir **eine Zeile** oder **einen Code**. Du machst immer dasselbe:

1. `Join.bat` doppelklicken.
2. Bei „Invite code or host's address“ das Erhaltene einfügen (Rechtsklick oder Strg+V) und Enter.
   - Eine Zeile wie `192.168.178.23:27510 ABCDEFGH…` (gleiches WLAN) oder `100.x.y.z:27510 ABCDEFGH…` (Tailscale): Adresse und Passwort werden beide übernommen.
   - Ein langer Code aus Buchstaben (Host online): das ist der Einladungscode, Passwort steckt drin.
3. Spielername eingeben, fertig. Im Spiel siehst du Chuck mit Namensschild. **Enter** öffnet den Chat, **Tab** gedrückt halten zeigt die Spielerliste, **F7** das Co-op-Panel (Ping).

**Wenn Join.bat nicht verbindet:** die Werte direkt in `emulator\user\config\coop.ini` eintragen und `play.cmd` starten:
```ini
server = 192.168.178.23
port = 27510
name = DeinName
password = <Passwort von Chuck>
```

**Umgekehrt hosten** (falls Chucks Host nicht geht): `Host.bat` starten. Es zeigt eine Einladung bzw. deine Adresse. Chuck tritt am Mac mit **Multiplayer → Join** bei. Laut Mac-Fork kann der Beitritt vom Mac aus bei „Connecting“ hängen, daher zuerst Chuck hosten lassen.

### Übers Internet
- **Tailscale (empfohlen):** Tailscale installieren (tailscale.com/download), anmelden, Chucks Freigabe annehmen bzw. in sein Tailnet. Dann wie oben mit der `100.x`-Zeile von Chuck. Fragt die Windows-Firewall: für `lichii.exe` **private und öffentliche** Netzwerke erlauben.
- **Ohne VPN:** Chuck nutzt „Host online“ und schickt dir den Einladungscode. Klappt nicht bei jedem Internetanschluss; dann Tailscale.

## 6. Spielstände
- **Der Spielstand des Hosts zählt.** Lädt der Host einen Spielstand, springen alle dahin.
- Startet der Host neu, ist der Fortschritt seit seinem letzten Speichern für alle weg: **oft speichern**.
- Für den ersten Test einen neuen Wegwerf-Spielstand nehmen, beide in derselben Szene starten.
- Keine Cheat- oder Code-Mods (`exefs`, `cheats`). Textur-Mods nur, wenn beide dieselben haben.

## 7. Updates
- Im Kit ist das automatische Update **aus** (`auto_update = no` in `coop-options.ini`). So lassen.
- **Kein** `Update.bat` ausführen und nichts vom offiziellen Squadala-Repo installieren.
- Neue Versionen kommen nur als neues Kit aus Chucks Repo, und dann aktualisiert Chuck seinen Mac gleichzeitig.

## Wenn etwas nicht geht
- Log: `collect-logs.cmd` erzeugt ein ZIP mit maskierten Logs. Nicht öffentlich hochladen.
- Im Emulator-Log stehen Zeilen mit `coop:`: `coop: on, server …` heißt, Co-op ist aktiv; `server refused: …` nennt den Grund (z. B. anderes Protokoll oder falsches Passwort).
- Unsichtbare Objekte oder sehr langsam: Mesh-Shader-Einstellung prüfen (siehe oben), Grafiktreiber aktualisieren.
