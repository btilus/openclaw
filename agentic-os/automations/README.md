# Automations — schedule and rationale

All jobs run through the OpenClaw Gateway cron scheduler
(`docs/automation/cron-jobs.md`). Register with `bash install.sh`; the script
skips jobs already present, so re-running is safe.

Timezone: `America/Chicago` (Brandon is Minnesota-based).

| Job              | Schedule           | Session                 | Why this shape                                                       |
| ---------------- | ------------------ | ----------------------- | -------------------------------------------------------------------- |
| Inbox triage     | every 30m          | isolated                | Small idempotent sweep; fresh session each run; `NO_REPLY` when quiet |
| Inbox ingest     | hourly at :15      | isolated                | Runs after triage has labeled; offset avoids racing the same mail    |
| Morning brief    | 05:30 daily, exact | `session:morning-brief` | Persistent session so each brief can reference the previous one      |
| Site health      | Mon 07:00          | isolated                | Weekly aggregation; alerts accumulate under `Processed/Other`        |
| GitHub digest    | Fri 15:00          | isolated                | Week is effectively done; mail-derived only                          |
| Weekly review    | Fri 16:00          | `session:weekly-review` | After the digest; persistent session builds week-over-week memory    |

Notes on the mechanics (from the cron docs):

- Isolated jobs need `--message`; the prompts here deliberately just invoke
  the skill so behavior changes are made in `SKILL.md`, not in job payloads.
- `--no-deliver` + the `message` tool: skills email Brandon directly via
  Gmail; a `NO_REPLY` final answer suppresses any fallback delivery.
- Recurring non-exact jobs get up to 5 minutes of automatic stagger; only the
  morning brief uses `--exact` because it has a hard 06:00 landing rule.
- Failure alerts: consider setting `cron.failureDestination` so a failing job
  notifies instead of silently backing off. Check history with
  `openclaw cron runs --id <jobId>`.

## Upgrade path: push instead of poll

The 30-minute triage poll is the simple, reliable default. When latency
matters, switch the trigger to Gmail PubSub push:

```bash
openclaw webhooks gmail setup --account claude@projectstart.co
```

The Gateway then starts `gog gmail watch serve` on boot and wakes the agent
on delivery (see the Gmail PubSub section of `docs/automation/cron-jobs.md`).
Keep the 30m cron as a backstop at a longer interval (e.g. `--every 6h`)
rather than deleting it — watches expire and pushes can be dropped.
