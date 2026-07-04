---
name: site-health
description: "Weekly SEO/security sweep across the Project Start client-site portfolio from Search Console and Wordfence alert mail."
---

# Site health — weekly portfolio sweep

Aggregate the week's Search Console and Wordfence signals per site and send
Brandon one prioritized report. Site registry: `memory/portfolio.md`.

## Gather

Query the last 8 days (one day of overlap for late mail):

```
{from:sc-noreply@google.com from:wordpress@* subject:Wordfence} newer_than:8d
label:Inbox/ToIngest subject:(indexed OR Wordfence OR "Search Console") newer_than:8d
```

Include forwarded copies (`.eml` attachments inside Brandon's forwards) —
dedupe everything by `site + reason`, keeping the earliest date.

## Normalize

Per finding: `site | source (SC/Wordfence/other) | reason | first seen | severity`.

Severity rubric:

- **P1 — act now**: site unreachable, malware/compromise, Wordfence critical,
  403 on the whole site, site not in the portfolio registry.
- **P2 — this week**: indexing blocked (403/404/robots) on real pages,
  noindex on pages that should rank, structured-data errors on live features.
- **P3 — cosmetic/expected**: duplicate-canonical choices, alternate-page
  canonical notices, routine admin-login alerts.

## Report

Email brandon@projectstart.co, subject `Site health — week of <monday-date>`:

1. Headline: one sentence — portfolio is fine / N sites need attention.
2. P1 section (if any) with the exact reason and the suggested first command
   or check per site.
3. Per-site table: site, findings this week, severity, suggested action.
4. Trend note: findings that repeat week over week (these are the real
   backlog; call out anything on its 3rd+ week).
5. Registry drift: alerts for sites missing from `memory/portfolio.md`, or
   portfolio sites with zero signal for 4+ weeks (possibly silence, possibly
   a broken alert pipe — say which check would distinguish).

Keep it scannable; no raw alert HTML.

## Rails

- Read-only toward the sites themselves: this skill reports; it does not log
  in to WordPress, change DNS, or touch Search Console settings.
- Wordfence admin-login alerts: normal when the actor is Brandon; unknown
  IP/geo goes in P1.
