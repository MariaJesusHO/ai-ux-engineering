#!/usr/bin/env bash
# Installs the UX Engineering Flow framework into a target React/TypeScript repo.
# Usage: bash scripts/setup.sh /path/to/target-repo

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$(dirname "$SCRIPT_DIR")"

if [[ -z "$1" ]]; then
  echo "Usage: bash scripts/setup.sh /path/to/target-repo"
  exit 1
fi

TARGET="$1"

if [[ ! -d "$TARGET" ]]; then
  echo "Error: target directory does not exist: $TARGET"
  exit 1
fi

echo "Installing UX Engineering Flow into: $TARGET"
echo ""

# Create directories
mkdir -p "$TARGET/.agent"
mkdir -p "$TARGET/.claude"
mkdir -p "$TARGET/.github/workflows"
mkdir -p "$TARGET/docs"

# Copy files
cp "$SOURCE_DIR/.agent/ux-engineering-flow.md"     "$TARGET/.agent/ux-engineering-flow.md"
cp "$SOURCE_DIR/.agent/component-inventory.json"   "$TARGET/.agent/component-inventory.json"
cp "$SOURCE_DIR/.github/pull_request_template.md"  "$TARGET/.github/pull_request_template.md"
cp "$SOURCE_DIR/templates/github/ux-engineering-qa.yml" "$TARGET/.github/workflows/ux-engineering-qa.yml"

# Only copy decision log if it doesn't already exist
if [[ ! -f "$TARGET/docs/component-decisions.md" ]]; then
  cp "$SOURCE_DIR/docs/component-decisions.md" "$TARGET/docs/component-decisions.md"
  echo "Created docs/component-decisions.md"
else
  echo "Skipped docs/component-decisions.md (already exists)"
fi

echo ""
echo "Files installed. Now configure .agent/component-inventory.json in your project:"
echo ""
echo "  Required fields:"
echo "    designSystem.path     Path to your design-system components (leave blank if none)"
echo "    designSystem.alias    Import alias e.g. @your-org/ui (leave blank if none)"
echo "    designSystem.tokenPrefix  CSS variable prefix e.g. --your-prefix-"
echo ""

# Interactive configuration
read -rp "Configure component-inventory.json now? [y/N] " CONFIGURE
if [[ "$CONFIGURE" =~ ^[Yy]$ ]]; then
  read -rp "  designSystem.path   (e.g. packages/ui/src/components): " DS_PATH
  read -rp "  designSystem.alias  (e.g. @acme/ui): " DS_ALIAS
  read -rp "  designSystem.cssImportPattern  (e.g. @acme/ui/components/{Component}/{Component}.css): " DS_CSS
  read -rp "  designSystem.tokenPrefix  (e.g. --acme-): " DS_PREFIX
  read -rp "  shared.path  (default: src/shared/components): " SHARED_PATH
  SHARED_PATH="${SHARED_PATH:-src/shared/components}"
  read -rp "  features.path  (default: src/features/*/components): " FEATURES_PATH
  FEATURES_PATH="${FEATURES_PATH:-src/features/*/components}"

  python3 - <<PYEOF
import json, sys
with open("$TARGET/.agent/component-inventory.json") as f:
    config = json.load(f)
config["designSystem"]["path"] = "$DS_PATH"
config["designSystem"]["alias"] = "$DS_ALIAS"
config["designSystem"]["cssImportPattern"] = "$DS_CSS"
config["designSystem"]["tokenPrefix"] = "$DS_PREFIX"
config["shared"]["path"] = "$SHARED_PATH"
config["features"]["path"] = "$FEATURES_PATH"
with open("$TARGET/.agent/component-inventory.json", "w") as f:
    json.dump(config, f, indent=2)
print("component-inventory.json updated.")
PYEOF
fi

echo ""
echo "Verify package.json has these scripts (required quality gates):"
echo '  "lint": "eslint ."'
echo '  "build": "tsc -b && vite build"   (or your build command)'
echo '  "qa":   "npm run lint && npm run build"'
echo ""
echo "Done. Start a task with:"
echo '  "Run UX Engineering Flow. [your context or idea]"'
