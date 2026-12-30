# Retrobox — Backlog

> **Inhalt:** Ideen, die noch nicht eingeplant sind. Kein Arbeitsauftrag. Regeln und Größen: [`task-tracking.md`](./standards/task-tracking.md) → Backlog.

## Qualität und Betrieb

- **(M)** Test-Target in Xcode anlegen und die eigenen Funktionen abdecken — die Testpflicht ist bis dahin ausgesetzt, zuerst zählen die Funktionen.
- **(M)** Automatischer Build mit GitHub Actions auf einem Mac-Runner — lohnt sich erst, wenn die eigenen Funktionen am Gerät geprüft sind. Voraussetzung für Tests in der CI: das Test-Target.
- **(S)** Cloud-Schlüssel aus einer von Git ignorierten Datei laden statt aus `Cipher.swift` — die Datei ist versioniert und das Repository öffentlich, eigene Schlüssel könnten sonst versehentlich veröffentlicht werden.
- **(M)** Token und Passwörter der Import-Dienste im Schlüsselbund ablegen — sie liegen als normale Felder in der Datenbank und wandern beim iCloud-Sync mit.

## Funktionen

- **(L)** ROMs und Spielstände in beide Richtungen über Google Drive synchronisieren — Alternative zum vorhandenen iCloud-Sync, falls die Entscheidung aus Roadmap 4.1 so ausfällt. Hochladen kann die eingebundene Bibliothek `CloudServiceKit` schon, Abgleich, Konflikte und Löschen fehlen. Braucht einen eigenen Google-Schlüssel und ist vor dem Einplanen zu zerlegen.

## Doku

- **(S)** `README.md` neu schreiben — sie beschreibt das Original. Dabei Retrobox als geänderte Fassung von Manic EMU kennzeichnen (siehe [`architecture.md`](./architecture.md) → Lizenz).
