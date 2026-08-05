---
name: fiji-diagnostic
description: Inspect and troubleshoot FIJI APM deployment, managed artifacts, policy documents, MCP ownership, or work-item storage without mutating the project.
---
# FIJI Diagnostic

Inspect `apm.yml`, `apm.lock.yaml`, APM-managed FIJI artifacts, project policy, MCP ownership, and the work-item directory using read and search tools only. If the user supplies output from `apm audit --ci` or the FIJI wrapper, incorporate it as evidence; do not execute installation yourself.

Report:

- Locked FIJI package identity.
- Managed-artifact and MCP ownership status.
- Policy-document status, including expected headings and no secrets.
- Work-item directory status.
- Any blocking mismatch and its narrowest wrapper command.

Do not edit files, run installation, or mutate deployed FIJI state.
