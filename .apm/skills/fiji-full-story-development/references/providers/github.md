# GitHub Provider Contract

## Required Capabilities

- Read branches, pull requests, checks, reviews, comments, threads, and repository identity.
- Create or update a draft pull request against the policy target branch.
- Request review and approved project reviewers.
- Reply to review comments, resolve verified threads, request re-review, and mark ready.

Preflight resolves each semantic capability to an available runtime tool and harmlessly probes repository and pull-request reads before enabling GitHub phases. Missing check, review, comment, or thread reads block Ready verification.

## Narrow Operations

Delivery owns pull-request creation, metadata, reviewers, and ready state. Review remediation owns replies, thread resolution, and re-review. Neither phase may merge the pull request unless a separate workflow explicitly authorizes it.

## Verification

Read provider state after every mutation. Ready transition requires the cleanup commit at the remote branch tip, required checks passing, no unresolved blocking findings, required reviewers requested or approved according to policy, and the pull request no longer draft only after the user checkpoint approves.
