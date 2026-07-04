# Agentic OS — foundation

Personal agent operating system for Brandon Tilus (Project Start), built on
OpenClaw primitives: **skills** as units of work, **cron** as the scheduler,
**Gmail labels** as the state machine, and small **memory** files as the fact
registry.

The `claude@projectstart.co` mailbox is the event bus. Everything that needs
agent attention already flows through it: forwarded source material from
Brandon, GitHub notifications, Search Console and Wordfence alerts for the
client-site portfolio, receipts, and marketing noise.

## Architecture

```
                 ┌──────────────────────────────────────────┐
  perception     │ claude@projectstart.co (Gmail)           │
                 │ GitHub notifications (cc: claude@)       │
                 └───────────────┬──────────────────────────┘
                                 │  cron poll (or Gmail PubSub push)
                 ┌───────────────▼──────────────────────────┐
  triage         │ skills/inbox-triage                      │
                 │ labels = state machine (memory/labels.md)│
                 └───────┬───────────────┬──────────────────┘
                         │               │
  work             inbox-ingest     site-health / github-digest
                   (Brandon's       (portfolio + repo sweeps)
                    forwards)
                         │               │
                 ┌───────▼───────────────▼──────────────────┐
  reporting      │ morning-brief (daily)                    │
                 │ weekly-review (Friday)                   │
                 └──────────────────────────────────────────┘
```

Design rules:

- **Labels are state, email is the queue.** A message's labels fully describe
  where it is in the pipeline. No hidden side-state.
- **Skills are idempotent.** Every skill queries by label, processes, and
  re-labels. Running a skill twice is safe.
- **Facts live in `memory/`,** not in skill bodies. Skills reference the label
  map, site portfolio, and repo list from there so there is one place to edit.
- **Reports summarize, triage acts.** Triage runs often and does small
  mechanical work; reports run on a schedule and synthesize.

## Layout

| Path                       | What                                                        |
| -------------------------- | ----------------------------------------------------------- |
| `skills/inbox-triage/`     | Classify + label every new message in claude@ (recurring)   |
| `skills/inbox-ingest/`     | Process Brandon's forwarded source material into artifacts  |
| `skills/site-health/`      | Weekly SEO/security sweep across the client-site portfolio  |
| `skills/github-digest/`    | Weekly summary of repo activity from GitHub notification mail |
| `skills/morning-brief/`    | Daily session synthesis email (codifies the existing brief) |
| `skills/weekly-review/`    | Friday rollup: decisions pending, money, research, wins     |
| `automations/install.sh`   | Registers the cron jobs via `openclaw cron add`             |
| `automations/README.md`    | Schedule table + Gmail PubSub upgrade path                  |
| `memory/labels.md`         | Gmail label taxonomy with account label IDs                 |
| `memory/portfolio.md`      | Client sites under management                               |
| `memory/repos.md`          | Active repositories and their mail signatures               |

## Install

1. Copy skills into the agent workspace (workspace skills have the highest
   load precedence — see `docs/tools/skills.md`):

   ```bash
   cp -R agentic-os/skills/* ~/.openclaw/workspace/skills/
   cp -R agentic-os/memory   ~/.openclaw/workspace/memory
   ```

2. Register the automations:

   ```bash
   bash agentic-os/automations/install.sh
   ```

3. Verify:

   ```bash
   openclaw cron list
   openclaw cron run <jobId> --wait   # smoke-test any job
   ```

## Safety rails (apply to every skill)

- Never delete or archive mail; only add/remove labels and mark read.
- Outbound email goes to `brandon@projectstart.co` only. Anything addressed
  elsewhere is prepared as a **draft** for Brandon to send.
- Never forward, quote, or store OTP codes, credentials, or payment card
  details; label `Processed/OTP` / `Processed/Security` and move on.
- Anything ambiguous gets `InboxTriage/Route/needs_brandon_decision` rather
  than a guess.

## Upgrade path

- **Push instead of poll:** wire Gmail PubSub (`openclaw webhooks gmail setup`)
  so triage fires on delivery instead of on a 30-minute poll. The triage skill
  is unchanged; only the trigger moves.
- **More perception:** Search Console API and Wordfence digests could feed
  site-health directly instead of via email parsing.
- **Standing orders:** durable "always do X when Y" policies belong in
  OpenClaw standing orders once patterns stabilize (see
  `docs/automation/standing-orders.md`).
