# Prüfungen am Gerät

> **Inhalt:** Schritte, mit denen der Benutzer umgesetzte Roadmap-Aufgaben 1.1, 1.2, 2.3, 2.4 und 6.1 am Gerät bestätigt, weil Agenten die App nicht bauen und nicht am Gerät prüfen können.

Schema zum Bauen: `ManicEmuDebug`, sofern nicht anders angegeben. „AirPlay-Vollbildmodus“ steht in der Voreinstellung auf an.

## 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad

Umgesetzt, am Gerät ungeprüft. Vor dem Verbinden den Schalter setzen; Umschalten während des Spiels gehört zu 1.2.

1. Vollbildmodus **aus**, DS-Spiel starten, AirPlay zum Fernseher verbinden. Der Fernseher zeigt Skin, Tasten und beide Bildschirme wie das iPad.
2. Dasselbe mit 3DS (Citra und Azahar, soweit vorhanden).
3. Skin wechseln, Gerät drehen, „Bildschirm wechseln“: beide Anzeigen ändern sich gleich.
4. Finger und Stift auf dem Touchscreen des iPads: Treffer an der richtigen Stelle.
5. Vollbildmodus **an**, neu verbinden oder Spiel neu starten: Das iPad zeigt das Spiel weiter. Ob der Fernseher das Spielbild zeigt, prüft 2.3.
6. Optional denselben Ablauf auf dem iPhone.
7. Beobachten, ob bei melonDS ohne Controller ein Cursor auf dem Touchscreen erscheint (Bug 4) und ob Erfolgsmeldungen auf dem iPad fehlen (Bug 5).

## 1.2 Bild wechselt zuverlässig

Umgesetzt, am Gerät ungeprüft. Jeder Schritt: Bild am richtigen Ort, kein Bildschirm schwarz. iPad. Systeme: ein DS-Spiel, ein 3DS-Spiel (Azahar; Citra wenn auf dem Gerät startbar), ein System mit einem Bildschirm (z. B. GBA oder SNES). Vollbildmodus in der Voreinstellung an; für Spiegelung den Schalter vorher ausschalten. Schema `ManicEmuDebug`.

1. Vollbildmodus an. AirPlay in der Spiel-Bibliothek verbinden, dann Spiel starten. iPad zeigt das Spiel. Fernseherwirkung des Vollbildmodus prüft 2.3.
2. Spiel läuft, Spielmenü zu. AirPlay trennen. iPad zeigt das Spiel weiter, kein Spielbereich schwarz.
3. Spiel läuft. AirPlay verbinden. iPad zeigt das Spiel weiter. Fernseherwirkung des Vollbildmodus prüft 2.3.
4. Spielmenü öffnen, AirPlay verbinden und trennen. Nach jedem Schritt bleibt das iPad mit Bild.
5. Vollbildmodus aus, AirPlay verbinden, Spiel starten. Fernseher spiegelt das iPad, beide DS- bzw. 3DS-Bildschirme sichtbar, 1.1 bleibt.
6. Schalter „AirPlay-Vollbildmodus“ unter Einstellungen → Erweitert setzen, danach Spiel starten, AirPlay verbunden: einmal mit Schalter an, einmal aus. iPad bleibt mit Bild. Ohne Vollbildmodus spiegelt der Fernseher. Mit Vollbildmodus prüft 2.3 den Fernseher. Das Spiel verdeckt die Einstellungen; Umschalten bei laufendem Spiel ist in `ManicEmuDebug` über die Oberfläche nicht möglich. Den Observer prüft der Code. Erscheint die Mitgliedschafts-Nachfrage und setzt den Schalter auf an, bleibt das Spiel auf dem iPad.
7. Spiel läuft, AirPlay verbunden, einmal mit Vollbildmodus an, einmal aus. App in den Hintergrund, zurück. iPad bleibt mit Bild. Ohne Vollbildmodus spiegelt der Fernseher.
8. Schritte 1 bis 4 und 6 mit dem System mit einem Bildschirm wiederholen.

## 2.3 Prototyp: Spielbild auf beiden Geräten

Funktional abgenommen (2026-12-31). Spätere Messung desselben Tages: PS1, PS2 und PSP, Weg 1 gut, der damalige Weg 2 zeigt das erste Bild und friert dann ein, Weg 3 schwarz. Nach 2.4 ist DEBUG-Weg 2 der reparierte Present-Mitschnitt; die Geräteprüfung dazu steht unter 2.4. DS danach ebenso; Weg 1 dort weiter langsam. Azahar läuft bei AirPlay. Citra stürzte damals bei AirPlay ab; nach 2.4 hing Citra bei AirPlay. Ohne Vollbildmodus spiegeln die geprüften Emulatoren. Der Fehler am oberen 3DS-Bildschirm erscheint auch auf dem Gerät. Die erste DS-Lesung von Weg 2 als laufendes Bild gilt nicht mehr. Jeder Schritt, soweit nicht anders gesagt: iPad nicht schwarz, beide DS- bzw. 3DS-Bildschirme auf dem iPad sichtbar. Vollbildmodus in der Voreinstellung an. Schema `ManicEmuDebug`. iPad, AirPlay zum Fernseher, Stift.

1. Vollbildmodus an. DS-Spiel starten, AirPlay verbinden. iPad zeigt Skin und beide Bildschirme. Stift trifft den Touchscreen. Fernseher zeigt das laufende Spielbild: bestätigt für Weg 1.
2. DS, PS1, PS2, PSP und Azahar, ohne neuen Bau: der damalige Weg 2 zeigte das erste Bild und fror dann ein. Weg 3 bleibt schwarz. Weg 1 zeigt ein laufendes Bild. Den heutigen DEBUG-Weg 2 prüft 2.4.
3. Azahar bei AirPlay: läuft, ohne Absturz. Die Wegmessung steht in Schritt 2.
4. Citra bei AirPlay: zuerst Absturz. Nach 2.4 kein Absturz mehr, dafür Hänger bis zum iPad-Neustart. Siehe Bug 8.
5. Tempo ohne AirPlay: dasselbe DS-Spiel etwa 30 Sekunden spielen, gefühlt flüssig ja/nein notieren. Die Messhilfe startet erst mit der Vollbild-Kopie; ohne AirPlay gibt es keine Kopienzahlen. `? wartet`.
6. Tempo mit Vollbild und Kopie: Weg 1 bei PS1, PS2 und PSP gut, bei DS langsam, zuerst 25–26 Kopien je Sekunde und 19–21 ms. Der damalige Weg 2 fror nach dem ersten Bild ein. Weg 3 ohne Bild. Schritt 5 ohne AirPlay ist nicht gemeldet. Citra stürzt bei AirPlay ab. Den heutigen DEBUG-Weg 2 prüft 2.4.
7. Vollbildmodus aus, AirPlay verbunden, DS-Spiel: Fernseher spiegelt das iPad wie 1.1. `? wartet`.
8. Verbinden, Trennen, Hintergrund wie 1.2, Vollbild an: iPad bleibt mit Bild, kein schwarzer Spielbereich. Fernseher nach dem erneuten Verbinden: `? wartet`.
9. Schritte 1, 5 und 6 mit GBA oder SNES wiederholen. Bei schwarzem Fernseher dieselben DEBUG-Wege wie Schritt 2.

## 2.4 Vollbildkopie bremst das Spiel nicht

Messung des Benutzers, 2026-12-31: Weg 2 läuft im Vollbildmodus ohne Einfrieren, geprüft an mehreren Emulatoren. Der Fix steht. Tempo-Zahlen, DS-Stift und die übrigen Einzelschritte hat der Benutzer in dieser Meldung nicht einzeln genannt. Citra stürzt nicht mehr ab, hing aber so fest, dass das iPad neu gestartet werden musste; siehe [`bugs.md`](../bugs.md) → Bug 8. Jeder Schritt, soweit nicht anders gesagt: iPad nicht schwarz, beide DS- bzw. 3DS-Bildschirme auf dem iPad sichtbar. Vollbildmodus in der Voreinstellung an. Schema `ManicEmuDebug`. iPad, AirPlay zum Fernseher, Stift. Systeme der Abnahme: ein DS-Spiel (melonDS, `defaultCore == 0`), ein 3DS-Spiel mit Azahar, je ein Spiel für PS1, PS2 und PSP. Citra nur beobachten.

1. Vollbildmodus an. DS-Spiel starten, AirPlay verbinden. iPad zeigt Skin und beide Bildschirme. Stift trifft den Touchscreen. Fernseher zeigt jedes Bild neu und friert nicht ein: bestätigt für den ausgelieferten Weg 2, ohne Umschalten, an mehreren Emulatoren.
2. Tempo ohne AirPlay: dasselbe DS-Spiel etwa 30 Sekunden spielen, gefühlt flüssig ja/nein notieren. `? wartet`.
3. Tempo mit Vollbild und Kopie: dasselbe Spiel, dieselben 30 Sekunden. Vergleich zu Schritt 2 notieren. Zahlen der Messhilfe notieren. `? wartet`.
4. Schritte 1 bis 3 mit Azahar, PS1, PS2 und PSP wiederholen. Laufendes Fernseherbild ohne Einfrieren: bestätigt an mehreren Emulatoren. Tempo-Zahlen: `? wartet`.
5. In derselben gebauten App die DEBUG-Einblendung antippen, Weg 1, dann Weg 3, dann zurück auf den ausgelieferten Weg. `? wartet` bzw. entfällt nach dem geplanten Rückbau der Messhilfe.
6. Vollbildmodus aus, AirPlay verbunden, DS-Spiel: Fernseher spiegelt das iPad wie 1.1. `? wartet`.
7. Verbinden, Trennen, Hintergrund wie 1.2, Vollbild an: iPad bleibt mit Bild, kein schwarzer Spielbereich. `? wartet`: Fernseher nach dem erneuten Verbinden, Bild läuft weiter.
8. Citra bei AirPlay: kein Absturz mehr. Der Emulator hing so fest, dass das iPad neu gestartet werden musste. Bug 8, kein Abnahmekriterium von 2.4.

## 6.1 App heißt RetroBox und zeigt das Cartridge-Icon

Umgesetzt, am Gerät ungeprüft. Schema `ManicEmuDebug`. Nach dem Bauen die App neu installieren, sonst bleibt der alte Homescreen-Name stehen.

1. iPhone oder iPad: Homescreen und App-Umschalter zeigen RetroBox und das Cartridge-Icon.
2. Einen Berechtigungsdialog auslösen, z. B. Fotos oder lokales Netzwerk: Der Text nennt RetroBox.
3. Startbildschirm und die Wortmarke in Spiele und Import zeigen RetroBox und die Cartridge, nicht MANIC EMU.
4. Einstellungen → Teilen bzw. ein Hinweis mit dem App-Namen: überall RetroBox, nicht Manic EMU. In der Dateien-App heißt der Ordner RetroBox. Eine zugehörige Datei zeigt das Cartridge-Symbol.
5. Apple TV: Homescreen, Icon, Startbildschirm und Top Shelf zeigen RetroBox und die Cartridge.
6. Apple Watch, falls gebaut: Name RetroBox und Cartridge-Icon.
7. Einstellungen → Icon: Das Standard-Icon ist die Cartridge. Die übrigen wählbaren Icons dürfen noch das alte Motiv zeigen.
