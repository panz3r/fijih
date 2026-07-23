# Figma Provider Contract

## Required Capabilities

- Detect Figma URLs in source intent.
- Read design context and screenshots for the referenced file and node.
- Extract requirements, annotations, tokens, mapped components, and interaction states relevant to the work item.

Preflight resolves and probes design-context reads only when source intent contains a Figma URL.

## Boundary

Figma access is read-only during FIJI story delivery. The Work Item Author records relevant design requirements and durable links without copying unrelated design content. Missing access or an invalid referenced node blocks Draft when the acceptance criteria depend on it.
