# RetroBox — Erledigte Bugs

> **Inhalt:** Vollständige Einträge erledigter Bugs aus [`bugs.md`](./bugs.md), mit Fehlerbild, Ursache, Fix und Regressionstest. Wird nicht mehr inhaltlich gepflegt. Nicht Teil der Standardlektüre.

<a id="bug-2"></a>
### 2. Spiel bleibt pausiert, wenn die schon gewählte AirPlay-Skalierung erneut gewählt wird

- **Fehlerbild:** „AirPlay-Skalierung“ ohne offenes Spielmenü aufrufen, z. B. über ein Kürzel, und die markierte Option antippen. Das Spiel läuft nicht weiter.
- **Ort:** `Business/Games/Models/GameOptionPerform.swift`, `performStringAction`, Zweig `airPlayScaling`
- **Ursache:** `resumeEmulationIfNeed` wird nur bei geänderter Auswahl aufgerufen.
- **Soll:** Das Spiel läuft nach jeder Auswahl weiter.
- **Fix (2026-12-31):** Auf iPhone und iPad entfallen Menüpunkt und Kürzel für AirPlay-Skalierung. Der bisherige Auslöser ist dort nicht mehr erreichbar. Apple TV zeigte den Punkt schon nicht.
- **Regressionstest:** keiner, weil es kein Test-Target gibt und Tests ausgesetzt sind. Manuelle Prüfung: Spielmenü auf iPhone oder iPad, der Eintrag „AirPlay-Skalierung“ fehlt. Am Gerät ungeprüft, T-008 `? wartet`.

<a id="bug-7"></a>
### 7. Debug-Bau scheitert an der AirPlay-Messhilfe

- **Fehlerbild:** Schema `ManicEmuDebug` baut nicht. Xcode meldet in `AirPlayCopyMetrics.swift`: „Overriding declaration requires an 'override' keyword“.
- **Ort:** `Business/AirPlay/AirPlayCopyMetrics.swift`, `private init()`
- **Ursache:** Die Klasse erbt von `NSObject`, damit das Tippen auf die DEBUG-Einblendung einen Selektor hat. `private init()` überschreibt `NSObject.init()`, ohne `override`.
- **Soll:** `ManicEmuDebug` übersetzt die Messhilfe.
- **Fix (2026-12-31):** `private override init()` ruft `super.init()` auf, wie die übrigen `NSObject`-Singletons im Projekt.
- **Regressionstest:** keiner, weil es kein Test-Target gibt und Tests ausgesetzt sind. Manuelle Prüfung: `xcodebuild` für Schema `ManicEmuDebug`, Ziel `generic/platform=iOS`, ohne Signierung, endete mit `BUILD SUCCEEDED`.

<!-- Vorlage für einen erledigten Bug:

<a id="bug-1"></a>
### 1. <ursprünglicher Titel aus bugs.md>

- **Fehlerbild:** …
- **Ort:** …
- **Ursache:** …
- **Soll:** …
- **Fix (JJJJ-MM-TT):** <was geändert wurde>
- **Regressionstest:** <Testdatei und was sie prüft>
-->
