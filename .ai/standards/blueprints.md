# Blueprints: bewährte Bausteine übernehmen statt neu schreiben

> **Inhalt:** Wann ein Blueprint geprüft wird, Kopie als Standard und Neubau als begründete Ausnahme, Anpassen und Anschlüsse, Herkunftsvermerk, eigenständige Pflege nach der Übernahme, gesammelte Fixes. Normative Datei. Diese Regeln stehen nur hier.

Blueprints sind bewährte Bausteine aus einem Referenzprojekt. Sie liegen in der Vorlage (`_template`) unter `blueprints/<name>/`. Jeder Blueprint nennt im Begleittext (`blueprints/<name>/README.md`) die Technik, für die er gebaut ist, seine Anschlüsse, die Normen, die er umsetzt, und bekannte Fallen. Aufbau des Begleittexts und Verzeichnis der Blueprints: `blueprints/README.md` in der Vorlage.

## Vor dem Bau prüfen

- Vor dem Bau einer UI-Komponente oder eines Querschnitts-Bausteins prüft der Agent, ob die Vorlage einen passenden Blueprint hat.
- **Kopie ist der Standard.** Passt der Blueprint zur Technik und zu den Anforderungen, wird er kopiert, nicht nach Vorbild neu geschrieben.
- **Ein Blueprint ist eine Richtlinie, keine Vorgabe.** Der Agent prüft, was der Blueprint kann, bewertet, ob das zum Ziel des Projekts passt, und entscheidet selbst. Erfüllt der Blueprint die Anforderungen nur mit Umwegen oder passt die Technik nicht, ist ein Neubau richtig. Die Entscheidung steht mit Grund in `architecture.md` → Entscheidungen. Der Neubau erfüllt die Normen und bekannten Fallen aus dem Begleittext trotzdem.

## Übernehmen

- Domänenbezug entfernen, Anschlüsse an das Projekt anbinden, nicht benötigte Teile weglassen. Anschlüsse sind typisierte Props oder Callbacks und im Code mit `// HOOKUP: <what to wire>` markiert, damit sie per Textsuche auffindbar sind.
- Die Tests des Blueprints werden mitkopiert und laufen im Projekt grün.
- Normen, die der Begleittext nennt, werden aktiviert (z. B. eine optionale Norm).
- Der Begleittext wird zur Projektnorm `.ai/standards/project-<name>.md` und dort an die Umsetzung des Projekts angepasst.
- **Herkunftsvermerk** im Kopf jeder übernommenen Datei: Blueprint-Name, Commit der Vorlage, Ursprung im Referenzprojekt. Er bleibt bei späteren Änderungen stehen. Beispiel:

  ```ts
  // Blueprint: table (_template@<commit>), origin <project> src/components/ui/table.tsx@<commit>
  ```

## Nach der Übernahme

- Die Kopie gehört dem Projekt und wird dort gepflegt, ohne Abgleich mit der Vorlage.
- Betrifft ein Fehler oder eine Verbesserung einen Blueprint in mehreren Projekten, wird er zuerst im Blueprint behoben und als Vorschlag in die betroffenen Projekte gebracht. Gefunden werden die Kopien über den Herkunftsvermerk. Ob ein Projekt den Fix übernimmt, entscheidet das Projekt.
- In welchen Projekten welcher Blueprint steckt, steht in der Vorlage in `template-projects.md` → Blueprints.
