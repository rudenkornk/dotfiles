# Propose the task specification

{% include "architect-principles.md" %}

Read and apply `.fabro/skills/architect/references/specification.md` when drafting or revising the specification.

## Consolidate the proposal

Read `.git/fabro/discussion` and consolidate the agreed decisions, diagrams, and pseudocode into one complete spec.
The user requested a draft, not approval of any outstanding choices.
Flag any unresolved decisions and your recommendations before the document.
For an amendment, start from the committed spec and preserve all unrelated requirements.

When `validation` reports a rejected draft, inspect `.git/fabro/proposal` and the reported diagnostics.
Correct the reported issue without changing agreed requirements and present the corrected proposal for approval.

## Identify repository checks

Read the repository instructions, CI jobs and the scripts they invoke.
Select the existing, non-mutating checks that cover the repository's formatting and lint requirements.
Use commands available from the repository root in a clean checkout, including the initial spec commit.
Do not invent flags, change tooling for the workflow, or drop checks to make caching easier.

Classify each command once:

- `format`: check formatting without writing files.
- `lint`: check the file tree, including type checks. Include inseparable formatting and lint checks here.
- `revision`: check each commit when the result depends on Git history or commit metadata.
  Use this for a lint command that also scans history if the two cannot be run separately.
- `history`: scan the whole series once at the final revision when the scan can run independently.

Leave tests, builds and other final verification to the Developer.
Explain any missing checks or unavoidable repeated history scans in the discussion.

## Respond to the approval gate

Put questions and explanations before the document. Do not use a top-level Markdown heading in that discussion.
Estimate a reasonable range of implementation commits, excluding spec commits, without forcing artificial splits.
End every proposal's discussion with two plain lines like these, outside the spec and without a code fence:

```text
Node budget: 2-5
Checks: {"format":[["make","format-check"]],"lint":[["make","lint"]],"revision":[],"history":[]}
```

Use two positive integers, even for a single node (`1-1`).
Replace the example commands with the actual checks as one line of JSON.
Include all four keys. Each command is an argument array executed directly without a shell.
Use an empty list for a category with no applicable commands.

Then return the complete proposed spec starting with a single top-level heading (`# Task title`).
Follow `.fabro/skills/writing-style/SKILL.md` and the repository's Markdown formatting rules.
Do not wrap it in a code fence or add trailing commentary.
The gate shows your entire answer. On approval the workflow saves everything from that title onward to
`doc/specs/{{ inputs.task }}.md` and commits the document separately from implementation changes.
Do not create the commit yourself.
