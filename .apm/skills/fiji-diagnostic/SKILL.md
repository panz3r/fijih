---
name: fiji-diagnostic
description: Inspect and troubleshoot FIJI APM deployment, managed artifacts, policy documents, MCP ownership, or work-item storage without mutating the project.
---
# FIJI Diagnostic

Inspect `apm.yml`, `apm.lock.yaml`, APM-managed FIJI artifacts, project policy, MCP ownership, and the work-item directory using read and search tools only. If the user supplies output from `apm audit --ci` or the FIJI wrapper, incorporate it as evidence; do not execute installation yourself.

This skill's `scripts/` also bundle the `fiji-install`, `fiji-uninstall`, `bootstrap-project`, and `validate-installation` implementations invoked by the root package wrapper and by other installed copies of FIJI; they are packaging, not part of this skill's own read-only diagnostic procedure.

Report:

- Locked FIJI package identity.
- Managed-artifact and MCP ownership status.
- Work-item directory status.
- Any blocking mismatch and its narrowest wrapper command.

Do not edit files, run installation, or mutate deployed FIJI state.
