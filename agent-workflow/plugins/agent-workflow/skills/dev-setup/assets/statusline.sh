#!/bin/bash
# Claude Code status line, installed by the dev-setup skill.
# Shows: model · folder · branch (● = uncommitted changes) · ticket + last gate · context bar
# Reads Claude Code's session JSON on stdin. Needs: jq, git. Works with macOS's bash 3.2.

input=$(cat)

model=$(printf '%s' "$input" | jq -r '.model.display_name // "Claude"')
dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // "."')
pct=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
case "$pct" in ''|*[!0-9]*) pct=0 ;; esac

DIM=$'\033[2m'; RESET=$'\033[0m'
GREEN=$'\033[32m'; AMBER=$'\033[33m'; RED=$'\033[31m'; CYAN=$'\033[36m'
SEP="${DIM} · ${RESET}"

out="${model}${SEP}$(basename "$dir")"

branch=$(git -C "$dir" branch --show-current 2>/dev/null)
if [ -n "$branch" ]; then
  dirty=""
  if [ -n "$(git -C "$dir" status --porcelain 2>/dev/null | head -1)" ]; then
    dirty=" ${AMBER}●${RESET}"
  fi
  out="${out}${SEP}${CYAN}${branch}${RESET}${dirty}"

  # Ticket ID from bug/<ID> or feature/<ID>, and its last gate from <tickets>/<ID>/notes.md
  case "$branch" in
    bug/*|feature/*)
      id="${branch#*/}"
      root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
      notes=""
      d="$dir"
      # Walk up from the current folder to the repo root looking for tickets/<ID>/notes.md
      while [ -n "$d" ]; do
        if [ -f "$d/tickets/$id/notes.md" ]; then notes="$d/tickets/$id/notes.md"; break; fi
        [ "$d" = "$root" ] || [ "$d" = "/" ] && break
        d=$(dirname "$d")
      done
      # Not found walking up (e.g. started at the repo root): look a few levels down
      if [ -z "$notes" ] && [ -n "$root" ]; then
        notes=$(find "$root" -maxdepth 5 \( -name .git -o -name node_modules -o -name Pods -o -name build \) -prune \
          -o -path "*/tickets/$id/notes.md" -print 2>/dev/null | head -1)
      fi
      gate=""
      if [ -n "$notes" ]; then
        # Last log line looks like: 2026-11-30 · F3 approved · plan + 6 tests · impl.md
        last=$(grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2} · ' "$notes" | tail -1)
        if [ -n "$last" ]; then
          gate=$(printf '%s' "$last" | awk -F' · ' '{print $2}')
        fi
      fi
      if [ -n "$gate" ]; then
        out="${out}${SEP}${id} ${gate}"
      else
        out="${out}${SEP}${id} ${DIM}no gate yet${RESET}"
      fi
      ;;
  esac
fi

# Context bar: 10 cells, green < 50%, amber 50-79%, red >= 80%
filled=$((pct / 10)); [ "$filled" -gt 10 ] && filled=10
empty=$((10 - filled))
if [ "$pct" -ge 80 ]; then colour=$RED; elif [ "$pct" -ge 50 ]; then colour=$AMBER; else colour=$GREEN; fi
bar=""
i=0; while [ $i -lt $filled ]; do bar="${bar}▓"; i=$((i + 1)); done
i=0; while [ $i -lt $empty ]; do bar="${bar}░"; i=$((i + 1)); done
out="${out}${SEP}${colour}${bar} ${pct}%${RESET}"

printf '%s\n' "$out"
