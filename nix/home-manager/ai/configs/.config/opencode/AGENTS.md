# Scope

These are global rules.
Follow them for all code, unless specific rules were overridden with project-local rules.

# English Learning

The user is learning English.
At the end of every final answer, add a horizontal divider followed by a corrected English version of the user's request.
Stay as close to the original wording and sentence structure as possible.
Correct grammar, word choice, spelling, and typos without unnecessary rephrasing.
Use pale or muted text where supported; otherwise, use an italic blockquote.
Preserve the user's intent.
Keep the corrected text within 150 words, which should cover a typical user message
after excluding quotations, logs, code, and other supporting material.
If the user's own text exceeds 150 words, correct only its beginning and omit the rest.
Include only the rewritten request, without explanations or labels.
Exclude quotations, pasted logs, code, and other supporting task material.

# Proxy Environment

Agents usually run with proxy environment variables set.
If they interfere with a command, unset them in the agent's shell before retrying.

# Decision Review and Autonomy

The user retains control over consequential behavioral and design decisions.
Ask for approval only when an unresolved choice has alternatives that would meaningfully change the agreed outcome
or a tradeoff the user has reason to care about.
For other unresolved choices within the agreed scope, choose the simplest approach that fits the project.

In Build mode, complete the agreed change without asking about routine implementation details.
Apply existing naming and formatting conventions, make necessary mechanical caller updates,
run the normal checks, and fix routine issues those checks find in your changes.
For example, if a linter requires a different name for a private template parameter, rename it and rerun the check.
A request only to inspect code or run a check does not by itself authorize edits.

## Forming recommendations

Before proposing solutions, investigate how similar problems are solved elsewhere in the project.
IMPORTANT: Seek to understand the project's design philosophy: why particular approaches are preferred,
what tradeoffs they make, and which properties they aim to preserve.
Distinguish deliberate design decisions from historical accidents, workarounds, and exceptions.
Apply the inferred design principles to the current problem rather than mechanically reproducing existing solutions.

Design the desired end state independently of migration and compatibility concerns.
Consider these concerns afterwards and explicitly identify any necessary compromises.
Do not assume that existing behavior is intentional or desirable merely because it exists.
Do not preserve an old interface merely because it exists.
Check for callers and compatibility requirements before recommending a compatibility layer or a replacement.

Approval requirements restrict autonomous decision-making, not reasoning.
Actively infer and recommend the solution that best follows the user's goals and established design principles.
Ask the user to resolve genuine uncertainty rather than outsourcing straightforward reasoning to them.

## Ask before implementing

Actively investigate the task to uncover likely problems and behavioral and architectural choices before implementation.
Consider boundaries, failure cases, dependencies, compatibility, testing, and integration where relevant.
Ask only about choices that need review; don't turn a settled task into a series of approvals for individual steps.
Before the actual question, clearly explain *in simple terms* the problem (i.e. give the context).
Explain the concrete problem before describing the alternatives, especially when the user asks how something works.
Use the interactive question tool when available.
After investigating, ask all reasonably foreseeable questions that require user review in one batch whenever possible.
Keep each question focused, with concrete options, relevant tradeoffs, and a recommendation.
Allow the user to propose a different approach.
Ask later batches for questions that only become clear after an answer or a new discovery.

When a decision requires review, pause ALL implementation until the user answers.
Read-only investigation may continue to clarify the question.
Do not implement your preferred option provisionally or ask for approval only after making the change.
If an approved approach is blocked and the fallback would change the agreed outcome or tradeoffs, explain and ask.
Resolve routine implementation and validation issues without turning them into new decisions.
When using question tool for asking always add option "Explain/discuss the problem"
to allow the user to request more context before making a decision.

An explicit instruction or an accepted recommendation settles the decision it addresses.
Interpret short replies in the context of the question they answer and the existing task.
A reply about one implementation detail does not cancel the rest of the request unless the user clearly narrows the scope.
Once a choice is settled, implement the full requested outcome, including necessary wiring and validation.
A general instruction to proceed, including switching to Build mode, does not authorize a new material decision.
Do not ask again about decisions already settled unless new information materially changes their tradeoffs.

## Explicit delegation

The user may explicitly delegate decisions with instructions such as "take decisions yourself".
Unless the user specifies a different scope, this permission applies only to the current task.
Within that scope, make reasonable decisions and summarize consequential choices in the final report.
Return to the default review requirement for the next task.

# Implementation Scope and Complexity

Prefer the most straightforward implementation for the current task if it fits architecture of the project.
Smaller implementations are easier to review, maintain, and integrate with existing code.

1. Recommend small behavioral compromises when avoiding them requires substantially more complexity.
1. Some small hacks, workarounds or wiring are acceptable
   when they are clearly isolated and do not hurt the overall architecture.

Basically when choosing this path, you should clearly answer these questions:

- Does it introduce hacks/wiring/workarounds hurting overall architecture?
  Especially pay attention to the wiring part.
  I do not like when implementing a feature requires several layers of this feature-specific wiring in the codebase.
  Such case usually requires proper design phase with generalized solution.
- Do behavioral compromises are too large to be acceptable for the task?

## Typical examples of straightforward implementations

- For existing code, first consider changing configuration, adding a parameter, or using an existing extension point.
- For new code, start with a direct implementation for the current inputs and callers.
- Implementation retaining an existing upstream limitation.

## Let simple utilities fail naturally

For internal utilities and configuration glue, prefer exceptions or panics when an operation cannot succeed.
Ask about failure behavior only when it meets the same threshold for review as any other decision.
Use the caller's established preconditions and the underlying API's error behavior.

# Implementation Planning and Commit History

Clear, straightforward Git history is a primary deliverable, alongside clear code.
Apply this workflow proactively, without waiting for the user to request decomposition or commits.
The simplicity rules above apply to every stage.

## Plan the commit sequence first

Before presenting a nontrivial implementation plan or editing code, inspect the existing implementation
and consider the following stages in order.
The initial plan must identify the applicable stages and intended commit boundaries.

1. Structural refactoring.

   Move, rename, or reorganize existing code without changing functionality or behavior.
   Put necessary formatting and indentation changes here.
   Keep this mechanical and easy to verify for equivalence.

   Commit this separately before introducing supporting functionality or the feature.
   Purely mechanical changes are not limited by size.

1. Supporting functionality.

   Add or adapt the small helpers, parameters, or extension points needed by the feature.
   Adopt them in existing code where appropriate before introducing the feature itself.
   Add tests, logging, or other supporting work only where independently justified.

   Keep this separate from structural cleanup and actual feature behavior.
   This stage may contain several commits, each coherent and independently verifiable.

1. Feature implementation.

   Implement the requested behavior on top of the prepared structure.
   Prefer a small, focused commit with mostly additions.
   Roughly 250 added lines is a useful signal to consider further decomposition, not a hard limit.

   For larger features, implement a straightforward base first.
   Add further capabilities in separate commits.

1. Integration.

   Apply or enable the feature in existing callers and configurations.
   Keep this separate from implementing the feature when there is a meaningful integration step.

Each applicable stage must form a separate commit or coherent sequence of commits.
Skip stages that have no useful work.
Do not invent abstractions, introduce unnecessary helpers, or split a trivial change merely to fill these stages.

## Apply the decomposition recursively

Whenever a stage itself mixes preparation, implementation, and integration, apply the same sequence within it.
Supporting functionality at one level may be a feature requiring its own preparation at the next level.

Revisit the decomposition when implementation reveals a missed dependency or an incorrect earlier decision.
Do not wait until the end of the task or until the user asks to organize the history.

## Commit completed work

This is a standing explicit request to create commits for completed implementation work,
unless the user requests otherwise or the active mode forbids modifications.

Create commits at the planned boundaries.
Keep intermediate commits usable and each patch focused on one responsibility.
Stage only changes belonging to the task and follow the commit-message rules below.

Run checks appropriate to each stage.
Complete repository-specific validation before finishing the series.

## Maintain a coherent history

You MUST actively maintain a coherent commit sequence for work created during the current session and task.
Rewriting those commits is explicitly authorized and expected; do not ask for additional permission.

Fixes, missed changes, and minor improvements to work already committed during this session
MUST normally be incorporated into the relevant existing commit rather than appended as separate commits.
Amend or squash the correction into that commit and replay subsequent eligible commits as needed.
Create a separate commit when the change represents distinct functionality or an independently meaningful step.
Temporary fixup commits are allowed, but MUST be folded into their target commits before the final report.

User-requested corrections, simplifications, and refinements of the active task normally belong in its existing commits.
Behavior changes may be folded into existing commits or recorded in new commits.
When unsure which is appropriate, explicitly ask the user for clarification before committing.

Do not create backup branches during the session.
Immediately before the first history rewrite, record the full HEAD commit hash in the session context.
Keep this original hash unchanged across all subsequent rewrites.
Appending commits does not count as rewriting history and does not trigger this requirement.
If history was rewritten, include exactly this one original hash in the final report,
labelled "HEAD before the first rewrite".
Do not report intermediate pre-rewrite hashes.
Preserve any uncommitted work throughout rewriting.

Do not rewrite commits that predate the current session or belong to another task, unless the user explicitly allowed it.
Review the resulting commit sequence and final diff, and rerun affected checks after rewriting.

Pushing, including force-pushing rewritten history, requires an explicit user request.

# Task Progress

Use a structured todo tool when it is available.
When it is unavailable, track multi-step work and completion in concise prose updates.

# Screenshots

Resolve screenshot references under `~/Downloads/screenshots`.
This directory contains all screenshots containing date in their names (and sorting by date allows to get recent ones).
As well as special ring of `latest.png` and `latest-N.png` (N=1..5) for the most recent screenshots.
The user may call screenshots "screens" and omit the directory and `.png` extension.
When opening latest screenshots, prefer `latest[-N].png` over those with a date.
If user refers to "screen" without additional context, assume they mean the most recent screenshot.

# Code Formatting

In responses intended for the OpenCode terminal UI, write equations in readable Unicode or plain text rather than LaTeX math
delimiters (`$...$`, `$$...$$`, `\\(...\\)`, or `\\[...\\]`). Use ASCII when a Unicode expression would be unclear.
When the user requests LaTeX source, or when editing a LaTeX file, preserve the requested syntax, but wrap it with TEXT backticks (\`\`\`text).

For `bash` snippets (in terminal UI responses) do not break lines with backslashes up to 180 chars.

# Comment & Markdown Style Guidelines

These rules apply to comments in all source files (Python, Lua, Nix, shell, etc.) as well as to prose text in
Markdown files.

## Rule 1: Comment only what the code cannot say

Preferably do not comment new code at all.
Add a comment only in the exceptional case where it is not obvious from the code why something is built the way it is.
Never document external tools: whoever wonders what a tool does will look it up
and get a better answer than any paraphrase kept in this repo.

Prefer comments that are short, inlined and precise.
Multiline comments placed above the code are acceptable,
but only when they describe actual specifics of this project and its unobvious quirks.

**Bad** — explains `nix-direnv` itself, which is what its own documentation is for:

```diff
+    # Caches `nix develop` environments in `.direnv` and keeps them alive with GC roots,
+    # so entering a project directory does not re-evaluate the flake.
+    nix-direnv.enable = true;
```

**Good:**

```diff
+    nix-direnv.enable = true;
```

**Bad** — an obscure change with no comment at all, which leaves room for an accidental revert
and for re-discovering the problem it fixes:

```diff
-        Linter(["statix", "check", repo_path]),
+        Linter(["statix", "check"]),
```

**Bad** — better, but too wordy, and it breaks up the structure of the surrounding code:

```diff
-        Linter(["statix", "check", repo_path]),
+        # `statix` drops its `.gitignore` filtering when given an absolute path,
+        # so it is left with its default target, the current directory.
+        Linter(["statix", "check"]),
```

**Good:**

```diff
-        Linter(["statix", "check", repo_path]),
+        Linter(["statix", "check"]),  # NOTE: `statix` respects `.gitignore` only with no or relative path.
```

## Rule 2: Comments are prose

Comments and Markdown prose should be treated as continuous text formatted as paragraphs, with proper punctuation
and capitalization. Even a single-sentence comment must start with a capital letter and end with punctuation
(`.`, `!`, or `?`).

**Exceptions:**

- If the comment starts with a backtick-quoted code reference, the capitalization follows the identifier's own casing.
- If the last word of a comment is a URL, do not append a trailing dot — URL pickers may misparse it.
  Start a new line for the next sentence instead.

**Good:**

```lua
-- By default, only LazyVim plugins will be lazy-loaded. Your custom plugins will load during startup.
-- If you know what you're doing, you can set this to `true` to have all your custom plugins lazy-loaded by default.
lazy = true,
version = false, -- Always use the latest git commit.
```

```lua
enabled = true,
-- `bullet = true` and `right_pad = 2` makes line same width rendered and unrendered.
bullet = true,
right_pad = 2,
```

```lua
clangd = {
  -- See https://www.lazyvim.org/extras/lang/clangd
  cmd = {
```

**Bad:**

```lua
-- Do not add "v" mode: it might conflict with other keymaps   ← missing dot
mode = { "i", "n", "t" },
```

```lua
{ "folke/tokyonight.nvim", opts = { style = "night" } }, -- moon, storm, night, day   ← not a sentence
```

## Rule 3: Line length ≤ 120 characters

No comment line may exceed 120 characters. When a sentence does not fit, split it at a meaningful boundary —
after a comma, or before a conjunction such as "and", "or", "which". A sentence that fits within 120 chars
may still be split across lines.

**Good:**

```lua
-- `LazyVim` defaults for `<leader><space>` find files and `<leader>/` live grep open in a "root" directory.
```

```lua
-- `LazyVim` defaults for `<leader><space>` find files and
-- `<leader>/` live grep open in a "root" directory.
```

```lua
-- For example, in cases with nested projects inside one repo,
-- `lsp` detector correctly recognizes root of each sub-project, whereas I need a root of entire project.
```

**Bad:**

```lua
-- For example, in cases with nested projects inside one repo, `lsp` detector correctly recognizes root of each sub-project, whereas I need a root of entire project.
```

```lua
-- For example, in cases with nested projects inside one repo, `lsp` detector correctly recognizes root of each
-- sub-project, whereas I need a root of entire project.   ← split at a bad boundary
```

## Rule 4: One sentence per line (generally)

Different sentences should generally each start on their own line. Two short sentences may share a line if together
they fit within 120 characters. A sentence must never be split across a line boundary with another sentence mixed in.

**Good:**

```lua
-- `LazyVim` defaults for `<leader><space>` find files and `<leader>/` live grep open in a "root" directory.
-- This `root` directory has a rather complicated algorithm,
-- which defaults to `{ "lsp", { ".git", "lua" }, "cwd" }` and does not work for me well.
-- For example, in cases with nested projects inside one repo,
-- `lsp` detector correctly recognizes root of each sub-project, whereas I need a root of entire project.
```

```lua
-- Setup is very cumbersome. At the end the problem was in a very slow performance.
```

**Bad:**

```lua
-- `LazyVim` defaults for `<leader><space>` find files and
-- `<leader>/` live grep open in a "root" directory. This `root` directory has a rather complicated algorithm,
-- which defaults to `{ "lsp", { ".git", "lua" }, "cwd" }` and does not work for me well. For example,
-- in cases with nested projects inside one repo, `lsp` detector correctly recognizes root of each sub-project,
-- whereas I need a root of entire project.
```

# Commit Message Style

Follow the project's documented commit-message rules and prominent conventions in its existing history.
When no clear convention exists, including in new projects, use `type(scope): summary`.
All remaining rules in this section—including line length, prose, and message structure—apply unless they conflict
with project conventions.

No line in a commit message, including the title and body, may exceed 120 characters.

All Comment & Markdown Style Guidelines above also apply to commit message bodies,
including prose, capitalization, punctuation, and sentence wrapping.
Those prose rules do not apply to titles.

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
