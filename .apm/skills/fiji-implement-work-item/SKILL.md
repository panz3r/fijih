---
name: fiji-implement-work-item
description: Implement or remediate an approved FIJI work item with focused tests, immediate validation, logical commits, and complete evidence.
---
# Implement FIJI Work Item

## Entry Gate

Require an approved work item, a clean or understood worktree, and project validation commands. Set lifecycle phase to `implementation` or `targeted-remediation` and apply the policy-mapped work-started transition when configured.

## Procedure

For each task in order:

1. Read the nearest controlling code, tests, and project instructions.
2. State one falsifiable implementation hypothesis and its cheapest check.
3. Add or adjust the focused test when practical.
4. Make the smallest task-scoped edit.
5. Run focused validation immediately; repair the same slice before expanding.
6. Run broader required validation when the task is complete.
7. Update task state, File List, Implementation Record, Validation Evidence, and Change Log.
8. Commit the logical code/test unit with its work-item evidence.

Stop as `blocked` when requirements conflict, a required dependency needs approval, validation cannot run, or repeated local repair does not converge. Do not mark incomplete or unverified work complete.

Return `fiji/phase-result/v1` with changed files, all commit SHAs, validation outcomes, residual risks, and next recommended phase `quality-review` only when every task and criterion is satisfied.
