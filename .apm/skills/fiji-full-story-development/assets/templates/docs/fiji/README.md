# FIJI Project Policy

FIJI is installed and locked through APM. Package identity, deployed artifacts, MCP ownership, and hashes are recorded in the repository's `apm.yml` and `apm.lock.yaml`.

This directory contains project-owned policy consumed at workflow execution time:

- [Project policy](project-policy.md)
- [Workflow policy](workflow-policy.md)
- [Provider policy](provider-policy.md)

Use the FIJI wrapper with `--target vscode` for install and frozen replay. Do not edit APM-managed FIJI agents, prompts, or skills directly.
