---
name: new-adr
description: Use when a decision is costly to reverse or spans features (datastore, auth, framework, API style, hosting), or when asked to record a decision. Creates a numbered MADR file in docs/adr/.
---
1. List docs/adr/ and take the next number (4 digits, zero-padded, after the highest existing one).
2. Copy docs/adr/0000-template.md to docs/adr/NNNN-kebab-case-title.md.
3. Fill "Context and problem statement" from the spec or plan that triggered it, and link that file by path.
4. List at least two real options with honest good and bad points. Never invent data, numbers or benchmarks;
   mark unknowns as open questions.
5. Set `status: proposed` and today's date. Never set `accepted` yourself: humans accept in PR review.
6. If it supersedes an ADR, link the old one from the new one. A hook blocks edits to accepted ADRs, so ask
   the human to change the old ADR's status line to `superseded by ADR-NNNN` in the same PR.
7. Add a link to the new ADR in the plan.md that triggered it.
8. Suggest the PR title `adr(NNNN): <title>`.
