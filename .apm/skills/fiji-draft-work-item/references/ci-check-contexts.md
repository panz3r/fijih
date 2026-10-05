# CI Check Contexts

Follow this when the change adds, removes, or renames CI check contexts, in addition to recording the dependency in Operational Requirements:

1. Read the repository rulesets and branch protection for the target branch.
2. Query `isRequired(pullRequestNumber: <N>)` on the check runs of a recently merged pull request. It reveals contexts required by rules the token cannot read, such as organization-level rulesets.
3. Compare the two, and record the exact contexts to add or remove and who can change them.

Use the read surfaces and the `unverified` rule from External Delivery Requirements in the skill.
