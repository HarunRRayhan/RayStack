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

Functions that work on every plan: `lower()`, `starts_with()`, `ends_with()`, `contains`, `in {...}`.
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

Pro and above: counting period 60 s, 5 to 10 requests, action `managed_challenge`, a longer timeout.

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
