#!/usr/bin/env bash
# Run Codex once and keep its files together. Windows (Git Bash), macOS and Linux.
# Usage: cx.sh check
#        [CX_EFFORT=medium|high|xhigh|max] [CX_MODEL=name] cx.sh build|read|fix <run-folder> <name> <work-folder> [session-id, for fix]
# Run folders live in ~/codex-handoff/runs and worktrees in ~/codex-handoff/worktrees.
# Reads <run-folder>/<name>-brief.md. Writes <name>-run.txt (mode and work folder), <name>.md (the answer), <name>.jsonl, <name>-stderr.txt, <name>-exit.txt.
set -u
die() { echo "cx: $*" >&2; exit 2; }
here() { pwd -W 2>/dev/null || pwd -P; }  # -W gives C:/... in Git Bash; other systems don't have it
lower() { tr 'A-Z' 'a-z'; }
# Apps started from the desktop often miss these folders, where the Codex installers put it.
PATH="$PATH:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$HOME/AppData/Local/Programs/OpenAI/Codex/bin:$HOME/AppData/Roaming/npm"
command -v git >/dev/null || die "Git is not installed"
codex=$(command -v codex.cmd || command -v codex) || die "Codex is not installed"
mkdir -p "$HOME/codex-handoff/runs" "$HOME/codex-handoff/worktrees" || die "cannot create $HOME/codex-handoff"
home=$(cd "$HOME/codex-handoff" && here) || die "cannot open $HOME/codex-handoff"
if timeout --version 2>/dev/null | grep -q GNU; then limited() { timeout "$@"; }
elif command -v perl >/dev/null; then  # macOS has no timeout command
  limited() { perl -e 'my $t = shift; my $p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV or exit 127 }
    $SIG{ALRM} = sub { kill "TERM", -$p; sleep 5; kill "KILL", -$p; exit 124 };
    alarm $t; waitpid $p, 0; exit($? & 127 ? 128 + ($? & 127) : $? >> 8)' "$@"; }
else die "no way to set a time limit: install GNU timeout or perl"; fi
if [ "${1:-}" = check ]; then
  limited 60 "$codex" --version || die "Codex is installed but does not start"
  limited 60 "$codex" login status || die "Codex is not signed in: run 'codex login'"
  echo "cx: ready, files go in $home"; exit 0
fi
[ $# -ge 4 ] || die "usage: cx.sh check, or cx.sh build|read|fix <run-folder> <name> <work-folder> [session-id]"
mode=$1 run=$2 name=$3 work=$4 session=${5:-}
case "$name" in ''|[.-]*|*[!A-Za-z0-9._-]*) die "run name may only use letters, digits, dot, dash and underscore, and starts with a letter or digit: $name" ;; esac
run=$(cd "$run" 2>/dev/null && here) || die "no such run folder: $2"
brief="$run/$name-brief.md"
[ -s "$brief" ] || die "missing or empty brief: $brief"
case "$(lower <<< "$run")" in "$(lower <<< "$home")"/runs/*) ;; *) die "run folder must be under $home/runs: $run" ;; esac
for f in .jsonl .md -stderr.txt -exit.txt -run.txt; do [ ! -e "$run/$name$f" ] || die "'$name' was already used in this run folder: pick a new name"; done
cd "$work" || die "no such folder: $work"
work=$(here)
# A linked worktree has its own git dir; the main checkout's git dir is the shared one.
linked=no
if gitdir=$(git rev-parse --path-format=absolute --git-dir 2>/dev/null); then
  common=$(git rev-parse --path-format=absolute --git-common-dir) || die "cannot identify shared Git directory"
  [ "$gitdir" != "$common" ] && linked=yes
  if [ "$linked" = no ]; then
    root=$(git rev-parse --show-toplevel) || die "cannot identify repository root"
    files=$(git -c core.quotePath=false -C "$root" ls-files -co -x node_modules) || die "could not list files in $work"
    if grep -iE '(^|/)(\.env|\.dev\.vars)(\.[^/]*)?$' <<< "$files" | grep -qivE '\.(example|sample|template)$'; then
      die "main checkout holds env files that may be real: use a worktree instead of $work"
    fi
  fi
else
  [ "$mode" = read ] && [ "$work" = "$run" ] || die "cannot identify repository in $work"
fi
if [ "$mode" != read ]; then
  [ "$linked" = yes ] || die "not a linked worktree: refusing to write in $work"
  case "$(lower <<< "$work")" in "$(lower <<< "$home")"/worktrees/*) ;; *) die "not under $home/worktrees: refusing to write in $work" ;; esac
  case "$(git branch --show-current)" in cx/*) ;; *) die "not on a cx/ branch: refusing to write in $work" ;; esac
  [ "$(basename "$work")" = "$(basename "$run")" ] || die "run folder and worktree are for different tasks: $run, $work"
  [ "$(git rev-parse --show-toplevel | lower)" = "$(lower <<< "$work")" ] || die "not a worktree root: $work"
fi
case "$mode" in
  build) limit=5400 effort=${CX_EFFORT:-high} ;;
  read)  limit=1800 effort=${CX_EFFORT:-xhigh} ;;
  fix)   limit=3600 effort=${CX_EFFORT:-high}
         [ -n "$session" ] || die "fix needs the build's session id"
         mine=no
         for f in $(cd "$run" && grep -lsF "\"thread_id\":\"$session\"" *.jsonl); do
           [ "$(cat "$run/${f%.jsonl}-run.txt" 2>/dev/null)" = "build $work" ] && mine=yes
         done
         [ "$mine" = yes ] || die "session $session did not build in this worktree" ;;
  *) die "unknown mode: $mode" ;;
esac
case "$effort" in medium|high|xhigh|max) ;; *) die "unknown effort: $effort" ;; esac
set -- exec -m "${CX_MODEL:-gpt-6.3-astra}" -c "model_reasoning_effort=$effort"
case "$mode" in
  build) set -- "$@" -s workspace-write ;;
  read)  set -- "$@" --skip-git-repo-check -s read-only ;;
  fix)   set -- "$@" -s workspace-write resume "$session" ;;
esac
echo "$mode $work" > "$run/$name-run.txt"
rc=0
limited "$limit" "$codex" "$@" --json -o "$run/$name.md" - < "$brief" > "$run/$name.jsonl" 2> "$run/$name-stderr.txt" || rc=$?
echo "$rc" > "$run/$name-exit.txt"
done=no; grep -q '"type":"turn.completed"' "$run/$name.jsonl" && done=yes
echo "exit=$rc finished=$done effort=$effort session=$(grep -o '"thread_id":"[^"]*"' "$run/$name.jsonl" | head -1 | cut -d'"' -f4)"
[ "$rc" -eq 0 ] && [ "$done" = yes ]
