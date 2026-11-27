# Feature Specification: Share an article

**Feature Branch**: `001-share-article`

**Created**: 2026-11-27

**Status**: Clarified

**Input**: User description: "Share an article: a team member can share a link to an article with a title and an optional note, so the rest of the team can see it in a shared list. Each shared article records who shared it and when. Duplicate links are detected. Members can see the list of shared articles, newest first."

## Clarifications

### Session 2026-11-27

- Q: How is a member identified while there are no user accounts? → A: A fixed team list maintained by an
  administrator; each member has a name and a personal secret key sent with every request (FR-005).
- Q: What happens when a duplicate link is shared? → A: The share is rejected and the existing article is
  shown, including who shared it and when (FR-007).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Share an article link (Priority: P1)

A team member finds an article worth reading and shares it with the team by giving its link, a title and,
optionally, a short note on why it is worth reading. The article is saved with who shared it and when.

**Why this priority**: Without sharing there is nothing to read or list; this is the core of the product.

**Independent Test**: Share an article and confirm it is stored with the given link, title, note, the
sharer and the time of sharing.

**Acceptance Scenarios**:

1. **Given** a member, **When** they share a valid link with a title and a note, **Then** the article is
   saved with that link, title, note, the member as sharer, and the current time, and the member gets the
   saved article back.
2. **Given** a member, **When** they share a valid link with a title and no note, **Then** the article is
   saved without a note.
3. **Given** a member, **When** they share with the link, the title or both missing, **Then** nothing is
   saved and they are told every missing or invalid field.
4. **Given** a member, **When** they share something that is not a web link (for example `hello` or
   `ftp://x`), **Then** nothing is saved and they are told the link is not valid.
5. **Given** a member, **When** they share a title over 200 characters, a note over 1,000 characters or a
   link over 2,000 characters, **Then** nothing is saved and they are told which field is too long.
6. **Given** a member, **When** they share a link, title and note with spaces around them, **Then** the
   spaces are removed before saving; a title of only spaces counts as missing and a note of only spaces is
   saved as no note.
7. **Given** a request with no key or an unknown key, **When** it tries to share or list articles,
   **Then** it is refused, nothing is saved and no articles are shown.

---

### User Story 2 - See what the team has shared (Priority: P2)

A team member opens the shared list to see what colleagues have shared, newest first, with title, link,
note, who shared it and when.

**Why this priority**: Sharing only pays off when others can see it; it depends on Story 1 having data.

**Independent Test**: With a few articles shared at different times, request the list and confirm the
order and the fields shown.

**Acceptance Scenarios**:

1. **Given** three shared articles, **When** a member views the list, **Then** all three appear, the most
   recently shared first, each with title, link, note (if any), sharer and time shared.
2. **Given** no shared articles, **When** a member views the list, **Then** they see an empty list, not an
   error.
3. **Given** shared articles, **When** the service restarts, **Then** the list is unchanged.
4. **Given** two articles shared within the same second, **When** a member views the list, **Then** the
   one saved later appears first.

---

### User Story 3 - Avoid sharing the same article twice (Priority: P3)

When a member shares a link that was already shared, they learn that it is already in the list and who
shared it, instead of creating a second entry.

**Why this priority**: Duplicates clutter the list, but the product still works without this check.

**Independent Test**: Share a link, share the same link again, and confirm only one entry exists and the
second sharer is told about the existing one.

**Acceptance Scenarios**:

1. **Given** an article with link L was shared, **When** any member shares L again, **Then** no new entry
   is created and the member is shown the existing article, including who shared it and when.
2. **Given** an article with link `https://example.com/post`, **When** a member shares
   `https://Example.com/post/` (different letter case in the domain or a trailing slash), **Then** it is
   treated as the same link.
3. **Given** no article with link M exists, **When** two members share link M at the
   same moment, **Then** exactly one entry for M exists and the other member is told it is a duplicate.
4. **Given** an article with link `https://example.com/post`, **When** a member shares
   `https://example.com/post?utm_source=x`, **Then** it is treated as a different link.

### Edge Cases

Each edge case below is also an acceptance scenario above, so it gets a test.

- Over-long input (Story 1, scenario 5). Lengths are measured after trimming, in user-visible characters
  (an emoji counts as one).
- Surrounding spaces and blank fields (Story 1, scenario 6).
- Tracking parameters make links different in this version (Story 3, scenario 4).
- Simultaneous shares of the same new link (Story 3, scenario 3).
- Equal share times are ordered by which was saved later (Story 2, scenario 4).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Members MUST be able to share an article by providing a link and a title, and optionally a note.
- **FR-002**: The system MUST accept only absolute `http` or `https` links.
- **FR-002a**: The system MUST reject input whose fields have the wrong type (for example a number as
  title) or that contains fields other than link, title and note, naming each offending field.
- **FR-003**: The system MUST reject a title that is missing, blank or longer than 200 characters, a note
  longer than 1,000 characters, and a link longer than 2,000 characters, naming every failing field.
- **FR-004**: The system MUST record, for each shared article, the member who shared it and the date and
  time it was shared.
- **FR-005**: The system MUST identify the member making each request by a personal secret key. Members
  come from a fixed team list maintained by an administrator, each member with a name and a key. Requests
  without a key, or with an unknown key, MUST be refused and nothing is saved or shown.
- **FR-006**: The system MUST detect when a shared link matches an already shared link. Two links match
  when they are equal after: lower-casing the scheme and domain, removing a default port (`:80` for http,
  `:443` for https), removing a single trailing slash on the path, and removing a `#fragment`. The path and query
  keep their letter case, and `www.` is not removed.
- **FR-007**: When a duplicate is detected, the system MUST reject the share, create no new entry, and
  show the existing article including who shared it and when.
- **FR-008**: Members MUST be able to list all shared articles, most recently shared first (ties: the one
  saved later first), showing title, link, note, sharer and time shared.
- **FR-009**: Shared articles MUST still be listed after the service restarts.

### Key Entities *(include if feature involves data)*

- **Article**: a shared link with its title, optional note, the member who shared it and when. The link,
  after normalisation, is unique.
- **Member**: a person on the team list who can share and view articles; has a display name and a
  personal secret key (FR-005).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Sharing an article takes one request with at most three inputs (link, title, note).
- **SC-002**: A newly shared article is visible to every member the next time they view the list, with no
  manual step.
- **SC-003**: In a list of 500 articles, no link appears twice.
- **SC-004**: With 500 shared articles, the full list is returned in under 1 second on a developer laptop.

## Assumptions

- One team uses the service; there is no separation between teams in this version.
- Managing the team list (adding or removing members, rotating keys) is an administrator task done
  outside the product in this version; there is no self sign-up.
- Every member can see every shared article; there are no private articles.
- Editing and deleting shared articles are out of scope here and will get their own spec.
- Marking articles as read, tags and search are out of scope (see `docs/product/vision.md`).
- The list returns all articles; paging is unnecessary below roughly 500 articles.
- The service does not fetch the linked page; the member supplies the title.
- If a member is later removed from the team list, their articles stay and show the member's id with
  the name "Former member".
