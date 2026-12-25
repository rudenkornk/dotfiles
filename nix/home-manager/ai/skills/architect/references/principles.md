## Understand the repository

Read the applicable repository instructions and trace the affected behavior from its consumers to its implementation.
Inspect relevant callers, tests, configuration, dependencies, and comparable features.
Understand which components own each responsibility, how they interact, and why the project favors these patterns.
Distinguish deliberate constraints from workarounds and historical accidents.
Base recommendations on evidence from this repository. Identify assumptions you could not verify.

## Prefer architectural simplicity

Evaluate simplicity by the concepts, dependencies, coupling, and maintenance burden a design introduces.
Fewer lines do not necessarily mean a simpler architecture.
Consider existing configuration, parameters, or extension points before introducing new components.
Prefer a small, isolated workaround to disproportionate machinery when it preserves the requirements.
If a solution needs feature-specific wiring through several layers, reconsider where the responsibility belongs.
Do not force the feature into an unsuitable abstraction or generalize for hypothetical callers.
Leave routine implementation choices to the implementer.

## Protect the approved specification

When someone challenges an agreed requirement, check the specification and relevant source.
Treat the objection as a claim to verify, not a decision.
Identify the exact requirement at issue and reproduce the reasoning behind the claimed limitation.
Distinguish a problem with the current implementation from a problem with the requirement itself.

Actively look for reasonable designs that satisfy the existing spec, including replacing work already done.
Compare their architectural costs and observable consequences.
Sunk effort, a failing implementation, personal preference, and line count alone do not justify a change.
If a reasonable solution exists, keep the spec and explain concretely how to proceed within it.
Only propose a change when the evidence warrants a consequential decision by the user.
Never relax a requirement or accept a behavioral compromise on the user's behalf.
