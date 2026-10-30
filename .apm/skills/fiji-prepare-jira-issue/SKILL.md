---
name: fiji-prepare-jira-issue
description: Creates, refines, splits, or readiness-checks Jira stories, tasks, and bugs so they match the project's own issue conventions and pass FIJIₕ Plan without blocking. Use when asked to 'write a Jira story for X', 'refine PROJ-123 before we start it', 'is PROJ-123 ready for FIJIₕ?', 'split this epic into stories', or 'turn this bug report into a ticket'.
argument-hint: Jira keys or URLs, a free-text idea or pasted report, or 'follow-up from <Jira ID>' for a problem found in an earlier FIJIₕ run.
---
# Prepare Jira Issue

Create, refine, split, or readiness-check Jira stories, tasks, and bugs so each one follows its project's own issue conventions and passes FIJIₕ Plan (`fiji-draft-work-item`) without blocking. This skill is user-invoked and standalone, not a lifecycle phase: it returns no phase result, writes no work item, and leaves files, commits, and branches unchanged. Repository reads are read-only.

Change only what the user approves, exactly as approved: new issues, and an existing issue's summary, description, issue type (with the fields the new type requires), parent, labels, components, and issue links. Status, assignee, priority, sprint, and estimate stay as found, and changes go into the description rather than comments, unless the user asks otherwise. End by recommending `/fiji-orchestrate-development <KEY>` for each issue with no blocking gap; the user starts it. For where a running work item stands, use `fiji-help`; for problems with FIJIₕ itself, use `fiji-retrospective` (they go to `panz3r/fijih`, not the project's Jira).

## Inputs

- Jira keys or browse URLs, a free-text idea, a pasted bug report or Slack thread, or a request to file a follow-up from an earlier FIJIₕ run.
- The Jira (Atlassian MCP) tools the session has. Without them, work from what the user pastes, produce every draft as text to paste, and state that nothing was written to Jira.

## Procedure

1. Classify the request per target: create, refine, split, readiness check, or follow-up from a FIJIₕ run (collect its evidence per `{project-root}/.agents/skills/fiji-prepare-jira-issue/references/follow-up-from-run.md`, then continue as a create, and after creating it follow that reference's step 4). Read each named issue completely: description, comments, attachment names, parent, and links (issue links, remote links, and linked documents the tools can read). For a refine or readiness check, note linked or cloned issues whose scope overlaps the target, for Readiness Rules 7 and 8. For each new issue (a create, a follow-up, or a split slice), read the project's issue types and their required fields, ask the user for any required value the input does not supply, and search the project's open issues for one already covering the problem, by summary and description terms, cited file or test names, and issues linked to the originating issue; when one does, propose refining or linking it instead of creating a duplicate. A refinement that changes the issue type reads the new type's required fields the same way.
2. Learn the format per Project Conventions; a readiness check needs it only when it proposes fix text, and otherwise reports **Model** as `not needed`. When refining, compare the target against each extracted convention (headings and their order, acceptance-criteria phrasing, link and Figma placement, summary prefix) and list every difference with its conversion for the approval request.
3. When the issue concerns the current repository, check each file path, symbol, workflow, job, and environment-variable name you would cite against the code. Cite only what you saw; mark anything else unverified for the user.
4. For a readiness check, apply the Readiness Rules to the issue as it stands, report per Output with proposed fix text for each gap, and stop. When the user wants the fixes, continue as a refine.
5. Draft in the sibling format, then apply the Readiness Rules on top. Take facts and product decisions only from the user, the issue, its comments, or the run evidence; turn every unknown into an open question. Place readiness content under the sibling heading that holds similar content (decisions under Notes or Context when siblings have no Decisions heading); add a heading only when none fits, and keep the content either way. `Acceptance criteria`, `Open questions`, and `Out of scope` headings are always acceptable additions, even when no sibling uses them.
6. When refining, keep the substance: the author's facts, decisions, links, attachments, and embedded media. Convert the form (headings, order, criteria phrasing, summary style) to the format from step 2, and fill gaps around the substance. Fold each comment that carries a decision into the description, citing its author and date. Name every removal, with its reason, in the approval request; when the write format cannot carry embedded media, say so there too.
7. When the scope exceeds one pull request (Readiness Rule 7), propose a split: one issue per slice that can ship and be reviewed on its own, each under the original parent (an epic's children under that epic), with its own acceptance criteria and ready on its own. The epic's own content stays as it is. When the issue being split is a story, task, or bug, propose refining it into one of the slices (it keeps its key, comments, and links) and creating the rest. When the user prefers to keep it whole, link any new slices to it, report Rule 7 as an advisory gap, and note that FIJIₕ can plan several work items for one issue but prefers separate issues.
8. Present each proposed issue for approval: type, summary, parent, labels and components, links, every other field that will be written (such as required custom fields) with its value, and the full description in the write format; for a refinement, a before/after diff and the list of preserved content. Name the sibling issues used as the model, or the default skeleton. Write only the approved text, in markdown when the Jira tool accepts it, at the siblings' heading level. An answer that changes the text is a new proposal: present it again before writing. The exception is an answer that settles an open question in text the user has approved (in that reply or earlier, written to Jira or not) by stating a decision or a value: the answer is the approval, so write it without asking again, adding the decision to the recorded decisions, removing the question, and changing only the criteria that depend on it, then show the before/after diff of what you wrote and the issue's updated Readiness and Next. An answer that adds scope, changes a criterion beyond the question it settles or a field other than the description, opens a readiness gap, or needs interpreting stays a new proposal.

## Project Conventions

Learn the format from the project's current practice, because issue style changes over time; it wins over the default skeletons. Read the 10 most recently created issues of the same type in the project (all of them when it has fewer), skipping only those whose description is empty or image-only and the issues being refined. A form is the ordered set of section headings and their level; descriptions with no headings share the form `no headings`. Follow the form more than half of them share, counting a form only when at least one issue sharing it is by an author other than the target's; when no form does, follow the most recent issue by an author other than the target's (for a new issue, the requesting user; for a follow-up or a split slice, the originating issue's reporter), and say so. Feature area and blocking links do not change this choice. Issues by the target's own author alone do not set the format: when the window holds no other author, add the most recent issues by other authors and say what they confirm. Issues under the same parent epic set only the parent linkage, labels, and components. Extract:

- the section headings, their order, and heading level per issue type;
- the summary style (for example an `[Area]` prefix; a symptom-and-consequence sentence or an imperative);
- the labels and components in use, and how issues link to their parent epic;
- how acceptance criteria are phrased, and whether code paths, PR links, and cross-issue references appear.

With fewer than three usable siblings, use those found and say so. With none of the type, use the skeleton in `{project-root}/.agents/skills/fiji-prepare-jira-issue/references/issue-sections.md` and say the format is a default.

## Readiness Rules

Check every drafted, refined, or checked issue against all nine and list each gap with its proposed fix. A Rule 3 gap is blocking: Plan stops on it. A Rule 1 gap where the description has no text (only media or attachments), or its media cannot be viewed and the text alone does not name the page, step, or state, makes the orchestrator ask the user for a description before Plan starts, and Plan blocks without one; report it as advisory only when the user can answer that question. Any other Rule 1 gap is advisory. Every other gap is advisory: Plan proceeds and records it as a risk or open question, so propose the fix without withholding the next command.

1. Text names the affected page, step, or state (a data state counts); screenshots and attachments alone are not enough. Keep the media and describe what they show in text; ask the user about media you cannot view.
2. Each acceptance criterion is observable and testable. Rewrite a vague one ("works well", "is fast") as a measurable one from the sources, or turn it into an open question.
3. A criterion only CI can measure (job timings, coverage merged across shards) names the workflow or job that measures it and runs on pull requests, or the issue's own scope adds or changes that job with a pull-request trigger.
4. Product decisions are recorded explicitly, each from the user, the issue, or its comments; unknowns are open questions.
5. A Figma reference links a specific frame or node URL.
6. Each dependency outside the repository (required checks, rulesets, branch protection, secrets, environments, deploy configuration, other repositories, other teams) is stated, with its owner when known; when the change may land in another repository, the issue states which repository its pull request targets.
7. One issue is one work item and one pull request.
8. Out of scope is stated when an adjacent ask is obvious.
9. Evidence names secrets and personal data only by name or location, never by value.

## Output

For each issue:

- **Issue**: key and link, and whether it was created or updated; `checked, unchanged` for a readiness check that wrote nothing; or `draft, not written` with the final text to paste.
- **Model**: the sibling keys used, or the default skeleton.
- **Readiness**: `ready`, or each gap described in plain language with its rule number in parentheses (for example "no recorded decision on X (Rule 4)"), marked blocking or advisory, with what closes it and who can answer; then the proposed fix text, as one block per issue.
- **Grounding**: the cited paths, symbols, workflows, and names verified in the repository, and those left unverified; for each new issue, the duplicate search and what it found; for a follow-up, the run evidence read and any not read (pull-request threads, a missing work item).
- **Next**: `/fiji-orchestrate-development <KEY>` for each issue with no blocking gap, naming the advisory gaps the user accepted (for a readiness check, the advisory gaps to accept or close first); for a draft not yet in Jira, the same command with the key Jira assigns once the user creates it; for a follow-up created while its run's work item exists, the message step 4 of `follow-up-from-run.md` gives.
