---
name: fiji-full-story-development
description: Run or resume the complete FIJI story-development lifecycle for a Jira issue or local work item.
argument-hint: Provide a Jira ID, local work-item ID, or work-item path.
agent: agent
input:
  - workItem: Jira ID, local work-item ID, or work-item path
---
Run the `fiji-full-story-development` skill for `${input:workItem}`, acting as the read-only orchestrator and spawning subagents for each phase as the skill directs. Resume from verified work-item state, obey FIJI's default checkpoint policy, and stop only at a required user decision, a genuine blocker, or verified completion.
