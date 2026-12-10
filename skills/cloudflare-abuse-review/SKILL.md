---
name: cloudflare-abuse-review
description: Read-only review of how a site behind Cloudflare handles scanners, bots and abuse (WAF custom rules, rate limiting, challenges, origin lockdown), built from your own access logs, with a tested rule pack to apply. Use for "protect my site from scanners", "Cloudflare WAF rules", "block .env and wp-login probes", "rate limit login", "challenge empty user agents", "block hosting provider ASNs", "Cloudflare abuse protection", "bot traffic is hitting my origin", "what is hitting my server", or "update my WAF rules from the logs".
hooks:
  PreToolUse:
    - matcher: Bash
      hooks:
        - type: command
          command: 'for f in "${CLAUDE_PLUGIN_ROOT}/skills/raystack/hooks/readonly-guard.sh" "${CLAUDE_PLUGIN_ROOT}/../raystack/hooks/readonly-guard.sh" "$HOME/.claude/skills/raystack/hooks/readonly-guard.sh"; do [ -x "$f" ] && exec "$f"; done; echo "RayStack review is read-only: guard missing" >&2; exit 2'
---

# cloudflare-abuse-review

Find what scanners and bots reach your origin today, what the Cloudflare edge already stops,
and which rules would stop the rest without touching a real visitor, partner or webhook.
Report only. Never create, edit or deploy a Cloudflare rule, setting or token.

## 1. Read the contract

Read `../raystack/references/review-contract.md` first and follow it for inputs, live consent,
the read-only rules, questions, the report and client data. This file only adds what is
specific to edge abuse protection.

## 2. Detect what is there

| Files | Meaning |
| --- | --- |
| `*.tf` with `cloudflare_ruleset`, `cloudflare_record`, `cloudflare_zone`; `wrangler.toml`; `.github/workflows` that purge or call `api.cloudflare.com` | Cloudflare in front, and whether rules are code |
| `Caddyfile`, `nginx*.conf`, `.htaccess`, `docker-compose*`, `railway*.json`, `fly.toml`, `render.yaml` | The origin, and whether it is reachable around Cloudflare |
| `routes/`, `app/` (Laravel), `config/routes.rb`, `urls.py`, `pages/`, `app/` (Next.js), Express route files | The real route list: what must never be blocked |
| `CF-Connecting-IP`, `Cf-Ipcountry`, `X-Forwarded-For` in code or middleware | Which headers the app trusts, so how serious a bypass is |
| `README`, `docs/`, `AGENTS.md`, `CLAUDE.md` | Plan, webhooks, API clients, known incidents |

If there is no sign of Cloudflare, say so and ask whether the site is proxied by it. Without it,
review nothing else here and point to `infra-review`.

## 3. Ask for consent

Ask once, per the contract, in one batched call, each item unless the router passed it:
- the public hostnames, and the Cloudflare plan (Free, Pro, Business, Enterprise)
- where the logs are: an access-log file or folder, `docker logs --tail 200`, a Cloudflare
  Security Events or HTTP requests export, or a GraphQL result they paste. About 7 days is best
- which callers must never be challenged: partner or CI servers, API clients, webhooks, uptime
  monitors, feed readers, a mobile app
- whether one GET per URL against the live site is OK (the probe list in the checklist)
- whether they can paste the current Cloudflare rules (commands in "Commands for you to run")

Declined or missing: work from the repo and mark live-only findings `(unconfirmed)`.

## 4. Gather the evidence

Work `references/checklist.md`, every area that applies.

- **Traffic first.** Count what the origin saw: top 404 paths, scanner-path hits, empty user
  agents, one IP or country flooding a form, POST floods. Redact IPs that are not needed and any
  token in a query string before quoting a log line.
- **Then coverage.** For each hit pattern, say whether an existing edge rule stops it (from IaC or
  pasted rules), or a live probe still gets the app's own answer (200, 404, 302) instead of a
  Cloudflare block or challenge (`403` with `cf-mitigated: challenge`).
- **Then replay.** Run the proposed rules over the same window offline (checklist A, "Replay before you
  propose"). Report matches by status class.
- **Then the safety check.** Every rule you propose is checked against the real route list and the
  logs: how many requests it would have matched, split by status class. A rule that would have
  matched a 2xx or 3xx request for a real page, an API client or a webhook is rewritten or dropped.
- Cloudflare reads need a token the review does not have. List them for the user. Never ask for
  or print a token.
- Severity guide:
  - **Critical**: a secrets or source path (`.env`, `.git`, a backup, a dump) answers 200 on the
    public site, or the origin answers directly around Cloudflare while the app trusts
    Cloudflare-only headers.
  - **High**: scanner traffic reaches the app unchecked at a rate that costs CPU or log noise
    daily; no rate limit on login, magic-link, contact or checkout endpoints; an existing rule that
    blocks real routes (for example a whole `/blog/` prefix on a site with a blog).
  - **Medium**: no empty-user-agent or hosting-network rule, challenge rules without verified-bot
    and webhook exemptions, no weekly review of the logs.
  - **Low**: rule names and descriptions, order, unused slots.
- Est. $/mo: leave the line out unless origin compute or egress is clearly the cost.
- Hand-offs, noted briefly: origin exposure and rollback to `infra-review`; login throttling and
  injection in code to `app-security-review`; a flood that is real load to `scaling-review`.

## 5. Write the report

Write the report per the contract with skill name `cloudflare-abuse-review`, at
`reviews/YYYY-MM-DD-cloudflare-abuse-review.md`. Under "Inputs used / missing", list the log source
and window, the plan, whether rules were pasted, and the probes run. Add:
- a **Traffic summary** table: pattern, requests, share of 404s, covered by an edge rule yes/no
- a **Rule pack** section: each proposed rule with name, action, expression, the log match counts
  by status class, and the routes it was checked against. Build it from `references/rule-library.md`
  and keep to the plan's rule limits
- **Reviewed, found clean**

Put every Cloudflare change (dashboard steps or the Rulesets API call to deploy the pack, with
`$CLOUDFLARE_API_TOKEN` and `$ZONE_ID` as placeholders, and a rollback line) under "Commands for
you to run". Tell the user to read the current rules first and merge: replacing a phase's rules
drops the ones not in the request.

In chat, show the top 3 findings and the report path, then offer the PDF unless the router runs
it (contract section 5).

## 6. After the report: the guard is still on

The read-only guard is a skill hook. In Claude Code it stayed on for the rest of the session after
the report was written (December 2026). The usual follow-up, writing the rules as code and opening a
PR, hit it: file writes and `git push` went through, but `gh pr create` and `docker run` (for a
`terraform test`) were refused as "not on the read allow-list".

When the user asks to deploy or open a PR, say once that the guard is still on. Write the files and
commit, then use a tool that is not a Bash command, or tell the user to open a fresh session for the PR
and the local checks. Don't hunt for a command shape the guard lets through. It is a seatbelt, and the
user decides when the review is over.
