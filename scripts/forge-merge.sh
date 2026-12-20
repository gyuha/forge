#!/usr/bin/env bash
# forge-merge.sh — deterministic branch-forge integration primitive
# (task forge-merge-script-extract; extends the ADR-0030/ADR-0020 script-backing
# pattern to fg-merge). The MECHANICAL integration runs here so it works AI-free
# in CI; the JUDGMENT (semantic ADR contradictions, conflict prose, handoff) stays
# in fg-merge's skill.
#
# Runs AFTER `git merge <branch>` brought `.forge/branch/<branch>/` into the
# default branch. It does NOT run git. (The interactive fg-merge skill may run
# `git merge` itself before calling this, in its merge-and-integrate mode — ADR
# 260717-10a — but this script never does; that git-free property is what keeps
# it usable AI-free in CI.) It integrates the branch root's permanent forge docs
# into the top-level `.forge/`:
#   ADRs   — time-based IDs moved as-is; exact-ID collision -> next free letter,
#            NO cascade renumber (the #77 scheme); incoming grandfathered NNNN
#            moved as-is, but a collision with a frozen target NNNN halts (exit 4).
#   retros — moved; `-2` on filename collision.
#   CONTEXT.md — terms appended; a term redefined differently halts (exit 4).
#   done/ + backlog/ — folded, with ONE monotonic task-number remap across both.
#   followups.md — IDs deduplicated; source/taken task refs remapped. Conflicting
#            same-ID records or malformed ledgers halt before any writes (exit 4).
#            Unresolved task references are preserved as historical references.
#   dropped/ — moved (never blocks).
#   bumped-ADR cross-references — rewritten within the moved incoming docs;
#            merge-changed non-.forge/ files are grepped and WARNED (never rewritten).
#   then the branch folder is removed (+ empty slashed parent pruned).
#
# GATE-FIRST, NON-DESTRUCTIVE-ON-REFUSE: blocking conditions exit non-zero BEFORE
# anything moves.
#
# Usage:  forge-merge.sh [<branch>] [--completed <YYYY-MM-DD>] [--gate-only]
#   <branch>  branch whose root to integrate; omitted => resolve (one leaf root =>
#             that one; several => exit 6 list).
#   --gate-only  resolve the root and judge ONLY the in-flight gate (exit 3), then
#             exit 0 (`GATE_OK`) without moving anything. fg-merge's `to <target>`
#             mode runs it on the feature branch before committing/merging (ADR
#             261006-102435). The conflict gates (exit 4) are skipped: they compare
#             against the target `.forge/`, which is stale on a feature branch.
#
# Exit codes (fg-merge routes; CI fails on any non-zero):
#   0  integrated OK (branch folder removed)
#   2  nothing to integrate (no branch root / named branch absent / empty)
#   3  in-flight branch state (active slot · executed/ · pending quick · loop.md)
#   4  genuine conflict needs a human: CONTEXT term redefinition, or an incoming
#      grandfathered NNNN ADR colliding with a frozen target NNNN. Nothing moved.
#      (Semantic ADR contradictions are NOT script-detectable — left to PR review.)
#   6  ambiguous: several branch roots and no <branch> given
#
# Dependencies: bash + coreutils + awk/sed/grep (+ git only for the warn-only
# external-ref grep, best-effort).  Dual dispatch: forge-merge.js twin.

set -u

# --- args --------------------------------------------------------------------
branch_arg=""; completed=""; gate_only=0
while [ $# -gt 0 ]; do
  case "$1" in
    --completed) completed="${2:-}"; shift 2 ;;
    --gate-only) gate_only=1; shift ;;
    -*) echo "forge-merge: unknown arg: $1" >&2; exit 64 ;;
    *)  branch_arg="$1"; shift ;;
  esac
done
[ -n "$completed" ] || completed="$(date +%F 2>/dev/null || echo 0000-00-00)"

top="$(git rev-parse --show-toplevel 2>/dev/null || true)"
prefix="${top:+$top/}"
TARGET="${prefix}.forge"
BRANCHES_DIR="$TARGET/branch"

# --- resolve which branch root to integrate ----------------------------------
is_leaf_root() {
  for m in adr retro done backlog dropped; do [ -d "$1/$m" ] && return 0; done
  for m in CONTEXT.md plan.md run.md STATUS.md loop.md followups.md; do [ -e "$1/$m" ] && return 0; done
  return 1
}
find_leaf_roots() {
  local parent="${1:-$BRANCHES_DIR}" d
  [ -d "$parent" ] || return 0
  for d in "$parent"/*; do
    [ -d "$d" ] && [ ! -L "$d" ] || continue
    if is_leaf_root "$d"; then echo "$d"; else find_leaf_roots "$d"; fi
  done
}
if [ -n "$branch_arg" ]; then
  SRC="$BRANCHES_DIR/$branch_arg"
  { [ -d "$SRC" ] && is_leaf_root "$SRC"; } || { echo "EMPTY no-branch-root branch=$branch_arg"; exit 2; }
else
  roots="$(find_leaf_roots)"; n="$(printf '%s\n' "$roots" | grep -c . )"
  if   [ "$n" -eq 0 ]; then echo "EMPTY nothing-to-integrate"; exit 2
  elif [ "$n" -eq 1 ]; then SRC="$roots"
  else echo "AMBIGUOUS several-branch-roots:"; printf '%s\n' "$roots"; exit 6; fi
fi

# --- helpers -----------------------------------------------------------------
slugof() { sed -n 's/.*forge-slug:[[:space:]]*\([^ ]*\)[[:space:]]*-->.*/\1/p' "$1" 2>/dev/null | head -1 | tr -d '\r'; }
taskof() { sed -n 's/.*task:[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$1" 2>/dev/null | head -1 | tr -d '\r'; }
is_timebased() { printf '%s' "$1" | grep -qE '^[0-9]{6}-[0-9]{2}[a-z]+-|^[0-9]{6}-[0-9]{6}[a-z]?-'; }
is_nnnn()      { printf '%s' "$1" | grep -qE '^[0-9]{4}-'; }
# CONTEXT.md units (CONTEXT-FORMAT.md): a TERM is a `**Name**:` entry; `## X` is
# an optional GROUP subheading, NOT a term. Reading groups as terms is what made
# two canonical glossaries always collide on their shared `## Language` (a false
# exit 4), while the merge path then skipped that heading and would have dropped
# the incoming terms — the false gate was accidentally preventing silent loss.
# `index()` on the remainder finds the FIRST `**:` so the name is non-greedy.
ctx_awk_nm='function nm(l,  i){ if (substr(l,1,2)!="**") return ""; i=index(substr(l,3),"**:"); return (i>1)?substr(l,3,i-1):"" }'
ctx_terms()    { [ -f "$1" ] || return 0; awk "$ctx_awk_nm"'{ n=nm($0); if (n!="") print n }' "$1" | tr -d '\r'; }
ctx_headings() { [ -f "$1" ] || return 0; awk '/^## /{s=$0; sub(/^## /,"",s); print s}' "$1" | tr -d '\r'; }
# body of term $2: lines after its `**$2**:` line, up to the next term / `## ` / EOF
ctx_body()  { awk -v t="$2" "$ctx_awk_nm"'
  BEGIN{f=0}
  { n=nm($0)
    if (n!="") { if (f) exit; if (n==t) f=1; next }
    if (substr($0,1,3)=="## ") { if (f) exit; next }
    if (f) print }' "$1"; }
# the group heading term $2 sits under ("" when it sits outside any group)
ctx_group() { awk -v t="$2" "$ctx_awk_nm"'
  { if (substr($0,1,3)=="## ") { g=substr($0,4) }
    else { n=nm($0); if (n!="" && n==t) { print g; exit } } }' "$1" | tr -d '\r'; }
# insert block file $3 into $1 at the end of group $2's section (before the next
# `## `), or append at EOF — adding the heading when the group is new.
ctx_insert() { # $1=target  $2=group ("" = ungrouped)  $3=block file
  local out; out="$(mktemp)"
  if [ -n "$2" ] && grep -qxF "## $2" "$1"; then
    awk -v g="## $2" -v bf="$3" '
      BEGIN{found=0; ins=0}
      { if ($0==g) { found=1; print; next }
        if (found && !ins && substr($0,1,3)=="## ") { while ((getline l < bf) > 0) print l; close(bf); ins=1 }
        print }
      END{ if (found && !ins) { while ((getline l < bf) > 0) print l; close(bf) } }' "$1" > "$out"
  else
    cp "$1" "$out"
    [ -n "$2" ] && printf '\n## %s\n' "$2" >> "$out"
    cat "$3" >> "$out"
  fi
  mv "$out" "$1"
}

# --- GATE 1: in-flight branch state ------------------------------------------
inflight=""
[ -f "$SRC/plan.md" ] && inflight="active-slot(plan.md)"
[ -z "$inflight" ] && [ -d "$SRC/executed" ] && [ -n "$(ls -A "$SRC/executed" 2>/dev/null)" ] && inflight="executed/"
[ -z "$inflight" ] && [ -f "$SRC/loop.md" ] && inflight="loop.md(goal contract)"
if [ -z "$inflight" ] && [ -f "$SRC/quick/LOG.md" ]; then
  grep -qiE '^(- )?(result|결과)[[:space:]]*:[[:space:]]*pending' "$SRC/quick/LOG.md" && inflight="quick(pending)"
fi
[ -n "$inflight" ] && { echo "GATE_INFLIGHT $inflight branch=$SRC — seal/recover/resume on the branch first"; exit 3; }
[ "$gate_only" -eq 1 ] && { echo "GATE_OK branch=$SRC"; exit 0; }

# --- GATE 2: CONTEXT term redefinition ---------------------------------------
if [ -f "$SRC/CONTEXT.md" ] && [ -f "$TARGET/CONTEXT.md" ]; then
  # Unrecognized shape: `## ` headings but zero `**Term**:` entries. Merging
  # would silently do nothing — worse than the false conflict this replaces — so
  # stop and let a human look.
  if [ -z "$(ctx_terms "$SRC/CONTEXT.md")" ] && [ -n "$(ctx_headings "$SRC/CONTEXT.md")" ]; then
    echo "GATE_CONFLICT context-unrecognized-shape (headings but no \`**Term**:\` entries) — human resolves"; exit 4
  fi
  while IFS= read -r term; do
    [ -n "$term" ] || continue
    ctx_terms "$TARGET/CONTEXT.md" | grep -qxF "$term" || continue
    sb="$(ctx_body "$SRC/CONTEXT.md" "$term")"; tb="$(ctx_body "$TARGET/CONTEXT.md" "$term")"
    [ "$sb" = "$tb" ] || { echo "GATE_CONFLICT context-term-redefinition term=[$term] — human resolves"; exit 4; }
  done <<EOF
$(ctx_terms "$SRC/CONTEXT.md")
EOF
fi

# --- GATE 3: incoming grandfathered NNNN ADR colliding with a frozen target --
if [ -d "$SRC/adr" ]; then
  for f in "$SRC"/adr/*.md; do
    [ -e "$f" ] || continue; bn="$(basename "$f")"
    is_nnnn "$bn" || continue
    num="$(printf '%s' "$bn" | sed -E 's/^([0-9]{4})-.*/\1/')"
    if ls "$TARGET"/adr/"$num"-*.md >/dev/null 2>&1 || ls "$TARGET"/adr/retired/"$num"-*.md >/dev/null 2>&1; then
      echo "GATE_CONFLICT incoming-NNNN-collides ADR-$num (frozen target) — human resolves (no cascade renumber)"; exit 4
    fi
  done
fi

# Prepare task references and the merged ledger before mutating either tree.
# Unknown legacy references stay unchanged; only incoming plans define mappings.
merge_tmp="$(mktemp -d)" || exit 4
trap 'rm -rf "$merge_tmp"' EXIT
: > "$merge_tmp/tasks"
plan_task_remap() {
  local tmax=0 n
  for p in "$TARGET"/backlog/*.md "$TARGET"/plan.md "$TARGET"/executed/*/plan.md "$TARGET"/done/*/plan.md; do
    [ -e "$p" ] || continue; n="$(taskof "$p")"; [ -n "$n" ] && [ "$n" -gt "$tmax" ] && tmax="$n"
  done
  # incoming plans in ascending old-N order (done/*/plan.md + backlog/*.md)
  local incoming="" line oldn f
  for f in "$SRC"/done/*/plan.md "$SRC"/backlog/*.md; do
    [ -e "$f" ] || continue; oldn="$(taskof "$f")"; [ -n "$oldn" ] || oldn=0
    incoming="$incoming$oldn	$f"$'\n'
  done
  incoming="$(printf '%s' "$incoming" | grep -c . >/dev/null 2>&1 && printf '%s' "$incoming" | sort -n)"
  while IFS=$'\t' read -r oldn f; do
    [ -n "${f:-}" ] || continue
    tmax=$((tmax+1))
    printf '%s\t%s\t%s\n' "$oldn" "$tmax" "$f" >> "$merge_tmp/tasks"

  done <<EOF
$incoming
EOF
}
plan_task_remap
if ! awk -F '\t' '$1 != "0" {if (seen[$1]++) exit 1}' "$merge_tmp/tasks"; then
  echo "GATE_CONFLICT duplicate-incoming-task — human resolves"; exit 4
fi
validate_followups() {
  awk -v mapfile="$merge_tmp/tasks" -v targetfile="$merge_tmp/target" '
    function fail(msg) { print "GATE_CONFLICT " msg " — human resolves" > "/dev/stderr"; bad=1; exit 1 }
    function trim(s) { sub(/\n+$/, "", s); return s }
    function flush(   b, body) {
      if (id == "") return
      b=trim(block)
      body=b; sub(/^[^\n]*\n?/, "", body); if(body !~ /[^[:space:]]/) fail("empty-followup-body")
      if (seenFile[side SUBSEP id]++) fail("duplicate-followup-id")
      if (id in blocks) { if (blocks[id] != b) fail("followup-id-conflict") }
      else { order[++count]=id; blocks[id]=b }
      id=""; block=""
    }
    BEGIN { while ((getline line < mapfile)>0) { split(line,m,"\t"); if(m[1]!="0") mapping[m[1]]=m[2] }; close(mapfile) }
    FNR==1 { flush(); side=(FILENAME==targetfile ? "target" : "source") }
    {
      gsub(/\r/, "")
      if (index($0,"<!-- followup:")) {
        flush()
        if ($0 !~ /^<!-- followup: fu-[a-f0-9]+ \| source: [^[:space:]|<>\/\\]+ \| task: ([1-9][0-9]*|-) \| date: [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] \| status: (open|taken|dismissed) \| taken: ([1-9][0-9]*|-)( \| bundle: [^[:space:]|<>\/\\]+)? -->$/) fail("invalid-followups")
        nf=split($0,a," [|] ")
        # Optional trailing bundle field (ADR 261220-152351): kept as-is, never remapped.
        bsfx=""
        if(nf==7) { bun=a[7]; sub(/^bundle: /,"",bun); sub(/ -->$/,"",bun); if(bun!="-" && (bun ~ /^\./ || index(bun,".."))) fail("invalid-followups"); if(bun!="-") bsfx=" | bundle: " bun }
        source=a[2]; sub(/^source: /,"",source)
        if(source ~ /^\./ || index(source,"..")) fail("invalid-followups")
        id=a[1]; sub(/^<!-- followup: /,"",id)
        if(length(id)!=15) fail("invalid-followups")
        task=a[3]; sub(/^task: /,"",task)
        state=a[5]; sub(/^status: /,"",state)
        taken=a[6]; sub(/^taken: /,"",taken); sub(/ -->$/,"",taken)
        if ((state=="taken") != (taken!="-")) fail("invalid-followups")
        if(side=="source") { if(task in mapping) task=mapping[task]; if(taken in mapping) taken=mapping[taken] }
        block=a[1] " | " a[2] " | task: " task " | " a[4] " | " a[5] " | taken: " taken bsfx " -->\n"
      } else if(id!="") block=block $0 "\n"
      else headers[side]=headers[side] $0 "\n"
    }
    END {
      if(bad) exit 1
      flush()
      h=trim(headers["target"]); if(h=="") h=trim(headers["source"]); if(h=="") h="# Follow-ups"
      printf "%s\n",h
      for(i=1;i<=count;i++) printf "\n%s\n",blocks[order[i]]
    }
  ' "$1" "$2"
}
if [ -e "$SRC/followups.md" ]; then
  for ledger in "$SRC/followups.md" "$TARGET/followups.md"; do
    if [ -L "$ledger" ] || { [ -e "$ledger" ] && [ ! -f "$ledger" ]; }; then
      echo "GATE_CONFLICT invalid-followups-file — human resolves"; exit 4
    fi
  done
  # Files are copied to fixed names so absent/empty ledgers are unambiguous to awk.
  : > "$merge_tmp/target"; : > "$merge_tmp/source"
  if [ -e "$TARGET/followups.md" ]; then cp "$TARGET/followups.md" "$merge_tmp/target" || exit 4; fi
  cp "$SRC/followups.md" "$merge_tmp/source" || exit 4
  if ! validate_followups "$merge_tmp/target" "$merge_tmp/source" > "$merge_tmp/followups"; then
    echo "GATE_CONFLICT followups — human resolves"; exit 4
  fi
fi

# Validate archived snapshots before mutation; stage only marker-field rewrites.
: > "$merge_tmp/snapshots"
: > "$merge_tmp/empty"
snapshot_index=0
for snapshot in "$SRC"/retro/*.md "$SRC"/done/*/run.md; do
  [ -f "$snapshot" ] || continue
  grep -q '<!-- followup:' "$snapshot" || continue
  if [ -L "$snapshot" ] || ! validate_followups "$merge_tmp/empty" "$snapshot" > /dev/null; then
    echo "GATE_CONFLICT followup-snapshot — human resolves"; exit 4
  fi
  snapshot_index=$((snapshot_index+1))
  staged="$merge_tmp/snapshot-$snapshot_index"
  awk -v mapfile="$merge_tmp/tasks" '
    BEGIN { while((getline line < mapfile)>0){split(line,m,"\t");if(m[1]!="0") mapping[m[1]]=m[2]};close(mapfile) }
    /^<!-- followup:/ {
      split($0,a," [|] "); task=a[3];sub(/^task: /,"",task); taken=a[6];sub(/^taken: /,"",taken);sub(/ -->\r?$/,"",taken)
      if(task in mapping) sub(/ [|] task: ([1-9][0-9]*|-) /," | task: " mapping[task] " ")
      if(taken in mapping) sub(/ [|] taken: ([1-9][0-9]*|-) /," | taken: " mapping[taken] " ")
    }
    {print}
  ' "$snapshot" > "$staged" || exit 4
  # awk prints a final newline; preserve an unterminated original body exactly.
  if [ -n "$(tail -c 1 "$snapshot")" ]; then
    bytes="$(wc -c < "$staged")"
    head -c "$((bytes-1))" "$staged" > "$staged.trim" || exit 4
    mv "$staged.trim" "$staged"
  fi
  printf '%s\t%s\n' "$staged" "$snapshot" >> "$merge_tmp/snapshots"
done

# =============================================================================
# MUTATION PHASE (past all gates)
# =============================================================================
MOVED=""              # newline-list of destination paths of moved incoming docs
track() { MOVED="$MOVED$1"$'\n'; }
BUMPS=""              # newline-list of "oldid newid" for cross-ref rewrite

next_free_letter() { # $1=adr-dir $2=base(YYMMDD-HH or YYMMDD-HHMMSS)
  local dir="$1" base="$2" used c
  # scan BOTH active adr/ and adr/retired/ — retired ids are frozen and never
  # reused, so a bumped letter must skip letters taken in either place.
  used="$( { ls "$dir"/"$base"[a-z]*-*.md 2>/dev/null; ls "$dir"/retired/"$base"[a-z]*-*.md 2>/dev/null; } | sed -n "s#.*/$base\([a-z]\{1,\}\)-.*#\1#p")"
  for c in a b c d e f g h i j k l m n o p q r s t u v w x y z; do
    printf '%s\n' "$used" | grep -qx "$c" || { echo "$c"; return 0; }
  done
  echo "aa"
}

integrate_adrs() {
  [ -d "$SRC/adr" ] || return 0
  mkdir -p "$TARGET/adr"
  local f bn id rest base letter newid dest
  for f in "$SRC"/adr/*.md; do
    [ -e "$f" ] || continue; bn="$(basename "$f")"
    if is_timebased "$bn"; then
      if printf '%s' "$bn" | grep -qE '^[0-9]{6}-[0-9]{6}[a-z]?-'; then    # second-granularity (current)
        id="$(printf '%s' "$bn" | sed -E 's/^([0-9]{6}-[0-9]{6}[a-z]?)-.*/\1/')"
        rest="$(printf '%s' "$bn" | sed -E 's/^[0-9]{6}-[0-9]{6}[a-z]?-(.*)/\1/')"
        base="$(printf '%s' "$id" | sed -E 's/([0-9]{6}-[0-9]{6})[a-z]?/\1/')"
      else                                                                 # hour-granularity (grandfathered)
        id="$(printf '%s' "$bn" | sed -E 's/^([0-9]{6}-[0-9]{2}[a-z]+)-.*/\1/')"
        rest="$(printf '%s' "$bn" | sed -E 's/^[0-9]{6}-[0-9]{2}[a-z]+-(.*)/\1/')"
        base="$(printf '%s' "$id" | sed -E 's/([0-9]{6}-[0-9]{2})[a-z]+/\1/')"
      fi
      if [ -e "$TARGET/adr/$bn" ] || ls "$TARGET"/adr/"$id"-*.md >/dev/null 2>&1 \
         || [ -e "$TARGET/adr/retired/$bn" ] || ls "$TARGET"/adr/retired/"$id"-*.md >/dev/null 2>&1; then
        letter="$(next_free_letter "$TARGET/adr" "$base")"; newid="${base}${letter}"
        dest="$TARGET/adr/${newid}-${rest}"
        echo "  adr collision: $id -> $newid"
        BUMPS="$BUMPS$id $newid"$'\n'
        mv "$f" "$dest"; track "$dest"
      else
        mv "$f" "$TARGET/adr/$bn"; track "$TARGET/adr/$bn"
      fi
    else
      # NNNN incoming: collision already gated out (GATE 3) -> safe move-as-is
      mv "$f" "$TARGET/adr/$bn"; track "$TARGET/adr/$bn"
    fi
  done
  # retired/ (if the branch retired any) — move as-is (ids are frozen either scheme)
  if [ -d "$SRC/adr/retired" ]; then
    mkdir -p "$TARGET/adr/retired"
    for f in "$SRC"/adr/retired/*.md; do [ -e "$f" ] || continue; mv "$f" "$TARGET/adr/retired/$(basename "$f")"; done
  fi
}

integrate_retros() {
  [ -d "$SRC/retro" ] || return 0
  mkdir -p "$TARGET/retro"
  local f bn dest
  for f in "$SRC"/retro/*.md; do
    [ -e "$f" ] || continue; bn="$(basename "$f")"; dest="$TARGET/retro/$bn"
    [ -e "$dest" ] && dest="$TARGET/retro/${bn%.md}-2.md"
    mv "$f" "$dest"; track "$dest"
  done
}

integrate_context() {
  [ -f "$SRC/CONTEXT.md" ] || return 0
  if [ ! -f "$TARGET/CONTEXT.md" ]; then
    cp "$SRC/CONTEXT.md" "$TARGET/CONTEXT.md"; track "$TARGET/CONTEXT.md"; return 0
  fi
  local term grp blk bdy
  while IFS= read -r term; do
    [ -n "$term" ] || continue
    ctx_terms "$TARGET/CONTEXT.md" | grep -qxF "$term" && continue  # exists (identical body — gated)
    grp="$(ctx_group "$SRC/CONTEXT.md" "$term")"
    blk="$(mktemp)"
    # `$( )` strips trailing newlines, mirroring the .js twin's trailing-empty
    # trim — without this the two emit a different number of blank lines.
    bdy="$(ctx_body "$SRC/CONTEXT.md" "$term")"
    { printf '\n**%s**:\n' "$term"; [ -n "$bdy" ] && printf '%s\n' "$bdy"; } > "$blk"
    ctx_insert "$TARGET/CONTEXT.md" "$grp" "$blk"
    rm -f "$blk"
  done <<EOF
$(ctx_terms "$SRC/CONTEXT.md")
EOF
  track "$TARGET/CONTEXT.md"
}

# ONE monotonic task-number remap across incoming done/ + backlog/, then fold.
integrate_done_and_backlog() {
  local oldn newn f
  while IFS=$'\t' read -r oldn newn f; do
    [ -n "${f:-}" ] || continue
    sed -i.bak -E "s/(task:[[:space:]]*)[0-9]+/\1$newn/" "$f" 2>/dev/null && rm -f "$f.bak"
  done < "$merge_tmp/tasks"
  # fold done/
  if [ -d "$SRC/done" ]; then
    mkdir -p "$TARGET/done"
    for d in "$SRC"/done/*/; do
      [ -d "$d" ] || continue; bn="$(basename "$d")"; dest="$TARGET/done/$bn"
      [ -e "$dest" ] && dest="$TARGET/done/${bn}-2"
      mv "$d" "$dest"; track "$dest"
    done
  fi
  # fold backlog/
  if [ -d "$SRC/backlog" ]; then
    mkdir -p "$TARGET/backlog"
    for f in "$SRC"/backlog/*.md; do
      [ -e "$f" ] || continue; bn="$(basename "$f")"; dest="$TARGET/backlog/$bn"
      if [ -e "$dest" ]; then dest="$TARGET/backlog/${bn%.md}-2.md"
        s="$(slugof "$f")"; [ -n "$s" ] && sed -i.bak "s/forge-slug:[[:space:]]*$s/forge-slug: ${s}-2/" "$f" 2>/dev/null && rm -f "$f.bak"
      fi
      mv "$f" "$dest"; track "$dest"
    done
  fi
}

integrate_dropped() {
  [ -d "$SRC/dropped" ] || return 0
  mkdir -p "$TARGET/dropped"
  for d in "$SRC"/dropped/*/; do
    [ -d "$d" ] || continue; bn="$(basename "$d")"; dest="$TARGET/dropped/$bn"
    [ -e "$dest" ] && dest="$TARGET/dropped/${bn}-2"
    mv "$d" "$dest"
  done
}

rewrite_bumped_crossrefs() {
  [ -n "$BUMPS" ] || return 0
  local bt='`'
  local oldid newid target
  while IFS=' ' read -r oldid newid; do
    [ -n "${newid:-}" ] || continue
    while IFS= read -r target; do
      [ -f "$target" ] || continue
      # `ADR-<id>` needs an id boundary (next char not [a-z0-9], or EOL) so an already-bumped
      # `<id>a` is not double-bumped to `<id>aa` and a prefix-sharing ADR `<id>b` is untouched.
      # The backtick form ADR `<id>` is bounded by its closing backtick. A bare backticked `<id>`
      # is NOT rewritten: it cannot be told from a same-second retro id.
      sed -i.bak "s/ADR-$oldid\([^a-z0-9]\)/ADR-$newid\1/g; s/ADR-$oldid\$/ADR-$newid/; s/$oldid-/$newid-/g; s/ADR $bt$oldid$bt/ADR $bt$newid$bt/g" "$target" 2>/dev/null && rm -f "$target.bak"
    done <<EOF
$MOVED
EOF
  done <<EOF
$BUMPS
EOF
  # warn-only: merge-changed non-.forge/ files may cite a bumped id by its old value
  if [ -n "$top" ] && git -C "$top" rev-parse ORIG_HEAD >/dev/null 2>&1; then
    while IFS=' ' read -r oldid newid; do
      [ -n "${newid:-}" ] || continue
      git -C "$top" diff --name-only ORIG_HEAD..HEAD 2>/dev/null | grep -v '^\.forge/' | while IFS= read -r pf; do
        [ -f "$top/$pf" ] || continue
        if grep -qF "ADR-$oldid" "$top/$pf" 2>/dev/null; then echo "  WARN external ref ADR-$oldid in $pf (now $newid) — rewrite by hand"
        elif grep -qF "ADR $bt$oldid$bt" "$top/$pf" 2>/dev/null; then echo "  WARN external ref ADR $bt$oldid$bt in $pf (now $newid) — rewrite by hand"; fi
      done
    done <<EOF
$BUMPS
EOF
  fi
}

remove_branch_folder() {
  rm -rf "$SRC"
  # prune empty slashed parent (feature/x -> feature/)
  local parent; parent="$(dirname "$SRC")"
  [ "$parent" != "$BRANCHES_DIR" ] && [ -d "$parent" ] && [ -z "$(ls -A "$parent" 2>/dev/null)" ] && rmdir "$parent" 2>/dev/null || true
}

while IFS=$'\t' read -r staged snapshot; do
  [ -n "${snapshot:-}" ] || continue
  cp "$staged" "$snapshot" || exit 4
done < "$merge_tmp/snapshots"
integrate_adrs
integrate_retros
integrate_context
integrate_done_and_backlog
integrate_dropped
if [ -f "$merge_tmp/followups" ]; then cp "$merge_tmp/followups" "$TARGET/followups.md" || exit 4; fi
rewrite_bumped_crossrefs
remove_branch_folder

echo "SEALED integrated branch=$SRC target=$TARGET"
exit 0
