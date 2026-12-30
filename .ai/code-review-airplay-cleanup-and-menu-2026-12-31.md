# Code-Review 2.2 — AirPlay aufräumen und Menüpunkte ausblenden

> **Inhalt:** Findings und Abgleich des Plans `airplay-cleanup-and-menu.md` gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-007 und T-009, Abnahmekriterien, Übersetzbarkeit, Review-Entscheidungen und ungeprüfter Punkte.

**Baseline:** Commit `fabcf7a736b52ef3f5d935b13fac5e89a6675e58` (`feat(airplay): remove debug copy paths and idle iOS menus`, Refs: 2.2) auf `agent/roadmap-2026-12-30`. Vergleich gegen `677d182e`. Geprüfte Task-Datei: `.ai/feature-tasks/airplay-cleanup-and-menu.md`. Zusätzlich Roadmap-Zeile 2.2; maßgeblich ist der Benutzerauftrag im Plan, nicht die überholte Pixel-Abnahme. Working Tree danach: uncommittete lokale Signierungs-, Sync- und JIT-Dateien sowie lokale Änderungen an `project.pbxproj`; sie gehören nicht zu diesem Review. Soll-Stand von `project.pbxproj`: `git show fabcf7a7:ManicEmu/ManicEmu.xcodeproj/project.pbxproj`. Der geprüfte Produktcode, die Doku und `Config-TV.xcconfig` entsprechen `fabcf7a7`. Nur Plan-Aufgaben mit `- [✅] (JJJJ-MM-TT)` geprüft: T-001 bis T-007 und T-009. T-008 bleibt `- [ ]` mit `? wartet` und ist kein Finding. Der Implementierer hat `ManicEmuDebug` ohne Signierung gebaut (`BUILD SUCCEEDED`); das ist keine Gerätebestätigung. Dieses Review hat nicht neu gebaut.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Toter Code | niedrig | offen | `onBlitFailure` und `reportFailure` haben nach dem Lösen der Messhilfe keinen Abnehmer |

## Abgleich der Plan-Aufgaben

Geprüft am Code in `fabcf7a7`, nicht am Gerät. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Aufgabe | Ergebnis aus dem Code |
|---|---|
| T-001 Code-Befund erneut festziehen | Erfüllt als Leseaufgabe. Der Plan enthält den Absatz „Umsetzung T-001 am 2026-12-31, HEAD `677d182e`“ ohne abweichenden Weg. Weg 3 gilt nicht als Vollbildweg, der Present-Mitschnitt nicht als umzubauender Weg, `usesCustomLayout` auf iOS nicht als aktiv, solange `gameMetalView` in der Spielszene liegt. |
| T-002 DEBUG-Messhilfe und Weg-Umschalter zurückbauen | Erfüllt. `AirPlayCopyMetrics.swift` fehlt. Keine Swift-Datei referenziert `AirPlayCopyMetrics` oder `cycleDebugPath`. `currentPathNumber` und `playView` sind weg. `startAirPlayPictureCopyIfPossible` ruft die Sitzung ohne Overlay-Parameter. Committete `project.pbxproj` enthält die Metrics-Zeilen nicht mehr; der Diff `677d182e..fabcf7a7` ändert dort nur zwölf gelöschte Zeilen, keine Signierungszeilen. `TV_EXCLUDED_BASE` nennt die Datei nicht mehr. `AirPlayMetalFrameTap.swift` ist unverändert. Citra startet weiter den Zweit-Layer. `gameMetalView` wird nicht umgehängt. CR-001 ist der zurückgebliebene Fehlschlag-Anschluss der Messhilfe. |
| T-003 Weg 3 entfernen, Weg 1 als stillen Rückfall behalten | Erfüllt. Kein Enum-Fall Weg 3, kein `snapshotView` und kein `copySnapshotView` in den Swift-Quellen. Ausgelieferter Nicht-Citra-Start bleibt `.metalLayer`. Scheitert der Mitschnitt, setzt die Sitzung `sessionFallbackToPath1` und `copy.candidate = .asImage`. Kein Umschalter. `UIView.asImage()` bleibt. `Dependencies/` unverändert. |
| T-004 Sechs Menüpunkte auf iPhone und iPad ausblenden | Erfüllt am Code. Auf iOS nimmt `iosHiddenMenuOptions` die sechs Fälle aus der Symbian-Liste und aus `allAvailableOptions(game:)`; die Mehrfachauswahl filtert zusätzlich. `sortableCases` und `sortableDefaultGroupAndSort` filtern dieselben sechs nur im iOS-Zweig. Enum-Rohwerte unverändert, neue Fälle weiter nur ans Ende. `tvUnavailableOptions` und die TV-Punkte unverändert. `performAction` behält die sechs Zweige, ohne iOS-Riegel. Gerätewirkung `? wartet` auf T-008. |
| T-005 Kürzel, Belegung und Sortierung ignorieren, `reverseScreens` behalten | Erfüllt am Code. Kürzel- und Sortieroberflächen filtern weiter über `availableOptions` bzw. `sortableCases`. `MappingOption.availableOptions` hängt auf iOS `reverseScreens` an, wenn jedes Spiel `supportSwapScreen` hat. `handleGameInput` prüft `availableOptions` und ruft `mappingKey.gameOption.performAction`, für `reverseScreens` also `GameOption.swapScreen`. Mapping-Enum-Fälle unverändert. Extra-Werte und `Game.swapScreen` unangetastet. `PlayViewController.swift` ändert sich nur um den in T-002 erlaubten Overlay-Parameter. Preference-Einträge nicht umgeschrieben. |
| T-006 Gespeicherte Bildwerte weiter lesen, Citra und Layout nicht umbauen | Erfüllt. Keine Migration, `schemaVersion` unverändert. Getter für `screenScaling`, `airPlayScaling`, `airPlayLayout`, Dual-Screen-Extras und `Game.swapScreen` bleiben. `updateScreenScaling` läuft weiter beim Start. `usesCustomLayout` auf iOS bleibt an die Spielszene gebunden. Citra-Pfad 4/5 derselbe, ohne DEBUG-Wechsel. Bug 8 unverändert. `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht. |
| T-007 2.4-Weg und 2.2-Menü am Code gegenprüfen | Erfüllt als Codeprüfung. Jeder Satz unter „Festgelegter technischer Weg“ ist am Code erfüllt, außer dem in CR-001 genannten toten Messanschluss in der unangetasteten Mitschnitt-Datei. Keine neue Swift-Datei. Submodule unverändert. Lokale Signierung nicht in diesem Commit. |
| T-009 Doku, Ist-Stand, Bug 2, Geräteabschnitt | Erfüllt. `documentation.md` hat keinen Abschnitt zu AirPlay-Skalierung und AirPlay-Layout, keinen Satz zur Menüwahl von Skalierung oder Layout, den festgelegten Spiegelungssatz und genau den festgelegten Vollbild-Absatz. `features.md` und `architecture.md` → AirPlay nennen den Rückbau und die fehlenden iOS-Menüpunkte, ohne diesen Lauf als am Gerät bestätigt. `E-14` steht, `E-13` ist nicht gelöscht und nicht als abgelöst markiert. Bug 2 steht in `bugs-done.md` mit Referenzzeile, Titel unverändert, Tests ausgesetzt, T-008 `? wartet`. Bug 8 unverändert. `device-checks.md` enthält den Abschnitt 2.2 und den angepassten Schritt 3 von 1.1. `.ai/roadmap.md` hat der Umsetzungs-Commit nur um die Prozesszellen ergänzt; dieses Review ändert sie nicht. |

## Abgleich der Roadmap-Abnahme 2.2

Maßgeblich ist der Plan und der Benutzerauftrag vom 2026-12-31: Anordnung = Skin, Fernseher = 1:1-Kopie. Die Sätze zu „Bildschirm wechseln“ als Menüpunkt, volle Breite und den Pixelzielen 960 × 720 sind überholt und kein Abnahmekriterium dieses Reviews.

| Kriterium aus dem Plan | Ergebnis aus dem Code |
|---|---|
| DEBUG-Messhilfe und Weg-Umschalter weg; Tippen wechselt keinen Weg | Erfüllt am Code. Overlay, Tippen und `cycleDebugPath` fehlen. Gerätewirkung `? wartet`. |
| Weg 3 entfernt; Weg 1 nur Sitzungsrückfall; Present-Mitschnitt unverändert außer Messanschlüssen | Erfüllt. Mitschnitt-Datei unverändert. Sitzung füttert keine Messhilfe mehr. CR-001 bleibt toter Fehlschlag-Anschluss in der Mitschnitt-Datei. |
| Sechs iOS-Menüpunkte fehlen, Sortierseite mitgefiltert, Apple TV unverändert | Erfüllt am Code. Menü, Kürzel und Sortierseite lesen die gefilterten Mengen. TV-Filter und TV-Punkte unverändert. Gerätewirkung `? wartet`. |
| `reverseScreens` bleibt und ruft `swapScreen.performAction` | Erfüllt. `handleGameInput` → `MappingOption.reverseScreens` → `GameOption.swapScreen.performAction`. Kein iOS-Riegel. |
| Gespeicherte Werte nicht migriert | Erfüllt. Extra-Keys, Realm-Feld, Kürzel, Sortierung und Mappings nicht umgeschrieben. |
| `documentation.md` entspricht dem neuen Verhalten | Erfüllt, Wortlaut wie in T-009. |
| Lokale Signierung nicht im Commit | Erfüllt. Committeter `project.pbxproj`-Diff enthält nur die Metrics-Zeilen. |

E-6, E-7 und E-13 gelten. 5.1 und Bug 8 sind nicht Teil dieses Reviews. T-008 bleibt Geräteaufgabe.

## Findings

### CR-001

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `onBlitFailure` (Zeile 18) und `reportFailure()` (Zeilen 419–423); Aufrufer `AirPlayPictureDisplay.swift`, `AirPlayPictureSession.init` (Zeilen 40–46), das nur noch `onBlitSuccess` und `onNeedFallback` setzt
- **Kategorie:** Toter Code
- **Schweregrad:** niedrig
- **Bezug (Task-ID):** T-002, T-007
- **Beschreibung:** Vor diesem Lauf hat die Sitzung `tap.onBlitFailure` gesetzt und über `handleTapFailure` die Messhilfe gefüttert. Nach dem Rückbau setzt niemand mehr `onBlitFailure`. Der Present-Mitschnitt ruft bei fehlgeschlagenem zugeordnetem Blit weiter `reportFailure()` auf, kopiert den leeren Callback und springt dafür auf den Hauptthread. Erfolg, Textur-Anzeige und der 30-Present-Rückfall über `onNeedFallback` bleiben. Die Datei durfte nach T-002 und T-003 unverändert bleiben, weil der Plan dort keinen Messanschluss erwartet hatte; nach dem Lösen der Messhilfe ist der Fehlschlag-Anschluss trotzdem tot. `copy.onCopyAttempt` und die ungenutzte Dauer in `onFrame`/`onBlitSuccess` erlaubt der Plan ausdrücklich und sind kein Teil dieses Findings.
- **Empfehlung:** In `AirPlayMetalFrameTap.swift` `onBlitFailure` und `reportFailure()` entfernen. Die bisherigen Aufrufe von `reportFailure()` in den Blit-Fehlerpfaden streichen oder durch ein leeres `return` ersetzen. `onBlitSuccess`, `onNeedFallback`, Present-Hooks, Blit, Texturwechsel und den 30-Present-Rückfall nicht umbauen. `AirPlayPictureDisplay.swift` für dieses Finding nicht ändern.
- **Abnahmekriterium:** `AirPlayMetalFrameTap.swift` enthält weder `onBlitFailure` noch `reportFailure`. Kein Blit-Fehlerpfad springt mehr nur für einen ungesetzten Fehlschlag-Callback auf den Hauptthread. `onBlitSuccess` zeigt weiter die kopierte Textur. `onNeedFallback` löst weiter den Sitzungsrückfall auf Weg 1 aus. Der Present-Mitschnitt ruft weiter weder Spiel-`nextDrawable` noch `currentDrawable` auf.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben, keine Secrets, keine Rechteänderung, keine neue Abhängigkeit. Lokale Signierung nicht im Commit.
2. **Runtime-Risiken:** Sitzungsrückfall Weg 1 bleibt. Mitschnitt-Hooks, Texturwechsel und Fernseheranzeige unverändert. `handleGameInput` führt entfernte Mapping-Rohwerte nicht aus. `PlayViewController` ändert den Bildschirmwechsel nicht. Citra startet weiter den Zweit-Layer, sonst die Fensterkopie.
3. **Toter Code:** CR-001. `cycleDebugPath`, Overlay und Weg 3 sind entfernt, nicht tot liegengelassen. `addLibretroView` bleibt ohne Aufrufer, wie der Plan es stehen lässt. `onCopyAttempt` darf laut Plan leer bleiben.
4. **Duplizierung:** Die sechs iOS-Fälle stehen in `iosHiddenMenuOptions` und noch einmal in `sortableCases` / `sortableDefaultGroupAndSort`, analog zu den bisherigen TV-Punkten. Kein Finding.
5. **Bad Practices:** Kleine Filter in Originaldateien, englische Kommentare, keine neue Datei. `project.pbxproj` nur Metrics-Zeilen. Kein Formatieren fremder Dateien.
6. **Lesbarkeit:** Filter und `reverseScreens`-Anhang sind benannt. Der Kommentar an `sortableCases` nennt weiter nur die TV-Punkte; die iOS-Filter stehen direkt darunter. Kein eigenes Finding.
7. **Fehlerbehandlung:** Fehlgeschlagener Mitschnitt fällt weiter auf Weg 1. CR-001 ist toter Fehlschlag-Anschluss, kein verschluckter Laufzeitfehler der Kopie. Leere `catch`-Blöcke gibt es in den geänderten Dateien nicht.
8. **Performance:** Kein Overlay, kein Tap-Takt der Messhilfe. Weg 1 nur als Rückfall. CR-001 ist ein unnötiger Hauptthread-Sprung bei Blit-Fehlschlag, kein zusätzlicher Kopieweg.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Der Plan verlangt keine Tests. Kein Finding deshalb. An ihre Stelle tritt die Geräteprüfung T-008.
10. **Aufgaben-Abgleich:** T-001 bis T-007 und T-009 sind am Code bzw. in der Doku umgesetzt. CR-001 betrifft den zurückgebliebenen Messanschluss. T-008 fehlt absichtlich. 5.1 und Bug 8 nicht verlangt.

## Übersetzbarkeit

Dieses Review hat nicht gebaut. Der Implementierer meldet `ManicEmuDebug` ohne Signierung mit `BUILD SUCCEEDED`; das ist keine Gerätebestätigung und kein Ersatz für T-008.

Statische Prüfung gegen `fabcf7a7`:

- `AirPlayCopyMetrics.swift` fehlt in Sources, Gruppe `AirPlay` und `TV_EXCLUDED_BASE`.
- `GameOption.swift` und `MappingOption.swift` nutzen `#if !os(tvOS)` um die iOS-Filter und den `reverseScreens`-Anhang. Apple TV behält `tvFiltered` und die bisherigen TV-Menüpunkte.
- `AirPlayMetalFrameTap.swift`, `AirPlayPictureCopy.swift` und `AirPlayPictureDisplay.swift` bleiben iOS-Dateien hinter `TV_EXCLUDED_BASE`.
- Keine neuen Oberflächentexte, keine gelöschten Übersetzungsschlüssel der sechs Punkte.
- Übersetzungsrisiko der Änderung: niedrig. Offenes Risiko: CR-001 ändert das Laufzeitverhalten nicht, T-008 bleibt ungemessen.

## Entscheidungen dieses Reviews

Maßstab: `project-autonomy.md`, Plan `airplay-cleanup-and-menu.md`, E-6, E-7, E-13, Benutzerauftrag 2026-12-31.

- **T-008 und fehlende Messung nicht als Finding.** T-008 ist `- [ ]` mit `? wartet`. Overlay, Menü, Fernseherbild, Skin-Taste und optionales Apple TV stehen unter Ungeprüft.
- **Tests und fehlender eigener App-Build nicht als Finding.** `AGENTS.md` setzt Tests aus. Der gemeldete `BUILD SUCCEEDED` des Implementierers wird nicht als Gerätebestätigung gewertet.
- **`onCopyAttempt` und ungenutzte Dauer kein Finding.** T-002 erlaubt beides ausdrücklich.
- **`addLibretroView` kein Finding.** Der Plan baut daran nicht.
- **E-13 bleibt stehen, obwohl Weg 1 dort noch „DEBUG und Sitzungsrückfall“ heißt.** Der Plan verlangt, E-13 nicht als abgelöst zu markieren. Der Ist-Stand steht in der AirPlay-Übersicht und in E-14.
- **Roadmap-Pixelziele und der Menüpunkt „Bildschirm wechseln“ in der alten 2.2-Abnahme kein Finding.** Der Plan erklärt sie für überholt und lässt `.ai/roadmap.md` unverändert durch T-009.
- **Bug 8 kein Finding.** Unverändert, außerhalb des Plans.
- **Arbeitsbaum-Signierung, Sync und JIT kein Review-Gegenstand.** Baseline ist der Commit `fabcf7a7`.

## Ungeprüft

- Kein eigener Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät in diesem Review.
- T-008: kein Overlay, Tippen wechselt keinen Weg, Fernseherbild in der Skin-Anordnung, fehlende iOS-Menüpunkte, Schalter „AirPlay-Vollbildmodus“, Skin- oder Controllertaste für den Bildschirmwechsel, Flex-Editor, optionales Apple TV.
- Citra bei AirPlay bleibt Bug 8.
- iOS-Laufzeitklassen der Present-Selektoren wie nach 2.4.
- Ob eine konkrete Skin-Datei `reverseScreens` sendet, bleibt Gerätefrage von T-008 Schritt 5.

## Prioritätenliste

1. CR-001 — toten Fehlschlag-Anschluss `onBlitFailure` / `reportFailure` im Present-Mitschnitt entfernen, ohne den Mitschnitt sonst umzubauen.

T-008 und die Geräteprüfung bleiben fällig und gehören nicht zur Finding-Liste. Sobald an CR-001 gearbeitet wurde, kann `/review-check` prüfen, ob das Finding noch mit dem aktuellen Code übereinstimmt.
