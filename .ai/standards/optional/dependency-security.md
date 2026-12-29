# Abhängigkeiten aktuell und sicher halten

> **Inhalt:** Dependabot, Ablauf für Updates, Umgang mit Majors, Bewertung von Befunden, Nachweis. Optionale Norm für Projekte auf GitHub mit Paketabhängigkeiten. Diese Regeln stehen nur hier. Vorlage für die Konfiguration: `.ai/standards/optional/dependabot.yml`, kopieren nach `.github/dependabot.yml`.

## 1 — Automatik (Dependabot)

- **Version-Updates wöchentlich:** nur Minor und Patch, gruppiert nach Produktion und Entwicklung. Majors öffnen keinen automatischen PR.
- **Security-Updates sofort:** kommen auch als Major, wenn das der einzige Fix ist.
- **Einmalig im Repository aktivieren** (nicht per Datei möglich): Dependabot alerts und Dependabot security updates. Als manuelle Aufgabe unter `.ai/manual-tasks/` festhalten.

## 2 — Ablauf

1. Grüne Minor- und Patch-PRs mergen, sobald `check` grün ist (in der CI oder lokal auf dem PR-Branch). Security-PRs haben Vorrang vor Feature-Arbeit.
2. Kein Versionssprung pro Merge. Die Version steigt nur beim Deploy (siehe `AGENTS.md`).
3. **Majors nie blind mergen:** Changelog lesen, betroffene Aufrufer prüfen, Tests grün, eigener Commit. Gilt auch für Majors aus Security-PRs.
4. Pakete, die nur gemeinsam funktionieren, in einer eigenen Gruppe in `dependabot.yml` führen und gemeinsam anheben.
5. Vor jedem Deploy: Audit der Produktionsabhängigkeiten, z. B. `npm audit --omit=dev`.

## 3 — Befunde bewerten

Produktionsabhängigkeiten haben Vorrang. Ein Befund in einem reinen Entwicklungs- oder Testwerkzeug ist kein Risiko im Betrieb und weniger dringend.

## 4 — Nachweis

Nach jedem Update, besonders nach einem Major: `check` grün, bevor gemergt wird (siehe `testing.md` → Gate). Abhängigkeits-Updates betreffen das ganze Projekt, deshalb gilt hier die volle Prüfung statt nur der betroffenen Tests.
