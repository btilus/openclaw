#!/usr/bin/env bash
# Register the agentic-os cron jobs on the OpenClaw Gateway.
# Idempotent: skips any job whose name already exists in `openclaw cron list`.
# Schedule rationale: automations/README.md. Skill bodies own the behavior;
# these prompts just invoke the skill by name.
set -euo pipefail

TZ_FLAG=(--tz "America/Chicago")
EXISTING="$(openclaw cron list 2>/dev/null || true)"

add_job() {
  local name="$1"; shift
  if grep -qF "$name" <<<"$EXISTING"; then
    echo "skip: $name (already registered)"
    return
  fi
  echo "add:  $name"
  openclaw cron add --name "$name" "$@"
}

# Triage: every 30 minutes. Small, idempotent, NO_REPLY when quiet.
add_job "Inbox triage" \
  --every 30m \
  --session isolated \
  --message "Run the inbox-triage skill for claude@projectstart.co. Follow SKILL.md exactly. If nothing new, reply NO_REPLY." \
  --no-deliver

# Ingest: hourly, offset from triage by scheduling on the half-hour pattern.
add_job "Inbox ingest" \
  --cron "15 * * * *" "${TZ_FLAG[@]}" \
  --session isolated \
  --message "Run the inbox-ingest skill: process label:Inbox/ToIngest in claude@projectstart.co per SKILL.md. If zero items, reply NO_REPLY." \
  --no-deliver

# Morning brief: daily 05:30 Central, exact (brief must land before 06:00).
add_job "Morning brief" \
  --cron "30 5 * * *" "${TZ_FLAG[@]}" --exact \
  --session "session:morning-brief" \
  --message "Run the morning-brief skill for yesterday. Follow the failure-handling rules in SKILL.md; a thin brief beats a missing one." \
  --no-deliver

# Site health: Mondays 07:00 Central.
add_job "Site health sweep" \
  --cron "0 7 * * 1" "${TZ_FLAG[@]}" \
  --session isolated \
  --message "Run the site-health skill: aggregate the last 8 days of Search Console and Wordfence mail per SKILL.md and email Brandon the weekly report." \
  --no-deliver

# GitHub digest: Fridays 15:00 Central.
add_job "GitHub digest" \
  --cron "0 15 * * 5" "${TZ_FLAG[@]}" \
  --session isolated \
  --message "Run the github-digest skill over label:Processed/GitHub newer_than:8d per SKILL.md. If zero GitHub mail, reply NO_REPLY." \
  --no-deliver

# Weekly review: Fridays 16:00 Central, after the digest.
add_job "Weekly review" \
  --cron "0 16 * * 5" "${TZ_FLAG[@]}" \
  --session "session:weekly-review" \
  --message "Run the weekly-review skill for this week per SKILL.md." \
  --no-deliver

echo
echo "Done. Verify with: openclaw cron list"
echo "Smoke-test a job:  openclaw cron run <jobId> --wait"
