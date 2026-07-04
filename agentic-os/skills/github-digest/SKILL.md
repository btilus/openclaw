---
name: github-digest
description: "Weekly digest of repository activity built from GitHub notification mail in claude@projectstart.co."
---

# GitHub digest — weekly repo activity

Summarize the week's development flow from `Processed/GitHub` mail so Brandon
gets one narrative instead of 50 notifications. Repo registry and mail
conventions: `memory/repos.md`.

## Gather

```
label:Processed/GitHub newer_than:8d
```

Group by repo, then by PR/issue number (thread subjects carry
`[owner/repo] Title (PR #N)`).

## Synthesize per repo

- **Merged**: PR number, title, one-line intent. Preserve "Requirement
  Linkage" R-numbers when the PR body used them.
- **Open / in flight**: PRs with pushes or comments but no merge mail.
- **Blocked on Brandon**: unread "requested your review" notifications —
  these lead the digest.
- **Churn signals**: PRs with 3+ push rounds before merge, reverts, or
  reopened threads — worth a look at why.

## Report

Email brandon@projectstart.co, subject `GitHub week — <monday-date>`:

1. Numbers line: N merged / N open / N awaiting your review.
2. Awaiting-review list first (action items).
3. Per-repo merged list, grouped thematically when PRs cluster (e.g. "report
   cycle/timezone fixes: #439, #443, #444, #446").
4. One-paragraph narrative: what the week's work amounted to.

If the week had zero GitHub mail: reply exactly `NO_REPLY`.

## Rails

- Mail-derived only: do not call GitHub APIs or post comments from this
  skill. If mail is ambiguous (e.g. a push with no merge/close), report it as
  "in flight" rather than guessing the outcome.
