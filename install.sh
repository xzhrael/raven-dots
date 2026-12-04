#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${RAVEN_REPO_URL:-https://github.com/xzhrael/raven-dots.git}"
TARGET_DIR="${RAVEN_DIR:-$HOME/raven-dots}"

run_setup() {
  cd "$TARGET_DIR"
  if [[ -r /dev/tty ]]; then
    exec ./setup install "$@" < /dev/tty
  else
    exec ./setup install "$@"
  fi
}

clone_or_update() {
  if [[ -d "$TARGET_DIR/.git" ]]; then
    git -C "$TARGET_DIR" pull --ff-only
  elif [[ -e "$TARGET_DIR" ]]; then
    echo "Error: $TARGET_DIR already exists and is not a git repository." >&2
    exit 1
  else
    git clone "$REPO_URL" "$TARGET_DIR"
  fi
}

if ! command -v git >/dev/null 2>&1; then
  if command -v nix-shell >/dev/null 2>&1; then
    # Provide git ephemerally on fresh NixOS minimal installs before nixos-rebuild adds it
    exec nix-shell -p git --run "
      set -euo pipefail
      if [[ -d '$TARGET_DIR/.git' ]]; then
        git -C '$TARGET_DIR' pull --ff-only
      elif [[ -e '$TARGET_DIR' ]]; then
        echo 'Error: $TARGET_DIR already exists and is not a git repository.' >&2
        exit 1
      else
        git clone '$REPO_URL' '$TARGET_DIR'
      fi
      cd '$TARGET_DIR'
      if [[ -r /dev/tty ]]; then
        exec ./setup install $(printf '%q ' "$@") < /dev/tty
      else
        exec ./setup install $(printf '%q ' "$@")
      fi
    "
  fi
  echo "Error: git is required to install raven-dots." >&2
  exit 1
fi

clone_or_update
run_setup "$@"
