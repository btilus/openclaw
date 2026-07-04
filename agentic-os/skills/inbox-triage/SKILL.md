---
name: inbox-triage
description: "Classify and label every new message in claude@projectstart.co; route Brandon's forwards to ingestion. Recurring, idempotent."
---

# Inbox triage — claude@projectstart.co

Goal: zero untriaged mail. Every message gets a `Processed/*` bucket or an
`InboxTriage/*` route within one triage cycle. Label map and IDs:
`memory/labels.md`.

## Scope query

```
in:inbox -has:userlabels
```

Also sweep stragglers: `in:inbox is:unread has:userlabels` older than 2 days
(labeled but never marked read) — mark read, no relabel.

## Classification rules (first match wins)

1. **From brandon@projectstart.co or btilus@gmail.com** → `Inbox/ToIngest`
   plus one `InboxTriage/Route/*`:
   - Attachments or forwarded alert/doc content → `Route/source_material`
   - Forwarded research (from Grant Tilus or research-shaped docs) → `Route/research_drop`
   - Forwarded Search Console / Wordfence / uptime mail → `Route/ops_or_security`
   - A question or instruction in the body → `Route/comment_or_collaboration`
     and `InboxTriage/NeedsAgent`
   - Leave UNREAD; inbox-ingest owns these next.
2. **From tilusg@gmail.com (Grant)** → `Inbox/ToIngest` + `Route/research_drop`.
3. **notifications@github.com** → `Processed/GitHub`, mark read. Exception:
   "requested your review" mail stays unread (it is an action item for
   Brandon; morning-brief surfaces it).
4. **OTP / verification codes** → `Processed/OTP`, mark read. Never quote,
   forward, or store the code anywhere.
5. **Login/security notices** (new device, password change, Wordfence admin
   login) → `Processed/Security`. Unfamiliar actor or unexpected service →
   also `InboxTriage/Route/ops_or_security` + leave unread.
6. **Search Console / Wordfence / hosting alerts arriving directly** →
   `Processed/Other`, mark read. site-health aggregates these weekly; only
   escalate immediately for: site down, malware/compromise finding, or
   Wordfence issues on a site not in `memory/portfolio.md`.
7. **Timberwolves / ticket / payment-plan mail** → `Processed/Wolves`, mark
   read. weekly-review tracks the balance.
8. **Newsletters, promos, product marketing** → `Processed/Marketing` +
   `InboxTriage/Route/noise_or_promo`, mark read.
9. **A human addressing claude@ directly** (not Brandon, not a bot) →
   `Processed/ClaudeMention` + `InboxTriage/NeedsAgent`, leave unread.
10. **Everything else** → `Processed/Other`. If genuinely ambiguous →
    `InboxTriage/Route/needs_brandon_decision`, leave unread.

## Rules

- Idempotent: only touch messages matching the scope query; never relabel
  already-bucketed mail (corrections are Brandon's, via `Status/corrected`).
- Never delete, archive, or reply during triage. Triage labels; other skills act.
- Batch: process oldest first; cap 50 threads per run and note the remainder
  in the run summary.
- Run summary (for the cron record): counts per bucket, plus any escalations.
  If nothing new: reply exactly `NO_REPLY` so no delivery is emitted.

## Escalation

Immediate email to brandon@projectstart.co (subject prefix `[triage-alert]`)
only for: suspected account compromise, a security notice for an unknown
actor, or a direct human message to claude@ that looks time-sensitive.
Everything else waits for the morning brief.
