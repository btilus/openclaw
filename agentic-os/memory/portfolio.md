# Client-site portfolio

Sites Brandon manages (observed from Search Console / Wordfence alert mail to
claude@ and brandon@, 30-day window ending 2026-07-04). site-health treats
this list as the sweep scope; add/remove rows as the portfolio changes.

| Site                    | Stack signals          | Alert sources seen                    |
| ----------------------- | ---------------------- | ------------------------------------- |
| riseincorp.com          | —                      | Search Console (403 blocked)          |
| knotheadwoodworking.com | —                      | Search Console (404)                  |
| prairiesmiles.com       | —                      | Search Console (403 blocked)          |
| moriartyapartments.com  | —                      | Search Console (noindex, canonical)   |
| beactiveinc.com         | —                      | Search Console (duplicate canonical)  |
| newdirectionsdsa.com    | —                      | Search Console (Events structured data) |
| landonweis.com          | WordPress + Wordfence  | Wordfence (admin login, scan issues)  |
| projectstart.co         | WordPress              | Own site (signature image host)       |

Notes:

- Search Console alerts arrive addressed to brandon@projectstart.co and are
  often re-forwarded into claude@ as `.eml` attachments — both forms count as
  the same signal; dedupe by site + reason.
- Wordfence "Admin Login" alerts are routine when the login is Brandon;
  unfamiliar IP/geo is an escalation.
