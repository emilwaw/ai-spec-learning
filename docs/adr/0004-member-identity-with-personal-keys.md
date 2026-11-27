---
status: proposed
date: 2026-11-27
deciders: EM
---
# ADR-0004: Identify members with personal keys from a team file

## Context and problem statement
Spec 001 (specs/001-share-article/spec.md, FR-005) needs to know which member shares an article, and the
team chose a fixed team list with a personal secret key per member (clarification of 2026-11-27). We need
to decide how keys are stored, sent and checked, without building user accounts.

## Decision drivers
- Reliable "who shared it" with minimal setup.
- No secrets in the repository.
- Easy to replace with real sign-in later.

## Considered options
1. Team file outside the repository (path in `TEAM_FILE`), each member with id, name and the SHA-256 hash
   of their key; clients send `Authorization: Bearer <key>`
2. Same, but plain-text keys in the file
3. Keys in environment variables, one per member
4. Real sign-in with an identity provider (out of scope for spec 001)

## Decision outcome
Chosen: option 1. Hashing means a leaked team file does not reveal keys; the file is small and edited by
an administrator; the standard bearer header keeps clients simple. Identification sits behind one function
(`identifyMember(authorizationHeader, team)`), so option 4 can replace it later without touching routes.

### Consequences
- Good: no accounts, no database table for members, no secrets in git (`config/team.example.json` only).
- Bad: adding a member or rotating a key means editing the file and restarting; keys are only as safe as
  the transport, so any non-local deployment needs HTTPS.

## Confirmation
Tests cover missing, unknown and valid keys (spec 001, Story 1 scenario 7). Revisit before more than one
team uses the service.
