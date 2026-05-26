#!/usr/bin/env bash
set -euo pipefail

# ─── Configuration ────────────────────────────────────────────
# Exclude files that consume LLM tokens without adding value.
# Using standard git pathspec magic ':!' which means exclude.
EXCLUDES=(
  ":!*package-lock.json"
  ":!*yarn.lock"
  ":!*pnpm-lock.yaml"
  ":!*bun.lockb"
  ":!*.svg"
  ":!*.min.js"
)

# ─── Pre-flight Checks ────────────────────────────────────────
if ! command -v git &> /dev/null; then
  echo "Error: git is not installed or not in PATH."
  exit 1
fi

if ! git rev-parse --is-inside-work-tree &> /dev/null; then
  echo "Error: You are not inside a git repository."
  exit 1
fi

if [[ -z "$(git diff --staged --name-only)" ]]; then
  echo "No staged changes found."
  echo "Stage your files first using 'git add <file>'"
  exit 0
fi

# ─── Helper: Build the Diff Output ────────────────────────────
build_diff_context() {
  local branch_name
  branch_name=$(git branch --show-current)

  echo "Branch: $branch_name"
  echo "==================================="
  echo "Files Changed:"
  git diff --staged --stat
  echo "==================================="
  echo "Diff:"
  # -U5 gives 5 lines of context around changes (better for AI)
  git diff --staged --patch -U5 -- . "${EXCLUDES[@]}"
}

# ─── Main Execution ───────────────────────────────────────────
DIFF_OUTPUT=$(build_diff_context)

# Check for Wayland clipboard utility
if command -v wl-copy &> /dev/null; then
  # Pipe output directly to Wayland clipboard
  echo "$DIFF_OUTPUT" | wl-copy
  echo "Staged diff with U5 context successfully copied to your Wayland clipboard!"
  echo "You can now paste it directly into your AI prompt."
else
  echo "'wl-copy' not found. Printing to stdout instead."
  echo "──────────────────────────────────────────────────"
  echo "$DIFF_OUTPUT"
fi
