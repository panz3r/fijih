---
name: fiji-apm-spike
description: Run the FIJI APM compatibility probe.
argument-hint: Provide a short label for this spike run.
agent: FIJI APM Spike
tools: [read, search, agent]
input:
  - label: Spike run label
---
Run the `fiji-apm-spike` skill for `${input:label}` and report package, resource, frontmatter, and MCP availability without mutating the project.
