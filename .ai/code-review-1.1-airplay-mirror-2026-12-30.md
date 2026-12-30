# Code-Review 1.1 — Spiegelung zeigt dieselbe Anordnung wie das iPad

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 1.1 gegen den Umsetzungsstand, einschließlich Abnahmekriterien, Übersetzbarkeit, CR-Review-Entscheidungen und ungeprüfter Punkte.

**Baseline:** Commit `c615f550f843b14a7763fa42124e6c0cdb9d6ae5` (`fix(airplay): keep skin layout while mirroring`, Refs: 1.1). Geprüfte Task-Datei: `.ai/roadmap.md`, Abschnitt „1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad“. Größe S, kein separates Plan-Dokument. Diff `HEAD~1..HEAD` entspricht diesem Commit. Working Tree danach: nur `.ai/roadmap.md` uncommittet (Zelle Code-Review `🚧 WIP 2026-12-30`); die Review bezieht sich auf den Code in `c615f550`.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Aufgaben-Abgleich | niedrig | behoben | `documentation.md` nennt die Voreinstellung „AirPlay-Vollbildmodus an“ nicht |

## Abgleich der Abnahmekriterien

Geprüft am Code in `c615f550`, nicht am Gerät.

| Kriterium | Ergebnis aus dem Code |
|---|---|
| Vollbildmodus aus, DS und 3DS: Fernseher zeigt dasselbe wie das iPad, mit Skin und Tasten. Beide Bildschirme auf beiden Geräten sichtbar. | Erfüllt, soweit der Code das hergibt. `usesCustomLayout` in `updateDualScreenViews` ist auf iOS nur noch wahr, wenn `PurchaseManager.isMember`, `Settings.defalut.airPlay` und `ExternalSceneDelegate.isAirPlaying` gelten — dieselbe Bedingung, unter der `updateAirPlay` das Spielbild auf den Fernseher legt und `ExternalSceneDelegate.updateScene` das externe Fenster zeigt. Ohne Vollbildmodus bleibt das Fenster versteckt, das Bild auf dem Gerät, und das Layout folgt dem Skin (Libretro über Skin-Frames, Citra über `updateViews` ohne `isAirPlay`). Ob iOS den versteckten Fensterinhalt wirklich durch die Gerätespiegelung ersetzt, ist am Gerät zu prüfen. |
| Skin wechseln, drehen und Bildschirme tauschen ändern beide Bilder gleich. | Erfüllt im Code. Skinwechsel (`SkinSettingsView` → `PlayViewController.updateSkin`), Drehen (`viewWillTransition` → `updateSkin`) und „Bildschirm wechseln“ (`Game.swapScreen` → `updateSkin`) laufen über `updateLibretroViews` bzw. `updateCitra3DSViews` nach `updateDualScreenViews`. Ohne Vollbildmodus gilt weiter der Skin-Pfad; die Spiegelung übernimmt das Gerätebild. Flex-Editor ruft nach dem Schließen ebenfalls `updateSkin` auf. |
| Finger und Stift treffen den Touchscreen auf dem iPad an der richtigen Stelle. | Erfüllt im Code. Ohne Vollbildmodus setzt der Skin-Pfad `touchInputFrame` aus den Skin-Frames (DS/Azahar). Citra nutzt die Skin-Rechtecke. Zuvor konnte bei verbundenem AirPlay der AirPlay-Pfad greifen, oft mit ungesetzter `aiplayScaledDimensions`. |
| Der Vollbildmodus verhält sich wie vorher. | Erfüllt im Code. Bei Mitgliedschaft, Schalter an und verbundenem Bildschirm bleibt der AirPlay-Layout-Zweig unverändert. tvOS-Zweig unverändert (`isAirPlaying \|\| tvHideSkin`). |
| `documentation.md` entspricht dem neuen Verhalten. | Teilweise. Spiegelung ohne Vollbildmodus, beide Bildschirme, Skinwechsel, Drehen, „Bildschirm wechseln“, Touch sowie Vollbild mit Skalierung und Layout sind beschrieben. Die Voreinstellung des Schalters fehlt (CR-001). |

Soll der Aufgabe: „Das AirPlay-Layout gilt nur, wenn das Spielbild wirklich auf dem Fernseher liegt.“ Die Umsetzung prüft dieselben Flags wie das Verschieben des Bildes, nicht die Superview der Spielansicht. Die bereits protokollierte Entscheidung dazu bleibt nachvollziehbar.

## Prüfbereiche

1. **Sicherheit:** Keine neuen Eingaben, keine Secrets, keine Rechteänderung.
2. **Runtime-Risiken:** Die neue Bedingung liest dieselben Quellen wie `updateAirPlay`. Kein neuer optionaler Unwrap. Frühe `guard`s im Layout unverändert.
3. **Toter Code:** Nichts Neues. Der tvOS-Zweig bleibt erreichbar.
4. **Duplizierung:** Die drei Flags stehen parallel in `updateAirPlay`, `ExternalSceneDelegate.updateScene` und jetzt in `updateDualScreenViews`. Für eine Änderung in der Originaldatei ist das der kleine Anschluss; kein Finding.
5. **Bad Practices:** Eine Zeile plus englischer Kommentar in der Originaldatei, kein Aufräumen, Stil des Originals.
6. **Lesbarkeit:** Der Kommentar beschreibt das Soll. `usesCustomLayout` bleibt der vorhandene Name.
7. **Fehlerbehandlung:** Unverändert. Bugs 4 und 5 (Cursor, Erfolgsmeldungen) stehen in `bugs.md` und gehören nicht zur 1.1-Anordnung; nicht erneut als Finding.
8. **Performance:** Kein zusätzlicher Pfad, kein Extra-Layout.
9. **Testabdeckung:** Tests sind im Projekt ausgesetzt, kein Test-Target. Kein Finding.
10. **Aufgaben-Abgleich:** Die gemeldete Ursache (AirPlay-Layout allein wegen `isAirPlaying`) ist behoben. Ist-Stand in `features.md` und `architecture.md` ist nachgezogen. Nebenbefunde 4 und 5 sind eingetragen. CR-001 betrifft die Anwenderdoku.

## Übersetzbarkeit

Die App wurde nicht gebaut. Statische Prüfung:

- Geändert ist nur `PlayViewController.swift`, bereits in den iOS- und tvOS-Targets. Keine neue Datei, `project.pbxproj` unverändert.
- Die neue Zeile steht in `#else` von `#if os(tvOS)`. tvOS kompiliert weiter `ExternalSceneDelegate.isAirPlaying || manicGame.tvHideSkin`. Der Stub `ExternalSceneDelegate` auf Apple TV bleibt unberührt.
- `PurchaseManager.isMember` ist unter `SIDE_LOAD || DEBUG` ein `static var`, sonst `private(set) static var` — beides als `Bool` lesbar. `ManicEmuDebug` setzt `DEBUG`.
- `Settings.defalut.airPlay` ist `@Persisted var airPlay: Bool`. `ExternalSceneDelegate.isAirPlaying` ist `static var` auf iOS und `static let` im tvOS-Stub; die neue Zeile gilt nur für iOS.
- `updateAirPlay` bleibt in `#if !os(tvOS)`. Keine neue API, kein iOS-27-Symbol in der Änderung.
- Übersetzungsrisiko der Änderung: gering. Offenes Risiko unabhängig davon: `registerAirPlayScene` mit `UISceneAccessory` ab iOS 27 (Aufgabe 1.2), in dieser Änderung nicht angefasst.

## CR-001

- **ID:** CR-001
- **Fundstelle:** `documentation.md`, Abschnitt „AirPlay-Vollbildmodus“ (Zeilen 19–25); zum Vergleich `Settings.airPlay` Voreinstellung `true` in `ManicEmu/ManicEmu/Sources/Business/Settings/Models/Settings.swift`
- **Kategorie:** Aufgaben-Abgleich
- **Schweregrad:** niedrig
- **Bezug (Task-ID):** 1.1
- **Beschreibung:** Die Anleitung beschreibt Spiegelung ohne Vollbildmodus und Übertragung mit Vollbildmodus und nennt den Ort des Schalters. Sie sagt nicht, dass „AirPlay-Vollbildmodus“ nach der Einrichtung eingeschaltet ist. `feature-docs.md` verlangt Standardwerte, soweit sie für die Funktion zutreffen. Ohne diesen Satz wirkt die neue Spiegelung wie der Normalfall, obwohl Anwender den Schalter zuerst ausschalten müssen. Die Geräteanleitung unter `.ai/manual-tasks/device-checks.md` nennt die Voreinstellung bereits.
- **Empfehlung:** In `documentation.md` im Abschnitt „AirPlay-Vollbildmodus“ den Absatz, der mit „Voraussetzung:“ beginnt, um genau diesen Satz ergänzen: „Der Schalter ist nach der Einrichtung eingeschaltet.“ Der Satz steht unmittelbar nach „Den Schalter finden Sie unter Einstellungen → Erweitert → AirPlay-Vollbildmodus.“ im selben Absatz. Stil der Neueinrichtung, ohne Upgrade-Hinweis. Nur diesen Satz einfügen. Jeder andere Satz in `documentation.md` bleibt unverändert. `.ai/features.md`, `architecture.md`, `.ai/manual-tasks/device-checks.md` und der App-Code bleiben bei der CR-Umsetzung unverändert. Mitgliedschaft und ein zusätzlicher Hinweis, den Schalter zum Spiegeln auszuschalten, gehören nicht zu diesem Finding: Der ausgeschaltete Zustand ist bereits beschrieben, und in den Debug- und Sideload-Builds ist der Schalter bedienbar.
- **Abnahmekriterium:** Im Abschnitt „AirPlay-Vollbildmodus“ enthält der Absatz mit „Voraussetzung:“ den Satz „Der Schalter ist nach der Einrichtung eingeschaltet.“ unmittelbar nach dem Satz zum Ort des Schalters. Jeder andere Satz in `documentation.md` ist unverändert. `.ai/features.md` bleibt unverändert.
- **CR-Umsetzung (2026-12-30):** Im Absatz „Voraussetzung:“ in `documentation.md` steht der Satz „Der Schalter ist nach der Einrichtung eingeschaltet.“ unmittelbar nach dem Satz zum Ort des Schalters. Kein anderer Satz in `documentation.md` geändert. `.ai/features.md`, `architecture.md`, `device-checks.md` und der App-Code unverändert. Status: `behoben`.
- **Review-Check (2026-12-30):** Fundstelle unverändert zuordenbar (Abschnitt „AirPlay-Vollbildmodus“, Absatz „Voraussetzung:“). Abnahmekriterium erfüllt: der festgelegte Satz steht unmittelbar nach dem Satz zum Ort des Schalters; übriger Text in `documentation.md` gegenüber der Baseline nur um diesen Satz ergänzt; `.ai/features.md` seit der Baseline unverändert. `Settings.airPlay` bleibt `@Persisted var airPlay: Bool = true`. Keine Regression. Status bleibt `behoben`.

## Prioritäten

1. CR-001 — Anwenderdoku um die Voreinstellung ergänzen.

## Ungeprüft

- Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.
- Ob der Fernseher ohne Vollbildmodus wirklich das Gerätebild spiegelt (verstecktes externes Fenster, ab iOS 27 zusätzlich `registerAirPlayScene`). Das gehört zur Geräteprüfung 1.1 und zu den Verdachtsfällen in 1.2.
- Citra auf dem Simulator ist nicht verfügbar (`SIMULATOR`); 3DS nur am Gerät.
- Release ohne `DEBUG`/`SIDE_LOAD`: Mitgliedschaft; die neue Bedingung berücksichtigt `PurchaseManager.isMember` bereits.
- iPhone nur optional in der Geräteanleitung; die Abnahme nennt das iPad.

## CR-Review 2026-12-30

Maßstab: Entscheidungen in `roadmap.md` und `architecture.md`, keine Daten verlieren, leicht rückgängig, wenig Änderung am Original, einfachste Lösung. Die Kennung CR-001 bleibt. Es gibt keine neue CR-ID.

Kaltstarttauglichkeit vorher: etwa 70 %. CR-001 nannte Datei, Abschnitt und Inhalt der Lücke, ließ aber Wortlaut, Einfügestelle und den Dateiumfang offen. Nachher: 100 %. CR-001 ist ohne Rückfrage startbar.

### Entscheidungen

- **Wortlaut:** Der einzufügende Satz lautet genau „Der Schalter ist nach der Einrichtung eingeschaltet.“ Verworfen: freie Formulierung mit gleichem Inhalt; Formulierung wie in `.ai/manual-tasks/device-checks.md` („Voreinstellung“). Der gebundene Satz macht die Abnahme eindeutig und folgt der Neueinrichtung.
- **Einfügestelle:** Im Absatz, der mit „Voraussetzung:“ beginnt, unmittelbar nach dem Satz zum Ort des Schalters, im selben Absatz. Verworfen: erster Satz des Abschnitts; eigener Absatz danach. So bleibt die übrige Beschreibung stehen, und der Standard steht beim Schalter.
- **Übriger Text:** Nur diesen einen Satz einfügen. Jeder andere Satz in `documentation.md` bleibt, einschließlich „AirPlay-Skalierung und AirPlay-Layout“. Verworfen: Abschnitt neu schreiben; zuerst den eingeschalteten Vollbildmodus beschreiben, weil das die Voreinstellung ist.
- **Ist-Stand:** `.ai/features.md` bleibt. Die beiden AirPlay-Modi stehen dort bereits. `task-tracking.md` verlangt, keine Werte aus dem Code abzuschreiben. Verworfen: den Standard analog zu iCloud in `features.md` eintragen; `architecture.md` um den Standard ergänzen.
- **Hinweis zum Ausschalten:** Nicht ergänzen. Der ausgeschaltete Zustand und die Spiegelung stehen schon im ersten Absatz des Abschnitts. Verworfen: Satz „Zum Spiegeln den Schalter ausschalten“; Umbau des Abschnitts.
- **Mitgliedschaft:** Nicht in die Anleitung. Release ohne Mitgliedschaft ist nicht der private Debug- und Sideload-Weg; die CR-Umsetzung soll die Anleitung nicht um das Original-Kaufmodell erweitern. Verworfen: Mitgliedschaft als Voraussetzung nennen; dafür eine neue CR-ID.
- **Aufgabenkennung:** CR-001 bleibt die stabile ID. Keine `T-`-IDs. Verworfen: CR-001 in T-001 umbenennen; zusätzlich T-001 vergeben.
- **Erledigt-Marker:** Die Spalte Status bleibt. Die CR-Umsetzung setzt CR-001 auf `behoben`. Verworfen: Checkboxen wie in `plan-run`; den Status nur im Chat führen.
- **Weitere Findings:** Keine neue CR-ID. Geräteprüfung, `registerAirPlayScene` (1.2) und Bugs 4 und 5 bleiben außerhalb der CR-Umsetzung. Verworfen: diese Punkte als Findings nachziehen; die Anleitung um Bugs 4 und 5 ergänzen.

### Hinweise für die CR-Umsetzung

- Nur CR-001 umsetzen, nur `documentation.md` ändern, genau den festgelegten Satz an der festgelegten Stelle einfügen.
- `.ai/features.md`, `architecture.md`, `device-checks.md`, `roadmap.md` und den App-Code nicht ändern.
- Keinen Satz streichen oder umformulieren.
- Nach der Änderung den Status von CR-001 in der Tabelle auf `behoben` setzen.

### Verbliebene offene Punkte

_Keine._ Die Geräteprüfung 1.1 bleibt fällig und gehört nicht zur CR-Umsetzung von CR-001.

## Review-Check 2026-12-30

Geprüfter Stand: Commit `cab6655c2d19b5baa976c4124d4a8cd1f5787113` (`docs(airplay): mention fullscreen default in the guide`, Refs: 1.1), Working Tree danach nur `.ai/roadmap.md` uncommittet (Zelle Review-Check `🚧 WIP 2026-12-30`). Vergleich gegen Baseline `c615f550f843b14a7763fa42124e6c0cdb9d6ae5`. Commits dazwischen: `9d1c4ba1` (Review-Dokument), `c5f0b8fe` (CR-Review), `cab6655c` (CR-Umsetzung). App-Code seit der Baseline unverändert.

| Finding | Status vorher | Status nachher |
|---|---|---|
| CR-001 | behoben | behoben |

Zusammenfassung: 0 neu `behoben`, 0 `drift`, 0 Regressionen. CR-001 blieb `behoben`; Empfehlung und Abnahmekriterium am aktuellen `documentation.md` bestätigt.

Nicht abgedeckte Änderungen an ursprünglich betroffenen Dateien: keine. `documentation.md` enthält nur die CR-001-Ergänzung. `PlayViewController.swift`, `.ai/features.md`, `.ai/architecture.md`, `.ai/manual-tasks/device-checks.md`, `.ai/bugs.md` und `Settings.swift` sind seit der Baseline unverändert.

Prozessänderungen der Kette, keinem Finding zuzuordnen und ohne Produktwirkung: Review-Dokument, Roadmap-Zellen, Protokoll in `.ai/autonomous-decisions.md`.

Empfehlung erneutes Code-Review: nein. Ein Finding, zuordenbar, behoben ohne Regression, kein neuer Produktcode.

Ungeprüft wie beim Review: kein Build, keine Typprüfung, kein Lauf auf Simulator oder Gerät; Spiegelung ohne Vollbildmodus, Citra/`SIMULATOR`, Release ohne `DEBUG`/`SIDE_LOAD`, iPhone nur optional. Die Geräteprüfung 1.1 bleibt fällig.
