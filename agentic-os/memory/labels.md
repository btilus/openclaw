# Gmail label taxonomy — claude@projectstart.co

Labels are the pipeline state machine. Every message gets exactly one
`Processed/*` label when triage classifies it. `InboxTriage/*` labels track
the ingestion workflow for items that need agent work or a decision.

Label IDs are account-specific (captured 2026-07-04). Use `list_labels` to
refresh if a lookup fails.

## Processed/* — terminal classification

| Label                  | ID       | Meaning / examples                                          |
| ---------------------- | -------- | ----------------------------------------------------------- |
| Processed/GitHub       | Label_1  | GitHub notification mail (PRs, pushes, reviews)             |
| Processed/Wolves       | Label_2  | Timberwolves ticket/payment-plan mail                       |
| Processed/Security     | Label_3  | Login alerts, security notices (PostHog device login, etc.) |
| Processed/Marketing    | Label_4  | Newsletters, promos                                         |
| Processed/OTP          | Label_5  | One-time codes. Never quote or forward the code.            |
| Processed/Other        | Label_6  | Operational alerts with no better bucket (Search Console, Wordfence) |
| Processed/Sources      | Label_7  | Source material accepted into the knowledge base            |
| Processed/InboxRelay   | Label_8  | Mail relayed from another inbox                             |
| Processed/ClaudeMention| Label_9  | Threads where claude@ is directly addressed by a human      |

## Inbox/ and InboxTriage/* — workflow state

| Label                                    | ID        | Meaning                                     |
| ---------------------------------------- | --------- | ------------------------------------------- |
| Inbox/ToIngest                           | Label_10  | Queued for inbox-ingest                     |
| InboxTriage/Submitted                    | Label_11  | Triage has classified; awaiting downstream  |
| InboxTriage/NeedsAgent                   | Label_14  | Requires an agent work session              |
| InboxTriage/FeedbackOnly                 | Label_23  | Informational; no action needed             |
| InboxTriage/Route/source_material        | Label_12  | Docs/files to ingest                        |
| InboxTriage/Route/comment_or_collaboration | Label_15 | Human conversation to join                  |
| InboxTriage/Route/noise_or_promo         | Label_16  | Discard-grade                               |
| InboxTriage/Route/ops_or_security        | Label_17  | Ops/security follow-up                      |
| InboxTriage/Route/research_drop          | Label_18  | Research documents (e.g. from Grant)        |
| InboxTriage/Route/product_or_build_signal| Label_19  | Product/build feedback worth logging        |
| InboxTriage/Route/needs_brandon_decision | Label_21  | Blocked on Brandon                          |
| InboxTriage/Status/approved              | Label_20  | Brandon approved                            |
| InboxTriage/Status/rejected              | Label_22  | Brandon rejected                            |
| InboxTriage/Status/corrected             | Label_13  | Brandon corrected a triage/ingest decision  |

## State flow

```
new mail ──triage──▶ Processed/<bucket>            (terminal for automated mail)
   │
   └─ from Brandon / collaborator
        └──▶ Inbox/ToIngest + InboxTriage/Route/<route>
                └─ingest──▶ Processed/Sources + InboxTriage/Submitted
                     └─ Brandon feedback ──▶ Status/{approved,rejected,corrected}
```

Corrections (`Status/corrected`) are training signal: when one appears, note
what triage/ingest got wrong in the next morning brief.
