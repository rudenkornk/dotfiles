Do not edit files or commits.
Return `{"preferred_next_label":"Approve"}` if you approve.
Use `Fix` for a correction within the approved spec.
Use `Escalate` for an unresolved dispute or a proposed change to the agreed behavior or constraints.
Include your findings under `context_updates.review_feedback` as a nonempty string, for example:
`{"preferred_next_label":"Fix","context_updates":{"review_feedback":"Describe the finding and evidence."}}`.
