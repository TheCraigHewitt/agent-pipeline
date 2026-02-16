# Configuration

The pipeline is configured via `.github/agent-pipeline.yml` in your repo. All fields are optional.

## Full Reference

```yaml
# AI agent: "codex" or "claude"
agent: claude

# Label that triggers the pipeline
trigger_label: agent

# Branch strategy
target_branch: develop
production_branch: main

# Safety limits
max_review_iterations: 3
agent_timeout: 30  # minutes

# Test commands (auto-detected if omitted)
test:
  build: npm run build
  unit: npm test -- --run
  e2e: npx playwright test

# Promotion behavior
skip_promotion: false
auto_promote: false

# Additional context for the agent prompt
agent_context: |
  This is a Next.js app using Supabase.
  Follow CLAUDE.md for all conventions.
```

## Field Details

### `agent`
Which AI agent to use. Options: `claude` (default), `codex`.

### `trigger_label`
The GitHub issue label that triggers implementation. Default: `agent`. Change this if `agent` conflicts with existing labels.

### `target_branch`
The branch agent PRs target. Default: `develop`. If the branch doesn't exist, falls back to the repo's default branch.

### `production_branch`
The branch promotion PRs target. Default: `main`.

### `max_review_iterations`
How many times the agent will attempt to fix review feedback before adding `needs-human-review`. Default: `3`.

### `agent_timeout`
Minutes before the agent workflow times out. Default: `30`.

### `test`
Commands to run on the develop branch after merge. If omitted, the pipeline auto-detects based on `package.json`.

- `build` — Build command (default: `npm run build --if-present`)
- `unit` — Unit test command (default: `npm test`)
- `e2e` — E2E test command (no default — skipped if not set)

### `skip_promotion`
Set to `true` to disable the develop→main promotion PR. Useful for single-branch repos.

### `auto_promote`
Set to `true` to auto-merge promotion PRs when tests pass. Default: `false` (human must approve).

### `agent_context`
Additional instructions included in the agent's prompt. Use this to point the agent at your repo's conventions, tech stack, or CLAUDE.md.

## Required Secrets

Add these to your repo's Settings → Secrets and variables → Actions:

| Secret | Required For |
|--------|-------------|
| `ANTHROPIC_API_KEY` | Claude agent |
| `OPENAI_API_KEY` | Codex agent |

`GITHUB_TOKEN` is provided automatically by GitHub Actions.

## Required Repo Settings

- **Allow auto-merge**: Settings → General → enable "Allow auto-merge"
- **Branch protection** (recommended): Require PR reviews and status checks on `develop` and `main`
