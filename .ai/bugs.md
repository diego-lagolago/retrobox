# Retrobox — Bugs

> **Inhalt:** Offene Fehler. Erledigte Bugs stehen vollständig in [`bugs-done.md`](./bugs-done.md), hier bleibt nur eine Referenzzeile. Ablauf: [`task-tracking.md`](./standards/task-tracking.md).

## Offene Bugs

Aus dem Lesen des Codes, nicht am Gerät nachgestellt.

<a id="bug-1"></a>
### 1. Anmelde-Token der Cloud-Dienste stehen im Protokoll

- **Fehlerbild:** Beim Verbinden von Google Drive, Dropbox und anderen schreibt die App Zugriffs- und Erneuerungs-Token im Klartext ins Protokoll. Betrifft nur Debug-Builds, also auch `ManicEmuDebug`.
- **Ort:** `Tools/Others/CloudDriveConnetor.swift`, `connect(service:in:)`
- **Ursache:** Die Meldung zur erfolgreichen Verbindung enthält `oauthToken` und `oauthRefreshToken`.
- **Soll:** Token erscheinen nie im Protokoll (siehe [`security-and-errors.md`](./standards/security-and-errors.md)).

<a id="bug-2"></a>
### 2. Spiel bleibt pausiert, wenn die schon gewählte AirPlay-Skalierung erneut gewählt wird

- **Fehlerbild:** „AirPlay-Skalierung“ ohne offenes Spielmenü aufrufen, z. B. über ein Kürzel, und die markierte Option antippen. Das Spiel läuft nicht weiter.
- **Ort:** `Business/Games/Models/GameOptionPerform.swift`, `performStringAction`, Zweig `airPlayScaling`
- **Ursache:** `resumeEmulationIfNeed` wird nur bei geänderter Auswahl aufgerufen.
- **Soll:** Das Spiel läuft nach jeder Auswahl weiter.

<a id="bug-3"></a>
### 3. Mikrofon und „Steuerung ausblenden“ lassen sich nicht für mehrere Spiele zugleich ändern

- **Fehlerbild:** Mehrere Spiele auswählen und eine der beiden Optionen ändern. Die Auswahl hat keine Wirkung.
- **Ort:** `Business/Games/Models/GameOptionPerform.swift`, `performSwitchAction`, Zweig für mehrere Spiele
- **Ursache:** Beide Zweige prüfen `ndsSystemType` statt `ndsMicrophone` und `hideControls`.
- **Soll:** Die Einstellung gilt für alle ausgewählten Spiele.

<!-- Vorlage für einen offenen Bug:

<a id="bug-1"></a>
### 1. <Titel aus Sicht des Fehlerbilds, z. B. „Entwurf geht beim Reiterwechsel verloren“>

- **Fehlerbild:** <was passiert, Schritte zum Nachstellen>
- **Ort:** <Seite, Funktion oder Datei>
- **Ursache:** <soweit bekannt>
- **Soll:** <was stattdessen passieren soll>
-->

## Referenzen

> Nicht Teil der Standardlektüre. Je erledigtem Bug eine Zeile: Nummer, ursprünglicher Titel, Link nach `bugs-done.md`, Datum. Nur bei Bedarf gezielt durchsuchen, z. B. bei einem ähnlichen Fehlerbild.

_Keine._
