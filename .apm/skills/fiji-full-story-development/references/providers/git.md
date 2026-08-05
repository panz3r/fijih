# Git Provider Contract

Use this code-host provider when delivery is branch-based without GitHub pull-request automation.

## Required Capabilities

- Read repository identity, current branch, branch tip, commit history, and worktree state.
- Create and switch the policy-named work branch.
- Commit logical changes and the final work-item deletion.
- Push only when project policy configures a remote.

## Verification

FIJI verifies a clean worktree, expected branch, required commits at the branch tip, and remote parity when a remote is configured. Review remediation and pull-request operations are skipped. The Ready transition means the branch is complete according to project policy; it does not imply a pull request exists.

Git history rewriting, force push, destructive reset, and merge are outside this provider contract.
