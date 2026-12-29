# Sprachen der Oberfläche

> **Inhalt:** Deutsch als führende Sprache, Englisch parallel, Umgang mit den übrigen Sprachen, Ablauf für neue und geänderte Texte. Projektspezifische Norm, ergänzt `AGENTS.md` → Sprache.

- **Deutsch führt, Englisch zieht im selben Commit mit.** Jeder neue oder geänderte Text steht in `de.lproj` und `en.lproj`, mit demselben Schlüssel. Ordner: `ManicEmu/ManicEmu/Resources/`.
- **Englisch darf nie fehlen.** Es ist die Entwicklungssprache des Xcode-Projekts. Aus ihr entstehen die Zugriffe `R.string.localizable.…`, und sie ist der Ersatz für alle übrigen Sprachen. Die Entwicklungssprache wird nicht umgestellt.
- **Die übrigen Sprachen bleiben, wie sie sind.** Sie werden weder gepflegt noch gelöscht, damit Updates aus dem Original ohne Konflikte bleiben.
- **Keine festen Texte im Code.** Zugriff immer über `R.string.localizable.<schluessel>()`. Schlüssel sind Englisch in der Schreibweise des Originals, z. B. `AirPlayLayout`.
- **Eigene Schlüssel stehen gesammelt am Ende der Datei** unter dem Kommentar `//Retrobox`, bestehende Texte werden an ihrer Stelle geändert.
- **Anrede „Sie“**, wie in den vorhandenen deutschen Texten.
