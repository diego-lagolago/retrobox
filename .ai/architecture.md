# RetroBox — Architektur

> **Inhalt:** Wie das System aufgebaut ist und wo man ansetzt, um es zu erweitern: Module, neue Dateien, AirPlay, Submodule ändern, Updates aus dem Original, lokaler Build, Cloud-Schlüssel, Daten, Lizenz, Entscheidungen. Was die App kann: [`features.md`](./features.md). Verbindliche Regeln: [`standards/`](./standards/).
>
> Maßstab: Ein neuer Agent kann aus dieser Datei ableiten, wo er für eine Änderung ansetzen muss. Pflege: ersetzen statt anhängen, Regeln nur verlinken (siehe [`task-tracking.md`](./standards/task-tracking.md)).

## Überblick

```text
RetroBox (App, dieses Repository)
  ├─ DeltaCore (Submodul, Fork): Skins, Controller, Emulator-Rahmen, Ton-Sitzung
  ├─ Libretro (Submodul, Fork von RetroArch): lädt die meisten Kerne, zeichnet Bild, gibt Ton aus
  │    └─ Cores/*.libretro.framework: Kerne als fertige Binärdateien (Git LFS)
  └─ eigene Kerne ohne Libretro: Citra, PCSX2, vita3K (Cores/), einige Systeme als Web-Kern
```

Je System gibt es eine Datei unter `Tools/Cores/`, die Kern, Eingaben und Dateitypen beschreibt.

## Stack und Laufzeit

Native App für iOS, iPadOS und tvOS, dazu eine Watch-App. Mindestversionen: `ManicEmu/ManicEmu.xcodeproj/project.pbxproj`. Der Code nutzt Schnittstellen aus iOS 27, das installierte Xcode muss dieses SDK enthalten. Abhängigkeiten: Swift-Pakete im Xcode-Projekt, `.gitmodules`, `Cores/`.

## Module

Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Ort | Zweck | Erweiterung |
|---|---|---|
| `Base/` | App-Start, Szenen, Konstanten (`Constants.swift`), Cloud-Schlüssel (`Cipher.swift`) | |
| `Business/Play/` | Spielbildschirm (`VIewControllers/PlayViewController.swift`), Modelle für Spiel, Skin, Save State, Cheat | zentrale, sehr große Datei: nur Anschlüsse ergänzen |
| `Business/Games/` | Sammlung und alle Aktionen je Spiel | neue Aktion: `GameOption.swift` (Eintrag, Titel, Sichtbarkeit), `GameOptionPerform.swift` (Ausführung) |
| `Business/Settings/` | Einstellungen | neuer Punkt: `SettingItem.swift` und `SettingsListView.swift`, Wert in `Settings.swift` |
| `Business/AirPlay/`, `Base/ExternalSceneDelegate.swift` | Ausgabe auf dem externen Bildschirm | siehe AirPlay |
| `Business/Skin/`, `Business/TriggerPro/`, `Business/Controllers/` | Skins, Trigger-Tasten, Controller-Belegung | |
| `Business/Import/`, `Tools/Others/CloudDriveConnetor.swift` | Import und Cloud-Dienste | |
| `Business/Purchase/`, `Tools/Others/PurchaseManager.swift` | Mitgliedschaft des Originals, in Debug- und Sideload-Builds immer freigeschaltet | |
| `Tools/Cores/` | Beschreibung je System | neues System |
| `Tools/Sync/` | iCloud-Sync über CloudKit | |
| `Tools/FocusKit/` | Bedienung per Controller, Tastatur, Fernbedienung | |
| `Tools/Others/Database.swift` | Realm-Datenbank, `schemaVersion` und Migration | neues gespeichertes Feld: `schemaVersion` erhöhen. Kleine Werte lassen sich ohne Migration über `ExtraKey` und `updateExtra` speichern |
| `ManicEmu/ManicEmuTV/Sources/` | nur Apple TV | |

**Übersetzungen:** `ManicEmu/ManicEmu/Resources/<sprache>.lproj`, Regeln in [`project-localization.md`](./standards/project-localization.md).

## Neue Dateien

Das Xcode-Projekt führt jede Datei einzeln. Eine neue Swift-Datei wird erst gebaut, wenn sie in `project.pbxproj` steht: als Dateieintrag, in ihrer Gruppe und in „Sources“ jedes Targets, das sie braucht. Das Muster zeigt eine Suche nach `Cipher.swift` in dieser Datei.

- iOS: `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`.
- Apple TV: `ManicEmuTV`, `ManicEmuTVSideload`. Dateien, die es nur auf iOS gibt, stehen in `ManicEmu/ManicEmu/Resources/Config-TV.xcconfig`. Code nur für iOS steht in `#if !os(tvOS)`.

## AirPlay

Das Spielbild bleibt auf dem iPad. Der Fernseher bekommt im Vollbildmodus eine Kopie oder bei Citra einen Zweit-Layer. `LibretroCore.snapshot` pausiert und ist kein Live-Weg. Ausgelieferter Nicht-Citra-Weg ist der reparierte Present-Mitschnitt: die App hört das Present der Spiel-`CAMetalLayer` mit, kopiert die Drawable-Textur in eine eigene Textur und zeigt diese auf dem Fernseher. Die Kopie ruft `nextDrawable` und `currentDrawable` nicht auf. Der heutige Weg 2 mit `contents` oder `currentDrawable` ist kein Vollbildweg. Weg 3 ist entfernt. Weg 1 (`asImage()`) bleibt Sitzungsrückfall ohne DEBUG-Umschalter, ohne `CAMetalLayer`, bei nicht setzbarem Hook und wenn der Mitschnitt nach dem Start kein erfolgreiches Bild liefert. Die DEBUG-Messhilfe ist entfernt. Auf iPhone und iPad fehlen im Spielmenü AirPlay, AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, Bildschirm wechseln und Zweiter Bildschirm; gespeicherte Werte bleiben lesbar, `reverseScreens` bleibt. Apple TV behält TV-Skalierung, TV-Layout und TV-Skin ausblenden. Azahar läuft bei AirPlay. Citra stürzt bei AirPlay nicht mehr ab, hing aber so fest, dass das iPad neu gestartet werden musste; siehe `bugs.md` → Bug 8. Ohne Vollbildmodus spiegeln die geprüften Emulatoren. Der reparierte Weg zeigt im Vollbildmodus jedes Fernseherbild neu und friert nicht ein, vom Benutzer an mehreren Emulatoren geprüft. Das Tempo ist flüssig und deutlich besser als Weg 1. Siehe E-13 und E-14. Der Rückbau dieses Laufs ist am Gerät ungeprüft.

**In der App (hier änderbar):**

| Ort | Aufgabe |
|---|---|
| `Base/ExternalSceneDelegate.swift` | Fenster auf dem externen Bildschirm, ein- und ausblenden |
| `Business/AirPlay/ViewController/AirPlayViewController.swift` | Kopien-View oder Citra-Zweitansicht einsetzen. `addLibretroView` bleibt ungenutzt, der Fernseher bekommt die Kopie des iPad-Bildes |
| `Business/AirPlay/AirPlayPictureCopy.swift`, `AirPlayPictureDisplay.swift`, `AirPlayMetalFrameTap.swift` | Laufende Kopie, Present-Mitschnitt, Fernseheranzeige. Nur iOS |
| `PlayViewController.swift` → `updateAirPlay`, `registerAirPlayScene`, `updateDualScreenViews` | Spielbild bleibt auf dem iPad. Im Vollbildmodus erhält der Fernseher eine Kopie oder bei Citra einen Zweit-Layer. Szene ab iOS 27 anmelden; die Anmeldung folgt Mitgliedschaft und Vollbildmodus. Den Vollbild-Schalter beobachten und nach dem Hintergrund den Bildort neu setzen. Solange das Bild in der Spielszene liegt, gilt auf dem iPad die Skin-Anordnung |
| `GameOptionTypes.swift` → `AirPlayScaling`, `AirPlayLayout` | Auswahlmöglichkeiten für Apple TV. Auf iPhone und iPad ohne Menü |

**In Submodulen (braucht einen Fork):**

| Ort | Aufgabe |
|---|---|
| `Dependencies/Libretro`: `gfx/drivers/metal.m`, `gfx/drivers_context/cocoa_*_ctx.m`, `gfx/display_servers/dispserv_apple.m` | Auflösung, Bildtakt |
| `Dependencies/Libretro`: `audio/drivers/coreaudio*` | Tonausgabe |
| `Dependencies/DeltaCore`: `DeltaCore/Emulator Core/Audio/AudioManager.swift` | Ton-Sitzung für Kerne ohne Libretro |

**Auffälligkeiten:**

- Die Lesbarkeit von Text hängt am Seitenverhältnis der Screens, nicht an der Fernseherauflösung. Abgeschnittener Text kam von den alten AirPlay-Layouts. Supersampling bleibt Sache des Emulatorkerns.
- Native geringe Auflösung wirkt auf einem großen Fernseher verpixelt. Das ist keine fehlende AirPlay-Auflösung.
- Libretro liest Skalierung und Bildfrequenz vom Bildschirm des iPhones (`UIScreen mainScreen`), nicht vom Fernseher. Das betrifft 3.1.

**Faustregel:** Größe, Lage, Layout, Verbinden und Trennen gehen in der App. Bildtakt und Ton liegen eher in Libretro, seltener in DeltaCore.

## Submodule ändern

Die Submodule zeigen auf Repositories anderer Entwickler. Dort gibt es keine Schreibrechte, und ein nur lokaler Commit fehlt in jedem anderen Klon. Muss ein Submodul geändert werden, z. B. DeltaCore oder Libretro:

1. Zuerst prüfen, ob es in der App geht (Extension, Unterklasse, eigener Skin). Das ist updatesicherer.
2. Wenn nicht: mit dem Benutzer klären, er legt den Fork in seinem GitHub-Konto an. Quelle ist die URL in `.gitmodules`, nicht das ursprüngliche Projekt.
3. In `.gitmodules` die URL auf den Fork ändern, `git submodule sync` ausführen.
4. Im Fork auf einem eigenen Branch arbeiten, **zuerst den Fork pushen**, dann hier den neuen Submodul-Stand committen.
5. Entscheidung unten eintragen.

Nur ein Submodul laden: `git submodule update --init --depth 1 Dependencies/DeltaCore`.

**Kerne unter `Cores/`** sind fertige Binärdateien. Fehler darin lassen sich nur beheben, indem der Kern aus seinem Quellcode neu gebaut oder ein anderer Kern gewählt wird.

## Updates aus dem Original

Quelle ist `https://github.com/Manic-EMU/ManicEMU.git`, üblicherweise als Remote `upstream`. Updates werden gemergt, nicht per Rebase übernommen, danach die Submodule aktualisiert. Regeln, die Konflikte klein halten: [`project-code-style.md`](./standards/project-code-style.md).

## Lokaler Build

Schritte: `README.md` → Build Steps.

| Schema | Wofür |
|---|---|
| `ManicEmuDebug` | iPhone und iPad **mit iCloud-Sync**, alle Funktionen freigeschaltet. Braucht ein bezahltes Entwicklerkonto. |
| `ManicEmuSideload` | iPhone und iPad ohne iCloud-Sync, dafür zusätzliche Kerne (z. B. PicoDrive, FinalBurn Neo, Snes9x) und JIT-Einrichtung |
| `ManicEmuTV`, `ManicEmuTVSideload` | Apple TV, mit und ohne iCloud-Sync |
| `ManicEmuRelease` | App-Store-Fassung des Originals, Funktionen hinter Mitgliedschaft |

Für das eigene Apple-Konto lokal ändern: Team, `APP_BUNDLE_IDENTIFIER` in `Config-Base.xcconfig`, App Group und iCloud-Container in den Entitlements. Die Kennungen des Originals (`aoshuang.manicemu`) kommen auch im Code vor, vor dem Umstellen danach suchen. Diese Änderungen bleiben lokal.

## Cloud-Schlüssel

Google Drive, Dropbox, OneDrive und andere Dienste brauchen eigene Schlüssel aus einer App-Registrierung beim Anbieter. Sie stehen in `Base/Cipher.swift`, für Google und Microsoft gehört zusätzlich ein URL-Schema in `Info.plist`.

**`Cipher.swift` ist versioniert und das Repository öffentlich.** Eigene Werte nie committen. Lokal absichern:

```bash
git update-index --skip-worktree ManicEmu/ManicEmu/Sources/Base/Cipher.swift
```

## Daten

| Datenart | Personenbezogen? | Speicherort | Aufbewahrung | Löschung |
|---|---|---|---|---|
| Spiele, Spielstände, Save States, Skins | nein | Dokumente der App auf dem Gerät | bis zum Löschen durch den Anwender | in der App oder mit der App |
| Sammlung, Einstellungen, Cheats | nein | Realm-Datenbank | wie oben | wie oben |
| Zugangsdaten zu Import-Diensten (Token, Passwörter) | ja | Realm-Datenbank (`ImportService`), bei aktivem iCloud-Sync auch in der iCloud des Anwenders | bis zum Entfernen | in der App |
| Zugangsdaten zu RetroAchievements | ja | auf dem Gerät | bis zum Abmelden | in der App |
| Übrige Daten beim iCloud-Sync | nein | iCloud des Anwenders | wie oben | in iCloud |

## Externe Systeme

Die App ruft Dienste des Originals und Dritter auf, u. a. für Cover und Metadaten (`manicemu.site`, SteamGridDB, Libretro), RetroAchievements und Online-Spiel. Adressen: `Base/Constants.swift` → `_URLs`. Einige Dienste des Originals verlangen einen Schlüssel, der im öffentlichen Code leer ist, und funktionieren in eigenen Builds voraussichtlich nicht.

## Lizenz

- **Manic EMU steht unter AGPLv3** (`LICENSE`). Private Nutzung und private Änderungen sind ohne Auflagen erlaubt.
- **Das Repository ist öffentlich, der Code wird damit weitergegeben.** Deshalb: AGPLv3 und Urheberhinweise bleiben, RetroBox ist als geänderte Fassung erkennbar, der eigene Code steht ebenfalls unter AGPLv3. Wer eine gebaute App weitergibt, muss den zugehörigen Quellcode anbieten.
- **Einzelne Kerne haben eigene Lizenzen**, siehe `THIRD_PARTY_NOTICES.md`. PicoDrive erlaubt keine kommerzielle Nutzung.
- **Delta** (`rileytestut/Delta`) steht ebenfalls unter AGPLv3. Code darf übernommen werden, mit Herkunftsvermerk (Repository, Commit, Datei) und erhaltenen Urheberhinweisen.

## Entscheidungen

> Wird nur ergänzt, nie überschrieben. Überholte Entscheidungen bekommen den Vermerk „Abgelöst“ und bleiben stehen (siehe [`task-tracking.md`](./standards/task-tracking.md) → Lebende Dateien).

### E-1 Manic EMU statt Delta als Grundlage (2026-12-29)

- **Entscheidung:** Retrobox baut auf Manic EMU auf. Es bringt mehr Systeme und Funktionen mit, eine Apple-TV-App und eine deutsche Übersetzung.
- **Verworfen:** Fork von Delta. Viele Funktionen müssten dort nachgebaut werden.

### E-2 Tests und automatischer Build zurückgestellt (2026-12-29)

- **Entscheidung:** Zuerst entstehen die Funktionen, geprüft wird am Gerät. Test-Target und CI stehen im Backlog.
- **Verworfen:** Test-Target und CI als erste Aufgabe. Der Benutzer baut lokal und nutzt die App nur selbst.

### E-3 Deutsch führt, Englisch parallel (2026-12-29)

- **Entscheidung:** Neue Texte entstehen auf Deutsch und im selben Commit auf Englisch. Englisch bleibt technische Entwicklungssprache.
- **Verworfen:** Alle Sprachen des Originals pflegen (Aufwand ohne Nutzen) oder löschen (Konflikte bei Updates).

### E-4 Formatierung folgt dem Original (2026-12-29)

- **Entscheidung:** Kein automatisches Formatieren, `.editorconfig` und `.vscode/settings.json` sind angepasst, die `.gitattributes` der Vorlage ist nicht übernommen, weil die vorhandene Git LFS steuert.
- **Verworfen:** Einstellungen der Vorlage unverändert. Sie würden bestehende Dateien beim Speichern ändern und Konflikte bei Updates erzeugen.

### E-5 Synchronisierung über iCloud (2026-12-30)

- **Entscheidung:** ROMs und Spielstände werden über den vorhandenen iCloud-Sync abgeglichen. Er arbeitet schon in beide Richtungen, und ein bezahltes Entwicklerkonto ist vorhanden.
- **Verworfen:** Eigener Sync über Google Drive. Abgleich, Konflikte und Löschen müssten neu gebaut werden.

### E-6 Eine Anordnung für iPad und Fernseher (2026-12-30)

- **Entscheidung:** Der AirPlay-Vollbildmodus übernimmt die Anordnung der Bildschirme aus dem Skin. Die Einstellungen „AirPlay-Skalierung“ und „AirPlay-Layout“ entfallen auf iPhone und iPad. Der Vollbildmodus bleibt, weil er nur das Spiel zeigt, ohne Skin, Tasten und Menü.
- **Verworfen:** Feste AirPlay-Layouts verbessern. Sie bleiben weniger flexibel als der Editor für Flex-Skins und müssten doppelt gepflegt werden.

### E-7 iPad zeigt bei AirPlay immer das Spiel (2026-12-30)

- **Entscheidung:** Das iPad zeigt in jedem AirPlay-Modus das vollständige Spielbild und bleibt per Finger und Stift bedienbar. Spiele mit Touchscreen sind sonst nicht spielbar.
- **Verworfen:** Das Spielbild wie im Original vom iPad auf den Fernseher verschieben.

### E-8 Sichtbarer Name RetroBox (2026-12-30)

- **Entscheidung:** Der sichtbare App-Name ist RetroBox, mit großem B. Das gilt für Homescreen, Berechtigungen, deutsche und englische Texte sowie die übrigen Sprachen, soweit dort nur der Markenname steht. Standard-Icon, Startbildschirm, Wortmarke und Dateisymbol sind die Cartridge. Interne Namen wie `ManicEmu`, URL-Schemas, Bonjour-Typen und Dateiendungen bleiben.
- **Verworfen:** Die Schreibweise Retrobox. Ebenfalls verworfen: interne Projekt- und Bundle-Namen mit umbenennen.

### E-9 Vorläufiger AirPlay-Weg für gleichzeitiges Spielbild (2026-12-30, vorläufig)

**Abgelöst 2026-12-31 durch E-12.** Citra bleibt bei E-9, solange die Citra-Messung fehlt.

- **Entscheidung:** Vorläufig, solange die Geräteprüfung fehlt. Libretro einschließlich Azahar und die übrigen Kerne mit eigener Spielansicht außer Citra: ausgeliefert ist die App-Kopie mit `asImage()` der Spielansicht bzw. der ersten `MTKView` darin. Layer-Aufnahme und `snapshotView` liegen im selben Code und sind in DEBUG umschaltbar. Citra: ausgeliefert ist der Zweit-Layer `allocateMetalLayer(..., isSecondary: true)`; die Fensterkopie liegt im selben Code und ist in DEBUG umschaltbar. Scheitert das Anlegen des Zweit-Layers schon im Code, gilt die Fensterkopie. Das iPad behält das Spielbild. `snapshot` bleibt kein Live-Weg. Die Gerätewerte zu Sichtbarkeit und Tempo fehlen.
- **Grund:** Eine View kann nicht in zwei Fenstern liegen. Die öffentlichen Wege ohne Fork bzw. ohne Citra-Neu-Bau sind die Kopie und der Header-Zweit-Layer. Ob sie auf dem Fernseher zeichnen, ist ungemessen.
- **Verworfen:** `gameMetalView` im Vollbildmodus umhängen. `LibretroCore.snapshot` je Frame. Sofortiger Libretro-Fork. Citra-Framework neu bauen.

### E-10 Gemessener Libretro-Erstweg bremst das Spiel (2026-12-31)

**Abgelöst 2026-12-31 durch E-11.**

- **Entscheidung:** Der ausgelieferte Libretro-Weg bleibt vorerst `asImage()`. Er zeigt am Gerät ein laufendes Fernseherbild und bremst das Spiel. Die gemessenen Werte sind 25–26 Kopien je Sekunde und 19–21 ms je Kopie auf Weg 1. Die Kopie darf das Spiel nicht weiter bremsen; das ist Aufgabe 2.4, vor 2.2. Ein Libretro-Fork wird erst Benutzer-Schritt, wenn weder Weg 2 noch Weg 3 ein laufendes Bild ohne diese Bremsung liefert und eine Änderung in der App das Tempo nicht hält.
- **Grund:** Die Roadmap verlangt, dass die Kopie das Spiel nicht bremst. Weg 1 erfüllt die Sichtbarkeit und verfehlt das Tempo. Wege 2 und 3 liegen im selben Bau und sind ohne neuen Bau umschaltbar, aber ungemessen. Ein Fork legt nur der Benutzer an.
- **Verworfen:** Weg 1 als fertigen Vollbildweg belassen. Sofort einen Fork verlangen, bevor Weg 2 und 3 gemessen sind. 2.2 auf der langsamen Kopie aufbauen.

### E-11 DS-Vollbildweg ist die Layer-Aufnahme (2026-12-31)

**Abgelöst 2026-12-31 durch E-12.** Die erste DS-Lesung von Weg 2 als laufendes Bild hält der späteren Prüfung nicht stand.

- **Entscheidung:** Für DS im AirPlay-Vollbildmodus ist Weg 2 der gewählte Weg: Aufnahme des `CAMetalLayer` bzw. der lesbaren Drawable-Textur. Weg 1 bleibt nur der bisher ausgelieferte Erstweg, bis 2.4 den Code umstellt. Weg 3 wird für DS nicht verwendet. Citra bleibt ungemessen bei E-9. Azahar ist nicht mitgemessen; die Umstellung in 2.4 gilt zuerst für den gemessenen DS-Weg.
- **Grund:** Messung am DS, Schema `ManicEmuDebug`, 2026-12-31. Weg 1 funktioniert, Tempo schlecht, 25–26 Kopien je Sekunde, 19–21 ms. Weg 2 funktioniert, Tempo perfekt, 50–60 Kopien je Sekunde, 0 ms. Weg 3 zeigt kein Bild bei gespiegeltem Gerät, 40 Kopien je Sekunde, 5 ms. Weg 2 ist der einzige gemessene Weg, der das Bild zeigt und das Spiel nicht bremst. Ein Libretro-Fork ist dafür nicht nötig.
- **Verworfen:** Weg 1 behalten, weil er zuerst gebaut war. Weg 3, weil kein Bild erscheint. Sofortiger Fork. Die Wahl auf Citra ausdehnen, ohne Citra zu messen.

### E-12 Weg 2 friert nach dem ersten Bild ein (2026-12-31)

**Abgelöst 2026-12-31 durch E-13.**

- **Entscheidung:** Weg 2 bleibt der bevorzugte Vollbildweg für die geprüften Emulatoren, sobald der Fernseher jedes Bild neu zeigt. Bis dahin stellt 2.4 den ausgelieferten Code nicht auf den heutigen Weg 2 um. Weg 1 bleibt der stabile Erstweg und bremst. Weg 3 scheidet aus. Der Code wird in diesem Schritt nicht geändert.
- **Grund:** Messung des Benutzers, 2026-12-31. PS1, PS2 und PSP: Weg 1 gut, Weg 2 zeigt das erste Bild und friert dann ein, Weg 3 schwarz. Dieselbe Einfrierung tritt danach auch bei DS auf; Weg 1 bleibt dort langsam. Azahar läuft bei AirPlay. Citra stürzt bei AirPlay ab, siehe `bugs.md` → Bug 8. Ohne Vollbildmodus spiegeln die geprüften Emulatoren. Der Fehler am oberen 3DS-Bildschirm erscheint auch auf dem Gerät und gehört nicht zu AirPlay. Im Code liefert Weg 2 nur dann ein neues Bild, wenn `layer.contents` ein `CGImage` ist oder eine `MTKView` eine lesbare Drawable-Textur hat. Die übliche Libretro-Fläche ist eine `UIView` mit `CAMetalLayer`, keine `MTKView`. Schlägt die Kopie fehl, bleibt das letzte Bild auf dem Fernseher stehen. Die Einblendung zählt auch fehlgeschlagene Versuche, deshalb können hohe Kopienzahlen und 0 ms neben einem eingefrorenen Bild stehen.
- **Verworfen:** Den heutigen Weg 2 ausliefern, weil er schnell wirkt. Weg 3. Die erste DS-Lesung von Weg 2 als laufendes Bild stehen lassen. Den Einfrier-Fehler als erledigt behandeln, bevor eine neue Aufnahme am Gerät ein laufendes Bild zeigt.

### E-13 Reparierter Weg 2 als Code-Stand (2026-12-31)

- **Entscheidung:** Ausgelieferter Nicht-Citra-Weg ist der reparierte Weg 2: Present-Mitschnitt der gefundenen Spiel-`CAMetalLayer`. Der Kern behält sein `nextDrawable`. Die App kopiert die Drawable-Textur vor dem Present in eine eigene Textur und zeigt diese auf dem Fernseher. Weg 1 bleibt DEBUG und Sitzungsrückfall ohne `CAMetalLayer`, bei nicht setzbarem Hook und nach 30 Spiel-Presents ohne erfolgreichen Blit. Der heutige Weg 2 wird nicht ausgeliefert. Citra bleibt bei E-9, soweit 2.4 Citra nicht umstellt. Bug 8 bleibt. Am 2026-12-31 hat der Benutzer Weg 2 im Vollbildmodus ohne Einfrieren an mehreren Emulatoren bestätigt. DS-Stift trifft. Das Tempo ist flüssig und deutlich besser als Weg 1.
- **Grund:** E-12 verbietet den heutigen Weg 2. Weg 1 erfüllt das Tempo-Soll nicht. Ohne Fork kann die App das laufende Metal-Bild lesen, indem sie das Present mithört und selbst weder `nextDrawable` noch `currentDrawable` aufruft. `MTLDrawable` hat öffentlich keine Layer-Eigenschaft; die Zuordnung nutzt `CAMetalDrawable.layer` und die gemerkte Drawable-Identität nach mithörendem `nextDrawable`.
- **Verworfen:** Den heutigen Weg 2 ausliefern. Weg 1 als Dauerweg. Weg 3. Sofortiger Fork. `currentDrawable` oder `nextDrawable` in der Kopie.

### E-14 Messhilfe und Weg 3 entfernt, iOS-Menü ohne wirkungslose Punkte (2026-12-31)

- **Entscheidung:** Die DEBUG-Messhilfe und Weg 3 sind entfernt. Weg 1 bleibt nur Sitzungsrückfall, ohne DEBUG-Umschalter. Der Present-Mitschnitt bleibt der ausgelieferte Nicht-Citra-Weg. Auf iPhone und iPad fehlen im Spielmenü AirPlay, AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, Bildschirm wechseln und Zweiter Bildschirm. Gespeicherte Extra-Werte, Kürzel, Sortierung und Mappings bleiben. `reverseScreens` bleibt. Apple TV behält TV-Skalierung, TV-Layout, TV-Skin ausblenden und die bisherigen TV-Menüpunkte. Dieser Lauf ist am Gerät ungeprüft.
- **Grund:** Benutzerauftrag 2026-12-31 sowie E-6, E-7 und E-13. Die Anordnung kommt aus dem Skin, der Fernseher kopiert das Spielbild 1:1. Die sechs Menüpunkte ändern das Rendering auf iPhone und iPad nicht oder sind durch die Skin-Anordnung abgedeckt.
- **Verworfen:** Weg 1 weiter DEBUG-schaltbar. Weg 3 behalten. Extra-Werte migrieren. `swapScreen`-Rohwert löschen. `reverseScreens` mit dem Menüpunkt abschalten. Layout neu bauen.
