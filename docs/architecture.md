# Architecture

## Pipeline Flow

```
Issue created (labeled "agent")
       |
       v
[1-implement.yml] — AI agent reads issue, creates branch, implements, opens PR
       |
       v
External reviewer runs (CodeRabbit, Cubic, Greptile — already configured per-repo)
       |
       v
Review submits "changes_requested"?
       |
  YES  v
[2-fix-review.yml] — AI agent reads review comments, pushes fixes
       |                (loop up to MAX_ITERATIONS, then "needs-human-review")
       |
  NO (approved)
       v
[3-merge-develop.yml] — Squash-merge PR to develop, close issue
       |
       v
[4-test-promote.yml] — Build + test on develop. If pass: create PR develop→main
```

## Key Design Decisions

### Reviewer-Agnostic

The pipeline does NOT install or manage a code reviewer. It reacts to standard GitHub review events (`pull_request_review` with `changes_requested` or `approved`). This means any review tool works — CodeRabbit, Cubic, Greptile, or a human.

### Agent-Agnostic

Supports Claude Code Action and OpenAI Codex Action. Configured per-repo via `agent: claude` or `agent: codex` in the config file.

### Branch Strategy

Default: `feature branch → develop → main`. Works with single-branch repos by setting `target_branch: main` and `skip_promotion: true`.

### Safety First

- All changes go through PRs (never direct push)
- Iteration cap prevents infinite fix loops
- Human can halt the pipeline at any point by removing `agent-pr` label
- Concurrency controls prevent parallel runs on the same issue/PR

## Workflow Triggers

| Workflow | Trigger | Gate |
|----------|---------|------|
| 1-implement | `issues: [opened, labeled]` | Issue has trigger label |
| 2-fix-review | `pull_request_review: [submitted]` | PR has `agent-pr` label, review is `changes_requested` |
| 3-merge-develop | `pull_request_review: [submitted]` + `check_suite: [completed]` | PR approved + checks pass |
| 4-test-promote | `push: branches: [develop]` | Tests pass, promotion not skipped |

## Labels

| Label | Purpose |
|-------|---------|
| `agent` | Triggers implementation (on issues) |
| `agent-pr` | Marks PRs created by the pipeline |
| `review-iteration-N` | Tracks fix iteration count |
| `needs-human-review` | Halts the pipeline for human intervention |
