# Prüfungen am Gerät

> **Inhalt:** Schritte, mit denen der Benutzer umgesetzte Roadmap-Aufgaben am Gerät bestätigt, weil Agenten die App nicht bauen und nicht am Gerät prüfen können.

Schema zum Bauen: `ManicEmuDebug`, sofern nicht anders angegeben. „AirPlay-Vollbildmodus“ steht in der Voreinstellung auf an.

## 1.1 Spiegelung zeigt dieselbe Anordnung wie das iPad

Umgesetzt, am Gerät ungeprüft. Vor dem Verbinden den Schalter setzen; Umschalten während des Spiels gehört zu 1.2.

1. Vollbildmodus **aus**, DS-Spiel starten, AirPlay zum Fernseher verbinden. Der Fernseher zeigt Skin, Tasten und beide Bildschirme wie das iPad.
2. Dasselbe mit 3DS (Citra und Azahar, soweit vorhanden).
3. Skin wechseln, Gerät drehen, „Bildschirm wechseln“: beide Anzeigen ändern sich gleich.
4. Finger und Stift auf dem Touchscreen des iPads: Treffer an der richtigen Stelle.
5. Vollbildmodus **an**, neu verbinden oder Spiel neu starten: Verhalten wie bisher (Spielbild auf dem Fernseher).
6. Optional denselben Ablauf auf dem iPhone.
7. Beobachten, ob bei melonDS ohne Controller ein Cursor auf dem Touchscreen erscheint (Bug 4) und ob Erfolgsmeldungen auf dem iPad fehlen (Bug 5).

## 1.2 Bild wechselt zuverlässig

Umgesetzt, am Gerät ungeprüft. Jeder Schritt: Bild am richtigen Ort, kein Bildschirm schwarz. iPad. Systeme: ein DS-Spiel, ein 3DS-Spiel (Azahar; Citra wenn auf dem Gerät startbar), ein System mit einem Bildschirm (z. B. GBA oder SNES). Vollbildmodus in der Voreinstellung an; für Spiegelung den Schalter vorher ausschalten. Schema `ManicEmuDebug`.

1. Vollbildmodus an. AirPlay in der Spiel-Bibliothek verbinden, dann Spiel starten. Fernseher zeigt das Spielbild.
2. Spiel läuft, Spielmenü zu. AirPlay trennen. iPad zeigt das Spiel wieder.
3. Spiel läuft. AirPlay verbinden. Fernseher zeigt das Spielbild.
4. Spielmenü öffnen, AirPlay verbinden und trennen. Nach jedem Schritt richtiger Ort.
5. Vollbildmodus aus, AirPlay verbinden, Spiel starten. Fernseher spiegelt das iPad, beide DS- bzw. 3DS-Bildschirme sichtbar, 1.1 bleibt.
6. Schalter „AirPlay-Vollbildmodus“ unter Einstellungen → Erweitert setzen, danach Spiel starten, AirPlay verbunden: einmal mit Schalter an, einmal aus. Jeweils richtiger Ort. Das Spiel verdeckt die Einstellungen; Umschalten bei laufendem Spiel ist in `ManicEmuDebug` über die Oberfläche nicht möglich. Den Observer prüft T-003 am Code. Erscheint die Mitgliedschafts-Nachfrage und setzt den Schalter auf an, folgt der Bildort.
7. Spiel läuft, AirPlay verbunden, einmal mit Vollbildmodus an, einmal aus. App in den Hintergrund, zurück. Bild am richtigen Ort.
8. Schritte 1 bis 4 und 6 mit dem System mit einem Bildschirm wiederholen.

## 6.1 App heißt RetroBox und zeigt das Cartridge-Icon

Umgesetzt, am Gerät ungeprüft. Schema `ManicEmuDebug`. Nach dem Bauen die App neu installieren, sonst bleibt der alte Homescreen-Name stehen.

1. iPhone oder iPad: Homescreen und App-Umschalter zeigen RetroBox und das Cartridge-Icon.
2. Einen Berechtigungsdialog auslösen, z. B. Fotos oder lokales Netzwerk: Der Text nennt RetroBox.
3. Startbildschirm und die Wortmarke in Spiele und Import zeigen RetroBox und die Cartridge, nicht MANIC EMU.
4. Einstellungen → Teilen bzw. ein Hinweis mit dem App-Namen: überall RetroBox, nicht Manic EMU. In der Dateien-App heißt der Ordner RetroBox. Eine zugehörige Datei zeigt das Cartridge-Symbol.
5. Apple TV: Homescreen, Icon, Startbildschirm und Top Shelf zeigen RetroBox und die Cartridge.
6. Apple Watch, falls gebaut: Name RetroBox und Cartridge-Icon.
7. Einstellungen → Icon: Das Standard-Icon ist die Cartridge. Die übrigen wählbaren Icons dürfen noch das alte Motiv zeigen.
