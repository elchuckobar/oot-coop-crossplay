# Ocarina of Time Remake – Co-op mit Chuck: Komplettanleitung für Windows

Für dich und deinen Claude. Du spielst auf Windows im Fritchii-Emulator (läuft auch auf GTX-10-Karten), Chuck auf dem Mac mit nxnative. Beide nutzen denselben Co-op-Code (Squadala!, Netzwerkprotokoll 16).

- **Repo:** https://github.com/elchuckobar/oot-coop-crossplay
- **Diese Anleitung im Repo:** https://github.com/elchuckobar/oot-coop-crossplay/blob/main/crossplay/ANLEITUNG-WINDOWS.md
- **Kit-Build (Download):** https://github.com/elchuckobar/oot-coop-crossplay/actions/workflows/windows-kit.yml

> **Hinweis an Claude:** Die ausführliche englische Doku liegt im Kit als `SETUP.md`, `PLAY-LAN.md` und `PLAY-ONLINE.md`. Bei Abweichungen gilt das Kit. **Nicht** das offizielle Squadala-Release von daurosk herunterladen und **kein** `Update.bat` ausführen: das hat ein anderes Protokoll und verbindet sich nicht mit Chucks Mac. Keine Spieldateien, Keys oder Firmware irgendwo hochladen oder weitergeben.

---

## Überblick
1. Kit herunterladen und entpacken
2. Keys, Firmware und Spiel-Update aus deiner Fritchii-Installation übernehmen
3. Erster Start, Shader vorbereiten lassen
4. Puppet-Pack erstellen (einmalig)
5. Mit Chuck spielen (gleiches WLAN oder Internet)

Dauer beim ersten Mal: etwa 30–60 Minuten, das meiste davon Warten.

## Was du brauchst
- Windows 10/11, 64-bit, 16 GB RAM, Grafikkarte mit Vulkan (GTX 10 geht, ist aber langsamer)
- Grafiktreiber aktuell (NVIDIA-App bzw. GeForce Experience)
- **Deine eigene Kopie** des Spiels: *Zelda: Ocarina of Time* (Switch 2), Version **1.1.1**, am besten als `.nup`
- **Deine eigenen** Keys (`prod.keys`, `title.keys`) und die Firmware deiner Konsole. Die hast du schon, weil Fritchii bei dir läuft.
- Etwa 10 GB freier Speicher

---

## 1. Kit herunterladen
**Weg A – Chuck schickt dir die ZIP** (`OoT Coop Windows-Kit.zip`). Am einfachsten.

**Weg B – selbst von GitHub** (du brauchst dafür ein kostenloses GitHub-Konto und musst eingeloggt sein):
1. https://github.com/elchuckobar/oot-coop-crossplay/actions/workflows/windows-kit.yml öffnen.
2. Den obersten Lauf mit **grünem Haken** anklicken.
3. Ganz unten bei **Artifacts** auf **oot-coop-windows-kit** klicken (ca. 130 MB). *Nicht* `lichii-coop-bin` nehmen, das ist nur der nackte Emulator.
4. Downloads bleiben 30 Tage. Ist keiner mehr da, Chuck Bescheid geben, er baut neu.

**Entpacken:**
1. Die ZIP in einen **kurzen Ordner** entpacken, z. B. `C:\oot-coop` (Rechtsklick → „Alle extrahieren“). Lange Pfade machen den Puppet-Pack kaputt.
2. Darin liegt ein Ordner `oot-coop-crossplay-…`. Das ist dein **Kit-Ordner**. Alles Weitere passiert dort.
3. Windows SmartScreen meckert evtl.: **Weitere Informationen → Trotzdem ausführen** (die Programme sind nicht signiert).

## 2. Keys, Firmware und Spiel-Update übernehmen
Das Kit hat einen eigenen Fritchii mit Co-op. Deine normale Fritchii-Installation bleibt unverändert und funktioniert weiter für Solo. Der Co-op geht aber **nur** mit dem Fritchii aus dem Kit.

1. Deinen Fritchii-Datenordner finden:
   - normale Installation: `%APPDATA%\eden` in die Explorer-Adresszeile einfügen, Enter
   - entpackte/portable Version: der Ordner `user` neben deiner `lichii.exe`
2. Daraus **kopieren** (nicht verschieben):
   - `keys` → `<Kit-Ordner>\emulator\user\keys`
   - `nand` → `<Kit-Ordner>\emulator\user\nand` (Firmware, Spiel-Update, Spielstände; einige GB)
3. **Nicht** den Ordner `cache` (Shader-Cache) kopieren: Ein Cache von einer anderen Fritchii-Version kann den Kit-Emulator abstürzen lassen. Das Kit baut sich seinen eigenen.

## 3. Erster Start
1. Im Kit-Ordner **`Join.bat`** doppelklicken.
2. Als Adresse erst mal `127.0.0.1` eingeben, dann einen Spielernamen (1–16 Zeichen, anders als Chucks).
3. Der Emulator öffnet sich. Doppelklick in die leere Spieleliste und den Ordner mit deiner `.nup` hinzufügen.
4. Das Spiel einmal starten. Es erscheint **„Preparing shaders“** (ca. 100.000 Shader): **komplett durchlaufen lassen, nicht „Play now“ klicken.** Sonst ruckelt es danach lange. Das passiert nur einmal (und wieder nach einem Grafiktreiber-Update).
5. Fragt die Windows-Firewall nach `lichii.exe` oder `coop_server.exe`: **Private Netzwerke** anhaken, **Zugriff zulassen**.
6. Fehlt `MSVCP140.dll` oder `VCRUNTIME140.dll`: „Microsoft Visual C++ 2015–2022 Redistributable (x64)“ installieren.
7. Emulator schließen.

**Einstellungen:** Das Kit startet schon mit den schnellsten Einstellungen. Nichts hochdrehen. Nur falls es Probleme gibt (unter **Emulation → Configure**):
- Grafikfehler oder unsichtbare Objekte: falls es **Mesh Shaders** gibt, auf **Automatic** oder **Compute** stellen, nicht auf Native.
- Zu wenig Grafikspeicher: Advanced → ASTC Recompression **BC1** (4–6 GB VRAM).

## 4. Puppet-Pack erstellen (einmalig)
Damit Chuck bei dir als Link erscheint.
1. **`make-puppet-pack.cmd`** doppelklicken.
2. Es sucht deine `.nup` in der Spieleliste. Fragt es danach: die `.nup` ins Fenster ziehen, Enter.
3. Etwa eine Minute warten, bis es „fertig“ meldet.

(Bei `.nsp`/`.xci` statt `.nup`: siehe `SETUP.md` im Kit, Abschnitt „Dump RomFS“.)

## 5. Mit Chuck spielen
Chuck hostet auf dem Mac und schickt dir **eine Zeile** oder **einen Code**. Du machst immer dasselbe:

1. **`Join.bat`** doppelklicken.
2. Bei „Invite code or host's address“ das Erhaltene einfügen (Strg+V) und Enter:
   - Zeile wie `192.168.178.23:27510 ABCD…` → gleiches WLAN
   - Zeile wie `100.x.y.z:27510 ABCD…` → über Tailscale (siehe unten)
   - langer Code → „Host online“ übers Internet
   Adresse und Passwort werden automatisch übernommen.
3. Spielername bestätigen, Spiel startet. Oben links steht `Co-op: player 2, ping … ms, encrypted`.
4. Im Spiel: **Enter** = Chat, **Tab** halten = Spielerliste, **F7** = Co-op-Panel.

**Wenn Join.bat nicht verbindet:** Werte direkt in `<Kit-Ordner>\emulator\user\config\coop.ini` eintragen und `play.cmd` starten:
```ini
server = 192.168.178.23
port = 27510
name = DeinName
password = <Passwort von Chuck>
```

**Umgekehrt** (falls Chucks Host nicht klappt): du startest **`Host.bat`**, es zeigt einen Einladungscode, den schickst du Chuck. Er tritt am Mac über **Multiplayer → Join** bei.

### Übers Internet mit Tailscale (empfohlen)
Funktioniert mit jedem Internetanschluss, kein Port muss geöffnet werden.
1. Tailscale installieren: https://tailscale.com/download/windows, anmelden.
2. Chuck teilt dir seinen Mac in Tailscale (du bekommst eine Einladung per Link/Mail) **oder** du meldest dich in seinem Tailnet an. Annehmen.
3. Chuck hostet und schickt dir seine **Tailscale-Zeile** (`100.x.y.z:27510 …`). Einfügen in `Join.bat` wie oben. Die Zeile bleibt gültig, solange Chuck sein Passwort nicht ändert: beim nächsten Mal einfach wieder dieselbe einfügen.
4. Fragt die Firewall erneut: für `lichii.exe` **private und öffentliche** Netzwerke erlauben.

### Übers Internet ohne VPN
Chuck wählt „Host online“ und schickt dir einen langen Einladungscode. Klappt nicht bei jedem Anschluss (DS-Lite/CGNAT, Router ohne UPnP). Dann Tailscale nehmen.

---

## Spielstände
- **Der Spielstand des Hosts zählt.** Lädt der Host einen Spielstand, springen alle dahin. Deine Solo-Spielstände bleiben in deiner normalen Fritchii-Installation unberührt.
- Startet der Host neu, ist alles seit seinem letzten Speichern für alle weg: **oft speichern**.
- Für den ersten Test einen neuen Spielstand nehmen und beide in derselben Gegend starten.
- Keine Cheat- oder Code-Mods. Textur-Mods nur, wenn beide dieselben haben.

## Updates
- Das automatische Update ist im Kit **aus**. So lassen und **kein `Update.bat`** ausführen.
- Neue Versionen gibt es nur als neues Kit aus Chucks Repo. Chuck aktualisiert dann gleichzeitig seinen Mac.
- Beim Wechsel auf ein neues Kit: `emulator\user\keys`, `nand`, `config` und `load` ins neue Kit kopieren, **nicht** `cache`.

## Wenn etwas nicht geht
| Problem | Lösung |
|---|---|
| „No keys“ / Spiel taucht nicht auf | `emulator\user\keys\prod.keys` muss direkt dort liegen (nicht eine Ebene tiefer). Emulator neu starten. |
| Emulator stürzt ab (nach Kopieren o. Update) | Emulator schließen, nur den Ordner `emulator\user\cache\shader` löschen. |
| Ruckelt stark | „Preparing shaders“ komplett durchlaufen lassen; die ersten 10–15 Minuten Spielzeit ruckeln normal; Grafiktreiber aktualisieren. |
| `wrong join password` | Chucks aktuelle Zeile neu einfügen. Normalerweise bleibt sein Passwort gleich (sein Mac merkt es sich), nur wenn er ein neues setzt, brauchst du eine neue Zeile. |
| `server refused: …` | Der Grund steht dahinter (z. B. anderes Protokoll → falsches Kit; Spielversion ≠ 1.1.1). |
| Verbindet gar nicht | Gleiches WLAN? Sonst Tailscale. Firewall-Freigabe prüfen. |

- **Log:** `emulator\user\log\eden_log.txt`. Zeilen mit `coop:` sind die wichtigen.
- **Logs an Chuck schicken:** `collect-logs.cmd` erzeugt ein ZIP mit maskierten Logs. Nicht öffentlich hochladen.
