# Code-Review 1.1 — Spiegelung zeigt dieselbe Anordnung wie das iPad

> **Inhalt:** Findings und Abgleich der Roadmap-Aufgabe 1.1 gegen den Umsetzungsstand, einschließlich Abnahmekriterien, Übersetzbarkeit und ungeprüfter Punkte.

**Baseline:** Commit `c615f550f843b14a7763fa42124e6c0cdb9d6ae5` (`fix(airplay): keep skin layout while mirroring`, Refs: 1.1). Geprüfte Task-Datei: `.ai/roadmap.md`, Abschnitt „1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad“. Größe S, kein separates Plan-Dokument. Diff `HEAD~1..HEAD` entspricht diesem Commit. Working Tree danach: nur `.ai/roadmap.md` uncommittet (Zelle Code-Review `🚧 WIP 2026-12-30`); die Review bezieht sich auf den Code in `c615f550`.

| ID | Kategorie | Schweregrad | Status | Kurzbeschreibung |
|----|-----------|-------------|--------|------------------|
| CR-001 | Aufgaben-Abgleich | niedrig | offen | `documentation.md` nennt die Voreinstellung „AirPlay-Vollbildmodus an“ nicht |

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
- **Empfehlung:** In `documentation.md` beim Schalter den aktuellen Standard nennen, im Stil der Neueinrichtung, ohne Upgrade-Hinweis. Beispielinhalt: Der Schalter ist nach der Einrichtung eingeschaltet.
- **Abnahmekriterium:** `documentation.md` sagt beim AirPlay-Vollbildmodus, dass er nach der Einrichtung eingeschaltet ist. Der übrige Text zu Spiegelung und Vollbild bleibt inhaltlich gleich.

## Prioritäten

1. CR-001 — Anwenderdoku um die Voreinstellung ergänzen.

## Ungeprüft

- Kein Build, keine Typprüfung durch den Compiler, kein Lauf auf Simulator oder Gerät.
- Ob der Fernseher ohne Vollbildmodus wirklich das Gerätebild spiegelt (verstecktes externes Fenster, ab iOS 27 zusätzlich `registerAirPlayScene`). Das gehört zur Geräteprüfung 1.1 und zu den Verdachtsfällen in 1.2.
- Citra auf dem Simulator ist nicht verfügbar (`SIMULATOR`); 3DS nur am Gerät.
- Release ohne `DEBUG`/`SIDE_LOAD`: Mitgliedschaft; die neue Bedingung berücksichtigt `PurchaseManager.isMember` bereits.
- iPhone nur optional in der Geräteanleitung; die Abnahme nennt das iPad.
