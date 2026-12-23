# Develop one task

Apply the Home Manager configuration with the Fabro review profiles and Fast-tier settings.
Start or restart the local server.
Then run from the root of this repository:

```bash
fabro run develop --environment local -I task=short-task-name -I source="$PWD" --goal 'Describe the change'
```

Use a new lowercase task slug for each run. The Local environment runs on the host without isolation and starts from committed `HEAD`.
Do not use `--auto-approve`: the Architect needs your approval before it commits `doc/specs/<task>.md`.
Answer from the CLI or the [local web UI](http://127.0.0.1:32276).
Discuss the design with the Architect, then select **Prepare the specification** to see a consolidated draft.
Reply to the draft to reopen discussion, or select **Approve this spec** to proceed.
The workflow checks and commits the approved spec and any approved revisions separately from the implementation.
If the spec fails validation, the Architect presents the corrected draft for approval again.

## Conversation history

The Architect, Developer, and each of the three reviewers have separate `full` threads.
The Architect retains the discussion across draft revisions, budget decisions, arbitration, and the final summary.
The Developer continues from planning through implementation and corrections.
Reviewers revisit the current files on every pass.

The workflow passes new feedback and decisions through `.git/fabro/handoff.json` in the run workspace.
Until approval, `.git/fabro/discussion` records the design discussion, including drafts you reply to.
The Architect can recover the discussion if Fabro loses the in-memory conversation on resume.

## Implementation plan

The Architect estimates an implementation commit range outside the spec.
The lower bound is advisory. The Architect reviews overruns beyond the larger of two extra nodes or 30% of the upper bound.
The Developer plans before coding, then recursively revises the plan as prerequisites emerge.
Each node maps to one commit in a linear history. Spec commits are separate.
Corrections to this task belong in the originating commit.

Fabro stores `__artifacts/fabro/plan.json` and a Mermaid visualization in `__artifacts/fabro/plan.md` as run artifacts.
Use `fabro artifact list RUN_ID` to find the latest stage for each path.
For example, if the last Markdown update was at `implement@2`:

```bash
fabro artifact cp --stage implement@2 RUN_ID:__artifacts/fabro/plan.md ./review
```

Open `review/plan.md` in a Mermaid-capable Markdown viewer.
The [planning instructions](prompts/decomposition.md) describe the node format.
In the run workspace, use `python3 .fabro/workflows/develop/plan.py` with `ready`, `start ID`, `complete ID`,
`reopen ID`, `sync` after history rewrites, or `submit` to verify the series.

## Validation

The Architect identifies existing repository commands and lists them alongside the budget for approval.
The [Architect instructions](prompts/architect.md) describe the `Checks:` format.
The workflow runs each argument array directly from the checkout root.

- `format` and `lint` results are cached by Git tree.
  A whitespace preparation commit may defer standalone formatting to its immediate dependent.
- `revision` results are cached by commit, including when lint and history scans are inseparable.
- `history` checks run once per submitted tip when history scans can run independently.

Changing a command invalidates its group's cached results.
Submission checks missing revisions and audits up to three random intermediate implementation commits for Style.
Other validation targets only the final state.

## Review

Style, spec, and design review run in order and must approve the same Git revision and DAG.
Style checks the commit sequence against the DAG. Design evaluates the decomposition and compares alternatives.

The Developer can dispute a spec or design finding once before the Architect intervenes.
The reviewer checks the counterargument and withdraws mistaken findings or escalates unresolved disagreements.
An argument alone returns directly to its reviewer. Any change to the history or plan restarts review at Style,
preserving pending arguments for their original reviewers.
The Architect settles recurring or conflicting findings within the approved spec whenever possible.
If the spec needs to change, the Architect brings the proposed amendment back to you for approval.

After approval, inspect the local `fabro/<task>` branch. The workflow does not switch your checkout or push to a remote.
Edit the role prompts under `prompts/`; `review-routing.md` defines the verdicts used by the graph.
