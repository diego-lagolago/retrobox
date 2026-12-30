# RetroBox — Features

> **Inhalt:** Was die App heute kann. Offene Arbeit: [`roadmap.md`](./roadmap.md). Zusammenhänge im System: [`architecture.md`](./architecture.md). Bedienung für Anwender: [`documentation.md`](../documentation.md). Regeln: [`standards/`](./standards/).
>
> Pflege: ersetzen statt anhängen, keine Chronik, keine Zähler (siehe [`task-tracking.md`](./standards/task-tracking.md)).

## Überblick

Emulator für viele klassische Systeme auf iPhone, iPad und Apple TV, Fork von Manic EMU. Die App heißt RetroBox. Gegenüber dem Original gilt bei AirPlay ohne Vollbildmodus die Skin-Anordnung des Geräts, auch bei DS und 3DS. Im Vollbildmodus bleibt das Spiel auf dem Gerät sichtbar und bedienbar; der Fernseher erhält eine Kopie in der Skin-Anordnung.

## Funktionen aus Manic EMU

Übernommen aus README und Quellcode des Originals, nicht einzeln am Gerät geprüft.

- **Systeme:** Nintendo, Sony, Sega, Atari, Arcade, Computer und weitere. Vollständige Liste: `README.md` → Supported Platforms, je System eine Datei unter `ManicEmu/ManicEmu/Sources/Tools/Cores/`. Bei mehreren Systemen ist der Kern wählbar.
- **Spielstände:** manuelle und automatische Save States, Zurückspulen.
- **Tempo:** Vorspulen und Zeitlupe.
- **Cheats**.
- **Steuerung:** Touch-Skins, auch von Dritten und selbst gestaltet, Gamecontroller, Tastatur, eigene Kürzel und Trigger-Tasten.
- **Bild:** Shader und Filter, Screenshots, Querformat-Ansicht der Sammlung.
- **AirPlay und externe Bildschirme:** Im Vollbildmodus bleibt das Spiel auf iPhone oder iPad, der Fernseher erhält die Kopie in der Skin-Anordnung. Ohne Vollbildmodus gilt die Anordnung unter „Eigene Funktionen“. Apple TV hat eigene TV-Skalierung und TV-Layout.
- **Apple-TV-App** als eigenes Target, mit eigener Sammlung oder Übertragung vom iPhone.
- **Import:** Dateien, WLAN, Google Drive, Dropbox, OneDrive, Baidu, Aliyun, WebDAV, SMB, RomM. Die Cloud-Dienste laden nur herunter und brauchen eigene Schlüssel.
- **iCloud-Sync** in beide Richtungen für ROMs, Spielstände, Save States, Skins und Einstellungen. Nach der Installation ausgeschaltet, nur in Builds ohne `SIDE_LOAD`.
- **RetroAchievements**.
- **Online-Spiel** bei einem Teil der Kerne.
- **Sprachen:** Deutsch und Englisch gepflegt, weitere aus dem Original.

## Eigene Funktionen

- **AirPlay ohne Vollbildmodus:** Der Fernseher spiegelt das Gerät einschließlich Skin und Tasten. Bei DS und 3DS sind beide Bildschirme auf beiden Geräten sichtbar.
- **AirPlay-Vollbildmodus:** Im Vollbildmodus bleibt das Spiel auf dem iPhone oder iPad sichtbar und bedienbar. Der Fernseher erhält die Kopie in der Skin-Anordnung. Auf iPhone und iPad fehlen im Spielmenü die Punkte AirPlay, AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, Bildschirm wechseln und Zweiter Bildschirm. Der Schalter AirPlay-Vollbildmodus bleibt unter Einstellungen → Erweitert. Bildschirm wechseln bleibt über eine Skin- oder Controllertaste erreichbar, soweit sie ihn sendet.
- **Name und Standard-Icon:** Die App heißt RetroBox. Das Standard-Icon, der Startbildschirm, die Wortmarke in der Navigation und die Dateisymbole zeigen eine Cartridge. Die wählbaren Alternativ-Icons des Originals bleiben.

## Bewusste Grenzen

- Keine Veröffentlichung im App Store, nur private Nutzung.
- Neue Texte gibt es nur auf Deutsch und Englisch.
