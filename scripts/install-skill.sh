#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Install the segfault-advanced skill into a local agent skills directory.

This script works in two modes:
- local mode: run from a cloned copy of this repository
- remote mode: run via curl | bash from GitHub raw

Usage:
  ./scripts/install-skill.sh codex
  ./scripts/install-skill.sh claude
  ./scripts/install-skill.sh auto
  ./scripts/install-skill.sh codex /custom/dest

Remote usage:
  curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- codex
  curl -fsSL https://raw.githubusercontent.com/charSLee013/segfault_skills/master/scripts/install-skill.sh | bash -s -- claude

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

script_source="${BASH_SOURCE[0]-}"
if [[ -n "${script_source}" ]]; then
  repo_root="$(cd "$(dirname "${script_source}")/.." 2>/dev/null && pwd || pwd)"
else
  repo_root="$(pwd)"
fi
src_dir="${repo_root}/skills/segfault-advanced"
source_mode="local"

github_owner="${SEGFAULT_SKILLS_OWNER:-charSLee013}"
github_repo="${SEGFAULT_SKILLS_REPO:-segfault_skills}"
github_ref="${SEGFAULT_SKILLS_REF:-master}"
tarball_url="https://codeload.github.com/${github_owner}/${github_repo}/tar.gz/refs/heads/${github_ref}"
tmp_dir=""

cleanup() {
  if [[ -n "${tmp_dir}" ]] && [[ -d "${tmp_dir}" ]]; then
    rm -rf "${tmp_dir}"
  fi
}
trap cleanup EXIT

if [[ ! -f "${src_dir}/SKILL.md" ]]; then
  source_mode="github"
  tmp_dir="$(mktemp -d)"
  archive_path="${tmp_dir}/repo.tar.gz"

  echo "Local skill source not found. Downloading from GitHub..." >&2
  curl -fsSL "${tarball_url}" -o "${archive_path}"
  tar -xzf "${archive_path}" -C "${tmp_dir}"

  extracted_root="$(find "${tmp_dir}" -mindepth 1 -maxdepth 1 -type d | head -n1)"
  if [[ -z "${extracted_root}" ]]; then
    echo "error: failed to extract repository tarball from ${tarball_url}" >&2
    exit 1
  fi

  src_dir="${extracted_root}/skills/segfault-advanced"
  if [[ ! -f "${src_dir}/SKILL.md" ]]; then
    echo "error: downloaded repository does not contain ${src_dir}/SKILL.md" >&2
    exit 1
  fi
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

if [[ ! -f "${dest}/SKILL.md" ]] || [[ ! -d "${dest}/references" ]] || [[ ! -d "${dest}/checklists" ]] || [[ ! -d "${dest}/scripts" ]]; then
  echo "error: install verification failed, expected SKILL.md, references/, checklists/, and scripts/ under ${dest}" >&2
  exit 1
fi

echo "Installed segfault-advanced for ${target} at:"
echo "  ${dest}"
echo "Source mode:"
echo "  ${source_mode}"
echo
echo "Installed files:"
echo "  ${dest}/SKILL.md"
echo "  ${dest}/references/"
echo "  ${dest}/checklists/"
echo "  ${dest}/scripts/"
