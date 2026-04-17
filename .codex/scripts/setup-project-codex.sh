#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
local_skills_dir="$repo_root/.codex/skills"
codex_home="${CODEX_HOME:-$HOME/.codex}"
global_skills_dir="$codex_home/skills"
global_config="$codex_home/config.toml"

mkdir -p "$global_skills_dir"

if [ -d "$local_skills_dir" ]; then
  for skill_dir in "$local_skills_dir"/*; do
    [ -d "$skill_dir" ] || continue

    skill_name="$(basename "$skill_dir")"
    target="$global_skills_dir/$skill_name"

    if [ -L "$target" ]; then
      existing_target="$(readlink "$target")"
      if [ "$existing_target" = "$skill_dir" ]; then
        echo "linked: $skill_name"
        continue
      fi

      echo "skip: $skill_name already links to $existing_target" >&2
      continue
    fi

    if [ -e "$target" ]; then
      echo "skip: $skill_name already exists at $target" >&2
      continue
    fi

    ln -s "$skill_dir" "$target"
    echo "linked: $skill_name"
  done
fi

mkdir -p "$(dirname "$global_config")"
touch "$global_config"

if ! rg -Fq "[projects.\"$repo_root\"]" "$global_config"; then
  printf '\n[projects.\"%s\"]\ntrust_level = "trusted"\n' "$repo_root" >> "$global_config"
  echo "trusted: $repo_root"
else
  echo "trusted: already configured"
fi
