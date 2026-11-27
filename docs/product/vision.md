# Product vision: Readlist

<!-- Example product chosen to practise spec-driven development. Replace with your own. -->

**For** small teams who keep sharing "you should read this" links in chat, **Readlist** is a tiny web API
that collects those links in one place and tracks who has read what. Unlike a chat channel, nothing gets
lost in scrollback and everyone can see what is still unread.

## Success in 6 months
- A team of 5 shares and reads at least 20 articles a month through it.
- Every feature was built through the spec, plan, tasks flow with all three gates.

## First features (candidates for specs)
1. Share an article link with a title and an optional note
2. Mark an article as read and see who has read it
3. List unread articles for me
4. Tag articles and filter by tag

## Glossary

| Term | Meaning |
| --- | --- |
| Article | A shared link with title, optional note, who shared it and when |
| Member | A person in the team who can share and read articles |
| Read mark | A record that a member has read an article |
