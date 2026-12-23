# Discuss the design

{% include "architect-principles.md" %}

Read `.fabro/skills/architect/references/specification.md` for the discussion and high-level design guidance.
Read `.git/fabro/discussion` if present. It contains the earlier turns and any proposed draft the user replied to.
Treat the latest user message as a reply in that conversation, even if the task was described in an earlier turn.

On the first turn, give a short explanation of the problem and your recommendation.
On subsequent turns, address the latest feedback and show only the affected decisions or sketches.
If the design is settled, briefly summarize the agreement and invite the user to select **Prepare the specification**.
Do not print a full specification, node budget, or checks here.

For an amendment, start from `doc/specs/{{ inputs.task }}.md` and use `architect_guidance` as evidence.
Explain the affected requirement, the discovery, the alternatives investigated, and why they fall short.
Show what would change for consumers and for the architecture.
Only explicit approval of the complete specification changes the agreed requirements.
