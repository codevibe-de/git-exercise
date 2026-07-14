# Übungen zur Git-Schulung

Diese Datei beschreibt einzelne Übungsaufgaben zu diversen Git-Themenfeldern.

Ziel ist es, dass auf der vorbereiteten Basis in diesem Repository diverse Alltagssituationen geübt werden können, um
Vertrauen und Verständnis im Umgang mit Git zu erwerben.

**Alle Aufgaben sind für die Kommandozeile beschrieben -- können aber auch in einer GUI durchgeführt werden.**

## So gehst du vor

Für jede Aufgabe ist bereits ein eigener Branch vorbereitet. Die Aufgaben bauen **nicht** aufeinander auf – du kannst
sie in beliebiger Reihenfolge und mehrfach bearbeiten.

**Branch-Schema:** Jede Aufgabe hat eine Kennung (`c1`, `c2`, `s1` … `r4`), die zugleich der Name der Branch-Gruppe ist.
Der Einstiegs-Branch heißt immer `<kennung>/start`. Benötigt eine Aufgabe einen zweiten Branch, trägt dieser dieselbe
Kennung mit einer Rolle als Suffix:

| Suffix      | Bedeutung                                                 |
|-------------|-----------------------------------------------------------|
| `/start`    | Hier beginnst du die Übung (auschecken mit `git switch`). |
| `/other`    | Ziel-Branch zum Wechseln (bei `s*`).                      |
| `/incoming` | Branch, den du hineinmergen sollst (bei `m*`).            |
| `/upstream` | Branch, auf den du rebasen sollst (bei `r*`).             |
| `/target`   | Richtiger Ziel-Branch für einen Cherry-Pick (bei `c2`).   |
| `/origin`   | Simuliert einen bereits gepushten Stand (bei `r2`).       |

Hinweis: Es ist hilfreich, sich vor einer Aufgabe die Commit-Historie der Branches der Aufgabe anzuschauen. Dazu
kann `git log` mit Benennung mehrerer Ausgangs-Revisions genutzt werden, z.B.
`git log --oneline --graph c1/start c1/other`.

## Commit

### c1) nachträglich ändern

Du hast einen Commit erstellt, merkst aber, dass du eine Datei vergessen hast oder die Commit-Message einen Tippfehler
enthält. Nutze `git commit --amend`, um den letzten Commit nachträglich zu korrigieren — sowohl den Inhalt als auch die
Message.

Beispielsweise hat der letzte `c1/start` Commit einen Tippfehler in der Message ("travel").

### c2) falsche Branch

Mache eine Änderung und committe sie auf dem Branch `c2/start`.

Oops, das war aber der falsche Branch! Nutze `git cherry-pick` um den Commit auf den Branch `c2/target` zu
duplizieren und entferne ihn anschließend vom ursprünglichen Branch mit `git reset`. Oder nutze nur `git reset`.

## Switch mit ausstehenden Änderungen

### s1) nur in ungetrackten Dateien

Leg eine neue Datei an, wie z.B. `untracked.txt`, und wechsle dann zum Branch `s1/other`.
Beobachte, was mit der ungetrackten Datei passiert. Git lässt diesen Wechsel in der Regel problemlos zu.

### s2) ohne Änderungen im Target-Branch

Mache eine Änderung an einer bereits getrackten Datei **außer** `octopus.md`.

Wechsle zu Branch `s2/other`, auf dem diese Datei nicht verändert wurde, und stelle fest, dass Git den Wechsel erlaubt
und deine Änderungen mitnimmt.

### s3) ohne Konflikt

Du machst lokale Änderungen in der Datei `octopus.md` im Abschnitt "Characteristics".

Wechsle zu Branch `s3/other`, auf dem diese Datei in einem anderen Abschnitt verändert wurde.

Git verbietet den Wechsel, da ein Checkout der kompletten Datei lokale Änderungen überschreiben würde.
Git ermöglicht den Wechsel aber ohne harte Merge-Konflikte z.B. unter Nutzung von "stash". Intellij bietet
hierfür z.B. auch den "Smart Checkout" an, der das automatisiert.

### s4) mit Konflikten

Ändere die Datei `wolf.md` und zwar in der Zeile "Wolves live ...".

Wechsele nun den Branch zu `s4/other`, auf dem dieselbe Zeile in `wolf.md` ebenfalls verändert wurde.
Git verweigert erneut den Wechsel, da ein Checkout der kompletten Datei lokale Änderungen überschreiben würde.

Löse die Situation entweder durch `git stash` oder indem du die Änderungen zuerst committest. Allerdings wird nun
ein Merge-Konflikt auftreten, der zu lösen ist.

## Merge

### m1) ohne Commit-Message ausführen

Führe einen Merge durch (`m1/incoming` in `m1/start`), bei dem Git automatisch einen Merge-Commit erstellt (also auf der
Kommandozeile ohne `-m <message>`).

Git öffnet dabei einen externen Editor für die Commit-Message. Lerne, wie du den Editor konfigurierst und die Message
anpasst.

### m2) rückgängig machen

Merge `m2/incoming` in `m2/start`.

Oops, damit hast du einen Merge durchgeführt, der nicht hätte stattfinden sollen. Mache ihn mit Reset rückgängig.

## Rebase

### r1) einfach

Du hast auf dem Feature-Branch `r1/start` gearbeitet und möchtest deine Commits auf den aktuellen Stand
von `r1/upstream` aufsetzen.

Nutze Rebase dafür.

### r2)

(wurde entfernt)

### r3) mit einem Konflikt

Beim Rebase entsteht ein Konflikt in einem einzelnen Commit. Löse den Konflikt manuell, stage die Änderungen mit
`git add` und setze den Rebase mit `git rebase --continue` fort.

### r4) mit Konflikten in mehreren Commits

Beim Rebase entstehen Konflikte in mehreren aufeinanderfolgenden Commits. Löse jeden Konflikt einzeln und führe den
Rebase schrittweise zu Ende — oder breche ihn mit `git rebase --abort` ab, falls nötig.
