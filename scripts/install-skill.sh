#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Install the segfault-advanced skill into a local agent skills directory.

Usage:
  ./scripts/install-skill.sh codex
  ./scripts/install-skill.sh claude
  ./scripts/install-skill.sh auto
  ./scripts/install-skill.sh codex /custom/dest

Targets:
  codex   -> ~/.codex/skills/segfault-advanced
  claude  -> ~/.claude/skills/segfault-advanced
  auto    -> prefers ~/.codex if present, otherwise ~/.claude
EOF
}

target="${1:-}"
dest_override="${2:-}"

if [[ -z "$target" ]] || [[ "$target" == "-h" ]] || [[ "$target" == "--help" ]]; then
  usage
  exit 0
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src_dir="${repo_root}/skills/segfault-advanced"

if [[ ! -f "${src_dir}/SKILL.md" ]]; then
  echo "error: missing ${src_dir}/SKILL.md" >&2
  exit 1
fi

case "$target" in
  codex)
    default_dest="${CODEX_HOME:-$HOME/.codex}/skills/segfault-advanced"
    ;;
  claude)
    default_dest="$HOME/.claude/skills/segfault-advanced"
    ;;
  auto)
    if [[ -d "${CODEX_HOME:-$HOME/.codex}" ]] || [[ -d "$HOME/.codex" ]]; then
      default_dest="${CODEX_HOME:-$HOME/.codex}/skills/segfault-advanced"
      target="codex"
    else
      default_dest="$HOME/.claude/skills/segfault-advanced"
      target="claude"
    fi
    ;;
  *)
    echo "error: unknown target '$target'" >&2
    usage >&2
    exit 1
    ;;
esac

dest="${dest_override:-$default_dest}"
parent_dir="$(dirname "$dest")"

mkdir -p "$parent_dir"
rm -rf "$dest"
cp -R "$src_dir" "$dest"

if [[ ! -f "${dest}/SKILL.md" ]]; then
  echo "error: install verification failed, missing ${dest}/SKILL.md" >&2
  exit 1
fi

echo "Installed segfault-advanced for ${target} at:"
echo "  ${dest}"
echo
echo "Installed files:"
echo "  ${dest}/SKILL.md"
echo "  ${dest}/references/"
echo "  ${dest}/checklists/"
