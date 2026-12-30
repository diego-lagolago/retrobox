# RetroBox — Bugs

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

<a id="bug-4"></a>
### 4. melonDS-Cursor bleibt bei gespiegeltem AirPlay sichtbar

- **Fehlerbild:** Ohne Vollbildmodus und ohne Controller kann auf dem DS-Touchscreen ein Cursor erscheinen, sobald ein externer Bildschirm verbunden ist. Die Spiegelung übernimmt ihn dann auf den Fernseher.
- **Ort:** `Business/Play/VIewControllers/PlayViewController.swift`, `updateNDSCursor`
- **Ursache:** Der Cursor wird eingeschaltet, sobald `ExternalSceneDelegate.isAirPlaying` gilt, unabhängig vom Vollbildmodus.
- **Soll:** Der Cursor erscheint nur, wenn ein Controller ihn braucht oder das Spielbild wirklich auf dem Fernseher liegt.

<a id="bug-5"></a>
### 5. Erfolgsmeldungen können bei gespiegeltem AirPlay auf dem versteckten Fernseherfenster landen

- **Fehlerbild:** Ohne Vollbildmodus kann eine Erfolgsmeldung (etwa RetroAchievements) auf dem iPad fehlen, obwohl ein Fernseher verbunden ist.
- **Ort:** `Business/Play/VIewControllers/PlayViewController.swift`, `showRetroAchievements`
- **Ursache:** Die Meldung wird auf `ExternalSceneDelegate.externalWindow` gelegt, sobald `isAirPlaying` gilt. Ohne Vollbildmodus ist dieses Fenster versteckt.
- **Soll:** Meldungen erscheinen auf dem sichtbaren Gerät, solange der Fernseher nur spiegelt.

<a id="bug-6"></a>
### 6. Spielbild bleibt auf dem Fernseher, wenn die Mitgliedschaft während des Spiels endet

- **Fehlerbild:** Läuft ein Spiel im AirPlay-Vollbildmodus und endet die Mitgliedschaft, blendet das externe Fenster aus. Das Spielbild kann auf dem versteckten Fernseherfenster bleiben, das iPad zeigt dann keinen Spielbereich.
- **Ort:** `Business/Play/VIewControllers/PlayViewController.swift`, Beobachter `MembershipChange`; `Base/ExternalSceneDelegate.swift`, `updateScene`
- **Ursache:** `PlayViewController` ruft `updateAirPlay` bei `MembershipChange` nur auf, wenn `PurchaseManager.isMember` gilt. `ExternalSceneDelegate` blendet das Fenster aus, holt das Bild aber nicht zurück. In Debug- und Sideload-Builds ist die Mitgliedschaft immer frei; betroffen wäre vor allem `ManicEmuRelease`.
- **Soll:** Endet die Mitgliedschaft bei laufendem Spiel, liegt das Spielbild wieder in der Spielszene.

<a id="bug-8"></a>
### 8. Citra stürzt bei AirPlay ab

- **Fehlerbild:** Ein 3DS-Spiel mit dem Kern Citra starten und AirPlay verbinden. Zuerst stürzte die App ab. Azahar läuft bei demselben Ablauf. Gemeldet vom Benutzer am 2026-12-31, Schema und Vollbildschalter nicht eigens genannt.
- **Update 2026-12-31:** Nach der 2.4-Messung mit Weg 2 stürzt Citra bei AirPlay nicht mehr ab. Stattdessen hing der ganze Emulator so fest, dass das iPad neu gestartet werden musste, bevor die App wieder geöffnet werden konnte. Schema der neuen Messung nicht eigens genannt. Vollbildmodus der 2.4-Prüfung.
- **Ort:** Citra-Start und AirPlay-Anschluss, `Business/Play/VIewControllers/PlayViewController.swift` → `updateCitra3DSViews`, `updateAirPlay`; `Business/AirPlay/AirPlayPictureDisplay.swift` → `startCitraSecondaryLayer`; `Tools/Cores/ThreeDS.swift` → `allocateSecondaryAirPlayLayer`. Die genaue Absturz- bzw. Hängestelle ist ohne Absturzbericht nicht festgelegt.
- **Ursache:** Unbekannt. Citra ist `defaultCore == 0` und kein Libretro-Kern. Der Vollbildweg legt für Citra einen Zweit-Layer an oder kopiert das Fenster.
- **Soll:** Citra läuft bei verbundenem AirPlay weiter, mit und ohne Vollbildmodus, ohne Absturz und ohne Hänger, der das Gerät blockiert.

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

- 7. Debug-Bau scheitert an der AirPlay-Messhilfe — [bugs-done.md](./bugs-done.md#bug-7) (2026-12-31)
