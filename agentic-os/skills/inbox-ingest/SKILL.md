---
name: inbox-ingest
description: "Process Inbox/ToIngest items in claude@projectstart.co: extract forwarded source material, file artifacts, and confirm back to Brandon."
---

# Inbox ingest — Brandon's forwards

Brandon (and Grant) forward source material into claude@ — Search Console
alerts as `.eml` attachments, research docs (`.md`/`.docx`), competitive
synthesis, product signals. The email body is usually just a signature; the
payload is the attachments and the forwarded content.

## Scope query

```
label:Inbox/ToIngest is:unread
```

Oldest first. Cap 20 threads per run.

## Per-item procedure

1. Read the full thread (`get_thread`, FULL_CONTENT) including attachment
   names. Identify the route label already applied by triage.
2. Extract by route:
   - **source_material / ops_or_security**: parse each forwarded alert
     (`.eml` attachments and inline forwards). Normalize to
     `site | source | reason | date`. Append to the site-health working notes
     for the week (dedupe by site + reason; `memory/portfolio.md` is the site
     registry — flag any site not listed there as `NEW SITE?`).
   - **research_drop**: summarize each document (5-10 bullets: thesis, key
     findings, recommendations). Note where the canonical copy lives (Google
     Drive if the mail says so). Credit the author (e.g. Grant).
   - **comment_or_collaboration**: there is an actual request in the body.
     Do the work if it is small and within rails; otherwise write up what is
     needed and label `InboxTriage/Route/needs_brandon_decision`.
   - **product_or_build_signal**: log the signal (one paragraph: what,
     source, suggested action) for weekly-review.
3. Re-label: remove `Inbox/ToIngest`, add `Processed/Sources` and
   `InboxTriage/Submitted`, mark read.
4. If an item cannot be processed (unreadable attachment, unclear intent),
   leave it unread, add `InboxTriage/Route/needs_brandon_decision`, and say
   why in the run summary.

## Output

One confirmation email per run (not per item) to brandon@projectstart.co,
subject `Ingested — <date> — <n> items`, listing each item with a one-line
digest and where its artifact/summary landed. If zero items: reply exactly
`NO_REPLY`.

## Feedback loop

Before processing, check for Brandon replies on previously `Submitted`
threads carrying `Status/corrected` or `Status/rejected`: read the
correction, adjust this run accordingly, and mention the correction in the
next morning brief so the pattern is remembered.

## Rails

- Never delete mail or attachments; never reply to anyone but Brandon.
- OTP/credentials found inside forwarded material: redact, never restate.
