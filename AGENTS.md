# Repository Instructions for Agents

## Scope

These instructions apply throughout this repository to agents that support `AGENTS.md`. Read any additional `AGENTS.md` files governing the files you work on; more specific instructions apply within their directory scope. Follow higher-priority system, developer, and explicit user instructions when they conflict with this file.

## Session Startup

At the start of a new session, establish the project context before making changes:

1. Read [the project overview](docs/project-overview.md) to understand the research objective, system scope, and intended workflow.
2. Identify and read the currently applicable meeting notes and work allocation in [meeting/](meeting/). Focus on decisions, ownership, and milestones relevant to the requested work; do not read the entire meeting history by default.
3. Read the current Jira ticket, its acceptance criteria and dependencies, and the documentation relevant to the task. Reuse information already read in the session unless it may have changed.
4. Read [the two-week learning roadmap](docs/two-week-learning-roadmap.md) only when the task requires background on the initial learning phase or the origin of the lab assignments. Do not treat the roadmap as the current sprint plan.

Do not infer the current project phase or active allocation solely from dates or folder names. Compare the applicable allocation with current Jira status. If they disagree, report the discrepancy and clarify decisions that affect task scope or ownership before proceeding with dependent work. If Jira is unavailable, state the limitation and use the available repository evidence without claiming it reflects the latest status.

## Understand the Task

- Read the relevant Jira ticket, acceptance criteria, dependencies, and project documentation before making changes. If Jira is unavailable, state that limitation and work from the available evidence without inventing requirements.
- Keep changes within the requested task. Do not implement unrelated tickets or change approved conventions without authorization.
- Inspect the working tree before editing. Preserve existing user and teammate changes; never discard or overwrite them to simplify your work.
- Make reasonable implementation decisions within the authorized scope. Ask for clarification when an unresolved decision materially affects correctness or ownership.

## Git Synchronization and History

- Prefer `git fetch` followed by `git rebase` when updating an individual task branch with upstream changes.
- Only rebase commits that have not been shared. Do not rewrite published commits or shared branch history without explicit authorization.
- If updating a branch requires rewriting shared history, explain the situation and obtain direction instead of automatically rebasing it.
- Resolve conflicts by preserving the intended changes from both contributors. Verify that newer teammate content remains intact, especially when resolving file moves or renames.
- Do not force-push unless explicitly authorized. When authorized, use `--force-with-lease`, never plain `--force`.
- Do not assume the preferred local synchronization method determines the PR integration method. Follow the team's configured PR policy; do not change repository merge settings.

## Branch Names

- Use a dedicated task branch when implementing a ticket, unless the user specifies another branch or workflow. Do not move unrelated work between branches.
- Use `<type>/<TICKET-KEY>-<short-english-description>`.
- Keep the ticket key uppercase and the description lowercase with hyphens.
- Common types: `feat`, `fix`, `docs`, `refactor`, `test`, and `chore`.
- Examples: `docs/SCRUM-18-benchmark-description`, `feat/SCRUM-26-benchmark-sample`.
- For work without a Jira ticket, use `<type>/<short-english-description>`; do not invent a ticket key.

## Commits and Pushes

- Do not commit or push unless the user explicitly requests it. Authorization applies to the requested work and does not automatically carry over to future tasks.
- Stage only changes belonging to the requested task. Inspect the staged diff before committing; do not include unrelated user or teammate changes.
- Write commit messages in English using `<type>(<TICKET-KEY>): <short description>`, for example `docs(SCRUM-18): add benchmark description template`.
- Omit the ticket scope when the work has no corresponding Jira ticket, for example `docs: organize project documentation`.
- Do not amend an existing commit or rewrite published history unless explicitly authorized.
- After pushing, verify success and report the branch and commit. If a push fails, report the actual state; do not claim remote delivery succeeded.

## File and Folder Names

- Use English names. Use lowercase `kebab-case` for new documentation files and folders, such as `benchmark-description/` and `scoring-rules.md`.
- Preserve language, framework, and tool conventions where applicable, such as `RewardPool.sol`, `RewardPool.t.sol`, `foundry.toml`, `README.md`, and `AGENTS.md`.
- Preserve established schema and interface filenames such as `answer_key.schema.json` unless renaming them is part of the task and all references are updated.
- Avoid naming shared documentation folders after individual contributors. Organize documents by purpose or topic; track ownership through Git, Jira, or document metadata.
- Avoid version suffixes in new documentation filenames unless separate versions must coexist. Record document versions and approval status in the document and retain history in Git.

## Moving or Renaming Files

- Preserve substantive content unless content changes are explicitly requested.
- Update affected relative links, configuration references, and documented paths, including references outside the moved directory.
- Distinguish actual file references from illustrative paths before changing them.
- Verify that moved files are present at their destinations, that references resolve, and that no content was lost. Remove old folders only when their relevant contents have been preserved.

## Verification

- Run checks appropriate to the change. For code changes, run relevant builds and tests; for documentation changes, check links, paths, formatting, and consistency.
- Use `git diff --check` and inspect the final diff before reporting completion. Also inspect newly created files, which may not appear in an unstaged diff.
- Do not add tests that merely duplicate implementation details for simple documentation or file-organization changes.
- Report what was checked and identify material checks that could not be completed. Do not claim tests, evaluations, or reviews were performed without evidence.

## Review and Jira Status

- Treat implementation, commit, push, review, and acceptance as separate steps.
- Do not claim team approval or mark a ticket Done solely because files were committed or pushed.
- Update Jira only when requested or explicitly authorized as part of the task. Check acceptance criteria and available evidence before changing status.
- Keep documents labeled as drafts until approval is recorded. Report outstanding review or acceptance steps without fabricating reviewers, dates, or evidence.
