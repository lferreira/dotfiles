#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
CLAUDE_DIR="$DOTFILES_DIR/claude/.claude"
CURSOR_DIR="$DOTFILES_DIR/cursor/.cursor"

mkdir -p "$CURSOR_DIR/rules" "$CURSOR_DIR/skills" "$CLAUDE_DIR/docs" "$CLAUDE_DIR/skills"

# Shared skills: Claude is the source of truth
rm -rf "$CURSOR_DIR/skills"
mkdir -p "$CURSOR_DIR/skills"
cp -R "$CLAUDE_DIR/skills/." "$CURSOR_DIR/skills/"

# Shared domain docs become Cursor rules
copy_doc_to_rule() {
  local name="$1"
  local description="$2"
  local globs="$3"
  local always="$4"
  local src="$CLAUDE_DIR/docs/${name}.md"
  local dest="$CURSOR_DIR/rules/${name}.mdc"

  {
    echo "---"
    echo "description: $description"
    if [ -n "$globs" ]; then
      echo "globs: $globs"
    fi
    echo "alwaysApply: $always"
    echo "---"
    echo
    cat "$src"
  } > "$dest"
}

copy_doc_to_rule source-control "Git and commit conventions shared with Claude" "" true
copy_doc_to_rule golang "Go language conventions for services and libraries" "**/*.go,**/go.mod,**/go.sum" false
copy_doc_to_rule docker "Dockerfile, image, and Compose conventions" "**/Dockerfile*,**/*.dockerfile,**/docker-compose*.yml,**/docker-compose*.yaml,**/compose*.yml,**/compose*.yaml,**/.dockerignore" false
copy_doc_to_rule kubernetes "Kubernetes manifest and cluster conventions" "**/*.yaml,**/*.yml,**/k8s/**,**/kubernetes/**,**/manifests/**,**/deploy/**" false
copy_doc_to_rule terraform "Terraform and OpenTofu conventions" "**/*.tf,**/*.tfvars,**/*.hcl,**/.terraform.lock.hcl" false
copy_doc_to_rule helm "Helm chart and release conventions" "**/Chart.yaml,**/values.yaml,**/values-*.yaml,**/templates/**,**/charts/**" false

echo "Synced Claude docs and skills into Cursor."
