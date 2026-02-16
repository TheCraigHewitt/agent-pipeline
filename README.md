# agent-pipeline

GitHub Issue → AI Agent → PR → Review → Merge → Test → Promote. Fully automated.

Create a GitHub issue, label it `agent`, and an AI agent (Claude or Codex) implements it, opens a PR, iterates on reviewer feedback, merges to develop, runs tests, and creates a promotion PR to main.

## How It Works

```
Issue labeled "agent"
       ↓
AI agent implements → opens PR to develop
       ↓
Code reviewer runs (CodeRabbit, Cubic, etc.)
       ↓
Changes requested? → Agent fixes → reviewer re-runs (up to 3x)
       ↓
Approved → auto-merge to develop
       ↓
Tests pass → promotion PR to main
```

**Reviewer-agnostic.** The pipeline doesn't install a reviewer — it reacts to standard GitHub review events. Whatever review tool your repo already uses (CodeRabbit, Cubic, Greptile, or humans) works automatically.

**Agent-agnostic.** Supports Claude Code Action and OpenAI Codex Action. Switch with one config line.

## Quick Start

### Option 1: Install Script

```bash
curl -sL https://raw.githubusercontent.com/craighewitt/agent-pipeline/main/scripts/install.sh | bash
```

### Option 2: Manual

1. Copy the 4 files from `workflows/` into your repo's `.github/workflows/`
2. Copy `config/agent-pipeline.example.yml` to `.github/agent-pipeline.yml`

### Setup

1. Add secrets to your repo (Settings → Secrets):
   - `ANTHROPIC_API_KEY` (for Claude) and/or `OPENAI_API_KEY` (for Codex)
2. Enable "Allow auto-merge" in repo Settings → General
3. Edit `.github/agent-pipeline.yml` to match your setup
4. Create an issue with the `agent` label to test

## Configuration

All configuration lives in `.github/agent-pipeline.yml`. Every field is optional — defaults work for most repos.

```yaml
agent: claude                  # or "codex"
trigger_label: agent
target_branch: develop
production_branch: main
max_review_iterations: 3
agent_timeout: 30

test:
  build: npm run build
  unit: npm test -- --run
  e2e: npx playwright test

skip_promotion: false
auto_promote: false

agent_context: |
  Follow CLAUDE.md for all conventions.
```

See [docs/configuration.md](docs/configuration.md) for full reference.

## Safety Guardrails

| Guardrail | How |
|-----------|-----|
| Opt-in only | Issue must have trigger label |
| Iteration cap | Max 3 review fix cycles, then `needs-human-review` |
| Concurrency | One agent run per issue/PR at a time |
| Timeouts | 30-minute cap per agent run |
| No direct push | All changes go through PRs |
| Human escape hatch | Remove `agent-pr` label or add `needs-human-review` |
| Audit trail | Comments on issue + PR at every step |

## Workflows

| File | Trigger | What It Does |
|------|---------|-------------|
| `1-implement.yml` | Issue labeled `agent` | Agent implements, opens PR |
| `2-fix-review.yml` | Review requests changes | Agent fixes feedback, pushes |
| `3-merge-develop.yml` | Review approves + checks pass | Squash-merge to develop |
| `4-test-promote.yml` | Push to develop | Build, test, create promotion PR |

## Single-Branch Repos

If your repo doesn't use a develop branch:

```yaml
target_branch: main
skip_promotion: true
```

The agent will create PRs directly to main and skip the promotion step.

## Stopping the Pipeline

- **Remove `agent-pr` label** from the PR
- **Add `needs-human-review` label** to the PR
- **Close the PR** or **cancel the workflow** in Actions tab

## Docs

- [Architecture](docs/architecture.md)
- [Configuration](docs/configuration.md)
- [Troubleshooting](docs/troubleshooting.md)

## License

MIT
