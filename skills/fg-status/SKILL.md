---
name: fg-status
description: A read-only status reporter for the forge loop — surveys .forge/ and shows where every task stands (active slot, backlog, awaiting-done, done history, quick lane) plus the single next step you need, with its trigger. Writes nothing, never auto-runs (fg-status reports; fg-next acts). On-demand utility outside the loop. Use in contexts like 'forge status', '상태', '어디까지 했지', '진행 상황', 'where am I'.
---

# fg-status — read-only status reporter (outside the loop)

**Host contract**: status interpretation is host-neutral. Read [../../core/HOST.md](../../core/HOST.md); render in the current conversation without relying on a host-specific statusline (`status_display` is not required — the report is plain text).

This is **not** a stage of the forge loop. It is a read-only dashboard: run it any time to see what has been worked on and what to do next. It **writes nothing** — no plan/run/STATUS/backlog/done/retro/adr/quick is ever created or modified — and it **never auto-runs** the next step; it only reports and points.

**Language**: This skill file is authored in English, but **you MUST write every message shown to the user — questions, menus, status/next-step lines, and handoff text — in the user's language (detect it from the user's own messages), never mirroring this file's English.** The status report and the next-step line are written in the user's language.

**Explaining forge**: forge's vocabulary is not the user's — `verified: failed`, `unsealed tail`, a pillar or gate name means nothing unread. **Always, never gated on `eco`**: gloss a forge-specific term on first use in a message (a few words, not a paragraph), put the purpose before the mechanism, and lead with the answer, closing on what it means for the user. A gloss is not filler — with `eco` on, ECO.md's terse rules govern **form** (length, padding) while these govern **vocabulary**, so terseness never deletes a gloss.

**Evidence and candor**: every claim you make about code, state, or results — in a message or in a document you write (plan, run notes, retro, ADR) — carries its evidence in the same sentence (a `file:line`, a command and its output) or a label: **Measured** (you checked it this session), **Inferred** (reasoned from what you checked), **Guess** (a prediction or an unseen cause), rendered in the user's language. A label is not a license to skip a check — if a cheap check would settle it, run it; never hand the user a check you could run. Agreement is not the default: when asked whether to do something, invited to add scope, or shown an approach, give your real judgment first — the strongest objection, and "don't do it" when that is true. Change a recommendation only for a new fact or argument, never for repetition; the decision stays the user's — state the objection once, then follow their call without re-arguing or silently deviating. Output a deterministic script printed is already measured and needs no label.

**Forge root**: every `.forge/...` path below is **relative to the resolved forge root** — `.forge/` on the default branch, `.forge/branch/<branch>/` (git-tracked) on any other branch. Resolve it per `${PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT}}/skills/fg-run/FORGE-ROOT.md` (skill-relative `../fg-run/FORGE-ROOT.md`) before reading state (ADR-0011). (fg-status only reports on the resolved root's branch; it does not survey other branches' roots.)

## How it runs (script-backed survey + table — ADR-0020 / ADR-0022)

The mechanical survey and the 6-column task table are produced by a **deterministic script**, not by an LLM re-reading `.forge/` and hand-rendering the table (that was slow — ADR-0020). Run the script and treat its rows, order, counts, values, and symbols as canonical — do not re-survey or recompute them. To honor the language contract, **translate only the fixed labels** (`No./Date/Task/Stage/Verify/Retro`, stage words, footer keys, and the no-state sentence) into the user's language while preserving every data value and row exactly; then derive the one next step in prose (the next-step machine below — the script never derives it).

**Machine mode (`--json`)**: pass `--json` to either script below and relay its JSON verbatim, with no translation, Markdown fence, diagnostic prose, next-step derivation or handoff table. Return immediately. The versioned schema and null/ordering/error contracts are in [STATUS-JSON.md](STATUS-JSON.md). This mode includes all history, full STATUS reasons, running/loop contracts and parsed follow-ups for external monitors. The following prose workflow applies only to human-readable modes.

Dual dispatch (ADR-0022): prefer bash, fall back to node.
- **Has bash** (mac/Linux/WSL/git-bash — the Bash tool's normal case): `bash "${PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT}}/scripts/forge-status.sh"` (full: table + footer) or `… --table` (table only).
- **No bash** (e.g. PowerShell-blocked Windows): `node "${PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT}}/scripts/forge-status.js"` — the node twin produces identical output (guarded by `scripts/forge-status.parity.test.sh`).

The two sections below (**What it prints** / **Task table**) are the **documentation of the script's output format** — the script emits exactly those columns and footer in canonical tokens. Keep them in sync with the script if the format ever changes (ADR-0020 consequence). Localize only those fixed tokens as described above; never alter task data or silently rebuild the table. The next-step line is also written in the user's language.

**The script outputs the table + footer counts ONLY — you must still surface what it omits, by reading those files directly (still read-only), or the report hides the very thing the user needs.** After running the script, before the handoff table:
- **`.forge/loop.md` present** → read it and report the **goal (one line), the `wall:` cause if set, and from the `## Check progress` ledger which stop-condition checks are failing — with each failing check's no-progress count (`×N`), regression count (`regressed: ×N`), `last-evidence`, and `reflection:`** (what was tried and why it stalled — Reflexion, ADR-0016) and round N/cap. This is load-bearing: without it the next step is a blind "resume fg-loop" every time, so a stuck loop looks identical run after run and the user never sees *why* it's stuck (the exact "keeps proposing the same task" failure mode). Name the failing check(s) and, when `×N ≥ 2`, `regressed: ×2`, or `wall:` is set, say *that* it's a no-progress/cap/fork/tension/safety/stalled-waiting/blocked-health/budget-exhausted wall the human must resolve — surfacing the `reflection` so they see the attempted approaches — not just "resume". **Report a `waiting ×N` check as a NON-wall, in different words from any wall**: a check declared `evidence: external` that is merely waiting asks *nothing* of the human, so say plainly "waiting on external evidence — nothing owed by you; re-trigger `fg-loop` once it lands" and give its `waiting ×N` + `last-evidence`. Do not fold it into the wall sentence — describing a wait as something the human must resolve recreates the very misclassification fg-loop's `waiting` state was added to remove (see `../fg-loop/SKILL.md` §2/§4). The exception is `wall: stalled-waiting`, which *is* a wall: the wait stalled at `×2` with unchanged evidence and the human now decides whether to keep waiting, fix the upstream, or drop the check. Likewise `wall: blocked-health (<capability>)` means a check command could not execute (missing tool/auth) — the fix is to the **environment**, not the code. **`wall: budget-exhausted` is different again — report it with NO failing-check framing, because there may be no failing check at all**: the drive reached its declared `budget-tokens` ceiling (or the pre-flight estimate said the remaining budget could not cover another task). Report `budget-spent` / `budget-tokens` (and the `avg`/`remaining` when pre-flight was the trigger), say plainly that nothing is broken and no code fix applies, and name the one real exit: the human **raises `budget-tokens`** — `budget-spent` is never reset (see `../fg-loop/SKILL.md` §4 #9). Reporting it as "checks are failing" would send the user hunting for a defect that does not exist. (These fields are persisted by fg-loop precisely so a stateless resume can report the real cause — see `../fg-loop/SKILL.md`.)
- **Active slot has a `run.md`** → read `STATUS.md` and state its `verified:` / `retro:` values in full (e.g. `failed (<reason>)`), not just the table glyph — the glyph says *that* it's blocked, the reason says *what to do*.
- **Recent quick-lane entries** → if `.forge/quick/LOG.md` has entries, show the most recent few (the footer only counts them).
- **`.forge/agenda.md` present** → read it and report in one line: the **destination** (from `## Destination`), the **number of `## Open questions` entries**, and **whether `## Not yet sharp` is non-empty** (fog standing or not) — plus the trigger to act on it: `/forge:fg-agenda`. The open-question count is what says whether the way is still foggy; **zero open questions with standing fog** means the next move is another **open** pass (re-trigger `fg-agenda` to sharpen the fog into questions), not resolving. **The script never reports this** — no agenda counter exists in the footer (deliberately: `scripts/forge-status.sh`/`.js` are left untouched), so this prose layer is the *only* place an agenda becomes visible. Report it and stop there: an agenda is a **parallel planning surface, not a stage of the loop**, so it is never derived as the next step below (see `../fg-agenda/SKILL.md`).

The table/counts are the at-a-glance layer; this is the diagnostic layer the next-step derivation actually depends on.

## What it surveys

Read these from `.forge/` (skip silently what doesn't exist):

- **Active slot** — `.forge/plan.md`, `.forge/run.md`, `.forge/STATUS.md` (read its `status:`, `verified:`, and `retro:` fields), and `.forge/running.md` (the **in-flight marker** fg-run writes immediately before launch with `workflow: pending`, then updates with a collectable host handle when available and deletes once `run.md` lands — its presence without a `run.md` means the launch boundary was reached but no durable result was collected). This is the one task currently active.
- **Backlog** — `.forge/backlog/*.md` (unexecuted ASKs produced by fg-ask). Read each plan's title (first `#` line) and `forge-slug`.
- **Awaiting done** — `.forge/executed/<slug>/` (parked by fg-run "Run all", each with `STATUS.md` at `status: executed`).
- **Done (history)** — `.forge/done/*/STATUS.md` (`status: done`; note each one's `retro:` = path or `skipped`).
- **Quick lane** — `.forge/quick/LOG.md` (entries written by fg-quick).
- **Goal loop** — `.forge/loop.md` (the goal contract written by fg-loop: one-line goal, `replan-round`/`replan-cap`, `budget-tokens`/`budget-spent`, stop-condition check states).
- **Agenda (decision queue)** — `.forge/agenda.md` (the decision queue written by fg-agenda: `## Destination`, the `## Open questions` entries, and whether `## Not yet sharp` holds fog). A parallel planning surface, not a task in the loop.
- **Supporting (counts only)** — `.forge/retro/` and `.forge/adr/` file counts.

## What it prints

Report in the user's language (the section labels below are canonical English — render them in the user's language). Show **in-flight detail, history in summary**:

- **Active slot** — task title · slug · has run.md? · STATUS `status`/`verified`/`retro`. (Or "none".)
- **Backlog** — list each unexecuted ASK (title · slug). (Or "none".)
- **Awaiting done (executed/)** — list each parked task. (Or "none".)
- **Done** — count + the most recent few (date-slug · `retro: done`/`skipped`). Summary, not a full dump.
- **Quick lane (quick/LOG)** — count + the most recent few entries. Summary.
- **Goal loop (loop.md)** — one line: goal · round N/cap · **spend `budget-spent`/`budget-tokens` when a ceiling is declared** (omit this part on `budget-tokens: none`) · checks passing/failing. Showing spend *before* it becomes a wall is the point — a ceiling the user only hears about at the halt is one they cannot pace against. **Say what the number is, not just the number**: it is raw token throughput for the whole project while the loop is alive (cache reads included, and work done in this repo between a wall and a resume counts), not this drive's billed cost — a safety bound, not an accounting ledger. Without that, a spend figure larger than the user expects reads as a bug rather than as the documented behavior (ADR-0016 amended 2026-08-20). (Omit the section when no `loop.md` exists.)
- **Follow-ups (followups.md)** — the script's last line `followups: open N — <bundle> <n> · … · unbundled <n>`: open candidates counted per follow-up bundle in ledger order (bundles with no open member are not listed). Relay it as is (localize only the fixed words); its point is that the user can name a bundle to fg-ask ("start bundle `docs-numbers`"), and that two names for one topic show up here so a human can merge them with `group` ([FOLLOWUPS-FORMAT.md](../fg-learn/FOLLOWUPS-FORMAT.md)). It is queue information, never the next step. (The script omits the line when nothing is open.)
- **Agenda (agenda.md)** — one line: destination · N open questions · fog yes/no · trigger `fg-agenda`. Comes from the diagnostic layer above, not from the script's output. (Omit the section when no `agenda.md` exists.)
- **Simple mode note** — when `simple` is `true` in the **top-level** `.forge/config.json`, add one line that auto-seal mode is on (after verification fg-run seals in the same turn as an unattended seal — ADR `260905-212045`), so an `executed`/awaiting-done entry should be rare while it is on. (Omit the line when `simple` is `false` or absent.)
- **Next step** — the single next step and how to trigger it, rendered as the **handoff table** (see below).

Keep it scannable. Don't paste full file contents — titles, slugs, and one-line states only.

### Task table

Render the tasks as a compact table with these six columns (column headers are canonical English — render them in the user's language):

```
No. | Date | Task | Stage | Verify | Retro
```

- **No.** — the task's **stable task number**, read from its `<!-- task: N -->` marker (assigned by fg-ask at creation; see PLAN-FORMAT.md). It never changes across buckets, so the same task shows the same number everywhere. A plan created before this feature has no marker — show `—`. This is the number fg-run accepts for selection ("run #7"). It is an identifier, not a position — the table's row order is still set by `priority`/`part`/recency, but the No. value is the fixed task number, not a row index.
- **Date** — the task's date. For `done/`, the directory's `YYYY-MM-DD`. For active/executed, the STATUS `executed:` date. For a fresh backlog item, `—`.
- **Task** — the task slug (or its one-line title). If the plan carries a `<!-- generated-by: fg-loop -->` marker (a fix-forward plan fg-loop auto-generated — see `../fg-loop/SKILL.md` §3), append a `(loop)` origin tag after the slug so auto-generated work is distinguishable from human-grilled work at a glance.
- **Stage (current stage only — not the full pipeline)** — the single stage the task currently sits at, mapped from its bucket:

  | Bucket | Stage |
  | --- | --- |
  | `backlog/` (planned, unexecuted) | `ask` |
  | active slot, `plan.md` only (no run.md) | `run` |
  | active slot, `plan.md` + `running.md` (no run.md — execution in flight) | `run` |
  | active slot `run.md` present, `verified:` **not** sealable (`pending`/missing/`failed`) | `run` |
  | active slot `run.md` present, `verified:` sealable (`yes`/`skipped`/`n/a`) | `done` |
  | `executed/`, `verified: failed` | `run` |
  | `executed/`, anything else | `done` |
  | `done/` (sealed) | `done ✔` |

  **Once a plan has run, the discriminator is who owns the next step — not which files exist.** (Before that it is simply where the work sits: an unexecuted `backlog/` plan reads `ask` even though fg-run is what promotes it.) A run whose UAT is owed or broken is still fg-run's — its verification-only resume (`pending`) or fix-and-re-run (`failed`) — so rendering it `done` would contradict the next-step machine below on the same screen (the table would read `done` while the handoff says `/forge:fg-run`). A parked `pending` is the one case that inverts: fg-run cannot reach it, so it routes to fg-done (step 3) and stays `done`. The statusline applies this same gating (ADR-0017, 3rd amendment) — the table now matches it.

- **Verify (O/~/—/✗)** — from the STATUS `verified:` field: `yes` → `O`; `skipped`/`n/a` → `~` (sealable waiver / not-applicable, not a positive confirmation); `pending` / missing / not yet reached → `—`; `failed` → `✗` (UAT ran, result broken — blocks seal). A `—` on a task that already has a `run.md` means the UAT is still owed; a `✗` means it needs fixing or re-grilling (see the next-step machine below). On a sealed `done/` task a `—` means **legacy** (sealed before ADR-0009, no `verified:` field) — not an in-flight pending; render it `—` (or note "legacy") and don't treat it as a gate violation.
- **Retro (O/X/—)** — from the STATUS `retro:` field: a retro path (retro done) → `O`; **a matching `.forge/retro/*-<slug>.md` file exists while STATUS still reads `pending` (normal pre-seal state — fg-done fills the field at seal; see the next-step machine) → `O`**; `skipped` → `X`; anything else (pending with no retro file / not yet reached) → `—`.

Example (No. is the stable `task:` number; `—` for plans created before task numbering):

```
No. | Date       | Task                  | Stage | Verify | Retro
#3  | 2026-06-06 | add-export-button     | run   | —      | —
#2  | 2026-06-06 | refactor-auth         | done  | O      | O
—   | 2026-06-04 | optional-retro-skip   | done  | ~      | X
```

The table derives purely from file location + the STATUS `verified:`/`retro:` fields (same read as everything else — still read-only). Keep the active slot / backlog / executed sections scannable too; the six columns are the shared shape.

## Deriving the next step (state machine)

Determine the one next step from the file layout, in this priority order:

0. **`.forge/loop.md` exists** → read its goal, scope, wall and check ledger, and report underlying task states for visibility. **If `wall:` is set and there is no relevant new evidence, explicit recheck request, or already-given resolving decision, the next step is the specific missing decision/evidence, NOT invoking fg-loop.** Name the affected checks, counts, evidence and round/cap (or spend/ceiling for budget-exhausted). Remain read-only. If there is no wall, or a resolving decision/relevant change/recheck request is present, route to **fg-loop's resume preflight** (`../fg-loop/SKILL.md`, §1), which owns validation and any contract writes; a re-trigger alone is not resolution. `waiting ×N` with `wall: none` remains a non-wall: no human decision is owed, resume when external evidence arrives. Every consumer, including fg-next one-shot and all-mode, must preserve this blocked-versus-runnable distinction.
1. **Active `run.md` exists** (a plan has run) — apply in this order (run → verify → done; the retro is decided inside the seal — ADR-0009, ADR `261024-191024`):
   - `STATUS.md` `verified: failed` → **the UAT ran and the result is broken** — fix it then re-run, or re-grill the plan. Routes to **fg-run** (fix-and-re-run) or fg-ask (re-grill), **not** fg-done. Trigger: `/forge:fg-run` (or `/forge:fg-ask`). Highest priority — a failed result blocks the seal.
   - `STATUS.md` `verified: pending` or missing → **verification is owed first** — the plan ran but its UAT was never completed. Re-entering fg-run takes its **verification-only resume** (it runs the UAT and writes `verified:` *without* re-executing the workflow — see fg-run step 4), which precedes the seal. Trigger: `/forge:fg-run`. Do not route past this to fg-done.
   - `verified:` sealable (`yes`/`skipped`/`n/a`), not yet sealed → **fg-done** — it seals and, in the same step, decides the retro (writes a log when the run left something to learn; asks once only if a promotion clears the bar). Trigger: `/forge:fg-done`. A present retro file or `retro: skipped` changes nothing here — still fg-done.
1b. **Active `plan.md` and `running.md` exist, but no `run.md`** → the execution is **in flight** (fg-run reached the launch boundary and `run.md` has not been written; `workflow: pending` means no collectable host handle was recorded yet). The next step is **to wait or collect, not to run**: fg-run uses the matching host adapter to collect or wait when it can; an unknown or uncollectable execution may still be running in another session, so it shows the marker age and requires human confirmation before rebuilding. Re-entering fg-run is safe because it never silently re-executes. Say that plainly; a bare "next: fg-run (execute)" here is the "keeps telling me to run fg-run" bug (ADR `260909-150614`). Trigger: `/forge:fg-run` (collects/waits; asks before any rebuild).
2. **Active `plan.md` exists but no `run.md` (and no `running.md`)** → **fg-run** (execute). Trigger: `/forge:fg-run`.
3. **Active slot empty, but `executed/` has parked tasks** → branch each parked task on its `STATUS.md` `verified:` first (same precedence as the active slot — verify before the seal):
   - `verified: failed` → **fix-and-re-run or re-grill**, **not** the seal. Routes to **fg-run**, which unparks this `executed/<slug>` task into the active slot before fix-and-re-run (see fg-run's "Failed parked-task recovery"), or fg-ask re-grill. Trigger: `/forge:fg-run` / `/forge:fg-ask`.
   - `verified: pending` or missing → **verification recovery**. Run all verifies each task before parking, so new tasks won't sit here; an older run predating the gate can. It has no active `run.md`, so fg-run's verification-only resume can't reach it — route to **fg-done**, which runs the UAT at seal time and records it before deciding the retro (Trigger: `/forge:fg-done`). Flag this so the user isn't surprised by the guard.
   - `verified:` sealable (`yes`/`skipped`/`n/a`) → **fg-done** (seal, deciding each task's retro on the way). Trigger: `/forge:fg-done`; `fg-done all` seals every parked task at once as unattended seals.

   When several are parked, report each task's state; the single next step is the highest-priority unmet one (failed → pending → seal).
4. **Active slot empty, but `backlog/` has unexecuted plans** → **fg-run** (it promotes from the backlog), or **fg-ask** to refine first. Trigger: `/forge:fg-run`.
5. **Everything empty (active + backlog + executed)** → no work in progress → **fg-ask** to start a new task. Trigger: `/forge:fg-ask`.

Render the derived step as the **handoff table** per [`../fg-next/HANDOFF.md`](../fg-next/HANDOFF.md) — the single definition of its shape; never restate that layout here. Fill it from this derivation: `Just did` = the survey just reported, `Next step` = the derived skill and its role, `How to start` = that step's trigger above, `Alternative` = the second route only where the derivation names one (e.g. the `verified: failed` fix-and-re-run **or** re-grill branch). Do **not** ask whether to proceed and do **not** invoke it — informing is fg-status's job; acting on the next step is `fg-next`'s (ADR-0015). The derivation above is unchanged by this: the table is only how the answer is rendered.

For step 0's unresolved-wall branch, override the skill/trigger cells: `Next step` names the concrete missing decision or evidence, and `How to start` tells the user what to supply in this conversation. Do not substitute `/forge:fg-loop` or `fg-next` for that missing input. A resolving decision already supplied routes to fg-loop's preflight instead of asking again.

## Handoff

There is no loop handoff — fg-status is self-contained and read-only. End with the handoff table (per `../fg-next/HANDOFF.md`, as filled above) so the user knows where they stand. The status report itself — the task table, the diagnostic layer, the section lines — is fg-status's *body*, not prose introducing the handoff, so it stays where it is; the table replaces only the next-step line and is the last thing on screen. If they want to act on it, they trigger the named skill themselves — or run `fg-next`, the acting sibling, which derives that same next step and runs it right away — announcing it in one line, with no separate go-ahead.

**If the user seems unsure what a step or skill actually does** (a newcomer, or a next step naming a skill they may not know), add one line below the table pointing to the usage help: *"명령 사용법이 필요하면 `/forge:fg-help`"* (render in the user's language). This is a light, optional pointer — omit it when the user is clearly fluent; fg-help is the read-only usage reporter, a sibling utility, not part of this state machine.

## Document impact

- **None.** fg-status creates and modifies nothing. It is pure read-only reporting.
