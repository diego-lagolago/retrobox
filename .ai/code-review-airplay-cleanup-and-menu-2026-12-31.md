# Code-Review 2.2 — AirPlay aufräumen und Menüpunkte ausblenden

> **Inhalt:** Findings und Abgleich des Plans `airplay-cleanup-and-menu.md` gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-007 und T-009, Abnahmekriterien, Übersetzbarkeit, Review-Entscheidungen, CR-Review-Bindung 2026-12-31, Review-Check 2026-12-31 und ungeprüfter Punkte.

**Baseline:** Commit `fabcf7a736b52ef3f5d935b13fac5e89a6675e58` (`feat(airplay): remove debug copy paths and idle iOS menus`, Refs: 2.2) auf `agent/roadmap-2026-12-30`. Vergleich gegen `677d182e`. Geprüfte Task-Datei: `.ai/feature-tasks/airplay-cleanup-and-menu.md`. Zusätzlich Roadmap-Zeile 2.2; maßgeblich ist der Benutzerauftrag im Plan, nicht die überholte Pixel-Abnahme. Working Tree danach: uncommittete lokale Signierungs-, Sync- und JIT-Dateien sowie lokale Änderungen an `project.pbxproj`; sie gehören nicht zu diesem Review. Soll-Stand von `project.pbxproj`: `git show fabcf7a7:ManicEmu/ManicEmu.xcodeproj/project.pbxproj`. Der geprüfte Produktcode, die Doku und `Config-TV.xcconfig` entsprechen `fabcf7a7`. Nur Plan-Aufgaben mit `- [✅] (JJJJ-MM-TT)` geprüft: T-001 bis T-007 und T-009. T-008 bleibt `- [ ]` mit `? wartet` und ist kein Finding. Der Implementierer hat `ManicEmuDebug` ohne Signierung gebaut (`BUILD SUCCEEDED`); das ist keine Gerätebestätigung. Dieses Review hat nicht neu gebaut.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Toter Code | niedrig | behoben | `onBlitFailure` und `reportFailure` haben nach dem Lösen der Messhilfe keinen Abnehmer |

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
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`. Die Eigenschaft `var onBlitFailure: (() -> Void)?` entfernen. Die Methode `reportFailure()` entfernen. An den vier Blit-Fehlerstellen in `blitIfGameDrawable` nur den Aufruf `reportFailure()` streichen und das bestehende `return false` behalten: kein `CAMetalDrawable`, keine Zieltextur, gehaltene oder noch beschriebene Zieltextur, fehlgeschlagener Encode. Kein leeres `return` ohne `false`, kein Ersatz durch einen anderen Callback, kein sofortiger Sitzungsrückfall an diesen Stellen. `onBlitSuccess`, `onNeedFallback`, Present-Hooks, Blit, Texturwechsel, `hadSuccessfulBlit` und der 30-Present-Rückfall bleiben. Die Dauer in `onBlitSuccess` darf ungenutzt bleiben. `AirPlayPictureDisplay.swift` für dieses Finding nicht ändern: die Sitzung setzt weiter nur `onBlitSuccess` und `onNeedFallback`. Keine andere Datei ändern. Der Plan ließ `AirPlayMetalFrameTap.swift` unverändert, außer einem Messanschluss; dieser Fehlschlag-Anschluss ist genau der zurückgebliebene Messanschluss und darf deshalb entfernt werden, ohne Present-Hooks, Blit oder Fernseheranzeige umzubauen.
- **Abnahme der CR-Umsetzung:** `AirPlayMetalFrameTap.swift` enthält weder `onBlitFailure` noch `reportFailure`. Die vier Blit-Fehlerstellen kehren weiter mit `return false` zurück, ohne `reportFailure()`. `AirPlayPictureDisplay.swift` setzt weiter `onBlitSuccess` und `onNeedFallback` und setzt `onBlitFailure` nicht. `handleTapSuccess` zeigt weiter `latestTexture`. `fallbackMetalTapToPath1` bleibt der Rückfall auf Weg 1. Der Mitschnitt ruft weiter weder Spiel-`nextDrawable` noch `currentDrawable` auf.
- **Review-Check (2026-12-31):** Am Stand `d22a5ed6` erneut gelesen. Commit `d22a5ed6` entfernt `onBlitFailure` und `reportFailure()` und streicht an den vier Blit-Fehlerstellen nur den Aufruf, mit weiterem `return false`. Die CR-Review-Bindung ist erfüllt. Status bleibt `behoben`. Keine Regression.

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

## CR-Review 2026-12-31

Maßstab: Entscheidungen in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig, wenig Änderung am Original, einfachste Lösung. Die Kennung CR-001 bleibt. Es gibt keine neue CR-ID. Der Status in der Tabelle bleibt `offen`.

Dieses CR-Review prüft das Review-Dokument als Eingabe für `plan-run` (Spalte CR-Umsetzung). Es ist kein neues Code-Review. CR-001 wurde am genannten Code in HEAD `434960cf` gegengelesen; der Produktcode, die Doku und `Config-TV.xcconfig` entsprechen weiter `fabcf7a7`. Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.

Kaltstarttauglichkeit vorher: etwa 55 %. CR-001 nannte Fundstelle, toten Anschluss und ein prüfbares Ziel, ließ aber die Umsetzung offen: `reportFailure()`-Aufrufe streichen oder durch ein leeres `return` ersetzen, und die Plan-Sätze, `AirPlayMetalFrameTap.swift` unverändert zu lassen, standen ungebunden neben der Empfehlung, dieselbe Datei zu ändern. `plan-run` sucht Checkboxen und Task-IDs; beides fehlt, ohne die CR-ID und den Erledigt-Marker zu binden. T-008 und Tests waren schon als Nicht-Finding entschieden, ohne zu sagen, dass die CR-Umsetzung sie nicht nachzieht. Nachher: 100 %. CR-001 hat Datei, genaue Änderung, Dateiumfang und prüfbares Abnahmekriterium der CR-Umsetzung. Die CR-Umsetzung ist ohne Rückfrage startbar.

### Entscheidungen

- **CR-001 bleibt und ist bestätigt.** `onBlitFailure` steht in Zeile 18, `reportFailure()` in den Zeilen 419–423. `blitIfGameDrawable` ruft `reportFailure()` an vier Stellen und kehrt danach mit `return false` zurück. `AirPlayPictureSession.init` setzt nur `onBlitSuccess` und `onNeedFallback`. Niemand setzt `onBlitFailure`. Der Fehlschlag springt trotzdem auf den Hauptthread und ruft den leeren Callback. Verworfen: das Finding streichen, weil der Callback tot und ohne Laufzeitwirkung der Kopie ist; das Finding streichen, weil T-002 die Mitschnitt-Datei unverändert lassen durfte.
- **CR-001 Umsetzung: Eigenschaft und Methode entfernen, nur die vier `reportFailure()`-Aufrufe streichen, `return false` behalten.** Die Fehlerpfade bleiben Abbrüche des Blits. Ein leeres `return` ohne `false` würde den Rückgabetyp von `blitIfGameDrawable` verletzen oder den Abbruch unsichtbar machen. Verworfen: `reportFailure()` als leere Methode ohne Hauptthread-Sprung behalten; `onBlitFailure` ungesetzt stehen lassen; an den Fehlerstellen sofort `onNeedFallback` auslösen.
- **Plan und Änderung an `AirPlayMetalFrameTap.swift`.** Der Plan ließ die Datei unverändert, außer einem Messanschluss, und nahm an, dort liege keiner. `onBlitFailure` / `reportFailure()` sind genau dieser zurückgebliebene Fehlschlag-Anschluss der Messhilfe. Die CR-Umsetzung darf nur diesen Anschluss entfernen. Present-Hooks, Blit, Texturwechsel und Fernseheranzeige bleiben. Das ist kein Umbau des Present-Mitschnitts. Verworfen: die Datei weiter unangetastet lassen und CR-001 nur dokumentieren; die Datei für den Rückbau weiter öffnen, etwa Dauerberechnung, Hooks oder Texturwechsel.
- **Fundstelle und Abnahmekriterium reichen nach der Bindung.** Zeilen und Aufrufer stimmen am aktuellen Code. Die ursprüngliche Empfehlung bleibt stehen; maßgeblich für die CR-Umsetzung ist die Bindung. Verworfen: die ursprünglichen Finding-Felder umschreiben; Zeilennummern nachziehen, obwohl sie noch stimmen.
- **`AirPlayPictureDisplay.swift` bleibt.** Die Sitzung füttert keine Messhilfe mehr und braucht keinen Fehlschlag-Callback. Verworfen: `onBlitFailure = nil` setzen; `handleTapFailure` wieder einführen.
- **T-008 und fehlende Messung bleiben Nicht-Finding.** T-008 ist `- [ ]` mit `? wartet` und blockiert weder T-009 noch die CR-Umsetzung. Overlay, Menü, Fernseherbild, Skin-Taste und optionales Apple TV stehen unter Ungeprüft und in `device-checks.md`. Verworfen: T-008 als CR-002 führen; T-008 in der CR-Umsetzung abhaken oder als bestätigt schreiben.
- **Tests und fehlender eigener App-Build bleiben Nicht-Finding.** `AGENTS.md` setzt Tests aus. Es gibt kein Test-Target. Der gemeldete `BUILD SUCCEEDED` des Implementierers ist keine Gerätebestätigung. Verworfen: fehlende Tests oder fehlenden Review-Build als CR-002 führen.
- **Keine neue CR-ID.** `onCopyAttempt`, die ungenutzte Dauer, `addLibretroView`, der Kommentar an `sortableCases`, E-13, Bug 8, die überholte Roadmap-Abnahme und die Arbeitsbaum-Signierung bleiben außerhalb, wie das Review entschieden hat. Stichprobe am Code in `fabcf7a7`: Messhilfe, Weg 3 und Umschalter fehlen; iOS-Filter und `reverseScreens` sitzen; `handleGameInput` prüft `availableOptions`; Doku, Ist-Stand, Bug 2 und Geräteabschnitt entsprechen T-009. Verworfen: CR-002 für eines dieser Themen.
- **Aufgabenkennung.** CR-001 bleibt. Keine `T-`-IDs. Verworfen: CR-001 in T-001 umbenennen.
- **Erledigt-Marker.** Die Spalte Status bleibt. Die CR-Umsetzung setzt CR-001 auf `behoben`. Verworfen: Checkboxen wie im allgemeinen `plan-run`; den Status nur im Chat führen.
- **Doku und Architektur unverändert.** CR-001 entfernt nur toten Messcode. Anleitung, Ist-Stand und E-14 nennen den Rückbau bereits. Verworfen: E-14 oder `documentation.md` in der CR-Umsetzung nachziehen.
- **Priorität.** Nur CR-001.

### Hinweise für die CR-Umsetzung

- Nur CR-001 umsetzen, genau nach der CR-Review-Bindung am Finding.
- Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift` ändern: `onBlitFailure` und `reportFailure()` entfernen; an den vier Blit-Fehlerstellen in `blitIfGameDrawable` nur `reportFailure()` streichen und `return false` behalten.
- `onBlitSuccess`, `onNeedFallback`, Present-Hooks, Blit, Texturwechsel, `hadSuccessfulBlit` und den 30-Present-Rückfall nicht umbauen.
- `AirPlayPictureDisplay.swift`, `AirPlayPictureCopy.swift`, Menüdateien, `PlayViewController.swift`, `documentation.md`, `.ai/features.md`, `architecture.md`, `device-checks.md` und `.ai/roadmap.md` nicht ändern.
- Keine neue Swift-Datei, kein Eintrag in `project.pbxproj`, Submodule unverändert, `gameMetalView` der Spielszene nicht umhängen.
- Abschnitt Ungeprüft, T-008, Geräteprüfung und Tests nicht als umzusetzende Aufgaben behandeln. Die Prüfung bleibt fällig unter `.ai/manual-tasks/device-checks.md`.
- Nach dem Finding den Status in der Tabelle auf `behoben` setzen.
- `.ai/roadmap.md` in der CR-Umsetzung nicht ändern. Danach endet die CR-Umsetzung. Review-Check folgt als nächster Prozessschritt.
- Die App in diesem Schritt nicht bauen und nichts als gebaut oder getestet melden.

### Verbliebene offene Punkte

_Keine_ für die CR-Umsetzung. T-008 und die Geräteprüfung 2.2 bleiben fällig und gehören nicht zur CR-Umsetzung. Citra bei AirPlay bleibt Bug 8. iOS-Laufzeitklassen der Present-Selektoren bleiben Ungeprüft.

## Review-Check 2026-12-31

Geprüfter Stand: Commit `d22a5ed6276593acea83b5a6a78565d932c00993` (`fix(airplay): drop unused blit failure callback`, Refs: 2.2). Isolierter Working Tree von HEAD, danach nur dieses Review-Dokument. Vergleich gegen Baseline `fabcf7a736b52ef3f5d935b13fac5e89a6675e58`. Commits dazwischen: `434960cf` (Review-Dokument), `f09f652c` (CR-Review), `d22a5ed6` (CR-Umsetzung).

| Finding | Status vorher | Status nachher |
|---|---|---|
| CR-001 | behoben | behoben |

Zusammenfassung: 0 neu `behoben` (bereits durch die CR-Umsetzung `behoben`), 0 `drift`, 0 Regressionen. Die eine Fundstelle ist zuordenbar; die CR-Review-Bindung am aktuellen Code ist erfüllt. CR-001: `AirPlayMetalFrameTap.swift` enthält weder `onBlitFailure` noch `reportFailure`. Die vier Blit-Fehlerstellen in `blitIfGameDrawable` kehren mit `return false` zurück. `AirPlayPictureDisplay.swift` setzt weiter nur `onBlitSuccess` und `onNeedFallback`. `handleTapSuccess` zeigt weiter `latestTexture`. `fallbackMetalTapToPath1` bleibt der Rückfall auf Weg 1. Present-Hooks, Blit, Texturwechsel und der 30-Present-Rückfall sind unverändert. Der Mitschnitt hakt Spiel-`nextDrawable` weiter nur mit, ruft es nicht selbst; `currentDrawable` kommt nicht vor. Die Fernseher-`AirPlayMetalTextureView` holt weiter ihr eigenes `nextDrawable`.

Nicht abgedeckte Änderungen an ursprünglich betroffenen Dateien: keine. Seit der Baseline geändert ist in den 2.2-Produktdateien nur `AirPlayMetalFrameTap.swift`, und zwar durch den CR-001-Fix. `AirPlayPictureDisplay.swift`, `AirPlayPictureCopy.swift`, `AirPlayViewController.swift`, `GameOption.swift`, `MappingOption.swift`, `PlayViewController.swift`, `documentation.md`, `.ai/architecture.md`, `.ai/features.md`, `.ai/manual-tasks/device-checks.md`, `.ai/bugs.md`, `.ai/bugs-done.md`, `project.pbxproj`, `Config-TV.xcconfig` und die Task-Datei sind seit der Baseline unverändert. `AirPlayCopyMetrics.swift` fehlt weiter.

Prozessänderungen der Kette, keinem Finding zuzuordnen und ohne Produktwirkung: Review-Dokument inklusive CR-Review und Status `behoben`, Roadmap-Zellen, Protokoll in `.ai/autonomous-decisions.md`.

Empfehlung erneutes Code-Review: nein. Ein Finding, zuordenbar, behoben ohne Regression, kein neuer Produktcode außerhalb der CR-Umsetzung.

Ungeprüft wie beim Review: kein Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät; T-008, fehlende iOS-Menüpunkte, Fernseherbild, Skin-Taste, optionales Apple TV, iOS-Laufzeitklassen der Present-Selektoren, Citra bei AirPlay (Bug 8). T-008 und die Geräteprüfung 2.2 bleiben fällig. Kein Finding nur deshalb.
