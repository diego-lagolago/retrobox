# Content-Security-Policy (CSP)

> **Inhalt:** Content-Security-Policy: eine Policy an einer Stelle, strikte Skripte, kein `eval`, Styles, neue externe Ziele, Nachweis. Optionale Norm für Webanwendungen, die im Browser laufen und eine CSP ausliefern. Diese Regeln stehen nur hier.

## 1 — Eine Policy, eine Stelle

Die Policy entsteht an genau einer Stelle im Code und wird an genau einer Stelle gesetzt. Keine zweite Policy in Konfiguration, Routen oder Komponenten. Wo das ist, steht in `architecture.md`. Jede Änderung an der Policy kommt mit Test.

## 2 — Strikt für Skripte

- Skripte nur über Nonce oder Hash, kein `'unsafe-inline'` und kein `'unsafe-eval'` in `script-src`.
- **Keine Lockerung als Workaround.** Ein Verstoß wird an der Ursache behoben: Nonce setzen, Skript auslagern, Bibliothek ersetzen.
- Inline-Skripte, auch aus Bibliotheken, tragen die Nonce der aktuellen Anfrage.

## 3 — Kein `eval` im Browser

Vor jeder neuen Client-Bibliothek prüfen, ob sie `eval`, `new Function` oder Ähnliches nutzt (häufig bei Validatoren, Template- und Diagrammbibliotheken). Das löst einen Verstoß aus, auch wenn der Aufruf abgefangen wird.

## 4 — Styles

Ausnahmen für Styles (z. B. `'unsafe-inline'` in `style-src`) sind erlaubt, wenn Bibliotheken sie brauchen. Sie werden mit Grund in dieser Datei festgehalten und gelten nie für Skripte.

## 5 — Neue externe Ziele

Ein neuer Host für Skripte, Bilder, Fonts, Frames oder Netzwerkzugriffe funktioniert nur über eine ausdrückliche Änderung der Policy mit Test. Feste Leitplanken: `object-src 'none'`, `base-uri 'self'`, `frame-ancestors` und `form-action` so eng wie möglich.

## 6 — Nachweis

Belege kommen aus Tests der Policy und, falls vorhanden, aus den Verstoß-Reports im Betrieb, nicht aus dem lokalen Entwicklungsmodus (dort sind Warnungen oft normal).
