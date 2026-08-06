---
name: fiji-diagnostic
description: Inspect and troubleshoot FIJI APM deployment, managed artifacts, policy documents, MCP ownership, or work-item storage without mutating the project.
---
# FIJI Diagnostic

Inspect `apm.yml`, `apm.lock.yaml`, APM-managed FIJI artifacts, project policy, MCP ownership, and the work-item directory using read and search tools only. If the user supplies output from `apm audit --ci`, incorporate it as evidence; do not execute installation yourself.

Report:

- Locked FIJI package identity.
- Managed-artifact and MCP ownership status.
- Work-item directory status.
- Any blocking mismatch and its narrowest `apm` command (e.g. `apm install --frozen`, `apm audit --ci`).

Do not edit files, run installation, or mutate deployed FIJI state.
