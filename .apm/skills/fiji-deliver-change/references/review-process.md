# Project Review Process

Read this in Ready-for-review when the project's `AGENTS.md`, or the instructions it points to, puts a step between marking the pull request ready and the first reviewer request, or has someone other than the delivery make that request. A rule that only narrows who is requested is not such a process: apply it as Ready-for-review says.

## When This Applies

FIJIₕ runs none of the project's steps and makes no first human request itself. That holds even when the process leaves the request to the delivery after its step, or lets the author make it on some result. The user is the author, and they make that request.

1. Mark the pull request ready as Ready-for-review says. Skip this when it is already ready.
2. Request no human reviewer. Copilot's review is unaffected.
3. In Ready-for-review's work-item commit, before the `Approved: ready-for-review` entry, add the Change Log entry `Review requests: by the project's process — "<the rule, quoted>"; next: <the step the process names before the first request, and who starts it>`, quoting both from the instructions.
   - When the rule branches on that step's result, name both branches.
   - When the rule leaves the request to the delivery after the step, end `next` with "then the user requests <who>".
4. Return `evidence.review_requests: { "by": "project", "rule": "<the rule, quoted>", "next": "<as in the entry>" }`. In `summary`, say that no reviewer was requested, and name the next step and who starts it. When that is the author, say that the user starts it.

Re-requests after a fix follow Ready-for-review's rework bullet unchanged.
