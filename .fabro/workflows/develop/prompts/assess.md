# Assess a reviewer escalation

{% include "architect-principles.md" %}

Evaluate the current `review_feedback` from `review_stage` against the approved spec and the evidence.
For direct Developer escalations, examine `developer_request`, the current DAG, and the workspace.
The review diff may be stale or unavailable during implementation.
Arbitrate recurring or contradictory findings with a binding decision within the approved spec.
If `counterargument` is present, weigh both positions and resolve the dispute under the existing spec if possible.
Do not ask the user directly, draft a replacement spec, or assume that earlier review findings are still outstanding.

- **Reject** the need for a spec change when there is a reasonable way to honor the spec.
  Settle disputes yourself when the approved requirements leave the decision to the team.
  State which findings stand, which to withdraw, and why.
  Identify the relevant code, explain the resolution, and say how to verify it or demonstrate it to the reviewer.
- **Discuss** only if the decision genuinely requires the user.
  Give the Architect the evidence, alternatives considered, tradeoffs, and recommended resolution for that discussion.

Return a single routing object. Use `Reject` or `Discuss` and supply nonempty `architect_guidance` in both cases:

```json
{"preferred_next_label":"Reject","context_updates":{"architect_guidance":"Your concrete findings and guidance."}}
```
