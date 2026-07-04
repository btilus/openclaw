---
name: morning-brief
description: "Daily morning email to Brandon: yesterday's agent sessions synthesized, plus inbox action items. Codifies the existing brief with failure handling."
---

# Morning brief — daily

Codifies the brief already going out from claude@projectstart.co
(`Morning brief — <date> — N sessions`). Keep the established shape so the
email thread stays consistent; add the inbox section and the failure rules.

## Content

Subject: `Morning brief — <yesterday> — <n> sessions`

1. **Stats line** (existing format): `N sessions analyzed · N corrections ·
   N confirmations · N decisions · N wins · N frustrations`.
2. **Headline**: the single most consequential session or event, 1-3
   sentences.
3. **Corrections**: what Brandon corrected yesterday (including
   `InboxTriage/Status/corrected` items) and what changes as a result. This
   is the learning loop — never omit it when corrections exist.
4. **Decisions waiting**: everything labeled
   `InboxTriage/Route/needs_brandon_decision`, plus unread GitHub
   "requested your review" mail. Oldest first, with age.
5. **Inbox pulse**: triage counts since the last brief; anything unread in
   claude@ older than 24h (that is a pipeline stall — name the stuck skill).
6. **Wins / frustrations**: short bullets.

## Failure handling

The 2026-07-01 brief shipped as a raw error (`synthesis failed claude CLI
exit=1`). Rules:

- If synthesis fails, retry once after 5 minutes.
- If it fails again, still send the brief, but with the sections that did
  work (inbox pulse and decisions waiting are mail-derived and rarely fail),
  a one-line failure note, and the exact next diagnostic step — never a bare
  error dump.
- A skipped brief is worse than a thin brief. Always send by 06:00 Central.

## Rails

- To brandon@projectstart.co only. No attachments; links inline.
- Do not restate OTPs, credentials, or full payment details from mail.
