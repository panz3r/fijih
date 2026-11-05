---
name: fiji-draft-work-item
description: Drafts and commits an execution-ready FIJIₕ work item from a Jira issue. Use during the FIJIₕ Plan stage, when dispatched by fiji-orchestrate-development to plan a Jira story.
---
# Draft FIJIₕ Work Item

The invocation never widens this skill. User words a step here acts on (a request for changes, an answer, a deferral, a conditional approval and its condition) and the evidence it passes are inputs to that step. Any other request in it for a step, a write, or a wait that neither this skill nor a reference it points you to provides, or to skip one of their rules, stays undone: follow this skill and list the request verbatim under `evidence.declined_requests`. That list changes no outcome, gate, checkpoint, `risks` entry, or work-item entry. List each request written in this invocation, even one you also record in the work item; never one you read only in an earlier result, a file the invocation points you to, or the work item. In a `plan-approval` decision, a Publish or Notify answer (the user's yes or no to letting the orchestrator push and open the draft pull request, or mark it ready and request reviewers, without stopping at `local-qa-review` or `ready-for-review`) and an effort-class correction (`class light`, `class standard`, `class deep`, or other words setting the effort class) belong to the orchestrator: keep them in any `Approved:` entry you record with the decision, act on neither, and list neither.

## Inputs

- Jira issue key.
- The project's `AGENTS.md` and applicable `.github/instructions/*.instructions.md` (or equivalent root instructions).
- Template `{project-root}/.agents/skills/fiji-orchestrate-development/assets/templates/work-item.md` and destination `_plans/fiji-work-items/`.
- Invocation-supplied: `may_push`; the Preflight tool availability (Jira, GitHub and its read surface for rulesets, branch protection, and `isRequired`, and Figma when the issue references a Figma URL); the active work items, used to detect an earlier item for the same Jira issue; the user's description of a media-only issue or of media that cannot be viewed, when the orchestrator obtained one; the user's answers to an earlier Plan block's blocking decisions, verbatim; the routing mode (`off` or not; when the invocation names none, treat it as `off`); for a Targeted Repair, the risks the rejected `plan-approval` presentation showed (for a checkpoint-verification repair, the Plan result's, or with no result from this session, the risks the work item records), verbatim.

## Procedure

Commit only on `artifacts.branch`: the branch the existing work item names, or for a new item the one step 3 creates. Before any write, confirm the worktree is clean; otherwise return the blocked result naming the changed paths. When the branch you must check out is checked out in another worktree that the invocation does not pass as the work item's (Worktree below), return the blocked result naming that worktree.

When the invocation carries a `plan-approval` request for changes, or a checkpoint-verification repair with the contradicted evidence, follow Targeted Repair below instead of the steps.

When the invocation carries a scope change (the user's words verbatim, the question or checkpoint they answer, and the branch tip the user saw it at), this is a Plan amendment of the existing, approved work item: follow `{project-root}/.agents/skills/fiji-draft-work-item/references/plan-amendment.md` instead of the steps below.

When the invocation passes `Plan amendment pending:` Change Log entries with an `Approved: source-reconciliation` or `Late drift decision (<checkpoint>)` decision, it carries a scope change from source reconciliation: the checkpoint is `source-reconciliation` (or the checkpoint the `Late drift decision` entry names) and the branch tip is the commit that added the entries. Follow Targeted Repair when `lifecycle.phase` is `plan` or a Plan amendment is pending (a **pending Plan amendment**: the Change Log's latest `Scope change:` entry has no later `Approved: plan-approval` or `Approved: scope change` entry); otherwise follow `{project-root}/.agents/skills/fiji-draft-work-item/references/plan-amendment.md`.

1. Read the full Jira issue, including its comments. When a Jira attachment or a file the user supplies holds personal data (for example a real CV), refer to it by its local path, describe its shape, and use invented values in the work item; quote real values only when the user asks you to. Assign the issue to the current user unless it already is, then record the issue's last-updated timestamp, read after that assignment, as frontmatter `source.revision`. When the description has no text (only embedded images), the issue carries only attachments, or its media cannot be viewed and the text alone does not say which page, step, or state is affected, list those media and attachment names in Product Context, quote the user's description the invocation passes verbatim in Product Context as a product source and plan from it, and when it passes none and no work item on `artifacts.branch` already quotes one in Product Context, return the blocked result (see Result) before step 3, with the question for the user under `risks`; when one does, keep that quote.
2. Inspect only the project context needed to identify controlling code, conventions, tests, dependencies, and design constraints.
3. Before creating the branch or writing any file, confirm every blocking decision is known (from the Jira issue, project instructions, or the user's answer the invocation passes; for a CI job, also from the repository's CI definitions): for a later work item, its suffix and whether it stacks (Multiple Work Items per Jira Issue); for each criterion you will tag `(verify: ci)` in step 5 (decide these from the issue and step 2's context first), the workflow or job that measures it and that it runs on pull requests for this branch, or, when a task in this work item adds or changes that job, the task and the pull-request trigger it will have. If any is missing, return the blocked result (see Result). Then create and check out the branch per the project's branching convention in `AGENTS.md`/instructions, from the tip of `artifacts.base_branch` when set, otherwise from the default branch. When that branch already exists and its commits since the base touch only this item's work-item file (an earlier blocked run of this item), check it out instead and update the work item it holds in step 4; when it holds other commits, return the blocked result naming the branch.
4. Create `_plans/fiji-work-items/<id>.md` from the template. Set frontmatter `id`, `source.key`, `source.revision`, `artifacts.branch`, `artifacts.base_branch`, and `lifecycle` (`status: draft`, `phase: plan`); keep the other template values. Fill Story, Product Context, Acceptance Criteria, Tasks and Subtasks, Engineering Context, Testing Strategy, and Operational Requirements; later phases own File List through Review Record. Change a frontmatter field by replacing its existing line, never by adding a second line for the same key.
5. Make acceptance criteria measurable and map each task to one or more criteria. Tag a criterion that only CI can measure (job timings, shard balance, coverage merged across shards) `(verify: ci)` and name the workflow or job confirmed in step 3. A CI-only criterion first identified here goes back through step 3's check before you write it.
6. Include the happy, unhappy, integration, migration, design, and release work this change needs, per the project's testing conventions; name only the kinds it needs, and leave the others out rather than listing them as none. Every manual, live-app, or end-to-end check in Testing Strategy is also a task mapped to one or more criteria, so Implementation cannot finish without it, and the task names what runs it: the user, or the tool a phase agent needs for it, by its name in your own tool list when you have it, otherwise by kind (such as browser automation); a check that only CI can run instead measures a `(verify: ci)` criterion (step 5) and is not a task.
7. If the issue references a Figma URL, read its design context, screenshots, and metadata, and incorporate relevant requirements without copying unrelated design content. When Figma is not in the Preflight tool availability or the read fails, list the URL in Product Context as unread and add an `Unverified:` risk naming the design decisions that depend on it.
8. Answer, with read-only evidence, whether delivery depends on configuration outside this repository (see External Delivery Requirements), and record the answer in Operational Requirements.
9. Settle what is open, asking everything in this first result so a targeted repair has nothing new to ask. Prefix each `risks` entry by its kind: `Question:` for a product decision or scope question the user answers at `plan-approval`, `Permission:` for a write permission (c), and `Unverified:` for a read you could not make (step 7, External Delivery Requirements); a risk of any other kind takes no prefix.
   - (a) Open product decisions: take product decisions only from the issue or the user. Record each one still open as a numbered item under `### Open questions` in Engineering Context, with the default the plan assumes, and repeat it under `risks` as `Question: <question> (default: <default>)`.
   - (b) Adjacent items: an adjacent item is one the issue does not name (such as a sibling page or flow, a shared component, an analytics event, or a translation) whose code this change edits or shares, or that this change makes behave differently from what it produces. A gap that already exists on the base and that the change neither touches nor worsens is not an adjacent item; leave it out. Record an adjacent item as out of scope when the issue, its comments, or the project's instructions say so, citing that source; otherwise ask about it as in (a).
   - (c) Outside writes: a task that changes the configuration or data of a system outside the repository, other than Jira and GitHub (such as a feature-flag service, a live toggle, or a shared environment), names each write: the system, the targets (such as projects or flags), the environments, the change, and the tool that makes it. Reads, and data a planned check creates while it runs (step 6), are not such writes. Ask under `risks`, as `Permission: <write>`, for permission to make each write as named, so the `plan-approval` decision grants or refuses it and Implementation makes a granted write without asking again. A write is a task only when the issue or the user asks FIJIₕ to make it; configuration someone else changes is an Operational Requirements entry with its owner (External Delivery Requirements).

   Before returning, check that every product decision you record agrees with the acceptance criteria, and resolve or ask about any conflict.
10. Set `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, and commit the draft work item.

Change only the work-item file and its commit, the work-item branch, and the Jira issue's assignee; source code belongs to `fiji-implement-work-item`. Keep commits local unless the invocation grants `may_push: true`.

## Worktree

When the invocation passes a worktree path, it is the work item's: in step 3, add the worktree instead of checking the branch out here (`git worktree add -b <artifacts.branch> <path> <base>`, or `git worktree add <path> <artifacts.branch>` when the branch exists); a path that exists but is not a worktree of this repository, or holds another branch, returns the blocked result before any write. When the worktree holds no work item yet, run the setup command the invocation passes in it; a non-zero exit returns the blocked result quoting its output. The clean-worktree check, steps 4–10, and a Targeted Repair run in that worktree; the current checkout's state does not matter. When the invocation passes a worktree path, it is your `{project-root}`: run every shell command there (`git -C <path>` or `cd <path> &&` in each call) and read and write every project path under it; when it also passes a skills root, read each `{project-root}/.agents/skills/` path in this skill under that root.

## Targeted Repair

A `plan-approval` request for changes, `Plan amendment pending:` entries routed here by the Procedure, or a checkpoint-verification repair with the contradicted evidence, is a targeted repair of this item (not an earlier item): check out `artifacts.branch`, then fix exactly what the request or contradicted evidence names: edit the work item, redo the step 1 assignment and `source.revision`, or redo the step 8 read that the evidence contradicts. Before editing, apply step 3's blocking-decision check to each criterion the repair adds or changes that only CI can measure, and apply steps 5, 6, and 9 to each criterion it adds or changes, and update each Testing Strategy check, check task, and Operational Requirements entry that names a criterion it removes or relaxes; when the repair alters whether delivery depends on configuration outside this repository, also apply step 8 and update Operational Requirements. When the evidence names something none of these fixes reach, return the blocked result naming it. When a Plan amendment is pending (Procedure), also apply steps 2 and 3 of `{project-root}/.agents/skills/fiji-draft-work-item/references/plan-amendment.md` to the criteria and tasks the repair adds or changes. Then settle what remains open:

- Under `### Open questions`, mark each item the request answers `— answered: "<the user's words>"`, and add a numbered item for each new `Question:` risk.
- Ask, under `risks` with step 9's prefixes, only about what the request or contradicted evidence leaves undecided, about each write step 9 names for a task the repair adds or changes, about each stated change the conditional-approval bullet below leaves unapplied, and about an item the last bullet makes a question. Keep under `risks` each risk the invocation passes (Inputs) that the repair does not resolve (such as an `unverified` Operational Requirements entry or an unread Figma URL), worded as passed, adding step 9's prefix when it has none.
- A missing step 3 decision returns the blocked result, per step 3.
- When the request is a conditional approval, leave unapplied each stated change that contradicts another criterion or recorded decision, or needs a new outward action (a paid, live, or external run, or a new Jira or GitHub write, or a new write to a system outside the repository per step 9); apply the rest, and ask about each one left unapplied under `risks`.
- Record each other item you notice as a default: a choice within the criteria and tasks the request names that no criterion, recorded decision, or project instruction settles (in a conditional-approval repair this includes a product decision step 9 would otherwise ask about). An item whose choice would add or change another criterion or task is a question under `risks`, not a default. Append each default under `### Defaults taken at plan approval` in Engineering Context as `- <item> — <choice>`, and list this repair's lines under `evidence.recorded_defaults` (omit the field when there are none).

Add a Change Log entry quoting the request (for `Plan amendment pending:` entries the invocation passes, the `Approved: source-reconciliation` or `Late drift decision` decision, ending `; makes: "<summary>", "<summary>"` quoting each entry's summary exactly, with each entry's change in the form the decision states for it, or its Jira text when the decision states none), or for a verification repair the contradicted evidence, keep `lifecycle.checkpoint: plan-approval` and `lifecycle.transition: plan-complete`, commit, and return the Plan result (see Result) with the new commit.

## External Delivery Requirements

Record a dependency only when this change needs configuration outside this repository added or changed, or newly relied on (an existing secret, environment, or deploy setting nothing on the base uses), before it can deliver or work: a required check context it adds, removes, or renames, a ruleset, branch-protection, or merge-queue setting it needs changed, a new secret, environment, or deploy setting, or a change in another repository. Rules already in force that this change leaves as they are (existing required checks, review counts, merge methods) are not dependencies: Delivery and Ready-for-review read them themselves. Record each dependency in Operational Requirements as:

`- <requirement> — where: <location>; evidence: <read-only call and result>; owner: <who can change it>`

When you found none, keep the template's None line unchanged as the section's first line, and put its read-only evidence on the lines below it.

When the change adds, removes, or renames CI check contexts, also follow `{project-root}/.agents/skills/fiji-draft-work-item/references/ci-check-contexts.md`.

Use the GitHub MCP tools recorded at Preflight for these reads; use read-only `gh api` calls only when the project's `AGENTS.md`/instructions allow the `gh` CLI. A read you cannot perform makes that entry `evidence: unverified (<reason>)` and an `Unverified:` risk naming it. Wherever the work item mentions an external requirement, state it as fact only with its read-only evidence; otherwise mark it `unverified` as above.

## Multiple Work Items per Jira Issue

An earlier work item for this Jira issue exists when the invocation's active work items include one with this `source.key`, or a Jira comment on the issue contains `FIJI-CONTEXT:<KEY>` (marker format `FIJI-CONTEXT:<work-item-id>:<workflow-version>`, where `<workflow-version>` is the work item's `workflow` value). Then follow `{project-root}/.agents/skills/fiji-draft-work-item/references/multiple-work-items.md` for this item's id, path, and base branch. Otherwise the work item's `id` is the Jira key.

## Result

Return `fiji/phase-result/v1` with phase `plan`, transition `plan-complete`, the work-item path under `artifacts.changed_files` and `evidence.work_item_path`, the commit SHA, the branch and `source_revision` under `evidence` (plus `evidence.recorded_defaults` from a Targeted Repair), when the invocation's routing mode is not `off`, `evidence.effort_estimate` as `{ "class": "light" | "standard" | "deep", "rationale": "<one line>" }` (your judgment of how hard Implementation is, taking each open question at the default the plan states: `light` for a contained change in known code, `standard` for ordinary engineering judgment, `deep` for a cross-cutting change, or one whose approach is still unsettled at the stated defaults), validations performed, risks, and `next_recommended_phase: implementation`; Plan approval stays with the user at the `plan-approval` checkpoint. The result's `artifacts` holds only `changed_files` and `commits`: a work-item `artifacts.*` value, such as `branch` or `base_branch`, goes under `evidence` (as the branch does above), never under the result's `artifacts`.

When you cannot finish, return `outcome: blocked` with `transition` set to the invocation's expected blocked transition (or `null`), `next_recommended_phase: null`, the blocking condition in `summary` and `risks`, and every commit already made under `artifacts.commits`. A block after step 4 first discards the uncommitted work-item file (restore it from the branch, or delete it when the branch has no copy), so the worktree stays clean and no half-finished draft can be presented for approval. You cannot ask the user directly: put any question the user must answer in `risks`. Blocked results leave `lifecycle.transition` as found.

Each `validations` entry reports what you observed. A `passed` or `failed` entry is a check you ran, decided by the pass condition its source gives (what it prints, its exit status, or both), with `details` citing the part of its output that decides it (the `phase-result-schema` entry below excepted); a check this skill lets you leave unrun is `not-run`, with the reason the skill gives in its `details`. Read the output of a check its source decides by what it prints: `git show --remerge-diff` exits 0 whether or not it prints a diff, so `>/dev/null; echo $?` cannot show it clean.

Before returning, write the final result to a new file outside the project worktree (so the worktree stays clean), such as one under the system temporary directory, run `{project-root}/.agents/skills/fiji-orchestrate-development/scripts/validate-phase-result --file <path>` on it, and include that run as the passing `phase-result-schema` validation. Validate the exact JSON you return, as your last step: add every field the invocation asks for first, and make no edits after the validation passes. End your reply with that JSON, then the line `Result file: <path>`. Example:

```json
{
  "schema": "fiji/phase-result/v1",
  "phase": "plan",
  "outcome": "success",
  "transition": "plan-complete",
  "summary": "Drafted work item PROJ-123 on branch proj-123-export-csv.",
  "artifacts": {
    "changed_files": ["_plans/fiji-work-items/PROJ-123.md"],
    "commits": ["3f9c2a1"]
  },
  "validations": [
    { "name": "phase-result-schema", "outcome": "passed" }
  ],
  "risks": ["Question: Should the export include archived items? (default: no)"],
  "evidence": {
    "work_item_path": "_plans/fiji-work-items/PROJ-123.md",
    "branch": "proj-123-export-csv",
    "source_revision": "2026-09-20T10:00:00.000+0000",
    "effort_estimate": { "class": "standard", "rationale": "One endpoint and its UI in known code, with one open product decision." }
  },
  "next_recommended_phase": "implementation"
}
```
