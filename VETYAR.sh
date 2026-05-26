#!/usr/bin/env bash
set -euo pipefail

SESSION="VETYAR"

# ─── Define your tmux windows ────────────────────────────────
declare -A WIN1=( [name]="app"      [setup]="cd ~/git/VetYar/frontend/"  [cmd]="nvim ."         )
declare -A WIN2=( [name]="frontEnd" [setup]="cd ~/git/VetYar/frontend/"  [cmd]="bun dev"        )
declare -A WIN3=( [name]="backEnd"  [setup]="cd ~/git/VetYar/backend/"   [cmd]="./entrypoint.sh")
declare -A WIN4=( [name]="examples" [setup]="cd ~/git/react_examples/"   [cmd]="nvim ."         )
declare -A WIN5=( [name]="gpt"      [setup]="cd ~/chatgpt/"              [cmd]="nvim ."         )

# ─── Automatically collect all WIN* variables ────────────────
WINDOWS=()
for var in $(compgen -A variable); do
  if [[ "$var" =~ ^WIN[0-9]+$ ]]; then
    WINDOWS+=("$var")
  fi
done
IFS=$'\n' WINDOWS=($(sort <<<"${WINDOWS[*]}"))
unset IFS

# ─── Helper: build full command ───────────────────────────────
build_command() {
  local setup="$1"
  local cmd="$2"
  local full=""

  # run setup if present
  [[ -n "$setup" ]] && full+="$setup && "
  # clear screen after setup
  full+="clear"
  # main command
  [[ -n "$cmd" ]] && full+=" && $cmd"

  echo "$full"
}

# ─── Attach if session exists ─────────────────────────────────
if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "tmux session $SESSION already exists — attaching..."
  tmux attach-session -t "$SESSION"
  exit 0
fi

# ─── Create first window ──────────────────────────────────────
first_window="${WINDOWS[0]}"
first_name=$(eval "echo \${$first_window[name]}")
first_setup=$(eval "echo \${$first_window[setup]}")
first_cmd=$(eval "echo \${$first_window[cmd]}")
full_command=$(build_command "$first_setup" "$first_cmd")

tmux new-session -d -s "$SESSION" -n "$first_name"
tmux send-keys -t "${SESSION}:${first_name}" "$full_command" C-m

# ─── Create the rest ──────────────────────────────────────────
for win_var in "${WINDOWS[@]:1}"; do
  name=$(eval "echo \${$win_var[name]}")
  setup=$(eval "echo \${$win_var[setup]}")
  cmd=$(eval "echo \${$win_var[cmd]}")
  full_command=$(build_command "$setup" "$cmd")

  tmux new-window -t "$SESSION" -n "$name"
  tmux send-keys -t "$SESSION:$name" "$full_command" C-m
done

# ─── Attach to the session ────────────────────────────────────
tmux select-window -t "${SESSION}:${first_name}"
tmux attach-session -t "$SESSION"
