# Code-Review 2.4 — Vollbildkopie bremst das Spiel nicht

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 2.4 gegen den Umsetzungsstand, einschließlich Plan-Aufgaben T-001 bis T-005 und T-007, Abnahmekriterien, Übersetzbarkeit, Review-Entscheidungen, CR-Review-Bindungen 2026-12-31, Review-Check 2026-12-31 und ungeprüfter Punkte.

**Baseline:** Commit `22f2290f967b85ab18fe76b9763784ac641ae18a` (`feat(airplay): tap presented frames for fullscreen copy`, Refs: 2.4). Geprüfte Task-Datei: `.ai/feature-tasks/airplay-copy-without-slowdown.md`. Zusätzlich Roadmap-Abnahme `.ai/roadmap.md` Abschnitt 2.4. Working Tree danach: uncommittete lokale Signatur-, Bundle- und Team-Änderungen sowie fremde Dateien; sie gehören nicht zu 2.4. Der 2.4-Produktcode in den AirPlay-Dateien, `documentation.md`, `.ai/architecture.md`, `.ai/features.md`, `.ai/manual-tasks/device-checks.md` und `Config-TV.xcconfig` entspricht `22f2290f`. Soll-Stand von `project.pbxproj`: `git show HEAD:ManicEmu/ManicEmu.xcodeproj/project.pbxproj`. Nur Plan-Aufgaben mit `- [✅]` geprüft: T-001 bis T-005 und T-007. T-006 bleibt `- [ ]` mit `? wartet` und ist kein Finding.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Runtime-Risiken | mittel | behoben | Fernseher-`nextDrawable` ohne Present, wenn nach dem Holen Encoder oder Größe scheitert |
| CR-002 | Runtime-Risiken | mittel | behoben | Dieselbe Zieltextur wird gelesen, während der nächste Spiel-Blit sie beschreibt |
| CR-003 | Runtime-Risiken | mittel | behoben | `drawable.present` präsentiert, bevor der eigene Blit die Drawable-Textur fertig gelesen hat |
| CR-004 | Aufgaben-Abgleich | mittel | behoben | Fernseher-`MTKView` streckt das Spielbild statt Seitenverhältnis wie die 2.3-`UIImageView` |
| CR-005 | Toter Code | niedrig | behoben | `gameMetalView` im Mitschnitt wird gesetzt und geleert, aber nie gelesen |

## Abgleich der Plan-Aufgaben

Geprüft am Code in `22f2290f`, nicht am Gerät. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

| Aufgabe | Ergebnis aus dem Code |
|---|---|
| T-001 Code-Befund erneut festziehen | Erfüllt als Leseaufgabe im späteren Code. Der alte Leser `copyMetalLayer` mit `contents` und `currentDrawable` ist aus `AirPlayPictureCopy.swift` entfernt. `LibretroCore.snapshot` bleibt ungenutzt. `MTLDrawable` wird nicht mit einer Layer-Eigenschaft angesprochen. `Dependencies/` und `Cores/Citra.framework` sind im 2.4-Commit unverändert. |
| T-002 Zeichenfläche finden, Drawable-Diebstahl nehmen | Erfüllt. `drawingSurface(in:)` nimmt `gameMetalView` als `MTKView`, sonst die erste verschachtelte `MTKView`, sonst `gameMetalView` mit `CAMetalLayer`, sonst die erste verschachtelte View mit `CAMetalLayer`, sonst `gameMetalView`. Kein Import von `metal_common.h`. `AirPlayPictureCopy.swift` enthält weder `currentDrawable` noch `nextDrawable`. Größen-Guard `> 1` für Quelle und Fläche. Citra startet den Mitschnitt nicht. `updateAirPlay` hängt `gameMetalView` nicht um. |
| T-003 Reparierten Weg 2 bauen | Teilweise. Neue Datei `AirPlayMetalFrameTap.swift` mit SPDX-Kopf, Gruppe `Business/AirPlay`, Sources der fünf iOS-Targets, Eintrag in `TV_EXCLUDED_BASE`. Ausgelieferter Nicht-Citra-Start ist `candidate = .metalLayer`. Die Kopie holt kein Spiel-`nextDrawable` und liest kein `currentDrawable`. Mithören von `-[CAMetalLayer nextDrawable]` ruft das Original und gibt das Drawable unverändert zurück. Zuordnung zuerst `CAMetalDrawable.layer`, sonst gemerkte Identität. Ohne `CAMetalLayer` Weg 1. Citra bleibt Zweit-Layer bzw. Fensterkopie. Findings CR-001 bis CR-004 gegen Fernseheranzeige, Zieltextur und den Drawable-Present-Pfad. Gerätewirkung `? wartet`. |
| T-004 DEBUG-Messhilfe | Erfüllt am Code. Erfolg und Fehlschlag getrennt. Zugeordneter Present ohne gelungenen Encode erhöht die Erfolgszahl nicht; Erfolg der Einblendung kommt erst nach dem GPU-Abschluss. Fremde Presents zählen nicht. `copyCurrentFrame` liefert für Weg 2 `nil` und ist keine Erfolgsquelle. Tippen: reparierter Weg 2, Weg 1, Weg 3. `#if DEBUG`. Kein neuer Schlüssel in `de.lproj` oder `en.lproj`. Messwerte `? wartet`. |
| T-005 1.1, 1.2, E-7, Citra nicht zurückdrehen | Erfüllt am Code. Ohne Vollbildmodus bleibt `usesCustomLayout` falsch, Skin-Anordnung. 1.2 holt das Bild ohne schwachen Controller zurück. Unter der Vollbild-Bedingung bleibt `gameMetalView` in der Spielszene. `updateNDSCursor` schaltet den melonDS-Cursor nicht allein wegen `isAirPlaying`, solange das Bild in der Spielszene liegt. `viewDidDisappear` stoppt die Sitzung und entfernt `gameMetalView` nicht. Citra versucht den Zweit-Layer, Größe unter 1 gilt als Fehlschlag, sonst Fensterkopie mit Weg 1. Bug 8 unverändert. |
| T-007 Weg festhalten, Doku | Erfüllt. `architecture.md` → AirPlay nennt Bildort iPad und den Present-Mitschnitt. `E-13` steht, `E-12` ist als abgelöst markiert und nicht gelöscht. `documentation.md` Abschnitt „AirPlay-Vollbildmodus“ trägt genau den festgelegten Vollbild-Absatz, ohne Langsamer-Satz, ohne gemessen gutes Tempo, ohne „dasselbe laufende Spielbild“. Die Absätze davor und danach sind unverändert. `features.md` sagt nicht mehr, die Kopie bremse, und behauptet kein gemessen gutes Tempo. `device-checks.md` enthält 2.4. `.ai/roadmap.md` hat der Umsetzungs-Commit nur um die Prozesszelle ergänzt; dieses Review ändert sie nicht. Messwerte bleiben `? wartet`. |

## Abgleich der Roadmap-Abnahme 2.4

| Kriterium | Ergebnis aus dem Code |
|---|---|
| DS, Azahar, PS1, PS2 und PSP im Vollbildmodus: iPad und Fernseher zeigen das laufende Spielbild, der Fernseher friert nicht ein. Beim DS trifft der Stift den Touchscreen. | iPad-Seite im Code: Bild bleibt in der Spielszene, Skin-Anordnung, Cursor nicht allein wegen AirPlay. Fernseherbild, Einfrieren und Stift `? wartet` auf T-006. CR-001 bis CR-004 betreffen die Fernseheranzeige im Code, ohne die fehlende Messung als eigenes Finding. |
| Das Tempo mit Vollbildkopie ist nicht schlechter als ohne AirPlay. | DEBUG-Messhilfe ist gebaut. Tempo `? wartet`. Kein Finding nur wegen der fehlenden Messung. |
| Der gewählte Weg steht in `architecture.md` → Entscheidungen. | `E-13` vorläufig, `E-12` abgelöst. |
| `documentation.md` sagt nicht mehr, das Spiel laufe im Vollbildmodus langsamer. | Der Langsamer-Satz fehlt. Kein Ersatzsatz über gleiches oder gemessen gutes Tempo. |

E-7 gilt: kein Umhängen von `gameMetalView`. E-12 gilt: der heutige Weg 2 mit `contents` oder `currentDrawable` ist weder Erstweg noch DEBUG-Weg 2. 2.2 und 2.1 sind nicht Teil dieses Reviews.

## Findings

### CR-001

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `AirPlayMetalTextureView.presentLatestTexture()`, Zeilen 562–593
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Die Fernseher-View holt ihr eigenes Drawable mit `layer.nextDrawable()`. Das ist erlaubt und trifft nicht die Spiel-Layer. Scheitert danach `destination.width/height > 0` oder `makeCommandBuffer` bzw. `makeBlitCommandEncoder`, kehrt die Methode zurück, ohne `commandBuffer.present(drawable)`. Das SDK von `CAMetalLayer.nextDrawable` sagt: höchstens drei Drawables, der Aufruf blockiert, bis eines frei ist, sonst nach einer Sekunde `nil`. Drei nicht präsentierte Drawables lassen den nächsten `nextDrawable` auf dem Hauptthread warten. `handleTapSuccess` läuft auf dem Hauptthread. Libretro zeichnet dort ebenfalls. Die Kopie darf das Spiel-Drawable nicht stehlen; die Fernseher-View darf ihr eigenes nicht unveröffentlicht halten.
- **Empfehlung:** Nach erfolgreichem `nextDrawable` jedes Fehlerende so beenden, dass dasselbe Drawable präsentiert oder der Layer es zurückbekommt. Encoder nur anlegen, wenn danach sicher präsentiert wird. `waitUntilCompleted` auf dem Hauptthread bleibt verboten.
- **Abnahmekriterium:** Jeder Pfad in `presentLatestTexture()`, der nach `layer.nextDrawable()` ein Drawable hält, ruft vor dem Verlassen `present` auf diesem Drawable auf oder gibt es frei, ohne den Drawable-Pool dauerhaft zu belegen. Ein simulierter Encoder-Fehlschlag lässt den folgenden `nextDrawable` derselben Fernseher-Layer nicht am vollen Pool hängen.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`, Methode `AirPlayMetalTextureView.presentLatestTexture()`. Nach erfolgreichem `layer.nextDrawable()` jedes spätere `return` in dieser Methode so ändern, dass dasselbe Drawable vor dem Verlassen präsentiert wird. Öffentlicher Weg: `drawable.present()` (`MTLDrawable.present`). Kein privates Zurückgeben, kein Verwerfen ohne Present, kein zweites `nextDrawable` auf der Spiel-Layer. Die beiden heutigen Abbrüche sind `destination.width/height > 0` und das Guard um `displayQueue`/`makeCommandBuffer`/`makeBlitCommandEncoder`. Der Erfolgspfad bleibt: Blit, `encoder.endEncoding()`, `commandBuffer.present(drawable)`, `commandBuffer.commit()`. `drawable.present()` auf dem Fehlerpfad und `commandBuffer.present(drawable)` auf dem Erfolgspfad nicht mischen. Encoder und Befehlspuffer dürfen weiter erst nach `nextDrawable` entstehen, solange jeder Fehlschlag danach präsentiert. `waitUntilCompleted` bleibt verboten. `AirPlayPictureDisplay.swift` und die Spiel-Layer für dieses Finding nicht ändern.
- **Abnahme der CR-Umsetzung:** In `presentLatestTexture()` gibt es nach `guard let drawable = layer.nextDrawable()` kein `return` ohne vorheriges Present desselben Drawables. Größen- oder Encoder-Fehlschlag ruft `drawable.present()`. Der Erfolgspfad ruft weiter `commandBuffer.present(drawable)` und `commit`. `waitUntilCompleted` fehlt. Die Kopie ruft kein Spiel-`nextDrawable` auf.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`AirPlayMetalTextureView.presentLatestTexture()`; Zeilen gegenüber der Baseline verschoben). CR-Review-Bindung erfüllt: nach `layer.nextDrawable()` rufen Größen- und Encoder-Fehlschlag `drawable.present()`; der Erfolgspfad bleibt Blit, `encoder.endEncoding()`, `commandBuffer.present(drawable)`, `commit`. Kein `return` mit gehaltenem Drawable ohne Present. `waitUntilCompleted` fehlt. Die Kopie ruft kein Spiel-`nextDrawable` auf. `AirPlayPictureDisplay.swift` seit der Baseline unverändert. Keine Regression. Status bleibt `behoben`.

### CR-002

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `destinationTexture(matching:)`, `encodeBlit`, `latestTexture`; `Business/AirPlay/AirPlayPictureDisplay.swift`, `handleTapSuccess`; `AirPlayMetalTextureView.presentLatestTexture()`
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Es gibt eine einzige `destinationTexture`. Der Spiel-Present kopiert die Drawable-Textur dorthin. Nach dem GPU-Abschluss legt `handleTapSuccess` dieselbe Textur auf die Fernseher-View, die sie in ihr eigenes Drawable blitt. Der nächste Spiel-Present darf denselben Speicher schon beschreiben, während der Fernseher-Blit noch liest oder der Hauptthread `show` noch nicht beendet hat. `publishTextureIfCurrent` prüft nur die Generation, es gibt keinen zweiten Puffer und keine Warteschlange zwischen Spiel-Schreiben und Fernseher-Lesen. Folge am Code: mögliches Zerreißen oder ein Fernseherbild aus zwei Spielbildern. Ob das am Gerät sichtbar wird, `? wartet`. Der Plan verlangt, dass die Fernseher-View nur die eigene Textur zeichnet, nicht dass eine einzige Textur ohne Wechselpuffer auskommt.
- **Empfehlung:** Zwei Zieltexturen im Wechsel, oder die Fernseher-View eine fertige Textur halten lassen, die der nächste Spiel-Blit nicht beschreibt. Spiel-Present und Hauptthread weiter nicht mit `waitUntilCompleted` blockieren.
- **Abnahmekriterium:** Während die Fernseher-View eine Zieltextur liest, beschreibt der nächste zugeordnete Spiel-Blit eine andere Textur, oder das Lesen ist abgeschlossen, bevor dieselbe Textur erneut beschrieben wird. `latestTexture` liefert nur eine Textur, deren letzter Blit abgeschlossen ist und die nicht gleichzeitig Ziel des laufenden Spiel-Blits ist.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`. Die eine `destinationTexture` durch zwei Zieltexturen derselben Größe, desselben Formats und derselben `device` ersetzen. `destinationTexture(matching:)` legt bei fehlender oder abweichender Textur beide neu an und liefert die Textur am Schreibindex. Jeder zugeordnete Spiel-Blit schreibt nur in diese Schreibtextur. `encodeBlit` merkt die beschriebene Textur für den Completed-Handler dieses Befehlspuffers. Im Completed-Handler, nur wenn `publishTextureIfCurrent` wahr ist: die soeben fertige Textur wird die veröffentlichte Textur, der Schreibindex wechselt auf die andere. `latestTexture` liefert nur die veröffentlichte Textur, nie die Schreibtextur eines noch laufenden Spiel-Blits. `arm` und `disarm` leeren beide Texturen, die veröffentlichte Textur und den Index. `AirPlayMetalTextureView.show` und `presentLatestTexture` behalten eine starke Referenz auf die gelesene Textur, bis der eigene Anzeige-Befehlspuffer im Completed-Handler fertig ist. Der Mitschnitt schreibt eine Textur nicht, solange die Fernseher-View sie noch hält. Sind beide Texturen gehalten, entfällt dieser Spiel-Blit: Fehlschlag zählen, Original-Present des Spiels trotzdem, kein Warten. `handleTapSuccess` in `AirPlayPictureDisplay.swift` darf weiter `textureView?.show(AirPlayMetalFrameTap.shared.latestTexture)` rufen. Kein `waitUntilCompleted` auf Spiel-Present oder Hauptthread. Keine dritte Kopie in ein fernsehergroßes Bild und kein CPU-`getBytes`.
- **Abnahme der CR-Umsetzung:** Es gibt zwei Zieltexturen. Der Spiel-Blit schreibt die Textur, die `latestTexture` in diesem Moment nicht liefert, außer beide gehaltenen Texturen erzwingen den Fehlschlag. Nach GPU-Abschluss liefert `latestTexture` die fertige Textur. Die Fernseher-View liest eine Textur, die der nächste Spiel-Blit nicht beschreibt, oder das Lesen ist im Completed-Handler der Anzeige beendet, bevor dieselbe Textur wieder Schreibziel wird. `waitUntilCompleted` fehlt.
- **Review-Check (2026-12-31):** Fundstellen unverändert zuordenbar (`destinationTexture(matching:)`, `encodeBlit`, `latestTexture`, `show`, `presentLatestTexture`, `handleTapSuccess`). CR-Review-Bindung erfüllt: zwei Zieltexturen derselben Größe, desselben Formats und derselben `device`; Schreibindex; Veröffentlichung und Indexwechsel nur im Completed-Handler nach `publishTextureIfCurrent`; `latestTexture` liefert nur `publishedTexture`; `arm` und `disarm` leeren Texturen, veröffentlichte Textur und Index. `show` und `presentLatestTexture` halten die gelesene Textur bis zum Anzeige-Completed-Handler. Der Mitschnitt schreibt eine gehaltene Textur nicht; der Spiel-Blit entfällt ohne Warten, das Original-Present des Spiels bleibt. `handleTapSuccess` ruft weiter `textureView?.show(AirPlayMetalFrameTap.shared.latestTexture)`. `waitUntilCompleted` und `getBytes` fehlen. Der zusätzliche Fehlschlag bei noch laufendem Schreib-Blit derselben Textur ändert die Bindung nicht. Keine Regression. Status bleibt `behoben`.

### CR-003

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `handleDrawablePresent`, `blitIfGameDrawable` mit `commandBuffer == nil`, `encodeBlitOnOwnQueue`, Drawable-Hooks `present` / `presentAtTime:` / `presentAfterMinimumDuration`
- **Kategorie:** Runtime-Risiken
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003
- **Beschreibung:** Sitzt der Hook auf `drawable.present…` und fehlt der Befehlspuffer des Kerns, encodiert der Mitschnitt den Blit auf einer eigenen Queue, ruft `commit` und kehrt zurück. Der Hook ruft danach sofort das Original-Present. Die Textur eines `CAMetalDrawable` gilt nur bis zum Present. Ohne Abschluss des eigenen Blits kann der Layer dieselbe Textur für das nächste `nextDrawable` wiederverwenden, während die GPU noch liest. Der Plan erlaubt, im Present-Ersatz nicht auf dem Hauptthread zu warten; er verlangt trotzdem, die Drawable-Textur vor dem Present zu kopieren. Der Befehlspuffer-Pfad von Libretro (`endEncoding`, dann `presentDrawable:`, dann `commit` in `metal_renderer.m`) legt den Blit auf denselben Puffer und ist davon nicht betroffen. PS2, Vulkan und andere Kerne können `drawable.present` nutzen; welcher Selektor dort läuft, ist ohne Lauf unbelegt. T-003 hängt beide Familien.
- **Empfehlung:** Im Drawable-Present-Pfad den eigenen Befehlspuffer committen und auf dessen Abschluss warten, aber nicht auf dem Hauptthread, zum Beispiel mit einem Wait auf der Kopier-Queue oder einem Present erst nach `addCompletedHandler`, ohne den Spiel-Thread mit `waitUntilCompleted` auf Main zu legen. Den Original-Present des Spiels nicht ein zweites Mal selbst auslösen.
- **Abnahmekriterium:** Wenn der Mitschnitt über `drawable.present` ohne Kern-Befehlspuffer kopiert, beginnt das Original-Present erst, nachdem der eigene Blit die Quelltextur fertig gelesen hat. Der Hauptthread wartet dabei nicht. Der Befehlspuffer-Pfad bleibt: Blit auf demselben Puffer, danach Original-`presentDrawable…`.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`, Drawable-Hooks `present` / `presentAtTime:` / `presentAfterMinimumDuration`, dazu `handleDrawablePresent`, `blitIfGameDrawable` mit `commandBuffer == nil` und `encodeBlitOnOwnQueue`. Kein Thread wartet: weder Hauptthread noch Kopier-Queue noch Aufrufer mit `waitUntilCompleted`. Wenn der Mitschnitt über `drawable.present…` ohne Kern-Befehlspuffer einen eigenen Blit encodiert und committet, ruft der Hook das Original-Present in diesem Aufruf **nicht** auf. Stattdessen `addCompletedHandler` auf **demselben** eigenen Kopier-Befehlspuffer: dort genau einmal das gemerkte Original-IMP mit denselben Argumenten aufrufen (`present`, bzw. `presentAtTime:` mit derselben Zeit, bzw. `presentAfterMinimumDuration:` mit derselben Dauer), danach `forgetDrawable`. Das Drawable-Objekt bis zu diesem Original-Aufruf halten. Der Hook kehrt zurück, ohne zu warten. Das Spiel-Present findet trotzdem statt, nur später und genau einmal über das Original-IMP. Die App ruft `drawable.present` / `presentAtTime:` / `presentAfterMinimumDuration:` nicht selbst zusätzlich zum Original. Schlägt der eigene Encode fehl, ist das Drawable kein Spiel-Drawable, oder `alreadyCopied` gilt (Befehlspuffer-Pfad hat schon kopiert): Original-Present sofort im Hook, danach `forgetDrawable`, kein Aufschub. Befehlspuffer-Hooks unverändert: Blit auf demselben Kern-Puffer, danach sofort Original-`presentDrawable…`. `hadSuccessfulBlit` und die Erfolgsmeldung nach GPU-Abschluss bleiben. `waitUntilCompleted` nicht einführen. Plan-Satz „Original-Present läuft trotzdem sofort“ gilt für diesen Drawable-Pfad nach der CR-Umsetzung nicht mehr; die Quelltextur muss vor dem Present gelesen sein.
- **Abnahme der CR-Umsetzung:** Im Drawable-Present-Pfad ohne Kern-Befehlspuffer steht das Original-Present nur im Completed-Handler des eigenen Kopier-Befehlspuffers, nicht zusätzlich im Hook. Der Hook und der Hauptthread rufen kein `waitUntilCompleted`. Bei Encode-Fehlschlag, fremdem Drawable oder `alreadyCopied` folgt das Original-Present sofort im Hook. Der Befehlspuffer-Pfad ruft weiter sofort Original-`presentDrawable…` nach dem Blit auf demselben Puffer. Es gibt keinen zweiten eigenen Present-Aufruf neben dem Original-IMP.
- **Review-Check (2026-12-31):** Fundstellen unverändert zuordenbar (Drawable-Hooks `present` / `presentAtTime:` / `presentAfterMinimumDuration`, `handleDrawablePresent`, `blitIfGameDrawable` mit `commandBuffer == nil`, `encodeBlitOnOwnQueue`). CR-Review-Bindung erfüllt: nach eigenem Encode und `commit` ruft der Hook das Original-Present in diesem Aufruf nicht auf; `addCompletedHandler` auf demselben Kopier-Befehlspuffer ruft das gemerkte Original-IMP mit denselben Argumenten, danach `forgetDrawable`; das Drawable bleibt über die Closure gehalten; der Hook kehrt ohne Warten zurück. Bei Encode-Fehlschlag, fremdem Drawable oder `alreadyCopied` folgt das Original-Present sofort im Hook, danach `forgetDrawable`. Befehlspuffer-Hooks weiter Blit auf demselben Kern-Puffer, danach sofort Original-`presentDrawable…`. Die App ruft die Spiel-`drawable.present…` nicht selbst. `waitUntilCompleted` fehlt. Keine Regression. Status bleibt `behoben`.

### CR-004

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `AirPlayMetalTextureView.configure` und `presentLatestTexture`; `Business/AirPlay/AirPlayPictureDisplay.swift`, `imageView.contentMode = .scaleAspectFit` gegenüber `showTextureView`
- **Kategorie:** Aufgaben-Abgleich
- **Schweregrad:** mittel
- **Bezug (Task-ID):** T-003, T-007
- **Beschreibung:** Weg 1 und der Sitzungsrückfall zeigen weiter die `UIImageView` mit `scaleAspectFit`. Der ausgelieferte Mitschnitt setzt eine `MTKView` kantenfüllend in denselben Container. `presentLatestTexture` setzt `drawableSize` auf die Pixelgröße der Spieltextur. `UIView`/`CALayer` strecken dieses Drawable auf die Fernseherfläche (`scaleToFill` bzw. Standard-`contentsGravity`). Ein 4:3-Spielbild auf einem 16:9-Fernseher wird in die Breite gezogen. 2.3 hat dasselbe Spielbild mit `scaleAspectFit` und schwarzem Rand gezeigt. 2.2 (Anordnung vom iPad) ist nicht Teil von 2.4; das Seitenverhältnis eines einzelnen kopierten Bildes ist es. `documentation.md` nennt weiter die Skalierung im Spielmenü.
- **Empfehlung:** Die Fernseher-`MTKView` so legen oder zeichnen, dass das kopierte Bild dasselbe Seitenverhältnis behält wie die bisherige `UIImageView` mit `scaleAspectFit`, mit schwarzem Rand. 2.2 nicht vorziehen. `gameMetalView` nicht umhängen.
- **Abnahmekriterium:** Im ausgelieferten Mitschnitt erscheint ein Spielbild, dessen Seitenverhältnis vom Fernseher abweicht, unverzerrt und mittig, mit Rand. Dieselbe Sitzung auf Weg 1 behält `scaleAspectFit`. Die View bleibt kantenfüllend im Container oder der Rand entsteht in der View.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`, `AirPlayMetalTextureView.configure()`. `contentMode = .scaleAspectFit` setzen. Ist `layer` eine `CAMetalLayer`, `contentsGravity = .resizeAspect` setzen. `autoResizeDrawable = false`, damit `MTKView` die in `presentLatestTexture` gesetzte `drawableSize` der Spieltextur nicht wieder auf die Fernseherfläche zieht. `backgroundColor` bleibt `.black`, `isOpaque` bleibt wahr. `presentLatestTexture` setzt `drawableSize` weiter auf die Pixelgröße der Spieltextur und kopiert weiter 1:1 mit `min` der Kanten. Die View bleibt über `addPictureCopyView` kantenfüllend. Kein Blit in ein fernsehergroßes Drawable, keine Letterbox-Zeichenroutine, keine Layout-Rechnung der iPad-Anordnung. `AirPlayViewController.addPictureCopyView`, `imageView.contentMode = .scaleAspectFit` und Weg 1 unverändert. 2.2 nicht vorziehen. `gameMetalView` nicht umhängen. `documentation.md` in dieser CR-Umsetzung nicht ändern.
- **Abnahme der CR-Umsetzung:** `AirPlayMetalTextureView.configure` setzt `contentMode = .scaleAspectFit`, `contentsGravity = .resizeAspect` und `autoResizeDrawable = false`. `presentLatestTexture` setzt `drawableSize` weiter auf die Spieltextur. `addPictureCopyView` und die `UIImageView` mit `scaleAspectFit` sind unverändert. Es gibt keinen Blit, der das Spielbild auf die Fernseherpixelgröße skaliert.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`AirPlayMetalTextureView.configure()`). CR-Review-Bindung erfüllt: `contentMode = .scaleAspectFit`, bei `CAMetalLayer` `contentsGravity = .resizeAspect`, `autoResizeDrawable = false`; `backgroundColor` bleibt `.black`, `isOpaque` bleibt wahr. `presentLatestTexture` setzt `drawableSize` weiter auf die Spieltextur und kopiert 1:1 mit `min` der Kanten. `addPictureCopyView` bleibt kantenfüllend (`make.edges.equalToSuperview()`). `AirPlayPictureDisplay.swift` (`imageView.contentMode = .scaleAspectFit`) und `AirPlayViewController.swift` seit der Baseline unverändert. Kein Letterbox-Blit. Keine Regression. Status bleibt `behoben`.

### CR-005

- **Fundstelle:** `Business/AirPlay/AirPlayMetalFrameTap.swift`, `gameMetalView`, Zeilen 26, 97, 123
- **Kategorie:** Toter Code
- **Schweregrad:** niedrig
- **Bezug (Task-ID):** T-003
- **Beschreibung:** `arm(layer:metalView:)` speichert die `MTKView` in `gameMetalView`. `disarm()` setzt sie auf `nil`. Gelesen wird die Eigenschaft nirgends. `framebufferOnly` der View läuft über `framebufferView`. Der ungelesene Speicher täuscht eine Nutzung der Spiel-`MTKView` vor, die der Mitschnitt nicht hat.
- **Empfehlung:** `gameMetalView` entfernen. `arm` braucht die View weiter nur für `applyFramebufferOnly`.
- **Abnahmekriterium:** `AirPlayMetalFrameTap` enthält kein Feld `gameMetalView`. `arm(layer:metalView:)` setzt `framebufferOnly` weiter auf Layer und, falls übergeben, auf der `MTKView`.
- **CR-Review-Bindung (2026-12-31):** Nur `ManicEmu/ManicEmu/Sources/Business/AirPlay/AirPlayMetalFrameTap.swift`. Das Feld `private weak var gameMetalView: MTKView?` entfernen, ebenso die Zuweisung `gameMetalView = metalView` in `arm(layer:metalView:)` und `gameMetalView = nil` in `disarm()`. Die Signatur `arm(layer:metalView:)` bleibt. `applyFramebufferOnly(layer:metalView:)` und `framebufferView` bleiben. `AirPlayPictureDisplay.swift` und `AirPlayViewController.swift` nicht ändern; deren Erwähnung von `gameMetalView` meint die Spielansicht, nicht dieses Feld.
- **Abnahme der CR-Umsetzung:** `AirPlayMetalFrameTap` enthält kein gespeichertes `gameMetalView`. `arm(layer:metalView:)` übergibt `metalView` weiter an `applyFramebufferOnly`. `framebufferOnly` wird auf Layer und, falls übergeben, auf der `MTKView` gesetzt und in `disarm` zurückgesetzt.
- **Review-Check (2026-12-31):** Fundstelle unverändert zuordenbar (`AirPlayMetalFrameTap`, früher Feld und Zuweisungen in `arm`/`disarm`). CR-Review-Bindung erfüllt: kein gespeichertes `gameMetalView` mehr; Signatur `arm(layer:metalView:)` bleibt; `applyFramebufferOnly(layer:metalView:)` setzt `framebufferOnly` auf Layer und, falls übergeben, auf der `MTKView`; `disarm` stellt über `restoreFramebufferOnly` zurück. `AirPlayPictureDisplay.swift` und `AirPlayViewController.swift` unverändert. Keine Regression. Status bleibt `behoben`.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben aus dem Netz, keine Secrets, keine neue Abhängigkeit. DEBUG-Protokoll nur Zahlen. Prozessweite Hooks sind Laufzeitrisiko, kein Rechteproblem.
2. **Runtime-Risiken:** CR-001 bis CR-003. Start und Stopp: `arm` bei derselben Layer bleibt scharf; `disarm` setzt `framebufferOnly` zurück; wiederholtes `updateAirPlay` mit derselben Quelle ruft `applyCurrentPath` und startet den Mitschnitt nicht doppelt. `NSLock` schützt Mitschnitt-Zustand; Erfolg, Fehlschlag und Rückfall gehen per `DispatchQueue.main.async`. `waitUntilCompleted` fehlt im Mitschnitt. Fallback nach dem ersten Spiel-Present plus 30 weitere ohne erfolgreichen Encode. Größe der Fläche `> 1`, sonst Weg 1 in dieser Sitzung.
3. **Toter Code:** CR-005. Der heutige `copyMetalLayer`-Zweig ist entfernt, nicht tot liegengelassen. `addLibretroView` bleibt ohne Aufrufer, wie nach 2.3.
4. **Duplizierung:** Drei Befehlspuffer-Hooks und drei Drawable-Hooks wiederholen dasselbe Muster. Für die kleinen Selektoren kein eigenes Finding.
5. **Bad Practices:** Eigene Datei, englische Kommentare, SPDX. Swizzle siehe Entscheidungen: auf diesem Mac trifft der Befehlspuffer-Hook die Superklasse `_MTLCommandBuffer`; das ist der prozessweite Metal-Present und kein eigenes Finding, solange jeder Ersatz das Original ruft.
6. **Lesbarkeit:** Namen `AirPlayMetalFrameTap` und `AirPlayMetalTextureView` passen. `publishTextureIfCurrent` veröffentlicht die Textur nicht, sie gibt nur zurück, ob die Generation noch gilt; CR-002 hängt an der einen Zieltextur, nicht am Namen.
7. **Fehlerbehandlung:** Fehlgeschlagener Blit zählt und behält das letzte Fernseherbild. Hook nicht setzbar: `arm` liefert `false`, Sitzung Weg 1. CR-001 ist der unbehandelte Fehler nach Fernseher-`nextDrawable`. Leere `catch`-Blöcke gibt es nicht.
8. **Performance:** Kein `asImage()` je Bild auf dem Mitschnitt-Weg. Ob das Tempo hält, `? wartet`. CR-002 kann Fernseher- und Spielarbeit an derselben Textur koppeln.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Kein Finding.
10. **Aufgaben-Abgleich:** T-001, T-002, T-004, T-005 und T-007 sind am Code bzw. in der Doku umgesetzt. T-003 hat CR-001 bis CR-004. T-006 fehlt absichtlich. Citra und Bug 8 unverändert. 2.2 und 2.1 nicht verlangt.

## Übersetzbarkeit

Die App wurde nicht gebaut. Statische Prüfung:

- `AirPlayMetalFrameTap.swift` steht in HEAD-`project.pbxproj` als Dateieintrag, in Gruppe `AirPlay` und in Sources von `ManicEmuDebug`, `ManicEmuRelease`, `ManicEmuSideload`, `ManicEmuSideloadWithWatch`, `ManicEmuSimulator`. `ManicEmuTV` und `ManicEmuTVSideload` enthalten die Datei nicht. `TV_EXCLUDED_BASE` nennt `AirPlayMetalFrameTap.swift`.
- Die Datei importiert Metal, MetalKit, ObjectiveC, QuartzCore und UIKit. Auf tvOS wird sie über `EXCLUDED_SOURCE_FILE_NAMES` nicht gebaut. `PlayViewController`-Anschlüsse bleiben hinter `#if !os(tvOS)`.
- Selektoren als `NSSelectorFromString`: `nextDrawable`, `presentDrawable:`, `presentDrawable:atTime:`, `presentDrawable:afterMinimumDuration:`, `present`, `presentAtTime:`, `presentAfterMinimumDuration:`. Das sind die öffentlichen SDK-Selektoren.
- `CAMetalDrawable.layer` und `.texture` sind im iOS-SDK dieses Macs öffentlich. `MTLDrawable` wird nicht nach `layer` gefragt.
- `#if DEBUG` umschließt Overlay, Tippen und `cycleDebugPath`. Citra-Aufrufe bleiben `#if !SIMULATOR && !os(tvOS)`.
- `class_getInstanceMethod`, `method_setImplementation`, `imp_implementationWithBlock`, `object_getClass` sind öffentliche Runtime.
- Übersetzungsrisiko der Änderung: mittel, weil die Laufzeitklassen von Befehlspuffer und Drawable erst im gebauten iOS-Lauf feststehen. Offenes Risiko unabhängig vom Compiler: CR-001 bis CR-004 und die Gerätewirkung.

## Entscheidungen dieses Reviews

Maßstab: `project-autonomy.md`, Plan 2.4, E-7, E-12, E-13, Roadmap-Abnahme 2.4.

- **T-006 und fehlende Messung nicht als Finding.** T-006 ist `- [ ]` mit `? wartet`. Fernseherbild, Einfrieren, Stift und Tempo stehen unter Ungeprüft.
- **Tests und fehlender App-Build nicht als Finding.** `AGENTS.md` setzt Tests aus. Die Übersetzbarkeit ist statisch geprüft.
- **Citra-Absturz Bug 8 nicht als Finding.** Der Citra-Code aus 2.3 ist nicht zurückgedreht. Citra startet den Mitschnitt nicht.
- **2.2 und 2.1 nicht verlangt.** CR-004 betrifft nur das Seitenverhältnis der einen kopierten Textur, nicht die iPad-Anordnung auf dem Fernseher.
- **Kopie stiehlt kein Spiel-`nextDrawable` und liest kein `currentDrawable`.** Mithören von `nextDrawable` gibt das Original-Drawable zurück. Die Fernseher-View ruft `nextDrawable` nur auf ihrer eigenen `CAMetalLayer`. Kein Finding dazu. CR-001 ist das fehlende Present dieses eigenen Drawables.
- **Geerbter Befehlspuffer-Swizzle kein Finding.** Auf diesem Mac ist die Laufzeitklasse `AGXG16XFamilyCommandBuffer`; `presentDrawable:` gehört `_MTLCommandBuffer`. `class_getInstanceMethod` plus `method_setImplementation` ändert die Superklasse. Der Plan verlangt prozessweite Hooks und Filter auf die Spiel-Layer. Jeder Ersatz ruft das Original. `CAMetalLayer.nextDrawable` und die drei `CAMetalDrawable.present…` gehören auf diesem Mac der jeweiligen Klasse selbst. Verworfen: CR nur wegen des geerbten Swizzles, ohne Bruch fremder Presents im Code. iOS-Klassen bleiben Ungeprüft.
- **Fremde Metal-Presents und die Fernseher-`MTKView`.** Ohne gemerkte Spiel-Layer oder bei anderer Layer folgt nur das Original, kein Blit. Die Fernseher-View präsentiert über `commandBuffer.present(drawable)` auf ihrer Layer. Kein Finding, dass der Hook die Fernseher-Presents absichtlich auf die Spiel-Layer legt. Ob iOS dieselben Klassen trifft, Ungeprüft.
- **Working Tree:** Signatur, Bundle und Team gehören nicht zu 2.4. Maßgeblich ist `22f2290f`.
- **`documentation.md` und `features.md`:** Langsamer-Satz und Brems-Satz sind weg, gemessen gutes Tempo wird nicht behauptet. Kein Finding.
- **Größe 0 der Zeichenfläche:** `startMetalTapIfPossible` liefert `false`, die Sitzung fällt auf Weg 1. `updateAirPlay` legt vorher das Layout. Kein Finding nur deshalb, analog zur Citra-Größe aus 2.3 nach dem dortigen Fix. Ob der erste Aufruf die Fläche noch ohne Größe trifft, Ungeprüft.

## Prioritäten

1. CR-001 — Fernseher-Drawable nach `nextDrawable` immer präsentieren oder freigeben
2. CR-003 — Drawable-Present erst nach abgeschlossenem eigenen Blit
3. CR-002 — Zieltextur nicht gleichzeitig schreiben und auf dem Fernseher lesen
4. CR-004 — Seitenverhältnis der Fernseher-`MTKView` wie `scaleAspectFit`
5. CR-005 — ungelesenes `gameMetalView` entfernen

## Ungeprüft

- Kein Build der App, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder iOS-Gerät. Eine Metal-Laufzeitprobe lief nur auf diesem Mac (Befehlspuffer- und Drawable-Klassen, Swizzle der Superklasse).
- Laufzeitklasse von `MTLCommandBuffer` und `CAMetalDrawable` auf iPhone/iPad, und ob dieselben Present-Selektoren dort Objective-C-Methoden sind.
- Ob PS2, PCSX2, MoltenVK/Vulkan, Vita und PSP-Renderer über `presentDrawable:` oder über `drawable.present` zeigen.
- Ob `PCSX2MetalView` und `Vita3KMetalView` zur Laufzeit `CAMetalLayer` tragen.
- Ob der Fernseher jedes Bild neu zeigt und nicht einfriert. T-006.
- Tempo mit und ohne Vollbildkopie. T-006.
- DS-Stift, 1.1-Spiegelung und 1.2-Wechsel am Gerät nach 2.4.
- Ob der erste `updateAirPlay` die Zeichenfläche noch mit Größe `≤ 1` sieht und die Sitzung deshalb auf Weg 1 bleibt.
- Ob `MTKView.currentDrawable` intern `nextDrawable` holt. Die reparierte Kopie ruft die Eigenschaft nicht auf.
- Tests: ausgesetzt, kein Test-Target.
- Working Tree enthält fremde uncommittete Änderungen außerhalb des 2.4-Codes; die wurden nicht als 2.4-Stand gewertet.

## CR-Review 2026-12-31

Maßstab: Entscheidungen in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig, wenig Änderung am Original, einfachste Lösung. Die Kennungen CR-001 bis CR-005 bleiben. Es gibt keine neue CR-ID. Der Status in der Tabelle bleibt `offen`.

Dieses CR-Review prüft das Review-Dokument als Eingabe für `plan-run` (Spalte CR-Umsetzung). Es ist kein neues Code-Review. Jedes Finding wurde am genannten Code in HEAD `c078991e` gegengelesen; der 2.4-Produktcode in `AirPlayMetalFrameTap.swift` und `AirPlayPictureDisplay.swift` entspricht weiter `22f2290f`. Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät. Das iOS-SDK dieses Macs bestätigt: `CAMetalLayer.nextDrawable` blockiert, Standard höchstens drei Drawables; `MTLDrawable` hat öffentliches `present`; `CAMetalDrawable` muss präsentiert und freigegeben werden, damit die Layer-Textur wiederverwendet wird; Standard-`contentsGravity` ist `resize`.

Kaltstarttauglichkeit vorher: etwa 20 %. Alle fünf Findings nannten Fundstelle und Lücke, ließen aber die Umsetzung offen: CR-001 Present oder Freigabe, CR-002 zwei Texturen oder Halten in der Fernseher-View, CR-003 Warten auf der Kopier-Queue oder Present nach Completed-Handler ohne genannten Thread, CR-004 Layer-Layout oder Letterbox-Blit, CR-005 ohne Dateibindung über die Empfehlung hinaus. `plan-run` sucht Checkboxen und Task-IDs; beides fehlt, ohne die CR-IDs und den Erledigt-Marker zu binden. Nachher: 100 %. Jedes Finding hat Datei, genaue Änderung und prüfbares Abnahmekriterium der CR-Umsetzung. Die CR-Umsetzung ist ohne Rückfrage startbar.

### Entscheidungen

- **CR-001 bleibt und ist bestätigt.** `presentLatestTexture` holt `layer.nextDrawable()` und kehrt bei Größe 0 oder fehlendem Encoder zurück, ohne Present. Verworfen: das Finding streichen, weil der Fehlerpfad selten ist.
- **CR-001 Umsetzung: nach dem Holen immer präsentieren.** Öffentlicher Weg ist Present, nicht ein privates Zurückgeben. Fehlerpfade rufen `drawable.present()`. Der Erfolgspfad bleibt `commandBuffer.present(drawable)`. Verworfen: das Drawable ohne Present fallen lassen; Encoder vor `nextDrawable` als einzige Pflicht; ein leerer zweiter Befehlspuffer nur zum Freigeben, obwohl `MTLDrawable.present` reicht.
- **CR-002 bleibt und ist bestätigt.** Eine `destinationTexture` wird vom Spiel-Blit beschrieben und von der Fernseher-View auf einer anderen Queue gelesen. `latestTexture` liefert dieselbe Instanz schon während des nächsten Schreibens. `handleTapSuccess` läuft nach dem Spiel-GPU-Ende, der Fernseher-Blit danach ist erneut asynchron. Verworfen: das Finding streichen, weil Zerreißen am Gerät `? wartet`.
- **CR-002 Umsetzung: zwei Zieltexturen im Wechsel, Fernseher-View hält die gelesene Textur bis zum eigenen Completed-Handler.** Der nächste Spiel-Blit schreibt die andere Textur. Sind beide gehalten, entfällt der Kopierversuch ohne Warten. Verworfen: nur eine Textur und die Fernseher-View eine CPU- oder GPU-Kopie halten lassen, ohne zweiten Schreibpuffer; drei Texturen als Erstweg; `waitUntilCompleted` zwischen Spiel und Fernseher.
- **CR-003 bleibt und ist bestätigt.** Im Drawable-Present-Pfad committet der Mitschnitt den eigenen Blit und der Hook ruft sofort das Original-Present. Die `CAMetalDrawable`-Textur gilt nur bis zum Present. Der Befehlspuffer-Pfad von Libretro ist davon nicht betroffen. Verworfen: das Finding streichen, weil der Plan den sofortigen Original-Present erlaubte; die Textur nach Present weiter als gültig behandeln.
- **CR-003 Umsetzung: Original-Present auf den Completed-Handler des eigenen Kopier-Befehlspuffers verschieben. Kein Thread wartet.** Wenn Present auf dem Hauptthread läuft, darf Main nicht blockieren; deshalb kein `waitUntilCompleted` und kein Warten auf der Kopier-Queue im Hook. Der Hook kehrt zurück, das Original-IMP läuft genau einmal im Completed-Handler, das Spiel-Present findet statt. Die App präsentiert das Spiel-Drawable nicht selbst ein zweites Mal. Verworfen: `waitUntilCompleted` auf dem Hauptthread; Warten nur wenn Present nicht auf Main läuft, plus zweiter Pfad für Main; Present im Hook belassen und die GPU-Lesung für beendet halten.
- **CR-004 bleibt und ist bestätigt.** Die Fernseher-`MTKView` setzt `drawableSize` auf die Spieltextur. Standard-`contentsGravity` `resize` streckt das Drawable auf die kantenfüllende View. Weg 1 nutzt `scaleAspectFit`. 2.2 ist nicht verlangt; das Seitenverhältnis des einen kopierten Bildes ist es. Verworfen: das Finding streichen, weil 2.2 die Anordnung später ändert.
- **CR-004 Umsetzung: `contentMode`, `contentsGravity` und `autoResizeDrawable` an der Fernseher-View.** Die View bleibt kantenfüllend, der Rand entsteht durch Aspect-Fit auf schwarzem Grund. `drawableSize` bleibt die Spieltextur, der Blit bleibt 1:1. Verworfen: Letterbox-Blit in ein fernsehergroßes Drawable; die View selbst im Container aspect-fit legen; 2.2 vorziehen.
- **CR-005 bleibt und ist bestätigt.** `gameMetalView` wird nur gesetzt und geleert. `framebufferOnly` läuft über `framebufferView`. Verworfen: das Feld behalten, weil `arm` die View als Parameter braucht.
- **CR-005 Umsetzung: Feld und die beiden Zuweisungen entfernen.** `arm(layer:metalView:)` behält den Parameter für `applyFramebufferOnly`. Verworfen: das Feld lesen, um eine Nutzung vorzutäuschen.
- **Keine neue CR-ID.** Stil, fehlende Tests, fehlender Build, T-006, Bug 8, 2.2 und 2.1 bleiben außerhalb. Verworfen: CR-006 für eines dieser Themen.
- **T-006, Geräteprüfung, Fork und Tempo bleiben außerhalb.** Die CR-Umsetzung misst nicht und legt keinen Fork an. T-006 bleibt `- [ ]` mit `? wartet`. Verworfen: die Geräteprüfung als Aufgabe der CR-Umsetzung.
- **Doku und Architektur unverändert.** CR-004 stellt nur das Seitenverhältnis der bestehenden Fernseher-`MTKView` her. `documentation.md` nennt die Skalierung im Spielmenü bereits. Verworfen: E-13 oder die Anleitung in der CR-Umsetzung nachziehen.
- **Aufgabenkennung.** CR-001 bis CR-005 bleiben. Keine `T-`-IDs. Verworfen: die Findings in T-001 umbenennen.
- **Erledigt-Marker.** Die Spalte Status bleibt. Die CR-Umsetzung setzt jedes umgesetzte Finding auf `behoben`. Verworfen: Checkboxen wie im allgemeinen `plan-run`; den Status nur im Chat führen.
- **Priorität.** CR-001, dann CR-003, dann CR-002, dann CR-004, dann CR-005, wie im Review.

### Hinweise für die CR-Umsetzung

- CR-001, CR-003, CR-002, CR-004 und CR-005 umsetzen, in dieser Reihenfolge, genau nach der CR-Review-Bindung am jeweiligen Finding.
- CR-001: nur `presentLatestTexture()` in `AirPlayMetalFrameTap.swift`. Nach `nextDrawable` jedes Fehlerende mit `drawable.present()`. Erfolgspfad unverändert `commandBuffer.present(drawable)`.
- CR-003: nur der Drawable-Present-Pfad in derselben Datei. Eigenen Blit committen, Original-Present in `addCompletedHandler` dieses Puffers, Hook kehrt ohne Warten zurück. Kein `waitUntilCompleted`. Befehlspuffer-Pfad unverändert. Original-IMP genau einmal, kein eigener zweiter Present.
- CR-002: zwei Zieltexturen in derselben Datei, Wechsel nach GPU-Abschluss, `latestTexture` nur die veröffentlichte Textur, Fernseher-View hält die gelesene Textur bis zum Anzeige-Completed-Handler. Bei zwei gehaltenen Texturen Kopier-Fehlschlag ohne Warten.
- CR-004: nur `AirPlayMetalTextureView.configure()`: `contentMode = .scaleAspectFit`, `contentsGravity = .resizeAspect`, `autoResizeDrawable = false`. `addPictureCopyView` und Weg 1 nicht ändern. Kein Letterbox-Blit.
- CR-005: Feld `gameMetalView` und die Zuweisungen in `arm` und `disarm` entfernen. `applyFramebufferOnly` behalten.
- Keine neue Swift-Datei, kein Eintrag in `project.pbxproj`, Submodule unverändert, `gameMetalView` der Spielszene nicht umhängen.
- `documentation.md`, `.ai/features.md`, `architecture.md`, `device-checks.md` und `.ai/roadmap.md` nicht ändern.
- Abschnitt Ungeprüft, T-006, Geräteprüfung, Fork und Tempo nicht als umzusetzende Aufgaben behandeln. Die Prüfung bleibt fällig unter `.ai/manual-tasks/device-checks.md`.
- Nach jedem Finding den Status in der Tabelle auf `behoben` setzen.
- `.ai/roadmap.md` in der CR-Umsetzung nicht ändern. Danach endet die CR-Umsetzung. Review-Check folgt als nächster Prozessschritt.
- Die App in diesem Schritt nicht bauen und nichts als gebaut oder getestet melden.

### Verbliebene offene Punkte

_Keine_ für die CR-Umsetzung. Die Geräteprüfung 2.4 und T-006 bleiben fällig und gehören nicht zur CR-Umsetzung. Ob PS2 und Vulkan `drawable.present` nutzen, ob das Fernseherbild jedes Bild neu zeigt und ob das Tempo hält, bleibt Ungeprüft. Der aufgeschobene Original-Present in CR-003 kann den nächsten Spiel-`nextDrawable` verzögern, bis das vorherige Drawable präsentiert ist; das ist die Folge der gültigen Quelltextur, kein Warten auf dem Hauptthread.

## Review-Check 2026-12-31

Geprüfter Stand: Commit `58d9dcd20fc0a1c026c3224f9907c4a4c3caea3b` (`fix(airplay): present TV frames without reuse races`, Refs: 2.4). Isolierter Working Tree von HEAD, danach nur dieses Review-Dokument. Vergleich gegen Baseline `22f2290f967b85ab18fe76b9763784ac641ae18a`. Commits dazwischen: `c078991e` (Review-Dokument), `9821c5eb` (CR-Review), `58d9dcd2` (CR-Umsetzung).

| Finding | Status vorher | Status nachher |
|---|---|---|
| CR-001 | behoben | behoben |
| CR-002 | behoben | behoben |
| CR-003 | behoben | behoben |
| CR-004 | behoben | behoben |
| CR-005 | behoben | behoben |

Zusammenfassung: 0 neu `behoben` (bereits durch die CR-Umsetzung `behoben`), 0 `drift`, 0 Regressionen. Alle fünf Fundstellen zuordenbar; die CR-Review-Bindung am aktuellen Code erfüllt. CR-001: Fehlerpfade nach Fernseher-`nextDrawable` rufen `drawable.present()`. CR-002: zwei Zieltexturen, Veröffentlichung nach GPU-Abschluss, Fernseher-View hält die gelesene Textur. CR-003: Original-`drawable.present…` nur im Completed-Handler des eigenen Kopier-Puffers. CR-004: `scaleAspectFit`, `resizeAspect`, `autoResizeDrawable = false`. CR-005: Feld `gameMetalView` entfernt.

Nicht abgedeckte Änderungen an ursprünglich betroffenen Dateien: keine. Seit der Baseline geändert ist in den 2.4-Produktdateien nur `AirPlayMetalFrameTap.swift`, und zwar durch die fünf CR-Fixes. `AirPlayPictureDisplay.swift`, `AirPlayViewController.swift`, `AirPlayPictureCopy.swift`, `AirPlayCopyMetrics.swift`, `documentation.md`, `.ai/architecture.md`, `.ai/features.md`, `.ai/manual-tasks/device-checks.md`, `project.pbxproj` und `Config-TV.xcconfig` sind seit der Baseline unverändert.

Prozessänderungen der Kette, keinem Finding zuzuordnen und ohne Produktwirkung: Review-Dokument inklusive CR-Review und Status `behoben`, Roadmap-Zellen, Protokoll in `.ai/autonomous-decisions.md`.

Empfehlung erneutes Code-Review: nein. Fünf Findings, zuordenbar, behoben ohne Regression, kein neuer Produktcode außerhalb der CR-Umsetzung.

Ungeprüft wie beim Review: kein Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät; Fernseherbild, Einfrieren, DS-Stift, Tempo, iOS-Laufzeitklassen der Present-Selektoren, Citra/`SIMULATOR`, Release ohne `DEBUG`/`SIDE_LOAD`. T-006 und die Geräteprüfung 2.4 bleiben fällig. Kein Finding nur deshalb.
