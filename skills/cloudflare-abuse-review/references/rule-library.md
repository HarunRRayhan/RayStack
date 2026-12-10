# Rule library

Patterns for the "Rule pack" section of the report. Replace every `APP_*` placeholder with the
user's own values from the route list, drop what the app really serves, and keep to the plan's limits.
Never paste this file into a report unchanged: each rule needs the log match counts and the routes it
was checked against.

## Plan limits (Cloudflare WAF, checked against the Cloudflare docs)

| | Free | Pro | Business | Enterprise |
| --- | --- | --- | --- | --- |
| Custom rules | 5 | 20 | 100 | 1,000 |
| Regex in expressions | no | no | yes | yes |
| Actions | all but Log | all but Log | all but Log | all |
| Rate limiting rules | 1 | 2 | 5 | 100 |
| Counting period | 10 s | up to 1 min | up to 10 min | up to 65,535 s |
| Mitigation timeout | 10 s | up to 1 h | up to 1 day | up to 1 day |
| Rate limit action | Block | Block, challenges | Block, challenges | Block, challenges, Log |

Available on every plan: the functions `lower()`, `starts_with()` and `ends_with()`, and the operators `contains` and `in {...}`. `contains` is an operator: write `lower(http.request.uri.path) contains "/.env"`, never `contains(path, "/.env")`, which Cloudflare rejects.
`cf.client.bot` (known bots) is available on every plan.

## Safety exemption (put it in every challenge rule)

```
not cf.client.bot
and not starts_with(http.request.uri.path, "/APP_API_PREFIX/")
and not starts_with(http.request.uri.path, "/APP_WEBHOOK_PREFIX/")
and not starts_with(http.request.uri.path, "/.well-known/")
and not starts_with(http.request.uri.path, "/cdn-cgi/")
and not http.request.uri.path in {"/robots.txt" "/sitemap.xml" "/llms.txt" "/feed" "/feed.xml" "/blog/feed.xml"}
```

Check the feed paths against the app: many sites publish `/blog/feed.xml` and nothing at `/feed.xml`, so
a set with only `/feed.xml` challenges the feed nobody notices is being requested until readers drop it.

A challenge on a JSON or XHR endpoint does not protect it, it breaks it. Cloudflare's own documentation
says a Challenge Page "fails when the browser expects a non-HTML response", so an API client gets an
HTML box it cannot parse. Keep `/api/` out of challenge rules and, when an API really needs a gate, use
Turnstile pre-clearance, which issues `cf_clearance` from a page the client renders as HTML.

## Rule 1: block scanner paths (action: block)

```
(http.host in {"APP_HOST" "www.APP_HOST"})
and (
  (lower(http.request.uri.path) contains "/.env")
  or (lower(http.request.uri.path) contains "/.git")
  or (lower(http.request.uri.path) contains "/.svn")
  or (lower(http.request.uri.path) contains "/.aws")
  or (lower(http.request.uri.path) contains "/.ssh")
  or (lower(http.request.uri.path) contains "/.ds_store")
  or (lower(http.request.uri.path) contains "/.dev.vars")
  or (lower(http.request.uri.path) contains "/wp-admin/")
  or (lower(http.request.uri.path) contains "/wp-content/")
  or (lower(http.request.uri.path) contains "/wp-includes/")
  or (starts_with(lower(http.request.uri.path), "/wp-login"))
  or (starts_with(lower(http.request.uri.path), "/wp-config"))
  or (starts_with(lower(http.request.uri.path), "/wp-cron"))
  or (starts_with(lower(http.request.uri.path), "/xmlrpc"))
  or (starts_with(lower(http.request.uri.path), "/phpmyadmin"))
  or (lower(http.request.uri.path) contains "/vendor/phpunit")
  or (lower(http.request.uri.path) contains "/cgi-bin")
  or (ends_with(lower(http.request.uri.path), ".php"))
)
```

Notes: match whole path segments (a slash on both sides) or the start or end of the path, never a bare
substring. `contains "wp-config"` or `contains "xmlrpc"` blocks a blog post slugged `wp-config-guide`;
`contains "/wp-content/"`, `starts_with("/xmlrpc")` and `ends_with(".php")` do not. This is why the
directory probes keep a trailing slash and the file probes are anchored with `starts_with`. Keep `.php`
only when no route of the app ends in `.php`. Keep the WordPress lines only when the app is not
WordPress. `contains "wp-"` (without a slash) matches blog slugs such as `my-wp-cli-notes`, and
`starts_with("/wp-")` blocks a real root page such as `/wp-hosting-guide`: use the anchored forms above.
Add `/backup`, `/old`, `/new`, `/test` prefixes only after checking the route list. Scope every rule to
the site's own hostnames with `http.host in {...}`. A zone commonly serves more than the website: an
`api.` host, a CDN host, a second app. A rule without it blocks `.php` on all of them, and the one that
breaks will be the app nobody was thinking about.

## Rule 2: challenge empty user agents (action: managed_challenge)

```
http.host in {"APP_HOST" "www.APP_HOST"}
and http.user_agent eq ""
and not cf.client.bot
and not starts_with(http.request.uri.path, "/APP_API_PREFIX/")
and not starts_with(http.request.uri.path, "/APP_WEBHOOK_PREFIX/")
```

Before this one ships, list every caller you know that sends no user agent: uptime checks, cron jobs, a
Cloudflare Worker's `fetch` (Workers send none unless the code sets one), and anything behind a proxy
that strips the header. One zone's 15 minute health check was 680 of the 1,614 empty-agent requests in
a week, and the challenge turned the monitor red within seven minutes. Either the monitor gets a user
agent, or its path goes in the exemption above. Challenging it and finding out from the incident email
is the wrong order.

## Rule 3: challenge commodity hosting networks (action: managed_challenge)

```
ip.src.asnum in {14061 20473 16276 51167 63949 12876 47583 8560 26347 22612 9009 16265 60781 197540 54290 45102 45090 9123 15003 24940}
and http.host in {"APP_HOST" "www.APP_HOST"}
and <safety exemption>
```

| ASN | Network |
| --- | --- |
| 14061 | DigitalOcean |
| 20473 | Vultr (Constant) |
| 16276 | OVHcloud |
| 51167 | Contabo |
| 63949 | Akamai Connected Cloud (Linode) |
| 12876 | Scaleway |
| 47583 | Hostinger |
| 8560 | IONOS |
| 26347 | DreamHost |
| 22612 | Namecheap |
| 9009 | M247 |
| 16265, 60781 | Leaseweb |
| 197540 | netcup |
| 54290 | Hostwinds |
| 45102, 45090 | Alibaba Cloud, Tencent Cloud |
| 9123 | TimeWeb |
| 15003 | Nobis |
| 24940 | Hetzner |

The list is a starting point. A longer community list exists (Beysim on X, December 2026). Do not
add a network until the Security Events export shows abuse from it, and do not add one the user runs
their own tools on. Never add AWS (16509), Google Cloud (15169, 396982), Azure (8075), Cloudflare (13335).

## Rule 4: challenge risky sources on sensitive paths (action: managed_challenge)

```
http.host in {"APP_HOST" "www.APP_HOST"}
and (ip.src.country in {"T1" "COUNTRY_1" "COUNTRY_2"})
and (http.request.uri.path in {"/login" "/register" "/contact" "/subscribe" "/APP_FORM_PATH"}
     or starts_with(http.request.uri.path, "/passkeys/"))
and not cf.client.bot
```

Pick the countries from the logs, not from a list. `T1` is Tor.

## Rule 5: challenge headless browsers (action: managed_challenge)

A headless browser is nobody's visitor, and it is rarely a crawler worth keeping. On the site this rule
came from, one `HeadlessChrome/159` client on a Linux host was the largest bucket of the week: 12,329
requests, every public page rendered, plus every `_next` chunk.

```
http.host in {"APP_HOST" "www.APP_HOST"}
and (lower(http.user_agent) contains "headless"
     or lower(http.user_agent) contains "puppeteer"
     or lower(http.user_agent) contains "playwright"
     or lower(http.user_agent) contains "phantomjs")
and <safety exemption>
```

`headless` alone covers `HeadlessChrome`, `HeadlessChrome/159` and `headless_shell`; the other three
catch the frameworks by name. A Managed Challenge is a JavaScript test, so a headless browser that runs
it can pass. Read the rule's matches a day after deploy, and switch to Block only if the origin still
sees the traffic. Leave the API out of this rule: the same crawler often drives a real integration.

## Rule 6: the one you do not write, the public API enumeration

Crawlers find `/api/<collection>` and then walk every id under it. On the same week, a `node` client
made 8,767 requests to `/api/bots` and about sixty `/api/bots/{id}` paths, all 200. A challenge would
break the client and a block would delist the site from whatever directory sent it.

Cache the collection and item GETs at the edge for a minute, and count them in the existing burst cap.
When the one Free slot is already taken, extend that rule's expression with
`starts_with(http.request.uri.path, "/api/")` rather than replacing it. This is a cost finding, not an
abuse finding, so report it under "Est. $/mo" and hand the cache rule to `infra-review`.

## Rule R1: rate limit the endpoints that cost something (rate limiting rule)

Free plan (one rule, per IP, 10 seconds, block for 10 seconds). Check first that the slot is free:
many zones already hold a global burst cap there.

```
expression:   http.request.method eq "POST" and (http.request.uri.path in {"/login/magic-link" "/contact" "/subscribe" "/APP_FORM_PATH"})
characteristics: ip.src
period: 10
requests_per_period: 5
mitigation_timeout: 10
action: block
```

Pro and above: counting period 60 s, 5 to 10 requests.

On Pro and Business the counting period can go to 60 seconds and the action can be a challenge, but the
duration still cannot be set. With a challenge action on Free, Pro or Business the rule always
throttles, and an API caller has to send `mitigation_timeout: 0` or the API refuses it. Only Enterprise
attaches a duration to a challenge.

`requests_to_origin` is the dashboard's "Also apply rate limiting to cached assets", with the meaning
flipped: `true` counts only requests that reach the origin. Leave the default when the rule is the only
thing standing between the zone and a flood, because a cache in front keeps the counter at zero and
passes every cache miss straight through.

On Free the expression itself is narrower than the custom rules phase: `http.user_agent` is rejected,
and so are `managed_challenge`, `challenge` and `js_challenge`, so the only usable shape is path and
method with the Block action. A rule that counts bots by user agent has to live in the custom phase
instead.

## Ownership

Give every proposed rule a description with the same prefix (for example `abuse: `). A deploy script then
replaces only the rules with that prefix and leaves the others alone, and a rollback can disable exactly
those. Keep the rules as code with a test that runs the real expressions against the route list.

## Deploy (always under "Commands for you to run", never run by the review)

Token: Zone > Zone WAF > Edit (and Zone > Zone Settings > Read to read settings). The review never asks for it.
Read the phase first and merge. `PUT` on the entry point replaces every rule in that phase.

```
curl -s -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
  "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/rulesets/phases/http_request_firewall_custom/entrypoint"

curl -s -X PUT -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H "Content-Type: application/json" \
  "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/rulesets/phases/http_request_firewall_custom/entrypoint" \
  --data @custom-rules.json
```

The rate limiting phase is `http_ratelimit`. Each rule in the JSON has `action`, `expression`,
`description`, `enabled` and, for a rate limit, `ratelimit` with `characteristics`, `period`,
`requests_per_period` and `mitigation_timeout`.

Rollback: set `enabled` to false on the rule and `PUT` again, or turn the rule off in the dashboard
(Security > Security rules). A challenge or block shows in Security > Events as the rule's description.

## Deploy as Terraform (when the zone is already managed with the Cloudflare provider)

If the repo has `cloudflare_ruleset` resources, offer the pack as code instead of a `PUT`. The user
still reviews and applies it; the review never runs it. This shape passed `terraform validate` and
`terraform test` in December 2026 (provider 5.x, mocked), then was planned and applied to a live Free-plan
zone on 2026-12-10. Mocked tests only compare strings. The plan is where Cloudflare parses each
expression: read the whole output for the warning "failed to make http request for the dry run", not
just the `Plan:` line. That warning caught an invalid `contains(...)` call the tests had passed.

```hcl
resource "cloudflare_ruleset" "abuse" {
  count   = var.abuse_rules == "on" ? 1 : 0   # off by default: merging changes nothing
  zone_id = var.cloudflare_zone_id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_firewall_custom"
  rules = [
    { ref = "abuse_scanner_paths", description = "abuse: scanner paths (Terraform)",
      expression = "...", action = "block", enabled = true },
    { ref = "abuse_empty_user_agent", description = "abuse: empty user agent (Terraform)",
      expression = "...", action = "managed_challenge", enabled = true },
  ]
}
```

- Build the expressions from lists in `locals` (one test per line, `join(" or ", ...)`). They stay
  readable and under the 4,096 character limit.
- A zone has one entrypoint ruleset per phase, so the resource owns the whole phase. It drops any
  rule that only exists in the dashboard, and the create should be refused when the phase already
  has one (not seen against a live zone yet). Before the
  switch goes on, read the phase (Deploy above), copy those rules into `rules` and import the entrypoint:
  `terraform import 'module.x.cloudflare_ruleset.abuse[0]' zones/$ZONE_ID/$RULESET_ID`. The import
  address needs the resource to exist, so run it with the switch on. Expect `0 to add, 1 to change` after.
  No entrypoint (the read says it cannot find one): nothing to import, the plan shows `1 to add`.
- Token: the Terraform token needs Zone WAF Edit, like the `PUT`. A token scoped to DNS and transform
  rules should fail the apply with an authorization error, so say that in the report.
- Test the expressions in `terraform test` (plan only, mocked provider): the action of each rule, the
  `abuse: ` prefix, the exemption strings, the API host missing from the challenge rule, and no bare
  `"/wp-"`, `"wp-config"` or `"xmlrpc"` substring test.
- Rollback: set the switch to off and apply (the ruleset is destroyed and the phase empties). For an
  immediate effect, disable one rule in the dashboard and fix the code afterwards.
