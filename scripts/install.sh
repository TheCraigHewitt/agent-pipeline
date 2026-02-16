#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://raw.githubusercontent.com/craighewitt/agent-pipeline/main"

WORKFLOWS=(
  "1-implement.yml"
  "2-fix-review.yml"
  "3-merge-develop.yml"
  "4-test-promote.yml"
)

echo "Installing agent-pipeline..."
echo ""

# Create directories
mkdir -p .github/workflows

# Download workflow files
for wf in "${WORKFLOWS[@]}"; do
  echo "  Downloading ${wf}..."
  curl -sL "${REPO_URL}/workflows/${wf}" -o ".github/workflows/${wf}"
done

# Create config file if it doesn't exist
if [ ! -f ".github/agent-pipeline.yml" ]; then
  echo "  Creating .github/agent-pipeline.yml..."
  curl -sL "${REPO_URL}/config/agent-pipeline.example.yml" -o ".github/agent-pipeline.yml"
else
  echo "  .github/agent-pipeline.yml already exists, skipping."
fi

echo ""
echo "Done! Next steps:"
echo ""
echo "  1. Edit .github/agent-pipeline.yml to configure your pipeline"
echo "  2. Add required secrets to your repo:"
echo "     - ANTHROPIC_API_KEY (for Claude agent)"
echo "     - OPENAI_API_KEY (for Codex agent)"
echo "  3. Enable 'Allow auto-merge' in repo Settings → General"
echo "  4. Create an issue with the 'agent' label to test"
echo ""
echo "Docs: https://github.com/craighewitt/agent-pipeline"
