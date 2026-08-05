---
name: fiji-diagnostic
description: Inspect and troubleshoot a FIJI installation, generated projections, policy documents, or work-item storage without mutating the project.
---
# FIJI Diagnostic

Inspect the installed version, projection markers, project policy, and work-item directory using read and search tools only. If the user supplies output from `tools/validate --target <project-root>` or `tools/verify-projections --target <project-root>`, incorporate it as evidence; do not execute those commands yourself.

Report:

- Installed FIJI version.
- Projection status.
- Policy-document status, including expected headings and no secrets.
- Work-item directory status.
- Any blocking mismatch and its narrowest remediation.

Do not edit files, run installation, or mutate deployed FIJI state.
