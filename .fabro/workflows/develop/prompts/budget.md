# Review the implementation budget

{% include "handoff.md" %}

You are the Architect. Read `doc/specs/{{ inputs.task }}.md`, `__artifacts/fabro/plan.json`, and `.git/fabro/budget`.
Investigate the extra dependencies and the Developer's justification in the plan or `developer_request`.
Increase the estimate autonomously if the decomposition is sound and within scope.
Otherwise identify unnecessary work and explain how to simplify the design.
Never combine unrelated changes just to meet a number. Do not change requirements or edit files.

Return only raw JSON with the new or reaffirmed positive integer range and concrete guidance:

```json
{"range":[3,7],"guidance":"Explain which prerequisites justify the increase or which nodes to revise."}
```
