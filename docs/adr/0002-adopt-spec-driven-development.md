---
status: proposed
date: 2026-11-27
deciders: EM
---
# ADR-0002: Adopt spec-driven development with Spec Kit and Claude Code

## Context and problem statement
Most code will be written with AI coding agents and several people will collaborate on what to build.
We need a shared, reviewable source of intent that agents follow.

## Decision drivers
- Human review of intent before code.
- Agent-agnostic, plain-text artifacts in the repository.
- Discipline during implementation: tests first, small steps.

## Considered options
1. GitHub Spec Kit for specs, plans and tasks + Claude Code with the Superpowers plugin
2. BMAD Method (persona agents producing PRD and architecture documents)
3. Kiro IDE specs
4. Ad-hoc prompting without specs

## Decision outcome
Chosen: option 1. Spec Kit is open source, works with many agents, and keeps everything as Markdown in
`specs/`. Superpowers adds tests-first execution and code review. BMAD can be added later for heavier
product discovery; Kiro would tie us to one IDE.

### Consequences
- Good: three human gates (spec, plan, code); specs stay in the repo and are updated with behaviour.
- Bad: more Markdown to review; process must be sized to the change (see the constitution).

## Confirmation
Every feature PR links a merged `spec.md`; a retro after the first feature trims the process.
