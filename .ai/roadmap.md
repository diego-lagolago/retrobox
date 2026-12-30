# RetroBox — Roadmap

> **Inhalt:** Was als Nächstes umgesetzt wird und in welchem Prozessschritt jede Aufgabe steht: AirPlay, Synchronisierung, Spielmenü, Rebranding, dazu offene Entscheidungen. Erledigt: [`roadmap-done.md`](./roadmap-done.md). Ideen: [`backlog.md`](./backlog.md). Ist-Stand: [`features.md`](./features.md). Regeln und Spalten: [`task-tracking.md`](./standards/task-tracking.md) → Roadmap.

## Fällige manuelle Prüfungen

- [ ] 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad — [Anleitung](./manual-tasks/device-checks.md)
- [ ] 1.2 Bild wechselt zuverlässig — [Anleitung](./manual-tasks/device-checks.md)
- [ ] 2.3 Prototyp: Spielbild gleichzeitig auf iPad und Fernseher — [Anleitung](./manual-tasks/device-checks.md)
- [ ] 2.4 Vollbildkopie bremst das Spiel nicht — Weg 2 ohne Einfrieren bestätigt; Tempo-Zahlen noch offen — [Anleitung](./manual-tasks/device-checks.md)
- [ ] 6.1 App heißt RetroBox und zeigt das Cartridge-Icon — [Anleitung](./manual-tasks/device-checks.md)

Grundlage ist die Funktionsliste des Benutzers vom 2026-12-30, abgeglichen mit [`features.md`](./features.md) und dem Code. Befunde stammen aus dem Lesen des Codes und sind nicht am Gerät geprüft, außer es steht dabei. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

## Offene Entscheidungen

_Keine._

## 1. AirPlay: iPad spiegeln

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 1.1 | Spiegelung zeigt bei DS und 3DS dieselbe Anordnung wie das iPad | S | – | – | 2026-12-30 | [2026-12-30](./code-review-1.1-airplay-mirror-2026-12-30.md) | 2026-12-30 | 2026-12-30 | 2026-12-30 |
| 1.2 | Bild wechselt beim Verbinden, Trennen und Umschalten zuverlässig | M | [2026-12-30](./feature-tasks/airplay-picture-handoff.md) | 2026-12-30 | 2026-12-30 | [2026-12-30](./code-review-airplay-picture-handoff-2026-12-30.md) | 2026-12-30 | 2026-12-30 | 2026-12-30 |

### 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad

- **Befund:** `PlayViewController.updateDualScreenViews` nimmt das AirPlay-Layout, sobald ein externer Bildschirm verbunden ist (`ExternalSceneDelegate.isAirPlaying`). Ob der „AirPlay-Vollbildmodus“ eingeschaltet ist, prüft die Stelle nicht. Ohne Vollbildmodus ersetzt das AirPlay-Layout deshalb die Anordnung des Skins, und zwar mit einer Bildgröße, die nie gesetzt wurde oder aus einem früheren Vollbildlauf stammt. Das passt zu allen drei gemeldeten Fehlern: Anordnung nicht übernommen, Bildschirme schwarz, beide Bildschirme auf einer Zone.
- **Soll:** Das AirPlay-Layout gilt nur, wenn das Spielbild wirklich auf dem Fernseher liegt.
- **Abnahme:**
  - Vollbildmodus aus, DS und 3DS: Der Fernseher zeigt dasselbe wie das iPad, mit Skin und Tasten. Beide Bildschirme sind auf beiden Geräten sichtbar.
  - Skin wechseln, drehen und Bildschirme tauschen ändern beide Bilder gleich.
  - Finger und Stift treffen den Touchscreen auf dem iPad an der richtigen Stelle.
  - Der Vollbildmodus verhält sich wie vorher. Das Bild auf beiden Geräten kommt dort mit 2.3 und den Folgeaufgaben.
  - `documentation.md` entspricht dem neuen Verhalten.

### 1.2 Bild wechselt zuverlässig

- **Befund, Verdacht:**
  - Die App reagiert auf das Verbinden womöglich, bevor `ExternalSceneDelegate` bereit ist. Delta wartet an dieser Stelle ausdrücklich.
  - Beim Trennen holt `updateAirPlay` das Bild nur zurück, wenn der Controller des externen Fensters noch existiert. Sonst bliebe das iPad schwarz.
  - `registerAirPlayScene` meldet die externe Szene ab iOS 27 immer an, auch ohne Vollbildmodus. Delta schaltet sie passend zur Einstellung.
- **Abnahme:**
  - AirPlay vor dem Spiel, im Spiel und im Menü verbinden und trennen: Das Bild ist jedes Mal am richtigen Ort, kein Bildschirm bleibt schwarz.
  - Dasselbe beim Umschalten des Vollbildmodus und nach einem Wechsel in den Hintergrund.
  - Geprüft mit DS, 3DS und einem System mit einem Bildschirm.
  - `documentation.md` entspricht dem neuen Verhalten.

## 2. AirPlay: Vollbildmodus

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 2.3 | Prototyp: Spielbild gleichzeitig auf iPad und Fernseher | M | [2026-12-30](./feature-tasks/airplay-simultaneous-picture.md) | 2026-12-30 | 2026-12-30 | [2026-12-31](./code-review-airplay-simultaneous-picture-2026-12-30.md) | 2026-12-31 | 2026-12-31 | 2026-12-31 |
| 2.4 | Vollbildkopie bremst das Spiel nicht | M | [2026-12-31](./feature-tasks/airplay-copy-without-slowdown.md) | 2026-12-31 | 2026-12-31 | [2026-12-31](./code-review-airplay-copy-without-slowdown-2026-12-31.md) | 2026-12-31 | 2026-12-31 | 2026-12-31 |
| 2.2 | Fernseher übernimmt die Anordnung vom iPad, eigene AirPlay-Einstellungen entfallen | M |  |  |  |  |  |  |  |
| 2.1 | Spielbild in der Auflösung des Fernsehers zeichnen | M |  |  |  |  |  |  |  |

### 2.3 Prototyp: Spielbild auf beiden Geräten

- **Entschieden (2026-12-30):** Das iPad zeigt in jedem Modus beide Bildschirme und bleibt per Finger und Stift bedienbar (siehe [`architecture.md`](./architecture.md) → E-7).
- **Befund:** Im Vollbildmodus verschiebt `updateAirPlay` das eine Spielbild vom iPad auf den Fernseher. Das iPad zeigt dann kein Bild.
- **Ansatz, zu prüfen:** Das Bild bleibt auf dem iPad, der Fernseher bekommt je Frame eine Kopie des Bereichs mit beiden Bildschirmen. Anordnung und Touch blieben damit unverändert, 2.2 würde deutlich kleiner. Deshalb steht diese Aufgabe vor 2.2.
- **Risiken:** Für Libretro ist voraussichtlich ein eigener Fork nötig, den der Benutzer anlegt. Citra liegt nur als fertiges Framework vor, dort ist ein anderer Weg nötig. Die Kopie darf das Spiel nicht bremsen (siehe 3.1).
- **Abnahme:**
  - Ein DS-Spiel läuft gleichzeitig auf iPad und Fernseher, der Touchscreen ist auf dem iPad per Stift bedienbar.
  - Tempo mit und ohne Kopie ist gemessen, der Weg für Libretro und Citra steht in [`architecture.md`](./architecture.md) → Entscheidungen.
  - Die Umsetzung ist als 2.4 und folgende mit Größe eingetragen, 2.2 und 2.1 sind an das Ergebnis angepasst.
- **Stand 2026-12-31:** Funktional abgenommen. Spätere Messung: Weg 1 zeigt bei PS1, PS2, PSP, DS und Azahar ein laufendes Bild. Weg 2 friert nach dem ersten Bild ein. Weg 3 bleibt schwarz. Azahar läuft bei AirPlay. Citra stürzte damals bei AirPlay ab. Nach 2.4 kein Absturz mehr, dafür ein Hänger bis zum iPad-Neustart. Siehe [`architecture.md`](./architecture.md) → E-12 und [`bugs.md`](./bugs.md) → Bug 8. Der damalige Code stand auf Weg 1.

### 2.4 Vollbildkopie bremst das Spiel nicht

- **Befund (2026-12-31):** PS1, PS2 und PSP: Weg 1 gut, Weg 2 friert nach dem ersten Bild ein, Weg 3 schwarz. DS danach ebenso, Weg 1 dort weiter langsam. Azahar läuft bei AirPlay. Citra stürzt bei AirPlay ab. Ohne Vollbildmodus spiegeln die geprüften Emulatoren. Der Fehler am oberen 3DS-Bildschirm erscheint auch auf dem Gerät und gehört nicht zu AirPlay. Die erste DS-Lesung, Weg 2 sei ein laufendes Bild mit 50–60 Kopien je Sekunde und 0 ms, gilt nicht mehr. Citra-Absturz: [`bugs.md`](./bugs.md) → Bug 8.
- **Gewählt (2026-12-31):** Weg 2 bleibt bevorzugt, aber erst wenn das Einfrieren behoben ist. Siehe [`architecture.md`](./architecture.md) → E-12, abgelöst durch E-13. Der ausgelieferte Nicht-Citra-Code ist der reparierte Present-Mitschnitt.
- **Soll:** Im Vollbildmodus bleibt das Spielbild auf iPad und Fernseher. Das Tempo ist nicht schlechter als ohne die Kopie. Der Fernseher zeigt jedes Bild neu.
- **Hängt ab von:** 2.3.
- **Stand 2026-12-31:** Weg 2 läuft im Vollbildmodus ohne Einfrieren, vom Benutzer an mehreren Emulatoren geprüft. Der Fix steht. Tempo-Zahlen und die übrigen Einzelschritte der Geräteprüfung sind in dieser Meldung nicht genannt. Ausgelieferter Nicht-Citra-Weg ist der reparierte Present-Mitschnitt. Siehe [`architecture.md`](./architecture.md) → E-13. Citra stürzt bei AirPlay nicht mehr ab, hing aber so fest, dass das iPad neu gestartet werden musste. Siehe [`bugs.md`](./bugs.md) → Bug 8. Bug 8 ist nicht Teil von 2.4.
- **Abnahme:**
  - DS, Azahar, PS1, PS2 und PSP im Vollbildmodus: iPad und Fernseher zeigen das laufende Spielbild, der Fernseher friert nicht ein. Beim DS trifft der Stift den Touchscreen.
  - Das Tempo mit Vollbildkopie ist nicht schlechter als ohne AirPlay.
  - Der gewählte Weg steht in [`architecture.md`](./architecture.md) → Entscheidungen.
  - `documentation.md` sagt nicht mehr, das Spiel laufe im Vollbildmodus langsamer.

### 2.2 Fernseher übernimmt die Anordnung vom iPad

- **Entschieden (2026-12-30):** Die freie Anordnung der Bildschirme aus dem Skin gilt auch im Vollbildmodus. „AirPlay-Skalierung“ und „AirPlay-Layout“ entfallen auf iPhone und iPad (siehe [`architecture.md`](./architecture.md) → E-6).
- **Befund, Anordnung:** Frei verschieben und skalieren lassen sich die Bildschirme im Editor für Flex-Skins (`FlexSkinSettingViewController`). Die Werte stehen im Skin. Ohne AirPlay rechnet `updateDualScreenViews` daraus schon heute die Lage beider Bildschirme in dem Rechteck aus, das beide umschließt (`getDualScreenViewFrame`). Der Vollbildmodus kann dieses Ergebnis verwenden, statt eigene Layouts zu berechnen.
- **Befund, oberer Bildschirm flacher und Text abgeschnitten:** Beim Layout „Nebeneinander“ übernimmt der obere DS-Bildschirm das Verhältnis der „AirPlay-Skalierung“, der Touchscreen bleibt fest bei 4:3. Bei „Vollbild“ oder „Breitbild“ auf einem iPad mit zweifacher Pixeldichte bekommt der Touchscreen 256 × 192 Pixel, genau wie das Original, der obere nur 256 × 144. Ein Viertel der Bildzeilen fehlt. Am Gerät bestätigt (2026-12-30): Mit „Standard (4:3)“ sind beide gleich hoch und gut lesbar, füllen den Fernseher aber nicht. Grund: Vergrößert wird nur nach der Höhe eines 4:3-Bilds, nicht auf die Breite des Fernsehers. Mit dem Wegfall der eigenen Layouts entfällt die Ursache.
- **Soll:** Der Fernseher zeigt den Bereich mit beiden Bildschirmen, ohne Skin, Tasten und Menü, so groß wie möglich und mittig. Zwei DS-Bildschirme nebeneinander füllen die ganze Breite, bei 1920 × 1080 also je 960 × 720 Pixel. Oben und unten bleibt dabei ein schwarzer Rand, weil nichts verzerrt wird. Der Rand ist in Ordnung, solange er beide Bildschirme gleich betrifft und keiner anders skaliert wird als der andere (vom Benutzer bestätigt, 2026-12-30).
- **Hängt ab von:** 2.3 und 2.4. 2.2 legt die Anordnung auf den Vollbildweg, nachdem 2.4 ein laufendes Fernseherbild ohne die Bremsung trägt.
- **Zu klären im Plan:**
  - Lücken zwischen den Bildschirmen im Skin: Sie würden das Bild auf dem Fernseher verkleinern.
  - Verhalten bei Systemen mit einem Bildschirm, wenn die Skalierung entfällt.
  - Gespeicherte Kürzel, Tastenbelegungen und Menüsortierungen, die auf die entfallenen Einstellungen zeigen.
  - Apple TV nutzt dieselben Auswahllisten für „TV-Layout“ und „TV-Skalierung“. Dort bleiben sie.
- **Abnahme:**
  - DS und 3DS: Jede im Flex-Editor erstellte Anordnung erscheint gleich auf dem Fernseher, auch nach Drehen, Skinwechsel und „Bildschirm wechseln“.
  - Nebeneinander ohne Lücke füllen beide DS-Bildschirme die volle Breite des Fernsehers und sind gleich hoch.
  - Beide Bildschirme haben die gleiche Qualität und das im Skin eingestellte Verhältnis. Bei gleicher Größe im Skin sind sie auf dem Fernseher gleich groß. Nichts ist abgeschnitten.
  - Das Menü ist auf dem Fernseher nicht zu sehen.
  - Die beiden AirPlay-Einstellungen erscheinen auf iPhone und iPad nirgends mehr.
  - `documentation.md` entspricht dem neuen Verhalten.

### 2.1 In der Auflösung des Fernsehers zeichnen

- **Befund:** `AirPlayViewController.addLibretroView` legt das Bild in der Größe des Originalsystems an und vergrößert es danach. Beide DS-Bildschirme teilen sich so auf einem iPad höchstens 512 × 384 Pixel. Sobald ein Bildschirm weniger Pixel bekommt als im Original, fehlen Teile der Schrift. In der Voreinstellung „Eingebettet“ bleiben dem kleinen Bildschirm rund 154 statt 256 Pixel Breite.
- **Hängt ab von:** 2.2.
- **Abnahme:**
  - Das Bild wird in der Auflösung des Fernsehers gezeichnet, kein Bildschirm bekommt weniger Pixel als im Original, soweit seine Größe im Skin es zulässt.
  - Text auf beiden Bildschirmen von DS und 3DS ist mindestens so gut lesbar wie in Delta.
  - Touch und Shader funktionieren weiter, das Tempo sinkt nicht spürbar.
  - `documentation.md` entspricht dem neuen Verhalten.

## 3. AirPlay: flüssig spielen

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 3.1 | Ursache für Ruckeln und Eingabeverzögerung messen | M |  |  |  |  |  |  |  |

### 3.1 Ursache messen

- **Verdacht, noch nicht belegt:**
  - Libretro rechnet, zeichnet und liest Eingaben auf dem Haupt-Thread. Wartet das Zeichnen auf den Takt des Fernsehers, wartet alles mit.
  - Libretro liest Bildfrequenz und Pixeldichte vom Bildschirm des iPads statt vom Fernseher. Ein iPad mit 120 Hz und ein Fernseher mit 60 Hz passen nicht zusammen.
  - Die App stellt für Libretro einen Tonpuffer von 200 ms ein und koppelt das Tempo an den Ton. Das verzögert mindestens den Ton.
  - Ein Teil der Verzögerung entsteht durch die Funkübertragung selbst und lässt sich in der App nicht beheben.
- **Vorgehen:** Der Agent baut die Messanzeige, der Benutzer misst am Gerät: dasselbe Spiel ohne AirPlay, gespiegelt und im Vollbildmodus, jeweils in RetroBox und Delta, einmal mit GBA und einmal mit DS, mit Controller.
- **Abnahme:** Messwerte und belegte Ursache stehen in [`architecture.md`](./architecture.md) → AirPlay. Die Aufgaben zur Behebung sind hier als 3.2 und folgende eingetragen, mit Angabe, ob ein Fork von Libretro nötig ist.

## 4. Synchronisierung von ROMs und Spielständen

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 4.1 | Vorhandenen iCloud-Sync auf iPhone und iPad prüfen | S | – | – |  |  |  |  |  |
| 4.2 | Spielstand auch beim Verlassen der App hochladen | M |  |  |  |  |  |  |  |

### 4.1 Vorhandenen iCloud-Sync prüfen

- **Befund:** Die gewünschte Synchronisierung in beide Richtungen gibt es bereits, aber über iCloud: ROMs, Spielstände, Save States, Skins und Einstellungen, mit Kopie der unterlegenen Fassung bei Konflikten. Sie ist nach der Installation ausgeschaltet und fehlt in den Sideload-Fassungen. Google Drive kann nur importieren.
- **Entschieden (2026-12-30):** iCloud ist der Weg für die Synchronisierung (siehe [`architecture.md`](./architecture.md) → E-5).
- **Voraussetzung:** bezahltes Apple-Entwicklerkonto (vorhanden), Schema `ManicEmuDebug`, eigener iCloud-Container (siehe [`architecture.md`](./architecture.md) → Lokaler Build), auf beiden Geräten dieselbe Apple-ID.
- **Umsetzung:** Der Agent schreibt Einrichtung und Prüfschritte nach `.ai/manual-tasks/`, der Benutzer führt sie aus.
- **Abnahme:**
  - Ein Save State und ein Spielstand vom iPad lassen sich auf dem iPhone fortsetzen, auch umgekehrt. Ein neues ROM erscheint auf dem zweiten Gerät.
  - Dauer und Fehler sind notiert, Fehler stehen in [`bugs.md`](./bugs.md).

### 4.2 Spielstand beim Verlassen der App hochladen

- **Befund:** Der Datei-Sync pausiert, solange ein Spiel läuft, und startet erst nach dem Beenden des Spiels. Wer die App aus dem Spiel heraus verlässt, lädt den Spielstand des Spiels also nicht hoch. Save States laufen über die Datenbank und sind davon nach dem Code nicht betroffen. Delta synchronisiert beim Wechsel in den Hintergrund und zurück.
- **Hängt ab von:** 4.1.
- **Risiko:** Ein halb geschriebener oder älterer Spielstand darf keinen neueren überschreiben.
- **Abnahme:**
  - Im Spiel speichern, App verlassen, auf dem zweiten Gerät öffnen: Der neue Spielstand ist da, sobald beide Geräte Internet hatten.
  - Ohne Internet oder bei gleichzeitigem Spielen auf beiden Geräten geht kein Spielstand verloren.
  - `documentation.md` entspricht dem neuen Verhalten.

## 5. Spielmenü

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 5.1 | Menü bleibt nach einer Einstellung offen | M |  |  |  |  |  |  |  |

### 5.1 Menü bleibt offen

- **Entschieden (2026-12-30):** Nach einer Auswahl schließt sich nur der Dialog der Einstellung, das Menü bleibt offen. Vorbild ist „Vorspulen“. Ausnahmen sind Save State erstellen und laden.
- **Befund:** Das Schließen ist je Option fest eingebaut (`hideSheetInGaming` in `Business/Games/Models/GameOptionPerform.swift`). „Vorspulen“ ruft es nicht auf. Beim AirPlay-Layout ist es technisch nicht nötig: Das Layout wird sofort bei der Auswahl gesetzt, nicht erst beim Schließen.
- **Risiko:** Bei offenem Menü ist das Spiel angehalten, und Libretro zeichnet dann kein neues Bild. Eine Änderung am Bild wäre erst nach dem Schließen zu sehen. Deshalb muss nach der Auswahl ein Bild neu gezeichnet werden, während das Spiel sonst angehalten bleibt.
- **Weiter schließen, vom Benutzer bestätigt (2026-12-30):** Aktionen, die das Spiel verlassen oder ein laufendes Spiel brauchen, schließen das Menü: Beenden, Neustart, Home-Menü, Disc wechseln, DS zuklappen und Pusten.
- **Abnahme:**
  - Jede Einstellung im Spielmenü lässt das Menü offen und zeigt den neuen Wert sofort an. Save State erstellen und laden schließen es.
  - Änderungen am Bild sind bei offenem Menü im sichtbaren Teil des Spiels und auf dem Fernseher zu sehen.
  - Nach dem Schließen läuft das Spiel weiter, auch bei Aufruf über ein Kürzel.
  - `documentation.md` entspricht dem neuen Verhalten.

## 6. Rebranding

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 6.1 | App heißt RetroBox und zeigt das Cartridge-Icon | M | – | – | 2026-12-30 |  |  |  |  |

### 6.1 App heißt RetroBox und zeigt das Cartridge-Icon

- **Entschieden (2026-12-30):** Sichtbarer Name ist RetroBox. Das Standard-Icon ist eine Cartridge (siehe [`architecture.md`](./architecture.md) → E-8).
- **Soll:** Auf iPhone, iPad, Apple TV und Apple Watch erscheint der Name RetroBox und das neue Standard-Icon. Deutsche und englische Texte nennen die App RetroBox.
- **Abnahme:**
  - Homescreen und App-Umschalter zeigen RetroBox und das Cartridge-Icon.
  - Startbildschirm und die Wortmarke in der Navigation zeigen RetroBox und die Cartridge.
  - Berechtigungsdialoge und sichtbare Texte auf Deutsch und Englisch nennen RetroBox, nicht Manic EMU.
  - Apple TV zeigt RetroBox, das Cartridge-Icon und das Top-Shelf-Bild mit Cartridge und Namen.
  - Die Apple Watch zeigt RetroBox und das Cartridge-Icon.
  - `documentation.md` entspricht dem neuen Namen.

## Referenzen

> Nicht Teil der Standardlektüre. Je erledigtem Abschnitt eine Zeile mit Link nach `roadmap-done.md`.

_Keine._
