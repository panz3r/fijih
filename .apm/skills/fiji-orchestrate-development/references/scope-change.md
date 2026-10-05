# Scope Change

Read this once Plan is approved and the user's answer or decision changes an acceptance criterion, or an answer to a blocked result's question changes tasks, or when the work item holds a pending Plan amendment.

## Classifying the Answer or Decision

- A change to an acceptance criterion (adds one, removes one, or changes what one requires) is a scope change, whether it arrives as the answer to a blocked result's question, as a request for more work, or with an approval. At a checkpoint it goes to Resume Routing's row 8, except at `plan-approval` (a targeted repair already applies it) and `source-reconciliation` (which adopts only the differences the user approves).
- An answer to a blocked result's question that adds or changes tasks but no criterion re-enters Implementation with reason `user-request`, unless the phase that asked is Plan, which applies it itself, or Implementation, which applies it as a targeted repair without a re-entry. The re-entry's reference is the question, the branch tip, and the answer.

## Plan Amendment

1. Invoke `fiji-draft-work-item` with the user's words verbatim, what they answer (the question, or the checkpoint), and the branch tip the user saw it at. It amends the approved work item, keeps `lifecycle.phase`, and sets `lifecycle.checkpoint: plan-approval`.
2. Present `plan-approval`, verifying first. A request for more work there is a targeted repair of the amendment.
3. Once it is approved, Implementation re-enters with reason `user-request`, recording both the approval and the re-entry, and the lifecycle runs forward as User-requested rework does ([lifecycle.md](lifecycle.md)).

The amendment stays pending until a later `Approved: plan-approval` entry follows its `Scope change:` entry in the Change Log. Meanwhile source drift suspends it like Plan (Resume Routing row 4), and `fiji-reconcile-source` restores `plan-approval` afterwards.

## Verifying an Amended Plan

Beyond the Plan approval checklist in [phase-contract.md](phase-contract.md): pull request, check, review, and comment evidence still belongs to later checkpoints. After a Plan amendment, also: the Change Log's latest `Scope change:` entry quotes the user's words, and every added or changed criterion maps to at least one task.
