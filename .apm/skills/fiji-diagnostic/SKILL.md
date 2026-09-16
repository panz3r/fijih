---
name: fiji-diagnostic
description: Inspect and troubleshoot FIJIₕ APM deployment, managed artifacts, policy documents, MCP ownership, or work-item storage without mutating the project.
---
# FIJIₕ Diagnostic

Inspect `apm.yml`, `apm.lock.yaml`, APM-managed FIJIₕ artifacts, project policy, MCP ownership, and the work-item directory using read and search tools only. If the user supplies output from `apm audit --ci`, incorporate it as evidence; do not execute installation yourself.

Report:

- Locked FIJIₕ package identity.
- Managed-artifact and MCP ownership status.
- Work-item directory status.
- Any blocking mismatch and its narrowest `apm` command (e.g. `apm install --frozen`, `apm audit --ci`).

Do not edit files, run installation, or mutate deployed FIJIₕ state.
