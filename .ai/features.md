# Retrobox — Features

> **Inhalt:** Was die App heute kann. Offene Arbeit: [`roadmap.md`](./roadmap.md). Zusammenhänge im System: [`architecture.md`](./architecture.md). Bedienung für Anwender: [`documentation.md`](../documentation.md). Regeln: [`standards/`](./standards/).
>
> Pflege: ersetzen statt anhängen, keine Chronik, keine Zähler (siehe [`task-tracking.md`](./standards/task-tracking.md)).

## Überblick

Emulator für viele klassische Systeme auf iPhone, iPad und Apple TV, Fork von Manic EMU. Der Funktionsumfang entspricht dem Original, eigene Funktionen gibt es noch nicht.

## Funktionen aus Manic EMU

Übernommen aus README und Quellcode des Originals, nicht einzeln am Gerät geprüft.

- **Systeme:** Nintendo, Sony, Sega, Atari, Arcade, Computer und weitere. Vollständige Liste: `README.md` → Supported Platforms, je System eine Datei unter `ManicEmu/ManicEmu/Sources/Tools/Cores/`. Bei mehreren Systemen ist der Kern wählbar.
- **Spielstände:** manuelle und automatische Save States, Zurückspulen.
- **Tempo:** Vorspulen und Zeitlupe.
- **Cheats**.
- **Steuerung:** Touch-Skins, auch von Dritten und selbst gestaltet, Gamecontroller, Tastatur, eigene Kürzel und Trigger-Tasten.
- **Bild:** Shader und Filter, Screenshots, Querformat-Ansicht der Sammlung.
- **AirPlay und externe Bildschirme:** Vollbild mit wählbarer Skalierung und bei zwei Bildschirmen (DS, 3DS) wählbarem Layout.
- **Apple-TV-App** als eigenes Target, mit eigener Sammlung oder Übertragung vom iPhone.
- **Import:** Dateien, WLAN, Google Drive, Dropbox, OneDrive, Baidu, Aliyun, WebDAV, SMB, RomM. Die Cloud-Dienste laden nur herunter und brauchen eigene Schlüssel.
- **iCloud-Sync** in beide Richtungen für ROMs, Spielstände, Save States, Skins und Einstellungen. Nach der Installation ausgeschaltet, nur in Builds ohne `SIDE_LOAD`.
- **RetroAchievements**.
- **Online-Spiel** bei einem Teil der Kerne.
- **Sprachen:** Deutsch und Englisch gepflegt, weitere aus dem Original.

## Eigene Funktionen

_Noch keine._

## Bewusste Grenzen

- Keine Veröffentlichung im App Store, nur private Nutzung.
- Neue Texte gibt es nur auf Deutsch und Englisch.
