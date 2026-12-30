# AirPlay aufräumen und wirkungslose Menüpunkte entfernen

> **Inhalt:** Plan für das vereinbarte Aufräumen von Roadmap 2.4 und den Rest von 2.2: DEBUG-Messhilfe und Weg 3 zurückbauen, Weg 1 als stillen Rückfall behalten, sechs Menüpunkte auf iPhone und iPad ausblenden, gespeicherte Werte und die Skin-Taste zum Bildschirmwechsel unangetastet lassen, Doku und Geräteprüfung nachziehen.

## Kontext & Ziel

Auftrag des Benutzers vom 2026-12-31: die Aufräumarbeiten von 2.4 wie vereinbart, einschließlich 2.2. Die Prozesskette dieses Laufs liegt in der Roadmap-Zeile 2.2. 2.4 bleibt abgenommen. Dieser Plan ändert [`../roadmap.md`](../roadmap.md) nicht.

**Soll, 2.4-Aufräumen:** DEBUG-Messhilfe und Weg-Umschalter sind weg (`AirPlayCopyMetrics.swift`, Tippen, Overlay, `cycleDebugPath`). Weg 3 (`snapshotView`) ist ganz entfernt. Weg 1 (`asImage()`) bleibt dokumentierter Sitzungsrückfall, toter Umschaltcode dazu verschwindet. Der abgenommene Present-Mitschnitt (reparierter Weg 2) bleibt der ausgelieferte Nicht-Citra-Weg und wird nicht umgebaut, außer den Anschlüssen der Messhilfe. Citra-Wege 4 und 5 und Bug 8 bleiben.

**Soll, 2.2-Rest:** Die Anordnung vom iPad auf dem Fernseher ist durch die 1:1-Kopie schon da. Kein neuer Layout-Umbau. `gameMetalView` bleibt in der Spielszene. `usesCustomLayout` greift auf iPhone und iPad nicht, solange das Bild in der Spielszene liegt. Auf iPhone und iPad verschwinden diese Menüpunkte, weil sie das Rendering nicht mehr ändern oder durch die Skin-Anordnung abgedeckt sind: AirPlay (`GameOption.airplay`, nur Hilfeseite), AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, Bildschirm wechseln, Zweiter Bildschirm. Apple TV behält TV-Skalierung, TV-Layout und TV-Skin ausblenden (`tvScaling`, `tvLayout`, `tvHideSkin`) sowie die übrigen TV-Menüpunkte. Gespeicherte Extra-Werte werden weder migriert noch gelöscht. Die 2.2-Abnahme „Bildschirm wechseln“ und die alten Vollbreiten-Pixelziele sind durch die Benutzerentscheidung überholt: Anordnung = Skin, 1:1-Kopie. Das Menü auf dem Fernseher bleibt unsichtbar, weil nur das Spielbild kopiert wird.

**Abgrenzung:** 5.1, Bug 8, 3.1, 4.1, 4.2 und 6.1 beginnen nicht. Entfernen der Menüpunkte erledigt 5.1 nicht. 2.1 ist entfallen. Normen bleiben unverändert. Keine Secrets. Lokale Signatur, Bundle, Team, App Group und iCloud bleiben unangetastet und sind kein Commit-Ziel. Submodule bleiben unverändert. Tests sind ausgesetzt. Der Benutzer baut lokal, Schema `ManicEmuDebug`. Eine Aufgabe ohne Gerät darf `? wartet` bleiben und blockiert den Plan nicht.

**Abnahme dieses Laufs gegenüber der Roadmap-Zeile 2.2:** Maßgeblich ist der Benutzerauftrag vom 2026-12-31, nicht die ältere 2.2-Abnahme in `roadmap.md`. Anordnung = Skin, Fernseher = 1:1-Kopie des Spielbildes. Die Sätze „auch nach … Bildschirm wechseln“, „Nebeneinander ohne Lücke füllen beide DS-Bildschirme die volle Breite“ und die Pixelziele 960 × 720 sind überholt. `plan-run` baut kein neues Layout und prüft diese Pixelziele nicht. `.ai/roadmap.md` bleibt unverändert; der Orchestrator führt die Abnahme später nach.

Pfade im Code relativ zu `ManicEmu/ManicEmu/Sources/`, außer wo anders angegeben.

**plan-run ohne Gerät:** T-001 bis T-007 und T-009 sind ohne Gerät abschließbar. T-008 ist die Geräteaufgabe und ohne Gerät nicht abschließbar. T-008 bleibt `- [ ]` mit `? wartet` und blockiert T-009 und die Prozesskette nicht. T-008 wird ohne Benutzerbestätigung nicht mit `- [✅]` markiert. Ungemessene Gerätewirkung schreibt die Doku nicht als bestätigt. `features.md` und `documentation.md` beschreiben nach T-009 den neuen Code-Stand, nicht eine Gerätebestätigung. Der Roadmap-Abschnitt 2 wandert nach `roadmap-done.md` erst, wenn die Geräteprüfung bestätigt ist.

## Analyse vor der Umsetzung

1. **Auswirkung auf das Projekt:** `Business/AirPlay/AirPlayCopyMetrics.swift` entfällt, Einträge in den fünf iOS-Targets von `project.pbxproj` und der Name in `Config-TV.xcconfig` → `TV_EXCLUDED_BASE` mit. Die fünf iOS-Targets sind `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch` und `ManicEmuSimulator`. `AirPlayPictureCopy.swift`, `AirPlayPictureDisplay.swift` verlieren Messhilfe, Umschalter und Weg 3. `AirPlayMetalFrameTap.swift` bleibt, außer dass niemand mehr Messwerte abholt. Menü: `GameOption.swift` und `MappingOption.swift`. `GameOptionPerform.swift` bleibt unverändert. `PlayViewController.swift` ändert sich für `reverseScreens` nicht: `handleGameInput` führt die Option weiter aus, sobald `MappingOption.availableOptions` sie enthält; Beobachter, `updateSkin`, `skinSwitchBindDatas` und `singleSkinScreenRects` lesen `Game.swapScreen` weiter. T-002 darf den Aufruf `startAirPlayPictureCopyIfPossible` anpassen, falls der nur für das Overlay genutzte Parameter `playView` entfällt. Keine neue Swift-Datei. Keine neuen gespeicherten Daten, keine neue Abhängigkeit, Submodule unverändert. Apple-TV-Layoutcode bleibt. `gameMetalView` bleibt in der Spielszene.
2. **Risiken im Betrieb:** Ein Umbau des Present-Mitschnitts könnte das abgenommene Fernseherbild wieder einfrieren. Deshalb nur Messanschlüsse lösen. Ohne Weg-1-Rückfall bliebe der Fernseher ohne `CAMetalLayer`, bei nicht setzbarem Hook oder nach 30 Spiel-Presents ohne erfolgreichen Blit schwarz oder stehen. Citra-DEBUG-Umschalten 4/5 entfällt mit dem Umschalter; der ausgelieferte Citra-Weg bleibt der Zweit-Layer, bei gescheitertem Anlegen die Fensterkopie. `MappingOption.availableOptions` leitet sich heute von `GameOption.availableOptions` ab: blendet man `swapScreen` dort aus, würde `reverseScreens` auf Skin, Controller und Trigger wirkungslos. `handleGameInput` ruft danach `GameOption.swapScreen.performAction` auf; ein iOS-Riegel auf alle sechs `performAction`-Zweige würde denselben Weg sperren. Deshalb kein Riegel auf `swapScreen`. Gespeicherte Kürzel und Sortierungen, die auf entfernte Rohwerte zeigen, dürfen Spiele nicht beschädigen. `screenScaling` ruft weiter `setFullScreen`; der Benutzer hat am DS geprüft, dass die Menüwahl das Rendering nicht ändert. Der Code setzt die gespeicherte Skalierung beim Start weiter. `allAvailableOptions` und `sortableCases` werden auch für Apple TV übersetzt; ein Filter ohne `#if !os(tvOS)` nähme TV `swapScreen`, `screenScaling` und `dualScreenPosition`. Ein unvorsichtiges Umschreiben von `project.pbxproj` könnte Signierungszeilen mitändern; deshalb nur die Metrics-Zeilen löschen. Ohne Gerät bleibt die Menü- und Fernseherprüfung `? wartet`.
3. **Was Anwender wissen müssen:** Im Spielmenü auf iPhone und iPad fehlen die sechs Punkte. AirPlay verbindet weiter über die Systemsteuerung; der Schalter „AirPlay-Vollbildmodus“ bleibt unter Einstellungen → Erweitert. Anordnung und zweiter Bildschirm folgen dem Skin bzw. dem Flex-Editor. „Bildschirm wechseln“ bleibt über eine Skin- oder Controllertaste erreichbar, soweit sie `reverseScreens` sendet. Bereits gespeicherte Werte für Skalierung, Layout, Bildskalierung, Bildschirmwechsel und zweiten Bildschirm bleiben gespeichert und werden weiter gelesen, wo der Code sie heute liest. Entfernen ist sichtbar und durch erneutes Einblenden umkehrbar. Kein Spielstand wird gelöscht. Apple TV behält seine TV-Punkte. 5.1 bleibt: andere Menüpunkte schließen das Menü weiter.

## Begriffe & Systeme

- **AirPlay:** Verbindung eines Fernsehers oder anderen externen Bildschirms mit dem iPhone oder iPad. In diesem Plan gleichbedeutend mit „externer Bildschirm verbunden“.
- **Vollbildmodus:** Einstellung „AirPlay-Vollbildmodus“ (`Settings.airPlay`, Oberfläche `AirPlayTitle`). Voreinstellung an.
- **Spiegelung:** Vollbildmodus aus. Der Fernseher zeigt dasselbe wie das Gerät, einschließlich Skin und Tasten. Unverändert 1.1.
- **Spielbild / `gameMetalView`:** Die eine Ansicht, die der Kern zeichnet. E-7: sie bleibt in jedem Modus in der Spielszene.
- **1:1-Kopie:** Der Fernseher zeigt im Vollbildmodus eine Kopie des Spielbildes aus der Spielszene, ohne Skin, Tasten und Menü. Anordnung = Skin auf dem Gerät.
- **Skin-Anordnung:** Lage der Bildschirme aus dem Controller-Skin, auf iPhone und iPad über `updateDualScreenViews` ohne AirPlay-Layout, solange das Bild in der Spielszene liegt.
- **`usesCustomLayout`:** Zweig in `updateDualScreenViews`, der das AirPlay- bzw. TV-Layout setzt. Auf iOS wahr nur, wenn die Vollbild-Bedingung gilt **und** `gameMetalView` nicht in der Spielszene hängt. Seit E-7 bleibt die View in der Spielszene, deshalb greift der Zweig auf iPhone und iPad nicht.
- **Present-Mitschnitt / reparierter Weg 2:** Ausgelieferter Nicht-Citra-Weg nach E-13. Nicht umbauen, außer Messanschlüsse.
- **Weg 1:** `asImage()` der Zeichenfläche. Bleibt Sitzungsrückfall ohne `CAMetalLayer`, bei nicht setzbarem Hook und nach 30 Spiel-Presents ohne erfolgreichen Blit. Kein DEBUG-Umschalter mehr.
- **Weg 3:** `snapshotView(afterScreenUpdates: false)`. Am Gerät schwarz. In diesem Plan ganz entfernen.
- **Weg 4 / 5:** Citra-Zweit-Layer und Citra-Fensterkopie. Ausgeliefertes Verhalten unverändert. Der DEBUG-Wechsel zwischen 4 und 5 entfällt mit dem Umschalter.
- **DEBUG-Messhilfe:** Nur in Builds mit `DEBUG`. Overlay, Tippen, `cycleDebugPath`, Datei `AirPlayCopyMetrics.swift`. Wird zurückgebaut.
- **Sitzungsrückfall Weg 1:** Automatisch, nicht per Tippen. `sessionFallbackToPath1` bzw. gleichwertiges Flag bleibt.
- **Entfernte iOS-Menüpunkte:** `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling`, `swapScreen`, `dualScreenPosition`. Nur iPhone und iPad. Enum-Fälle und Rohwerte bleiben, weil Kürzel, Sortierung und Sync Rohwerte speichern.
- **`reverseScreens`:** Bindbare Mapping-Option für `Game.swapScreen`. Kein eigener Menüpunkt. Bleibt auf iPhone und iPad wirksam.
- **Apple-TV-Punkte:** `tvHideSkin`, `tvScaling`, `tvLayout`. Bleiben. `swapScreen`, `screenScaling` und `dualScreenPosition` erscheinen auf Apple TV weiter, soweit der Code sie dort heute zeigt.
- **Extra-Werte:** `ExtraKey.airPlayScaling`, `airPlayLayout`, `screenScaling`, `dualScreenSize`, `dualScreenPosition` und das Realm-Feld `Game.swapScreen`. Nicht migrieren, nicht löschen.
- **Kürzel:** `Prefference` `gameShortcut`, speichert `GameOption`-Rohwerte.
- **Menüsortierung:** `Prefference` `gameOptionsSort`, speichert `GameOption`-Rohwerte.
- **Tastenbelegung:** Controller-Mapping und TriggerPro speichern `MappingOption`-Rohwerte als Zeichenketten.
- **Ignorieren:** Gespeicherte Einträge bleiben in der Datenbank. Oberfläche und Laufzeit überspringen Einträge, die nicht mehr verfügbar sind. Kein Umschreiben, kein Löschen.
- **Vollbild-Bedingung:** `PurchaseManager.isMember && Settings.defalut.airPlay && ExternalSceneDelegate.isAirPlaying`.
- **Citra:** 3DS-Kern `defaultCore == 0`. Bug 8 bleibt.
- **Azahar:** 3DS-Kern über Libretro. Gleicher Kopieweg wie andere Nicht-Citra-Spiele.
- **`? wartet`:** Gerätebefund, den der Agent nicht selbst erhebt. Gilt nicht als bestätigt.

## Befund aus dem Code

Gelesen am 2026-12-31 für diesen Plan. Keine Geräteprüfung in diesem Lauf. Plan-Review 2026-12-31 hat denselben Code im isolierten Stand erneut gelesen, ohne Gerät. Wo der Review den Befund ergänzt hat, steht das im jeweiligen Absatz.

Umsetzung T-001 am 2026-12-31, HEAD `677d182e`: Die Stellen unter „Befund aus dem Code“ sind am Arbeitsstand erneut gelesen. Es gibt keine Abweichung, die den festgelegten Weg ändert. Uncommitted bleibt nur die lokale Signierung in `project.pbxproj` und den genannten Signierungsdateien; die Metrics-Zeilen stehen unverändert wie im Befund.

### 2.4-Stand, belegt

`updateAirPlay` lässt `gameMetalView` unter der Vollbild-Bedingung in der Spielszene und startet `AirPlayPictureSession`. Ausgelieferter Nicht-Citra-Kandidat ist `.metalLayer` (reparierter Present-Mitschnitt). `AirPlayMetalFrameTap` hört Present mit und kopiert in eine eigene Textur. `AirPlayPictureDisplay` zeigt die Textur auf `AirPlayMetalTextureView`.

`AirPlayCopyMetrics` legt in DEBUG ein Overlay oben links auf die Spielansicht. Tippen ruft `cycleDebugPath`. Nicht-Citra-Zyklus: Weg 2 → Weg 1 → Weg 3 → Weg 2. Citra-Zyklus: 4 ↔ 5. Die Sitzung ruft `AirPlayCopyMetrics` an Start, Stopp, Erfolg, Fehlschlag, Tap-Takt und nach dem Umschalten. `PlayViewController` ruft `AirPlayCopyMetrics` nicht direkt auf; der Anschluss sitzt in `AirPlayPictureSession.start` / `stop` und in den Tap-Callbacks. `viewDidDisappear` stoppt die Sitzung.

`AirPlayPictureCopy.copyCurrentFrame` kennt noch `.snapshotView` und `copySnapshotView`. `.metalLayer` liefert dort `nil`, weil der Mitschnitt nicht über `copyCurrentFrame` läuft. Weg 1 nutzt `surface.asImage()`. `UIView.asImage()` liegt in `UIViewExtensions.swift` und bleibt, weil Screenshots und andere Stellen dieselbe Hilfe nutzen.

`cycleDebugPath` setzt `sessionFallbackToPath1` beim DEBUG-Wechsel zurück. Nach dem Rückbau entfällt der Wechsel; der automatische Rückfall auf Weg 1 bleibt.

Citra: `applyCurrentPath` startet Weg 4, sonst Weg 5 mit `copy.candidate = .asImage`. Das bleibt. `citraPath` startet bei `.secondaryLayer`.

`AirPlayCopyMetrics.swift` steht in den fünf iOS-Sources von `project.pbxproj` und in `TV_EXCLUDED_BASE`. Plan-Review 2026-12-31 hat die Einträge im committeten Stand gelesen. Die Datei zu löschen berührt keine Signierungszeilen: Team, Bundle, `CODE_SIGN_IDENTITY` und `DEVELOPMENT_TEAM` stehen in den Build-Konfigurationen, nicht neben den Metrics-Einträgen. Nur diese Zeilen entfernen, `project.pbxproj` nicht neu erzeugen und nicht von Xcode umschreiben lassen:

- PBXBuildFile: `A2B3C0230000000000000103`, `…0203`, `…0303`, `…0403`, `…0503` (`AirPlayCopyMetrics.swift in Sources`)
- PBXFileReference: `A2B3C0230000000000000003`
- Gruppe `AirPlay`: dieselbe File-Reference-Zeile
- Sources der fünf iOS-Targets: je die passende `in Sources`-Zeile mit Endung `0103` bis `0503`

TV-Targets führen die Datei nicht in Sources. `PlayViewController` ruft `addLibretroView` nicht mehr auf. `addLibretroView` bleibt in `AirPlayViewController.swift` ungenutzt; dieser Plan baut daran nicht.

`PlayViewController` braucht für `reverseScreens` keine Änderung, sobald `MappingOption.availableOptions` die Option wieder aufnimmt. `startAirPlayPictureCopyIfPossible` übergibt `playView: view` nur für das Overlay der Messhilfe. `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht.

### 2.2-Menü und Layout, belegt

`usesCustomLayout` auf iOS: `fullscreenAirPlay && gameMetalView != nil && gameMetalView?.superview != view`. Solange E-7 gilt, ist das falsch. Der iOS-Zweig mit `Settings.defalut.airPlayLayout` und `aiplayScaledDimensions` läuft dann nicht. Apple TV setzt `usesCustomLayout` weiter bei `isAirPlaying || tvHideSkin`.

`GameOption.availableOptions` zeigt die sechs Punkte auf iOS je nach Szene und System. `airplay` und `airPlayScaling` stehen auch in der fest verdrahteten Symbian-Liste. `airPlayLayout` nur bei `supportAirPlayLayout` (DS, 3DS). `dualScreenPosition` nur bei DS und 3DS. `swapScreen` bei `supportSwapScreen`. `screenScaling` bei `supportScreenScaling`. Apple TV filtert `airplay`, `airPlayScaling` und `airPlayLayout` bereits in `tvUnavailableOptions`. `tvHideSkin`, `tvScaling`, `tvLayout` sind auf iOS schon ausgeblendet.

`sortableCases` auf iOS filtert nur die drei TV-Punkte. `GameOptionsSortView` lädt `groupAndSortOptions(GameOption.sortableCases)`, nicht `availableOptions`. Die Sortierseite zeigt deshalb die sechs iOS-Punkte weiter, auch nach einem bloßen Ausblenden in `availableOptions`, solange `sortableCases` sie noch enthält. `sortableDefaultGroupAndSort` muss dieselben sechs auf iOS mitfiltern, sonst gilt eine gespeicherte oder zurückgesetzte Sortierung nicht als Standard. Plan-Review 2026-12-31 hat das am Code bestätigt.

Kürzel: `GameOptionsView`, `ShortcutButtonContainerView` und `GameShortcutView` filtern gespeicherte Kürzel bereits mit `availableOptions`. Fehlt ein Rohwert in `availableOptions`, erscheint das Kürzel nicht. Die gespeicherte Liste bleibt.

Mapping: `handleGameInput` führt eine Mapping-Option nur aus, wenn `MappingOption.availableOptions` sie enthält. `availableOptions` entsteht aus `GameOption.availableOptions(scene: .gaming)` plus `GameOptionMappings`. Fehlt `swapScreen` in den GameOptions, fehlt `reverseScreens` in den Mapping-Optionen, und Skin-, Controller- und Trigger-Tasten mit `reverseScreens` tun nichts. `handleGameInput` ruft danach `mappingKey.gameOption.performAction` auf, für `reverseScreens` also `GameOption.swapScreen`. `dualScreenPosition` hat keine Mapping-Option. Kürzel in `GameOptionsView`, `ShortcutButtonContainerView` und `GameShortcutView` filtern bereits mit `availableOptions` und rufen danach `performAction` auf. Es gibt keinen UIKeyCommand-Weg, der die sechs Fälle direkt auslöst. Plan-Review 2026-12-31 hat das am Code bestätigt.

`Game.swapScreen` bleibt ein Realm-Feld. Beobachter, `controllerSkin.isSwapScreen`, `singleSkinScreenRects` und der ungenutzte iOS-Custom-Layout-Zweig lesen es weiter. `updateScreenScaling` ruft bei Libretro `setFullScreen` und bei J2ME `setScaleMode`. Aufrufe beim Spielstart bleiben.

`GameOption`-Kommentar: neue Fälle nur ans Ende, sonst verschieben sich gespeicherte Rohwerte. Deshalb Fälle nicht löschen und nicht umnummerieren.

`documentation.md` nennt noch den Abschnitt „AirPlay-Skalierung und AirPlay-Layout“, im Vollbildabsatz die Wahl von Skalierung und Layout im Spielmenü, und bei der Spiegelung „Bildschirm wechseln“.

Bug 2 beschreibt das erneute Wählen der schon markierten AirPlay-Skalierung. Nach dem Ausblenden ist der Menü- und Kürzelweg auf iPhone und iPad weg.

## Festgelegter technischer Weg

### Aufräumen 2.4

1. Datei `AirPlayCopyMetrics.swift` löschen. Alle `AirPlayCopyMetrics`-Aufrufe aus `AirPlayPictureDisplay.swift` entfernen. `cycleDebugPath` und `currentPathNumber` entfernen, soweit sie nur dem Umschalter dienten.
2. `project.pbxproj`: nur die unter „Befund aus dem Code“ genannten Metrics-Zeilen entfernen: fünf `PBXBuildFile`, eine `PBXFileReference`, eine Gruppenzeile, fünf Sources-Zeilen der Targets `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`. Datei im Editor zeilenweise löschen, nicht die ganze `project.pbxproj` neu schreiben. Unbeteiligte und lokale Signierungszeilen nicht anfassen. Nach dem Löschen prüfen, dass `DEVELOPMENT_TEAM`, `CODE_SIGN_IDENTITY` und Bundle-Zeilen unverändert sind.
3. `TV_EXCLUDED_BASE` in `ManicEmu/ManicEmu/Resources/Config-TV.xcconfig`: den Namen `AirPlayCopyMetrics.swift` streichen.
4. Weg 3 vollständig entfernen: Enum-Fall `.snapshotView`, Zweig in `copyCurrentFrame`, Methode `copySnapshotView`.
5. Weg 1 behalten als Sitzungsrückfall. `copy.candidate` für den ausgelieferten Start bleibt `.metalLayer`. Automatischer Rückfall setzt weiter `.asImage` und startet die Fensterkopie. Kein Tippen, kein Overlay, keine Wegnummer.
6. Present-Mitschnitt, Flächensuche, `framebufferOnly`, Blit, 30-Present-Rückfall, Fernseher-`MTKView`: unverändert, außer dass Erfolg und Fehlschlag keine Messhilfe mehr füttern. `onBlitSuccess` zeigt weiter die Textur. Dauer darf ungenutzt bleiben.
7. Citra: `startCitraSecondaryLayer`, Fensterkopie und der Fallback bei gescheitertem Anlegen bleiben. Kein DEBUG-Wechsel 4/5 mehr. Bug 8 nicht anfassen.
8. `asImage()` in `UIViewExtensions.swift` bleibt.

### Rest 2.2, Menü

1. Nur auf iOS (`#if !os(tvOS)`) die sechs Fälle aus `GameOption.availableOptions` / `allAvailableOptions` nehmen, einschließlich der Symbian-Liste, in jeder Szene (Bibliothek, Spielinfo, laufendes Spiel). `allAvailableOptions` wird auch für Apple TV übersetzt; ohne Compiler-Weiche verschwänden dort `swapScreen`, `screenScaling` und `dualScreenPosition`. Enum-Fälle, Icons, Titel und `performAction`-Zweige bleiben im Code.
2. `sortableCases` und `sortableDefaultGroupAndSort` nur im bestehenden iOS-Zweig (`#else` zu `#if os(tvOS)`) dieselben sechs Fälle ausfiltern, analog zu den TV-Punkten. `defaultGroupAndSort` selbst nicht umbauen; `groupAndSortOptions` filtert schon gegen die übergebene Menge. Gespeicherte Sortierung beim Ausblenden nicht umschreiben. Öffnet und speichert der Anwender später die Sortierseite, fehlen die sechs in der neu geschriebenen Reihenfolge, weil die Seite nur die gefilterte Menge zeigt. Das ist dieselbe Wirkung wie heute bei den TV-Punkten auf iOS.
3. `MappingOption.availableOptions` auf iOS: `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling` erscheinen nicht mehr, weil sie aus den GameOptions fallen. `reverseScreens` nach dem bisherigen `compactMap` anhängen, wenn jedes übergebene Spiel `supportSwapScreen` hat und die Option noch fehlt. Das entspricht der heutigen Schnittmenge: `swapScreen` stand nur in den GameOptions, wenn jedes Spiel es zeigte. Mapping-Enum-Fälle nicht löschen. Auf tvOS bleibt `swapScreen` in den GameOptions, `reverseScreens` entsteht weiter über `GameOptionMappings`.
4. Kürzel, Controller-Mapping und TriggerPro: gespeicherte Rohwerte der entfernten Optionen **ignorieren**, nicht bereinigen. Laufzeit und Auswahllisten nutzen die gefilterten `availableOptions`. `reverseScreens` bleibt ausführbar und ruft weiter `GameOption.swapScreen.performAction` auf.
5. Extra-Werte und `Game.swapScreen` nicht migrieren und nicht löschen. Lesart bleibt: `Game.screenScaling`, `Settings.airPlayScaling`, `Settings.airPlayLayout`, `dualScreenSize` / `dualScreenCorner`, `swapScreen` liefern weiter die gespeicherten oder bisherigen Standardwerte. `updateScreenScaling` beim Start bleibt. `usesCustomLayout` und der Skin-Pfad in `updateDualScreenViews` bleiben. Kein Layout-Umbau. `PlayViewController.swift` für den Menü- und Mapping-Weg nicht ändern.
6. Apple TV: `tvFiltered` und die TV-Punkte unverändert lassen. `swapScreen`, `screenScaling` und `dualScreenPosition` auf Apple TV nicht in diesem Plan entfernen.
7. Auf iOS sind `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling` und `dualScreenPosition` über Menü, Kürzel und die gefilterten Mappings unerreichbar. `swapScreen.performAction` bleibt über `reverseScreens` erreichbar und darf nicht gesperrt werden. Kein zusätzlicher iOS-Riegel in `performAction`: die Filter in Menü, Kürzel und `handleGameInput` reichen, und ein Riegel auf die sechs Fälle würde den Bildschirmwechsel sperren.
8. Übersetzungsschlüssel der sechs Punkte nicht löschen, weil Apple TV und die übrigen Sprachen sie brauchen können und Updates aus dem Original sonst konflikten. Keine neuen Oberflächentexte.

### Daten, fest entschieden

| Gespeicherter Eintrag | Entscheidung | Grund |
|---|---|---|
| Extra `airPlayScaling`, `airPlayLayout` | behalten, weiter lesen | keine Migration; iOS-Menü weg; TV nutzt eigene Keys `tvScaling` / `tvLayout` |
| Extra `screenScaling` | behalten, Start setzt weiter `updateScreenScaling` | keine Migration; Menü weg |
| `Game.swapScreen` | behalten, Skin und `reverseScreens` lesen weiter | keine Migration; Menü weg |
| Extra `dualScreenSize`, `dualScreenPosition` | behalten, Skin ohne zweiten Skin-Rahmen liest weiter | keine Migration; Menü weg |
| Kürzel mit entfernten Rohwerten | ignorieren | vorhandener Filter über `availableOptions`; kein Datenverlust |
| Menüsortierung mit entfernten Rohwerten | ignorieren | `groupAndSortOptions` filtert; Sortierseite zeigt sie nach Filter von `sortableCases` nicht mehr |
| Mapping/Trigger `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling` | ignorieren | `handleGameInput` prüft `availableOptions` |
| Mapping/Trigger/Skin `reverseScreens` | weiter ausführen | Skin-Anordnung; sonst bräche der Bildschirmwechsel ohne Menü |

## Relevante Normen

- [`../../AGENTS.md`](../../AGENTS.md) — Analyse, Git, Sprache; Tests ausgesetzt, Prüfung am Gerät
- [`../standards/project-autonomy.md`](../standards/project-autonomy.md)
- [`../standards/project-code-style.md`](../standards/project-code-style.md) — kleine Änderungen, keine neue Datei nötig
- [`../standards/project-localization.md`](../standards/project-localization.md) — keine neuen Oberflächentexte; Schlüssel nicht löschen
- [`../standards/feature-docs.md`](../standards/feature-docs.md)
- [`../standards/definition-of-done.md`](../standards/definition-of-done.md)
- [`../standards/task-tracking.md`](../standards/task-tracking.md)
- [`../standards/security-and-errors.md`](../standards/security-and-errors.md)
- [`../standards/brand.md`](../standards/brand.md) — keine neue Bedienoberfläche
- [`../architecture.md`](../architecture.md) → AirPlay, Neue Dateien, E-6, E-7, E-13
- [`../features.md`](../features.md), [`../bugs.md`](../bugs.md) → Bug 2 und Bug 8, [`../../documentation.md`](../../documentation.md)
- [`../manual-tasks/device-checks.md`](../manual-tasks/device-checks.md)

## Globale Abhängigkeiten

- 2.4 ist abgenommen. E-13 gilt: ausgelieferter Nicht-Citra-Weg ist der Present-Mitschnitt.
- 1.1 und 1.2 bleiben. E-7 gilt. `gameMetalView` nicht umhängen.
- E-6 gilt: AirPlay-Skalierung und AirPlay-Layout entfallen auf iPhone und iPad.
- 5.1 bleibt eigene spätere Aufgabe.
- Bug 8 bleibt offen und außerhalb dieses Plans.
- Submodule unverändert. Kein Fork.
- `.ai/roadmap.md` ändert dieser Plan nicht. Tracking der Prozesszellen macht der Orchestrator.

## Aufgaben-Markierung

Offene Aufgaben bleiben `- [ ]`. `plan-run` markiert eine erledigte Aufgabe als `- [✅] (JJJJ-MM-TT)` gemäß [`../standards/task-tracking.md`](../standards/task-tracking.md). Das Format `- [x]` gilt in diesem Projekt nicht. Task-IDs bleiben unverändert.

Gerätebefunde stehen als `? wartet`. T-008 bleibt `- [ ]` mit `? wartet`, solange der Benutzer nicht misst, und blockiert T-009 nicht.

## Aufgaben

### T-001: Code-Befund zu Messhilfe, Wegen und Menü erneut festziehen

- [✅] (2026-12-31) Beschreibung: Vor jeder Verhaltensänderung die Stellen in „Befund aus dem Code“ am aktuellen Quelltext erneut lesen: `AirPlayCopyMetrics.swift`, `AirPlayPictureCopy.swift` (`candidate`, `snapshotView`, `asImage`, `drawingSurface`), `AirPlayPictureDisplay.swift` (`cycleDebugPath`, Metrics-Aufrufe, Citra 4/5, `sessionFallbackToPath1`, Present-Mitschnitt-Start), `AirPlayMetalFrameTap.swift` nur auf Messanschlüsse prüfen und sonst nicht ändern, `AirPlayViewController.addPictureCopyView` / ungenutztes `addLibretroView`, `PlayViewController.updateAirPlay`, `startAirPlayPictureCopyIfPossible`, `viewDidDisappear`, `updateDualScreenViews` / `usesCustomLayout`, `updateScreenScaling`, `Game.swapScreen`-Beobachter, `GameOption.swift` (`availableOptions`, Symbian-Liste, `sortableCases`, `defaultGroupAndSort`, Enum-Rohwerte), `GameOptionPerform.swift` (die sechs Fälle), `MappingOption.swift` (`GameOptionMappings`, `availableOptions`), Kürzel-Filter in `GameOptionsView`, `ShortcutButtonContainerView`, `GameShortcutView`, `handleGameInput`, `GameOptionTypes.swift` (`AirPlayScaling`, `AirPlayLayout`, `ScreenScaling`), `ExtraKey`, `Settings.airPlayScaling` / `airPlayLayout`, `Game.screenScaling` / Dual-Screen-Extras, `TV_EXCLUDED_BASE`, die fünf iOS-Targets und die Metrics-Zeilen in `project.pbxproj`, `documentation.md`. Weicht der Code vom Befund ab, den Befund in diesem Plan ersetzen und den weiteren Weg daran ausrichten. Kein Produktverhalten ändern. Submodule nur lesen.
- Abhängigkeiten: keine
- Abnahmekriterium: Jede der genannten Stellen ist im Umsetzungsstand gelesen. Jede Abweichung steht in diesem Plan unter „Befund aus dem Code“, mit Datei und Aussage. Der Plan behandelt Weg 3 nicht als Vollbildweg, den Present-Mitschnitt nicht als umzubauenden Weg und `usesCustomLayout` auf iOS nicht als aktiv, solange `gameMetalView` in der Spielszene liegt.

### T-002: DEBUG-Messhilfe und Weg-Umschalter zurückbauen

- [✅] (2026-12-31) Beschreibung: `AirPlayCopyMetrics.swift` löschen. In `AirPlayPictureDisplay.swift` jeden Aufruf von `AirPlayCopyMetrics` entfernen, ebenso `cycleDebugPath` und die nur dafür nötige `currentPathNumber`. Overlay, Tippen und Tap-Takt der Messhilfe entfallen. `playView` der Sitzung diente nur dem Overlay und darf entfallen; `PlayViewController.startAirPlayPictureCopyIfPossible` dann ohne diesen Parameter aufrufen. `copy.onFrame` setzt weiter `imageView.image`; die Dauer darf ungenutzt bleiben. `copy.onCopyAttempt` darf leer bleiben oder entfallen. `PlayViewController` braucht keinen neuen Messanschluss. `project.pbxproj`: nur die Metrics-Zeilen aus dem Befund entfernen, siehe „Festgelegter technischer Weg“ Punkt 2. `TV_EXCLUDED_BASE`: `AirPlayCopyMetrics.swift` streichen. Lokale Signierungszeilen nicht anfassen. Present-Mitschnitt, Fernseheranzeige und Citra-Start unverändert lassen, außer den entfernten Messaufrufen. `onBlitSuccess` zeigt weiter die kopierte Textur. Kein Overlay in `ManicEmuDebug`. Kein Anwendertext.
- Abhängigkeiten: T-001
- Abnahmekriterium: `AirPlayCopyMetrics.swift` fehlt. Keine Swift-Datei referenziert `AirPlayCopyMetrics` oder `cycleDebugPath`. `project.pbxproj` enthält `AirPlayCopyMetrics` nicht mehr und zeigt unveränderte Signierungszeilen. `TV_EXCLUDED_BASE` nennt die Datei nicht mehr. Tippen auf die Spielansicht wechselt keinen Kopieweg. `AirPlayMetalFrameTap.swift` ist inhaltlich unverändert, außer ein reiner Messanschluss läge dort; nach dem Befund liegt keiner dort. Citra startet weiter den Zweit-Layer. `gameMetalView` wird nicht umgehängt.

### T-003: Weg 3 entfernen, Weg 1 als stillen Rückfall behalten

- [✅] (2026-12-31) Beschreibung: In `AirPlayPictureCopy.swift` den Fall `.snapshotView` und `copySnapshotView` entfernen. `.asImage` und `drawingSurface` bleiben. Ausgelieferter Startkandidat bleibt `.metalLayer`. Scheitert der Mitschnitt wie bisher (keine `CAMetalLayer`, Hook nicht setzbar, 30 Spiel-Presents ohne erfolgreichen Blit), startet die Sitzung Weg 1 mit `asImage()` der gefundenen Fläche, ohne DEBUG-Wahl. `UIView.asImage()` bleibt. Citra-Fensterkopie darf weiter `asImage` nutzen. `LibretroCore.snapshot` bleibt ungenutzt. `AirPlayMetalFrameTap` nicht umbauen. `CADisplayLink` der Fensterkopie bleibt für Weg 1 und die Citra-Fensterkopie.
- Abhängigkeiten: T-002
- Abnahmekriterium: Der Code enthält keinen Aufruf von `snapshotView` für die AirPlay-Kopie und keinen Enum-Fall Weg 3. Der ausgelieferte Nicht-Citra-Weg ist weiter der Present-Mitschnitt, sobald eine `CAMetalLayer` gefunden ist. Ohne Mitschnitt nutzt die Sitzung Weg 1. Es gibt keinen Umschalter zurück auf Weg 3. `Dependencies/` ist unverändert.

### T-004: Sechs Menüpunkte auf iPhone und iPad ausblenden

- [✅] (2026-12-31) Beschreibung: Nur auf iOS (`#if !os(tvOS)`) `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling`, `swapScreen` und `dualScreenPosition` aus `GameOption.availableOptions` nehmen, in jeder Szene, einschließlich der Symbian-Liste. Dieselben sechs Fälle nur im iOS-Zweig von `sortableCases` und `sortableDefaultGroupAndSort` nehmen. Enum-Fälle, Rohwerte und `defaultGroupAndSort`-Einträge nicht löschen und nicht umnummerieren. Apple TV: `tvUnavailableOptions` und die TV-Punkte `tvHideSkin`, `tvScaling`, `tvLayout` nicht ändern; `swapScreen`, `screenScaling` und `dualScreenPosition` auf Apple TV nicht entfernen. `usesCustomLayout`, Skin-Pfad und `updateAirPlay` nicht umbauen. Einstellungen → Erweitert → „AirPlay-Vollbildmodus“ bleibt. Übersetzungsdateien nicht kürzen. `performAction` behält die alten Zweige. Kein iOS-Riegel in `performAction`. `swapScreen.performAction` bleibt für `reverseScreens` aufrufbar.
- Abhängigkeiten: T-001
- Abnahmekriterium: `GameOption.availableOptions` liefert auf iOS keines der sechs Fälle, weder in der Bibliothek noch im Spielmenü noch bei Symbian. Die Sortierseite auf iOS zeigt keines der sechs. Apple TV zeigt weiter TV-Skalierung, TV-Layout und TV-Skin ausblenden, soweit der bisherige TV-Code sie zeigt, zeigt weiter `swapScreen`, `screenScaling` und `dualScreenPosition`, soweit der bisherige TV-Code sie zeigt, und filtert weiter die schon bisher TV-fremden AirPlay-Punkte. `GameOption`-Rohwerte der sechs Fälle sind unverändert. `documentation.md` zieht T-009 nach.

### T-005: Kürzel, Belegung und Sortierung ignorieren, `reverseScreens` behalten

- [✅] (2026-12-31) Beschreibung: Gespeicherte Kürzel, Menüsortierung, Controller-Mapping und TriggerPro-Zuordnungen nicht umschreiben und nicht löschen. Kürzel- und Sortieroberflächen filtern weiter über `availableOptions` bzw. die gefilterte Sortiermenge; entfernte Rohwerte erscheinen nicht und lösen auf iOS keine Aktion aus. `MappingOption.availableOptions` auf iOS ohne `airplay`, `airPlayScaling`, `airPlayLayout` und `screenScaling`. `reverseScreens` auf iOS nach dem `compactMap` anhängen, wenn jedes übergebene Spiel `supportSwapScreen` hat, unabhängig davon, dass `swapScreen` kein Menüpunkt mehr ist. `handleGameInput` führt `reverseScreens` weiter aus und ruft `GameOption.swapScreen.performAction` auf. `PlayViewController.swift` nicht ändern. Mapping-Enum-Fälle nicht löschen. Extra-Werte und `Game.swapScreen` nicht anfassen.
- Abhängigkeiten: T-004
- Abnahmekriterium: Ein gespeichertes Kürzel oder Mapping auf einen der vier Mapping-Fälle `airplay`, `airPlayScaling`, `airPlayLayout`, `screenScaling` erscheint in der iOS-Auswahl nicht und führt `performAction` nicht aus. `reverseScreens` bleibt in `MappingOption.availableOptions` für DS und 3DS auf iOS und toggelt weiter `Game.swapScreen` über `swapScreen.performAction`. Die Preference-Einträge selbst sind unverändert. Spiele, Spielstände und Skins sind unangetastet. `PlayViewController.swift` ist durch diese Aufgabe unverändert.

### T-006: Gespeicherte Bildwerte weiter lesen, Citra und Layout nicht umbauen

- [✅] (2026-12-31) Beschreibung: `ExtraKey`- und Realm-Werte zu AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, zweitem Bildschirm und `swapScreen` weder migrieren noch löschen. Getter und `updateScreenScaling` beim Start unverändert lassen. `updateDualScreenViews` weder den iOS-Skin-Pfad noch den TV-Zweig umbauen. `aiplayScaledDimensions` und der iOS-Custom-Layout-Zweig dürfen ungenutzt bleiben. Citra-Zweit-Layer und Fensterkopie wie nach T-002/T-003. Bug 8 nicht bearbeiten. 1.1, 1.2 und E-7 nicht zurückdrehen: ohne Vollbildmodus Spiegelung, Bildwechsel ohne schwachen Controller, `gameMetalView` in der Spielszene, `viewDidDisappear` entfernt `gameMetalView` nicht.
- Abhängigkeiten: T-003, T-005
- Abnahmekriterium: Es gibt keine Migration und kein Löschen der genannten Extra-Keys oder von `Game.swapScreen`. `usesCustomLayout` auf iOS bleibt an die Spielszene gebunden. Citra-Codepfad 4/5 ist derselbe wie vor diesem Plan, ohne DEBUG-Wechsel. Bug 8 in `bugs.md` ist unverändert. `gameMetalView` wird nicht umgehängt.

### T-007: 2.4-Weg und 2.2-Menü am Code gegenprüfen

- [✅] (2026-12-31) Beschreibung: Nach T-002 bis T-006 am Code prüfen: Messhilfe und Weg 3 fehlen; Weg 1 ist nur Rückfall; Present-Mitschnitt unverändert außer gelösten Messanschlüssen; sechs iOS-Menüpunkte fehlen in `availableOptions`; TV-Punkte bleiben; `reverseScreens` bleibt; gespeicherte Werte bleiben lesbar; keine neue Swift-Datei; Submodule unverändert; lokale Signierung unverändert durch diese Aufgabe.
- Abhängigkeiten: T-006
- Abnahmekriterium: Jeder Satz unter „Festgelegter technischer Weg“ ist am Code erfüllt oder als Abweichung mit Datei in diesem Plan nachgetragen. `documentation.md` darf zu diesem Zeitpunkt noch den alten Stand haben; T-009 zieht sie nach.

### T-008: Geräteprüfung

- [ ] Beschreibung: Geräteprüfung durch den Benutzer, nicht durch den Agenten. T-009 schreibt die Schritte nach `.ai/manual-tasks/device-checks.md`, bevor oder während diese Aufgabe `? wartet`. Der Agent misst nicht selbst. Schema `ManicEmuDebug`. iPhone oder iPad, AirPlay zum Fernseher. Ohne Gerät bleibt diese Aufgabe `- [ ]` und `? wartet`. `plan-run` setzt T-009 trotzdem fort und markiert T-008 nicht als erledigt. `definition-of-done.md` und `project-autonomy.md` sind damit vereinbar: T-008 ist ohne Gerätebestätigung nicht fertig; die übrigen Aufgaben dürfen fertig werden; ungemessene Wirkung heißt „umgesetzt, am Gerät ungeprüft“, nie „bestätigt“.
- Abhängigkeiten: T-007. T-009 darf die Anleitung schreiben, während T-008 `? wartet`.
- Abnahmekriterium: `? wartet` bis der Benutzer prüft. Danach gelten die Schritte unten, ohne die überholten 2.2-Pixelziele und ohne den entfernten Menüpunkt „Bildschirm wechseln“. Fehlt das Gerät, bleibt die Aufgabe offen und blockiert den Plan nicht.

Geräteprüfung dieses Laufs, zur späteren Übernahme nach `device-checks.md`. Vollbildmodus in der Voreinstellung an. Schema `ManicEmuDebug`.

1. `ManicEmuDebug`: Im Spiel mit Vollbild und AirPlay erscheint kein Zahlen-Overlay. Tippen oben links wechselt keinen Weg. `? wartet`.
2. DS, Azahar, PS1, PS2 oder PSP, Vollbild an: iPad zeigt das Spiel, Fernseher zeigt das laufende Spielbild in der Skin-Anordnung, ohne Menü. `? wartet`.
3. Spielmenü auf iPhone oder iPad, laufendes Spiel und Bibliothek: die Einträge „AirPlay“, „AirPlay-Skalierung“, „AirPlay-Layout“, „Bildskalierung“, „Bildschirm wechseln“ und „Zweiter Bildschirm“ fehlen. `? wartet`.
4. Einstellungen → Erweitert → „AirPlay-Vollbildmodus“ ist weiter da. `? wartet`.
5. DS oder 3DS: Eine Skin- oder Controllertaste mit Bildschirmwechsel tauscht weiter, falls eine solche Taste belegt ist. Der entfernte Menüpunkt ist dafür nicht nötig. Flex-Editor ändert die Anordnung auf Gerät und Fernseher. `? wartet`.
6. Optional Apple TV: TV-Skalierung, TV-Layout und TV-Skin ausblenden sind weiter im Menü. „Bildschirm wechseln“, „Bildskalierung“ und „Zweiter Bildschirm“ bleiben, soweit sie dort bisher standen. `? wartet`.
7. Citra bei AirPlay nur als FYI: Bug 8, kein Abnahmekriterium dieses Plans.

### T-009: Doku, Ist-Stand, Bug 2, Geräteabschnitt

- [✅] (2026-12-31) Beschreibung: `documentation.md` auf den neuen Stand bringen, Neueinrichtung, keine Upgrade-Sätze, keine Code-Namen, Beschriftungen aus `de.lproj`. Den Abschnitt „AirPlay-Skalierung und AirPlay-Layout“ entfernen. Im Abschnitt „AirPlay-Vollbildmodus“ den Spiegelungssatz ohne „Bildschirm wechseln“ fassen und den Vollbildabsatz so, dass Anordnung und Skin genannt sind und keine Menüwahl von Skalierung oder Layout mehr vorkommt. Festgelegter Vollbild-Absatz, genau dieser Wortlaut:

  „Mit eingeschaltetem Vollbildmodus bleibt das Spiel auf dem iPhone oder iPad sichtbar. Finger und Stift treffen den Touchscreen weiter auf dem Gerät. Bei DS und 3DS sind beide Bildschirme auf dem Gerät sichtbar. Der Fernseher zeigt das Spielbild in der Anordnung des Skins. Das Menü ist auf dem Fernseher nicht zu sehen.“

  Festgelegter Spiegelungssatz statt des Satzes mit „Bildschirm wechseln“:

  „Ohne eingeschalteten Vollbildmodus zeigt ein per AirPlay verbundener Fernseher dasselbe wie das iPhone oder iPad, einschließlich Skin und Tasten. Bei DS und 3DS sind beide Bildschirme auf beiden Geräten sichtbar. Ein Skinwechsel und das Drehen des Geräts ändern beide Anzeigen gleich. Finger und Stift treffen den Touchscreen auf dem Gerät.“

  `.ai/features.md`: Ist-Stand ersetzen, keine Chronik. Auch den Überblick und den übernommenen Satz „Vollbild mit wählbarer Skalierung und … wählbarem Layout“ ersetzen. AirPlay ohne Vollbild spiegelt weiter. Vollbild: Spiel bleibt auf dem Gerät, Fernseher erhält die Kopie in der Skin-Anordnung. Die sechs Menüpunkte auf iPhone und iPad nicht mehr als vorhandene Bedienung führen. Apple TV behält eigene TV-Skalierung und TV-Layout. Keine Gerätebestätigung für diesen Lauf erfinden, solange T-008 `? wartet`. Nicht schreiben, 5.1 sei erledigt.

  `.ai/architecture.md` → AirPlay: Messhilfe und Weg 3 sind entfernt. Weg 1 bleibt Sitzungsrückfall ohne DEBUG-Umschalter. Present-Mitschnitt bleibt. Tabelle: `AirPlayCopyMetrics.swift` streichen. `GameOptionTypes.swift` → `AirPlayScaling`, `AirPlayLayout` bleiben für Apple TV. Überholte Sätze ersetzen. Unter Entscheidungen die nächste freie Kennung ergänzen. Zum Zeitpunkt dieses Plans ist `E-13` die letzte Kennung; die neue Kennung ist `E-14`. `E-13` bleibt stehen und wird nicht als abgelöst markiert, weil der Present-Mitschnitt weiter gilt. `E-14` Inhalt: Messhilfe und Weg 3 entfernt, Weg 1 nur Rückfall, iOS-Menü ohne die sechs Punkte, gespeicherte Werte bleiben, `reverseScreens` bleibt, TV-Punkte bleiben. Grund: Benutzerauftrag 2026-12-31 und E-6/E-7/E-13. Verworfen: Weg 1 weiter DEBUG-schaltbar, Weg 3 behalten, Extra-Werte migrieren, `swapScreen`-Rohwert löschen, `reverseScreens` mit dem Menüpunkt abschalten, Layout neu bauen.

  Bug 2: Eintrag nach `bugs-done.md` verschieben, weil der iOS-Menü- und Kürzelweg der AirPlay-Skalierung entfällt. Fix-Datum der Umsetzung. Regressionstest: keiner, Tests ausgesetzt. In `bugs.md` die Referenzzeile setzen, Titel unverändert. Bug 8 unverändert lassen.

  `device-checks.md`: Inhaltszeile um diesen Lauf ergänzen. Abschnitt für diese Prüfung mit den Schritten aus T-008 anlegen. Abschnitt 1.1 Schritt 3 nur ändern, wenn „Bildschirm wechseln“ dort noch den entfernten Menüpunkt meint; dann Skin- oder Controllertaste nennen, ohne Messwerte zu erfinden. `.ai/roadmap.md` in dieser Aufgabe nicht ändern. `.ai/autonomous-decisions.md` in dieser Aufgabe nicht ändern.
- Abhängigkeiten: T-003, T-005, T-007. T-008 liefert die Gerätebestätigung; solange T-008 `? wartet`, schreibt T-009 den Code-Stand und erfindet keine Gerätebestätigung. T-008 blockiert T-009 nicht. Der festgelegte Vollbild-Wortlaut folgt der Benutzerentscheidung 1:1 Skin, nicht den überholten 2.2-Pixelzielen.
- Abnahmekriterium: `documentation.md` entspricht dem neuen Verhalten: kein Abschnitt zu AirPlay-Skalierung und AirPlay-Layout, kein Satz zur Menüwahl von Skalierung oder Layout, Spiegelung ohne den Menüpunkt „Bildschirm wechseln“, Vollbildabsatz genau der festgelegte Wortlaut. `features.md` und `architecture.md` → AirPlay nennen den Rückbau und die fehlenden iOS-Menüpunkte, ohne diesen Lauf als am Gerät bestätigt zu schreiben, solange T-008 `? wartet`. `E-14` steht, `E-13` ist nicht gelöscht. Bug 2 steht nicht mehr unter den offenen Bugs. `device-checks.md` enthält die Schritte dieses Laufs. `.ai/roadmap.md` ist unverändert durch T-009.

## Nach diesem Plan

Diesen Abschnitt ändert T-009 nicht in der Roadmap. Nur Hinweis für den Orchestrator:

- **5.1** bleibt: Menü nach einer Einstellung offen. Das Entfernen der sechs Punkte erledigt 5.1 nicht.
- **Bug 8** bleibt eigene Arbeit.
- **2.1** bleibt entfallen.
- **3.1, 4.1, 4.2, 6.1** beginnen nicht.

## Während des Baus definieren

Keine offenen Bau-Entscheidungen mehr. Die früheren Punkte sind im Plan-Review 2026-12-31 entschieden:

- **Gerätebefunde Overlay, Menü, Fernseherbild, Skin-Wechsel, optionales Apple TV.** Bleiben `? wartet` auf T-008. Das blockiert T-001 bis T-007 und T-009 nicht.
- **Ob eine konkrete Skin-Datei `reverseScreens` sendet.** Nicht nötig: der Code-Weg bleibt. T-008 Schritt 5 nutzt eine belegte Taste oder gilt als teilweise erfüllt, wenn keine Taste da ist.

## Autonome Entscheidungen zu diesem Plan

Protokoll durch den Orchestrator, nicht in dieser Datei und nicht in `.ai/autonomous-decisions.md`. Kurz, einschließlich Plan-Review 2026-12-31:

- Gemeinsamer Plan für 2.4-Aufräumen und 2.2-Rest. Roadmap unverändert durch den Plan.
- Messhilfe und Weg 3 vollständig weg. Weg 1 nur stiller Rückfall. Present-Mitschnitt unangetastet außer Messanschlüssen.
- Citra-DEBUG-Wechsel 4/5 entfällt mit dem Umschalter; ausgeliefertes Citra-Verhalten bleibt. Bug 8 unangetastet.
- Sechs Menüpunkte auf iOS ausblenden, Enum-Rohwerte behalten. Apple TV behält TV-Punkte und die bisherigen TV-Menüpunkte `swapScreen`, `screenScaling`, `dualScreenPosition`. Filter nur mit `#if !os(tvOS)` bzw. im bestehenden iOS-Zweig von `sortableCases`.
- `sortableCases` allein über `availableOptions` zu ändern reicht nicht: die Sortierseite liest `sortableCases`.
- Gespeicherte Extra-Werte, Kürzel, Sortierung und Mappings ignorieren statt bereinigen. `reverseScreens` bleibt und wird auf iOS in `MappingOption.availableOptions` angehängt, wenn jedes Spiel `supportSwapScreen` hat.
- `swapScreen.performAction` bleibt über `reverseScreens` erreichbar. Kein iOS-Riegel in `performAction`.
- `PlayViewController` ändert sich für den Bildschirmwechsel nicht. T-002 darf den Overlay-Parameter `playView` streichen.
- `project.pbxproj`: nur die Metrics-Zeilen der fünf iOS-Targets löschen. Das Löschen der Swift-Datei verlangt keine Änderung an Signierungszeilen.
- `updateScreenScaling` und das Lesen der Extra-Werte bleiben.
- Kein Layout-Umbau. `usesCustomLayout` bleibt wirkungslos, solange das Bild in der Spielszene liegt. Maßgeblich ist die 1:1-Skin-Kopie, nicht die überholten 2.2-Pixelziele.
- Der festgelegte Vollbild-Wortlaut in T-009 bleibt. Er widerspricht der Benutzerentscheidung nicht.
- Bug 2 schließen, weil der iOS-Auslöser entfällt. 5.1 bleibt offen.
- `E-14` ergänzen, `E-13` stehen lassen.
- T-008 bleibt Geräteaufgabe `- [ ]` mit `? wartet`, ist ohne Gerät nicht fertig und blockiert plan-run nicht. T-009 schreibt den Code-Stand ohne Gerätebestätigung.
- `plan-run` markiert erledigte Aufgaben mit `- [✅] (JJJJ-MM-TT)`. Offene Aufgaben bleiben `- [ ]`. Das Format `- [x]` gilt nicht.
