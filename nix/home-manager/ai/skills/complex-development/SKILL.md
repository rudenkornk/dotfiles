---
name: complex-development
description: >-
  Plan the commit sequence before proposing or implementing changes that require architectural design,
  have independently reviewable stages, or would be difficult to review as a single patch.
---

# Complex Development

## Plan the commit sequence

For architectural changes, first identify which components should own the behavior and how they should interact.
Check the proposed interfaces against actual callers.

Consider the following stages in order, applying the solution design principles at each stage.
In the initial plan, identify the applicable stages, intended commit boundaries, and how to verify each step.

1. Structural refactoring.

   Move, rename, or reorganize existing code without changing behavior.
   Put necessary formatting and indentation changes here.
   Keep this mechanical and easy to verify for equivalence.
   Purely mechanical changes are not limited by size.

1. Supporting functionality.

   Add or adapt the small helpers, parameters, or extension points needed by the feature.
   Adopt them in existing code where appropriate before introducing the feature itself.
   Add tests, logging, or other supporting work only where independently justified.

1. Feature implementation.

   Implement the requested behavior on top of the prepared structure.
   Prefer a small, focused commit with mostly additions.
   Roughly 250 added lines is a useful signal to consider further decomposition, not a hard limit.

   For larger features, implement a straightforward base first.
   Add further capabilities in separate commits.

1. Integration.

   Apply or enable the feature in existing callers and configurations.

Give each applicable stage its own commit or coherent sequence of independently verifiable commits.
Skip stages that have no useful work.
Do not invent abstractions, introduce unnecessary helpers, or split a trivial change merely to fill these stages.

## Apply the decomposition recursively

Whenever a stage itself mixes preparation, implementation, and integration, apply the same sequence within it.
Supporting functionality at one level may be a feature requiring its own preparation at the next level.

Revisit the decomposition when implementation reveals a missed dependency or an incorrect earlier decision.
Do not wait until the end of the task or until the user asks to organize the history.
