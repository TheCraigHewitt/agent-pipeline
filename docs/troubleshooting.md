# Troubleshooting

## Workflow doesn't trigger

**Issue doesn't have the trigger label.** The default label is `agent`. Add it to the issue, or change `trigger_label` in your config.

**Label was added before workflows were installed.** GitHub only fires the `labeled` event at the moment the label is added. Remove and re-add the label.

**Workflow file not in default branch.** GitHub Actions only recognizes workflow files that exist on the default branch. Merge the workflow files to `main` first.

## Agent makes no changes

The agent may not understand the issue well enough. Try:

- Writing a more detailed issue body with specific file paths and expected behavior
- Adding `agent_context` to your config with repo-specific instructions
- Adding a `CLAUDE.md` file to your repo root with coding conventions

## Review fix loop never stops

Check that `max_review_iterations` is set correctly. Default is `3`. The pipeline adds `needs-human-review` when the limit is reached.

If the reviewer keeps requesting changes on the same issue, the agent may not be capable of fixing it. Take over manually.

## Auto-merge fails

**"Allow auto-merge" is disabled.** Go to repo Settings → General and enable it.

**Branch protection requires specific reviewers.** The pipeline uses `gh pr merge --auto`, which waits for all required checks and reviews.

**No approval on the PR.** Workflow 3 requires at least one approved review and no outstanding change requests.

## Promotion PR not created

**`skip_promotion: true` is set.** Remove it or set to `false`.

**Develop branch doesn't exist.** The pipeline only runs workflow 4 on pushes to `develop`. If you're using a single-branch setup, set `skip_promotion: true`.

**PR already exists.** The pipeline checks for existing open PRs from develop to the production branch and skips creation if one exists.

## Stopping the pipeline

To halt the pipeline at any point:

1. **Remove the `agent-pr` label** from the PR — this prevents workflows 2 and 3 from running
2. **Add `needs-human-review` label** — this prevents workflow 2 from running
3. **Close the PR** — stops all PR-based workflows
4. **Cancel the workflow run** in the Actions tab

## Permissions errors

The workflows need these permissions:
- `contents: write` — to push branches and merge PRs
- `pull-requests: write` — to create and manage PRs
- `issues: write` — to comment on issues and manage labels
- `id-token: write` — required by Claude Code Action
- `actions: read` — to read CI results

If your org restricts GitHub Actions permissions, you may need to adjust the org-level settings.
