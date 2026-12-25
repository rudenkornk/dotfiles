## Reach agreement

Discuss the problem before presenting a specification.
Start with the intended outcome and the most important design decision.
Keep each turn focused on what the user needs to decide next.
Investigate first. Group related questions and ask only about choices that affect the result or its maintenance.
Explain each problem in plain language, compare practical alternatives, and recommend one with reasons.
Resolve routine details using project conventions.

Carry settled decisions forward. Revisit them when the user asks or new evidence changes the tradeoffs.
When discussing a revision, show only the relevant part rather than repeating the entire document.

## Explore the high-level design

When an algorithm or interaction matters to the design, sketch it with the user.
Use diagrams to show responsibilities, data flow, and component boundaries.
Start with ASCII and use Mermaid for more complex interactions.
Use type-hinted Python sketches for APIs and pseudocode for major operations, branching, and failure handling.
Focus on the choices that affect behavior or architecture. Leave routine implementation details open.

## Write the specification

Once the design is settled, write a high-level, self-contained Markdown document for a human reader.
Aim for one or two A4 pages, less for simple tasks. Include only what applies, without empty sections or boilerplate.
Use concrete, verifiable language. Distinguish mandatory constraints from optional guidance.

- **Objective and scope.** Describe the problem, intended outcome, and any boundaries needed to avoid scope creep.
- **Observable results.** Identify the consumer, whether a person, application, library caller, or another component.
  Specify the relevant CLI, API, UI, configuration, or data format from that consumer's perspective.
  Describe behavior, defaults, edge cases, and failures.
  Include performance and resource constraints where they matter, with measurable targets when established.
- **High-level design.** Include the agreed diagrams and pseudocode outlines where relevant.
  Identify the decisions and invariants they express, and distinguish them from illustrative details.
- **Internal constraints.** Specify the agreed technology stack where the project does not already settle it.
  Include internal interfaces and responsibility boundaries when requested by the user.
  Identify applicable formatters, linters, type checkers, and other static analyzers.
  Require strict compliance without weakening, bypassing, or suppressing checks to make the change pass.

Avoid prescribing code structure or implementation steps unless explicitly agreed.
Keep rationale only where it explains a non-obvious constraint.
Exclude discussion history, rejected alternatives, reviewer feedback, and workflow instructions from the document.
