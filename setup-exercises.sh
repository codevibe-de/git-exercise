#!/usr/bin/env bash
#
# Rebuilds all Git-training exercise branches from scratch.
#
# Branch scheme: each task id from EXERCISES.md (c1, c2, s1..s4, m1, m2, r1..r4)
# is a branch group. The entry branch is always <id>/start; helper branches share
# the id with a role suffix: /other (switch target), /incoming (merge), /upstream
# (rebase), /target (cherry-pick destination), /origin (simulated pushed state).
#
# All branches fork independently from main, so the exercises have no dependency
# on each other. Re-running this script deletes and recreates every [csmr]N/ branch.
# The working-tree copy of EXERCISES.md is never staged, so local edits survive.
#
# Usage:  bash setup-exercises.sh   (run from the repository root, on a clean main)

set -euo pipefail
cd "$(dirname "$0")"

# --- helpers ---------------------------------------------------------------
# literal (non-regex) replace of the first occurrence of OLD with NEW in a file
replace() {
  OLD="$2" NEW="$3" perl -0777 -i -pe '
    my $o=$ENV{OLD}; my $n=$ENV{NEW};
    my $i=index($_,$o);
    die "pattern not found in '"$1"': $o\n" if $i<0;
    substr($_,$i,length($o))=$n;' "$1"
}
appendline() { printf '%s\n' "$2" >> "$1"; }
# commit ONLY the named files (never -A, so an uncommitted EXERCISES.md is left alone)
commitf() { local msg="$1"; shift; git add "$@"; git commit -q -m "$msg"; }
mk() { git switch -qc "$1" main; }   # create a fresh branch off main

# --- start clean on main, remove any previous scaffolding ------------------
git switch -q main
for b in $(git for-each-ref --format='%(refname:short)' refs/heads/ | grep -E '^[csmr][0-9]/' || true); do
  git branch -qD "$b"
done

# === COMMIT ================================================================
# c1) nachträglich ändern  -> commit with a typo message to amend
mk c1/start
appendline wolf.md "- Wolves can cover more than 60 km while hunting in a single night"
commitf "Add wolf travle range to wolf.md" wolf.md   # 'travle' typo is intentional

# c2) falscher Branch  -> a commit sitting on the wrong branch
mk c2/target                                          # where the commit SHOULD live
mk c2/start                                           # where it was committed by mistake
appendline octopus.md "- Octopuses can taste what they touch through receptors in their suckers"
commitf "Add octopus sucker taste fact" octopus.md

# === SWITCH mit ausstehenden Änderungen ====================================
# s1) nur ungetrackte Dateien -> switching is fine, untracked files travel
mk s1/other
appendline penguin.md "- Penguins can drink seawater and shed the salt through a gland above the eyes"
commitf "Add penguin seawater fact" penguin.md
mk s1/start

# s2) ohne Änderungen im Target-Branch -> target does not touch your file
mk s2/other
appendline octopus.md "- Octopuses can regrow a lost arm completely"
commitf "Add octopus arm-regeneration fact" octopus.md
mk s2/start

# s3) ohne Konflikt -> target advanced other files; your edit is elsewhere
mk s3/other
appendline elephant.md "- Elephants use infrasound to communicate over several kilometres"
appendline octopus.md "- Octopuses have existed for more than 300 million years"
commitf "Advance s3/other with elephant and octopus facts" elephant.md octopus.md
mk s3/start

# s4) mit Konflikten -> target changed the SAME line you will edit locally
mk s4/other
replace wolf.md \
  "- Wolves live in family-based packs with a clear social hierarchy" \
  "- Wolves live in tightly bonded packs led by a single breeding pair"
commitf "Reword wolf social-structure bullet (s4/other)" wolf.md
mk s4/start

# === MERGE =================================================================
# m1) ohne Commit-Message ausführen -> clean, divergent -> merge commit + editor
mk m1/incoming
appendline octopus.md "- Some octopuses mimic other sea creatures to escape predators"
commitf "Add octopus mimicry fact (m1/incoming)" octopus.md
mk m1/start
appendline elephant.md "- Elephants can remember migration routes for many years"
commitf "Add elephant memory fact" elephant.md

# m2) rückgängig machen -> same clean-merge shape, to be undone afterwards
mk m2/incoming
appendline red_fox.md "- Red foxes use the Earth's magnetic field to aim their pounce"
commitf "Add red fox magnetic-hunting fact (m2/incoming)" red_fox.md
mk m2/start
appendline penguin.md "- Penguins huddle in large groups to conserve body heat"
commitf "Add penguin huddling fact" penguin.md

# === REBASE ================================================================
# r1) einfach -> upstream and feature touch different files -> clean rebase
mk r1/upstream
appendline elephant.md "- Elephants can recognise hundreds of individual companions"
commitf "Advance r1/upstream with elephant recognition fact" elephant.md
mk r1/start
appendline wolf.md "- Wolves have one of the strongest bite forces among canines"
commitf "Feature: add wolf bite-force fact" wolf.md

# r2) schon gepushte Commits -> like r1, plus an 'origin' marker at feature tip
mk r2/upstream
appendline octopus.md "- An octopus has three hearts and blue, copper-based blood"
commitf "Advance r2/upstream with octopus circulatory fact" octopus.md
mk r2/start
appendline penguin.md "- The largest emperor-penguin colonies hold tens of thousands of birds"
commitf "Feature: add penguin colony-size fact" penguin.md
git branch -q r2/origin r2/start                       # simulates the already-pushed state

# r3) mit einem Konflikt -> upstream and feature reword the SAME line
mk r3/upstream
replace red_fox.md \
  "- Found across the entire Northern Hemisphere and introduced to Australia" \
  "- Native to the whole Northern Hemisphere and later introduced to Australia"
commitf "Upstream: reword fox distribution bullet" red_fox.md
mk r3/start
replace red_fox.md \
  "- Found across the entire Northern Hemisphere and introduced to Australia" \
  "- Present throughout the Northern Hemisphere, with introduced populations in Australia"
commitf "Feature: reword fox distribution bullet" red_fox.md

# r4) mit Konflikten in mehreren Commits -> two feature commits, each conflicts.
# The two edited bullets are far apart (Characteristics vs Behavior) so they form
# separate hunks -> the conflict surfaces once per feature commit.
mk r4/upstream
replace wolf.md \
  "- Wolves live in family-based packs with a clear social hierarchy" \
  "- Wolves live in cooperative packs with a strict pecking order"
replace wolf.md \
  "- Wolves are apex predators and primarily hunt large ungulates like deer and elk" \
  "- Wolves are apex predators that mainly take large hoofed prey such as deer and elk"
commitf "Upstream: rewrite two wolf bullets" wolf.md
mk r4/start
replace wolf.md \
  "- Wolves live in family-based packs with a clear social hierarchy" \
  "- Wolves form family packs organised around a dominant breeding pair"
commitf "Feature: reword wolf pack bullet" wolf.md
replace wolf.md \
  "- Wolves are apex predators and primarily hunt large ungulates like deer and elk" \
  "- Wolves are apex hunters, preying chiefly on large ungulates like deer and elk"
commitf "Feature: reword wolf hunting bullet" wolf.md

# --- back to main ----------------------------------------------------------
git switch -q main
echo "DONE — created $(git for-each-ref --format='%(refname:short)' refs/heads/ | grep -cE '^[csmr][0-9]/') exercise branches."
