---
status: proposed
date: 2026-11-27
deciders: EM
---
# ADR-0001: Record architecture decisions

## Context and problem statement
Humans and AI agents both make design choices in this project. Without a record, the reasons get lost
and agents re-open settled questions.

## Decision drivers
- Decisions must be findable by people and by agents.
- Low ceremony, plain Markdown, reviewed like code.

## Considered options
1. MADR files in `docs/adr/`, numbered, reviewed in pull requests
2. Decisions in a wiki
3. No formal record (commit messages and PR descriptions only)

## Decision outcome
Chosen: option 1, because it lives next to the code, agents read it, and PR review gives the approval step.

### Consequences
- Good: one place for decisions; history in git; agents can check plans against accepted ADRs.
- Bad: small extra step per decision.

## Confirmation
A hook blocks edits to accepted ADRs; `plan.md` files link the ADRs they depend on.
