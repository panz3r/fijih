# Scope Change

Read this once Plan is approved and the user's answer or decision changes an acceptance criterion, or an answer to a blocked result's question changes tasks, or when the work item holds a pending Plan amendment or an open `Plan amendment pending:` entry (Resume Routing row 6a in [resume.md](resume.md)).

## Classifying the Answer or Decision

A scope change is defined in Transition Rules in [lifecycle.md](lifecycle.md). At `plan-approval` and `source-reconciliation`, route it per Checkpoint Approval in [resume.md](resume.md); everywhere else, route it by its kind below. Beyond that, an answer to a blocked result's question that adds or changes tasks but no criterion re-enters Implementation with reason `user-request`, unless the phase that asked is Plan, which applies it itself, or Implementation, which applies it as a targeted repair without a re-entry. The re-entry's reference is the one the Attempt Counter in [lifecycle.md](lifecycle.md) gives for an answer to a blocked result's question.

## Kinds of Scope Change

Classify each scope change by what it changes, first match wins:

| Kind | The change | Route |
|---|---|---|
| Full | Adds a `(verify: ci)` criterion, or changes one other than by relaxing it to wording its latest Validation Evidence line already meets; adds a kind of check Testing Strategy does not already plan (paid, live, or external runs included); changes Operational Requirements; or the user asks to see the plan | [Plan Amendment](#plan-amendment) |
| Narrowing | Only relaxes or removes criteria (`(verify: ci)` ones included) or adds an exception to one, adds no task, and each changed criterion's latest Validation Evidence line already meets its new wording | [Inline Scope Change](#inline-scope-change), recorded without new work |
| Inline | Anything else | [Inline Scope Change](#inline-scope-change) |

## The Answer Is the Approval

A Narrowing or Inline change needs no `plan-approval`: the user's answer approves it, so the question must state the change exactly. Name each affected criterion with its new wording (or that it is removed), and the tasks the change adds, with each outside write those tasks make, named as `fiji-draft-work-item` step 9 names it. When the user's words do not determine the new wording, ask one more question that states it; that answer is the approval. Pass the user's words verbatim, the question or checkpoint they answer, the branch tip they saw, and each criterion's wording exactly as the question showed it to the phase that writes it; never expand or reword it, so the criterion holds only what the user approved. That phase commits the Change Log entries `Scope change: <the user's words> — <the question or checkpoint> at <branch tip>` and `Approved: scope change — <the answer>` together.

## Inline Scope Change

The writer depends on where the answer arrives. A scope change answered alongside a `quality-fail` or `ci-fail` re-entry rides on that re-entry: its reason stays, and Implementation applies the change in the same first commit.

| The answer arrives | Narrowing | Inline |
|---|---|---|
| To a blocked Implementation result, at `implementation-approval`, or declined by a `source-reconciliation` result while Implementation is suspended (Checkpoint Approval in [resume.md](resume.md)) | `fiji-implement-work-item`, as a targeted repair | `fiji-implement-work-item`, as a targeted repair |
| At `local-qa-review`, `ready-for-review`, or `jira-handoff` | `fiji-finalize-work-item` Scope record, then present the same checkpoint again (at `jira-handoff`, after the Jira handoff Draft rewrites the draft it marked stale), unless a conditional approval has approved it (Checkpoint Approval in [resume.md](resume.md)) | Re-enter Implementation with reason `user-request` |
| To a blocked Delivery, Copilot pass, or Review remediation result, or at `review-remediation` | `fiji-finalize-work-item` Scope record, then re-run Delivery, or re-invoke `fiji-address-pr-review` with the rest of the answer | Re-enter Implementation with reason `user-request` |

A Scope record runs under the current phase's `may_push` default per Push Rights in [phase-contract.md](phase-contract.md); its commit is work-item-only, so it waits for the next push. When a writer finds that the change needs more than its kind allows (a Narrowing that the evidence does not meet, or an Inline change that turns out Full), it returns blocked, and the change is routed again as the next kind.

## Plan Amendment

1. Invoke `fiji-draft-work-item` with the user's words verbatim, what they answer (the question, or the checkpoint), and the branch tip the user saw it at. It amends the approved work item, keeps `lifecycle.phase`, and sets `lifecycle.checkpoint: plan-approval`.
2. Present `plan-approval`, verifying first. A request for more work there is a targeted repair of the amendment.
3. Once it is approved, when every task in the work item is checked, run `fiji-finalize-work-item` Amendment record with the decision: it records the approval and returns the work item to where the amendment interrupted it (the checkpoint it answered, or, after Delivery has run, Delivery again to measure a changed `(verify: ci)` criterion), with no re-entry. Otherwise, or when the Amendment record returns blocked, Implementation re-enters with reason `user-request`, recording both the approval and the re-entry, and the lifecycle runs forward as User-requested rework does ([lifecycle.md](lifecycle.md)).

Step 6 of the Resume Protocol in [resume.md](resume.md) defines when the amendment is pending. Meanwhile source drift suspends it like Plan (Resume Routing row 4), and `fiji-reconcile-source` restores `plan-approval` afterwards.

## Verifying an Amended Plan

Beyond the Plan approval checklist in [phase-contract.md](phase-contract.md): pull request, check, review, and comment evidence still belongs to later checkpoints. After a Plan amendment, also: the Change Log's latest `Scope change:` entry quotes the user's words (after row 6a in [resume.md](resume.md), the `Approved: source-reconciliation` or `Late drift decision` decision, with a `; makes:` list quoting every pending entry's summary), and every added or changed criterion maps to at least one task.
