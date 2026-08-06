---
name: fiji-verify-evidence
description: Independently verify FIJI phase-result claims against durable Jira, GitHub, and git evidence without mutating any system. Spawn as a subagent when the orchestrator validates a phase result or resume state.
---
# Verify FIJI Evidence

Read the claimed phase result, work item, commits, source issue, pull request, checks, reviews, comments, and threads required by the phase contract. For local git state, execute only `{project-root}/.agents/skills/fiji-full-story-development/scripts/verify-git-evidence --target {project-root}`; do not run arbitrary terminal commands. Verify exact identities, IDs, markers, transitions, remote branch tips, and checkpoint evidence. Distinguish unavailable evidence from false evidence.

Return `PASS`, `CONCERNS`, or `FAIL` with concise verified facts and contradictions. Do not edit files, execute any command except the installed read-only git verifier, call mutating Jira or GitHub operations, accept a transition, or recommend implementation changes.
