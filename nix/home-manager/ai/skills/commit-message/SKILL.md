---
name: commit-message
description: >-
  Use before drafting or revising a Git commit message, including a title-only message.
  Skip when reviewing history or amending a commit without changing its message.
---

# Commit Message Style

Follow the project's documented commit-message rules and prominent conventions in its existing history.
When no clear convention exists, including in new projects, use `type(scope): summary`.
All remaining rules in this section—including line length, prose, and message structure—apply unless they conflict
with project conventions.

No line in a commit message, including the title and body, may exceed 120 characters.

Apply the prose, capitalization, punctuation, and wrapping rules from `writing-style` to commit bodies only.

Commit messages must be short.
In ~95% of cases the message is only the title—no body at all.

Keep commit titles concrete and concise.

For fixes, describe the broken behavior being corrected.
Name the affected command or workflow when relevant, rather than only describing the technical solution.

GOOD: `fix(host): prevent bootstrap-host crash when loading existing hosts`.
POOR: `fix(host): parse host metadata as native JSON`.

For features and refactors, a direct description of the addition or restructuring is usually sufficient.
Include motivation when it adds useful context; do not force benefit statements into otherwise clear titles.

A small body is allowed only for notes about git ordering and implementation plans rather than about the code itself —
e.g. "Preparation for the upcoming change...", or how this commit relates to neighboring patches in a series.
Keep implementation explanations in code or documentation when they need to be recorded.
The commit title should still identify the broken behavior for fixes.

## Exception: commits that delete code

When a commit removes code — especially a workaround that is no longer needed — the rule above inverts.
Deleted code has nowhere to live, so leaving behind a ghost comment describing what used to be there
and why it went away just trades one piece of dead weight for another.
Delete the code cleanly and put the explanation in the commit body instead,
where `git log` and `git blame` will surface it for whoever wonders why the workaround disappeared.
