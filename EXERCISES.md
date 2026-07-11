# Übungen zur Git-Schulung

Diese Datei beschreibt einzelne Übungsaufgaben zu diversen Git-Themenfeldern.

Ziel ist es, dass auf der vorbereiteten Basis in diesem Repository diverse Alltagssituationen geübt werden können, um Vertrauen und Verständnis im Umgang mit Git zu erwerben.

## So gehst du vor

Für jede Übung ist bereits ein eigener Branch vorbereitet. Die Übungen bauen **nicht** aufeinander auf – du kannst sie in beliebiger Reihenfolge und mehrfach bearbeiten.

**Branch-Schema:** Jede Aufgabe hat eine Kennung (`c1`, `c2`, `s1` … `r4`), die zugleich der Name der Branch-Gruppe ist. Der Einstiegs-Branch heißt immer `<kennung>/start`. Benötigt eine Übung einen zweiten Branch, trägt dieser dieselbe Kennung mit einer Rolle als Suffix:

| Suffix | Bedeutung |
| --- | --- |
| `/start` | Hier beginnst du die Übung (auschecken mit `git switch`). |
| `/other` | Ziel-Branch zum Wechseln (bei `s*`). |
| `/incoming` | Branch, den du hineinmergen sollst (bei `m*`). |
| `/upstream` | Branch, auf den du rebasen sollst (bei `r*`). |
| `/target` | Richtiger Ziel-Branch für einen Cherry-Pick (bei `c2`). |
| `/origin` | Simuliert einen bereits gepushten Stand (bei `r2`). |

**Ablauf einer Übung:**

1. Alle Übungs-Branches auflisten: `git branch --list '[csmr][0-9]/*'`
2. Aktuellen Stand sichern/prüfen: `git status` sollte sauber sein.
3. In die Übung einsteigen, z. B. `git switch c1/start`.
4. Die Aufgabenbeschreibung im jeweiligen Abschnitt unten umsetzen. Nutze `git log --oneline --graph --all`, um die Situation zu verstehen.
5. Verirrt? Jederzeit abbrechen und neu beginnen:
   - laufenden Merge/Rebase abbrechen: `git merge --abort` bzw. `git rebase --abort`
   - hast du den Start-Branch bereits verschoben (z. B. gemergt oder rebased) und willst zurück zum Ausgangszustand, finde den ursprünglichen Commit im Reflog und setze zurück: `git reflog` → `git reset --hard <commit-vor-der-Aktion>`.

> Tipp: Experimentiere ruhig frei. Solange du nur einen Merge/Rebase abbrichst oder das Reflog nutzt, lässt sich jeder Zustand wiederherstellen – nichts geht dauerhaft verloren.

## Commit

### c1) nachträglich ändern

Du hast einen Commit erstellt, merkst aber, dass du eine Datei vergessen hast oder die Commit-Message einen Tippfehler enthält. Nutze `git commit --amend`, um den letzten Commit nachträglich zu korrigieren — sowohl den Inhalt als auch die Message.

- Dateien
- Message

### c2) falsche Branch

Du hast Änderungen auf den falschen Branch committed. Nutze `git cherry-pick` um den Commit auf den richtigen Branch zu duplizieren und entferne ihn anschließend vom ursprünglichen Branch mit `git reset`. Oder nutze nur `git reset`.

## Switch mit ausstehenden Änderungen

### s1) nur in ungetrackten Dateien

Du hast neue Dateien angelegt, die Git noch nicht verfolgt. Wechsle den Branch und beobachte, was mit den ungetrackten Dateien passiert — Git lässt diesen Wechsel in der Regel problemlos zu.

### s2) ohne Änderungen im Target-Branch

Du hast offene Änderungen an bereits getrackten Dateien. Wechsle zu einem Branch, auf dem diese Dateien nicht verändert wurden, und stelle fest, dass Git den Wechsel erlaubt und deine Änderungen mitnimmt.

### s3) ohne Konflikt

Du hast lokale Änderungen, die sich nicht mit dem Stand des Ziel-Branchs überschneiden. Git erlaubt den Branch-Wechsel, weil kein Konflikt entstehen kann — deine Änderungen bleiben erhalten.

### s4) mit Konflikten

Du versuchst den Branch zu wechseln, aber deine lokalen Änderungen betreffen dieselben Stellen wie der Ziel-Branch. Git verweigert den Wechsel. Löse die Situation entweder durch `git stash` oder indem du die Änderungen zuerst committest.

## Merge

### m1) ohne Commit-Message ausführen

Führe einen Merge durch, bei dem Git automatisch einen Merge-Commit erstellt. Git öffnet dabei einen externen Editor für die Commit-Message. Lerne, wie du den Editor konfigurierst und die Message anpasst.

### m2) rückgängig machen

Du hast einen Merge durchgeführt, der nicht hätte stattfinden sollen. Mache ihn mit `git merge --abort` (während des Merges) oder `git reset --hard ORIG_HEAD` (nach dem Merge) rückgängig.

## Rebase

### r1) einfach

Du hast auf einem Feature-Branch gearbeitet und möchtest deine Commits auf den aktuellen Stand von `main` aufsetzen. Nutze `git rebase main`, um die Branch-Historie linear zu halten.

### r2) schon gepushte Commits

Du hast Commits bereits gepusht und möchtest danach einen Rebase durchführen. Verstehe die Risiken eines Force-Push (`git push --force-with-lease`) und wann er akzeptabel ist.

### r3) mit einem Konflikt

Beim Rebase entsteht ein Konflikt in einem einzelnen Commit. Löse den Konflikt manuell, stage die Änderungen mit `git add` und setze den Rebase mit `git rebase --continue` fort.

### r4) mit Konflikten in mehreren Commits

Beim Rebase entstehen Konflikte in mehreren aufeinanderfolgenden Commits. Löse jeden Konflikt einzeln und führe den Rebase schrittweise zu Ende — oder breche ihn mit `git rebase --abort` ab, falls nötig.
