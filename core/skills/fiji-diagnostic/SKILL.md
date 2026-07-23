---
name: fiji-diagnostic
description: Inspect and troubleshoot a FIJI installation, generated projections, policy documents, or work-item storage without mutating the project.
---
# FIJI Diagnostic

Use the installed `tools/validate --target <project-root>` and `tools/verify-projections --target <project-root>` commands when available. Otherwise inspect the same surfaces read-only.

Report:

- Installed FIJI version.
- Projection status.
- Policy-document status.
- Work-item directory status.
- Any blocking mismatch and its narrowest remediation.

Do not edit files, run installation, or mutate provider state.
