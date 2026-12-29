# Brand / Designsystem

> **Inhalt:** Designsystem des Projekts: Farben, Schriften, Abstände, Light/Dark, Bausteine, Apple TV, Barrierefreiheit. Normative Datei.

Es gilt das vorhandene Designsystem von Manic EMU. Neue Oberflächen verwenden dessen Werte und Bausteine, keine eigenen Farben, Schriftgrößen oder Abstände.

| Thema | Quelle (`ManicEmu/ManicEmu/Sources/`) |
|---|---|
| Farben, mit Werten für Light und Dark | `Base/Constants.swift` → `_Color`, Zugriff `R.Color.…` |
| Schriften | `Base/Constants.swift` → `_Font`, Zugriff `R.Font.…` |
| Größen und Abstände | `Base/Constants.swift` → `_Size`, Zugriff `R.Size.…` |
| Akzentfarbe, vom Anwender wählbar | `R.Color.Main` über `ThemeManager` |
| Fertige Bausteine | `Business/Common/`, Präfix `AS…` |

- **Apple TV:** Maße laufen über `sizeScaled(…)`, Bedienung per Fokus über `Tools/FocusKit/`.
- **Barrierefreiheit:** keine Vorgaben über `feature-docs.md` → Bedienbarkeit hinaus.
