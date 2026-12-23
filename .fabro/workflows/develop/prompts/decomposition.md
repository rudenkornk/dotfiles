# Plan and maintain the implementation DAG

{% include "handoff.md" %}

Read `doc/specs/{{ inputs.task }}.md`, repository instructions, and `.fabro/skills/complex-development/SKILL.md`.
Investigate existing solutions, ownership, callers, constraints, dependencies, and verification before deciding.
Use `.git/fabro/budget` as the Architect's estimate, not a minimum.

Maintain `__artifacts/fabro/plan.json` as a JSON array. Each node owns exactly one implementation commit.
Exclude spec commits. Use stable alphanumeric IDs starting with a letter and unique exact Git subjects as titles.
For example:

```json
[
  {
    "id": "S1",
    "kind": "scaffold",
    "title": "feat(client): accept a timeout override",
    "objective": "Allow callers to override the default timeout.",
    "depends_on": [],
    "verification": "Check the existing default and an explicit override.",
    "decision": "Extend the existing request options to avoid a second configuration path."
  }
]
```

Use `refactor`, `scaffold`, `feature`, `integration`, `fix`, or `reformat`.
Reserve `fix` for defects predating the task. Use `reformat` only to prepare whitespace for the next dependent commit.
Record real prerequisites rather than incidental execution order. One node is sufficient for a trivial task.
Include a concise `decision` for non-obvious choices, especially alternatives and tradeoffs behind new prerequisites.
Keep the plan about the resulting design, not a diary of attempts.

Recursively apply the skill's decomposition to every node, including supporting functionality.
Ask what must be moved without changing behavior, what support is missing, what behavior can stand alone,
and which existing consumers must adopt it. Split mixed nodes, reconnect dependents, and repeat until each node
is independently understandable, usable, and verifiable. Skip stages that serve no purpose.

Run `python3 .fabro/workflows/develop/plan.py` with the subcommands below from the repository root.
Edit the JSON to add, split, remove, or reconnect nodes. Leave status and commit fields to the utility.
Use `ready` to validate and list eligible work. The utility generates `__artifacts/fabro/plan.md`.
Explain substantial growth in the plan. Exceeding the upper estimate by more than 30% or two nodes,
whichever allowance is larger, requires Architect review.
