# Retrobox — Roadmap

> **Inhalt:** Was als Nächstes umgesetzt wird und in welchem Prozessschritt jede Aufgabe steht: AirPlay, Synchronisierung, Spielmenü, dazu offene Entscheidungen. Erledigt: [`roadmap-done.md`](./roadmap-done.md). Ideen: [`backlog.md`](./backlog.md). Ist-Stand: [`features.md`](./features.md). Regeln und Spalten: [`task-tracking.md`](./standards/task-tracking.md) → Roadmap.

## Fällige manuelle Prüfungen

_Keine._

Grundlage ist die Funktionsliste des Benutzers vom 2026-12-30, abgeglichen mit [`features.md`](./features.md) und dem Code. Befunde stammen aus dem Lesen des Codes und sind nicht am Gerät geprüft, außer es steht dabei. Pfade relativ zu `ManicEmu/ManicEmu/Sources/`.

## Offene Entscheidungen

| Nr. | Frage | Vorschlag |
|---|---|---|
| 2.2 | Reichen „Nebeneinander“ und „Gestapelt“ in guter Qualität, oder sollen die Bildschirme auf dem Fernseher frei verschiebbar und skalierbar sein? | Erst 1.1 und 2.1 am Gerät prüfen, dann entscheiden. Delta bietet in den Einstellungen auch nur untereinander und nebeneinander, freie Anordnung nur über eigene AirPlay-Skins (experimentell). |
| 2.3 | Reicht die Spiegelung aus 1.1, oder soll das Spiel im Vollbildmodus gleichzeitig auf iPad und Fernseher laufen? | Erst 1.1 am Gerät prüfen. Der Vollbildmodus auf beiden Geräten braucht voraussichtlich einen Fork von Libretro. |
| 4.1 | Reicht iCloud als Weg für die Synchronisierung, oder muss es Google Drive sein? | iCloud, der Sync ist schon eingebaut. Google Drive steht im [`backlog.md`](./backlog.md). |

## 1. AirPlay: iPad spiegeln

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 1.1 | Spiegelung zeigt bei DS und 3DS dieselbe Anordnung wie das iPad | S | – | – |  |  |  |  |  |
| 1.2 | Bild wechselt beim Verbinden, Trennen und Umschalten zuverlässig | M |  |  |  |  |  |  |  |

### 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad

- **Befund:** `PlayViewController.updateDualScreenViews` nimmt das AirPlay-Layout, sobald ein externer Bildschirm verbunden ist (`ExternalSceneDelegate.isAirPlaying`). Ob der „AirPlay-Vollbildmodus“ eingeschaltet ist, prüft die Stelle nicht. Ohne Vollbildmodus ersetzt das AirPlay-Layout deshalb die Anordnung des Skins, und zwar mit einer Bildgröße, die nie gesetzt wurde oder aus einem früheren Vollbildlauf stammt. Das passt zu allen drei gemeldeten Fehlern: Anordnung nicht übernommen, Bildschirme schwarz, beide Bildschirme auf einer Zone.
- **Soll:** Das AirPlay-Layout gilt nur, wenn das Spielbild wirklich auf dem Fernseher liegt.
- **Abnahme:**
  - Vollbildmodus aus, DS und 3DS: Der Fernseher zeigt dasselbe wie das iPad, mit Skin und Tasten. Beide Bildschirme sind auf beiden Geräten sichtbar.
  - Skin wechseln, drehen und Bildschirme tauschen ändern beide Bilder gleich.
  - Touch trifft den unteren Bildschirm an der richtigen Stelle.
  - Der Vollbildmodus verhält sich wie vorher.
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
| 2.1 | Scharfes, unverzerrtes Bild auf dem Fernseher | M |  |  |  |  |  |  |  |
| 2.2 | Bildschirme auf dem Fernseher anordnen | M | ⏸ wartet |  |  |  |  |  |  |
| 2.3 | Prototyp: Spielbild gleichzeitig auf iPad und Fernseher | M | ⏸ wartet |  |  |  |  |  |  |

### 2.1 Scharfes, unverzerrtes Bild

- **Befund, Auflösung:** `AirPlayViewController.addLibretroView` legt das Bild in der Größe des Originalsystems an und vergrößert es danach. Beispiel DS auf einem iPad mit zweifacher Pixeldichte: Beide Bildschirme teilen sich 512 × 384 Pixel. Der kleine Bildschirm im eingebetteten Layout, auch die Voreinstellung, bekommt davon 30 % der Breite, also rund 154 Pixel für 256 Pixel des Originals. Text wird dadurch unlesbar, bevor das Bild auf dem Fernseher vergrößert wird.
- **Befund, Seitenverhältnis:** Der obere Bildschirm übernimmt das Verhältnis der gewählten „AirPlay-Skalierung“, der untere bleibt bei 4:3. Bei „Vollbild“ ist der obere also verzerrt. Vergrößert wird nur nach der Höhe, breite Bilder können seitlich abgeschnitten werden.
- **Abnahme:**
  - Das Bild wird in der Auflösung des Fernsehers gezeichnet.
  - Text auf beiden Bildschirmen von DS und 3DS ist in jedem Layout lesbar, soweit die Größe es zulässt, und mindestens so gut wie in Delta.
  - Beide Bildschirme behalten das Seitenverhältnis des Originals, außer der Anwender wählt eine Verzerrung. Nichts ist abgeschnitten.
  - Touch und Shader funktionieren weiter.
  - `documentation.md` entspricht dem neuen Verhalten.

### 2.2 Bildschirme anordnen

- **Befund:** Untereinander und nebeneinander gibt es schon: Spielmenü → „AirPlay-Layout“ → „Gestapelt (Vertikal)“ und „Nebeneinander (Horizontal)“, dazu Groß+Klein, Eingebettet und Einzelbildschirm. „Bildschirm wechseln“ tauscht die Reihenfolge. Voreingestellt ist „Eingebettet (Unten-Rechts)“, dabei liegt der untere Bildschirm auf dem oberen. Freies Verschieben fehlt. Das Layout gilt für alle Spiele gemeinsam.
- **Hängt ab von:** 2.1 und der Entscheidung oben.
- **Abnahme:** wird nach der Entscheidung im Plan festgelegt, mindestens: DS und 3DS lassen sich ohne Überlappung unter- und nebeneinander anordnen, `documentation.md` entspricht dem neuen Verhalten.

### 2.3 Prototyp: Spielbild auf beiden Geräten

- **Befund:** Im Vollbildmodus wird das eine Spielbild vom iPad auf den Fernseher verschoben. Das iPad zeigt dann kein Bild, das ist die Bauart und kein Einzelfehler. Delta zeigt in dem Fall ebenfalls nur einen Hinweis auf dem iPad, lässt in der Voreinstellung aber den Touchscreen dort.
- **Ziel:** klären, ob und wie das Bild ohne spürbaren Tempoverlust doppelt ausgegeben werden kann, bei Libretro-Kernen und bei Citra.
- **Abnahme:** Ergebnis und Entscheidung stehen in [`architecture.md`](./architecture.md) → Entscheidungen, Folgeaufgaben sind mit Größe eingetragen.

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
- **Vorgehen:** Der Agent baut die Messanzeige, der Benutzer misst am Gerät: dasselbe Spiel ohne AirPlay, gespiegelt und im Vollbildmodus, jeweils in Retrobox und Delta, einmal mit GBA und einmal mit DS, mit Controller.
- **Abnahme:** Messwerte und belegte Ursache stehen in [`architecture.md`](./architecture.md) → AirPlay. Die Aufgaben zur Behebung sind hier als 3.2 und folgende eingetragen, mit Angabe, ob ein Fork von Libretro nötig ist.

## 4. Synchronisierung von ROMs und Spielständen

| Nr. | Aufgabe | Größe | Plan | Plan-Review | Umsetzung | Code-Review | CR-Review | CR-Umsetzung | Review-Check |
|---|---|---|---|---|---|---|---|---|---|
| 4.1 | Vorhandenen iCloud-Sync auf iPhone und iPad prüfen | S | – | – |  |  |  |  |  |
| 4.2 | Spielstand auch beim Verlassen der App hochladen | M |  |  |  |  |  |  |  |

### 4.1 Vorhandenen iCloud-Sync prüfen

- **Befund:** Die gewünschte Synchronisierung in beide Richtungen gibt es bereits, aber über iCloud: ROMs, Spielstände, Save States, Skins und Einstellungen, mit Kopie der unterlegenen Fassung bei Konflikten. Sie ist nach der Installation ausgeschaltet und fehlt in den Sideload-Fassungen. Google Drive kann nur importieren.
- **Voraussetzung:** bezahltes Apple-Entwicklerkonto, Schema `ManicEmuDebug`, eigener iCloud-Container (siehe [`architecture.md`](./architecture.md) → Lokaler Build), auf beiden Geräten dieselbe Apple-ID.
- **Umsetzung:** Der Agent schreibt Einrichtung und Prüfschritte nach `.ai/manual-tasks/`, der Benutzer führt sie aus.
- **Abnahme:**
  - Ein Save State und ein Spielstand vom iPad lassen sich auf dem iPhone fortsetzen, auch umgekehrt. Ein neues ROM erscheint auf dem zweiten Gerät.
  - Dauer und Fehler sind notiert, Fehler stehen in [`bugs.md`](./bugs.md).
  - Die Entscheidung iCloud oder Google Drive ist in [`architecture.md`](./architecture.md) → Entscheidungen eingetragen.

### 4.2 Spielstand beim Verlassen der App hochladen

- **Befund:** Der Datei-Sync pausiert, solange ein Spiel läuft, und startet erst nach dem Beenden des Spiels. Wer die App aus dem Spiel heraus verlässt, lädt den Spielstand des Spiels also nicht hoch. Save States laufen über die Datenbank und sind davon nach dem Code nicht betroffen. Delta synchronisiert beim Wechsel in den Hintergrund und zurück.
- **Hängt ab von:** 4.1. Bei einer Entscheidung für Google Drive entfällt die Aufgabe in dieser Form.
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

- **Befund:** Das Schließen ist je Option fest eingebaut (`hideSheetInGaming` in `Business/Games/Models/GameOptionPerform.swift`). Zusätzlich schließt sich jede Auswahlliste nach dem ersten Tippen (`OptionsSheetView`). „Zweiter Bildschirm“ (`performDualScreenPosition`) bleibt schon heute offen und ist das Vorbild.
- **Vorschlag, im Plan zu bestätigen:**
  - Offen bleiben: AirPlay-Skalierung, AirPlay-Layout, Bildskalierung, Bildschirm wechseln, Steuerung ausblenden, 3DS-Shader und rechtes Auge, Trigger-Tasten sowie die übrigen Auswahllisten.
  - Weiter schließen: Save State anlegen und laden, Neustart, Beenden, Home-Menü, Screenshot, Disc wechseln, DS zuklappen und Pusten.
- **Zu klären im Plan:** Bei offenem Menü pausiert das Spiel. Die Wirkung einer Einstellung muss trotzdem sichtbar sein.
- **Abnahme:**
  - Mehrere Einstellungen lassen sich nacheinander ändern, ohne das Menü neu zu öffnen. Die gewählte Option ist sofort markiert.
  - Nach dem Schließen läuft das Spiel weiter, auch bei Aufruf über ein Kürzel.
  - `documentation.md` entspricht dem neuen Verhalten.

## Referenzen

> Nicht Teil der Standardlektüre. Je erledigtem Abschnitt eine Zeile mit Link nach `roadmap-done.md`.

_Keine._
