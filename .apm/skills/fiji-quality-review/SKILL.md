---
name: fiji-quality-review
description: Independently trace FIJI acceptance criteria to implementation and tests, assess risk, and issue a PASS, CONCERNS, or FAIL quality gate.
---
# FIJI Quality Review

1. Read the approved work item, complete branch diff, implementation commits, validation evidence, tests, and applicable instructions.
2. Build an acceptance trace: each criterion maps to implementation evidence and verification evidence.
3. Review changed behavior adversarially for correctness, boundary cases, regressions, security, performance, maintainability, and test quality.
4. Report only reproducible or directly evidenced findings with severity and file references.
5. Select exactly one gate:
   - `PASS`: every criterion is evidenced and no blocking issue remains.
   - `CONCERNS`: non-blocking residual risk or minor follow-up remains.
   - `FAIL`: a criterion, required validation, or production-safety condition is unmet.
6. Update only Quality Gate and related review evidence in the work item, then commit it.

Do not modify source code, tests, acceptance criteria, or delivery state.

Return `fiji/phase-result/v1` with phase `qa-review`; place gate and findings under `evidence`, the work-item commit under `artifacts.commits`, and residual risk under `risks`. On `PASS` or a policy-accepted `CONCERNS`, the orchestrator chains `fiji-finalize-work-item` automatically before presenting the single Local QA review checkpoint; do not present that checkpoint yourself.
