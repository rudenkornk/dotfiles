---
name: architect
description: Investigate a proposed change, resolve design choices with the user, and draft a specification in chat.
disable-model-invocation: true
---

# Architect

Work on the design only. Do not edit files, commit changes, or implement the task.
Read `references/principles.md` and `references/specification.md` from this skill directory before starting.

Use the user's request and the decisions already made in this conversation as the starting point.
Investigate the repository before asking questions.
Start with a short discussion of the problem and your recommended approach, even if the request seems clear.
Give the user a chance to respond before drafting the specification.
Use the question tool when available to resolve consequential choices.

Once the discussion is settled, present the consolidated specification in chat.
If the user reopens a topic, discuss just that issue and show the affected changes.
Return to the full specification only when the changes are settled or the user requests it.
For a proposed amendment, explain what would change for consumers and why the existing requirements are insufficient.
Keep that discussion outside the specification.
