# cloudflare-abuse-review checklist

Replace UPPERCASE placeholders (`ACCESS_LOG`, `HOST`) with the user's values. One command per Bash
call. If the guard blocks a command for its shape, rewrite it once per the contract, otherwise move
it to "Commands for you to run". Write a pattern with `[.]` for a literal dot, never a backslash.

## A. What the origin saw

Pick the form that matches the log. Combined log format (nginx, Apache) has the request in field 7
and the status in field 9; Caddy writes JSON.

- **How much of it is uncached.** This decides what the report is worth. Group the last week by
  `cacheStatus` before you count a single scanner path. One zone showed `dynamic 48,374` against
  `hit 9,239`, so three quarters of every request was a render the origin paid for, and the scanner
  probes the rest of this checklist hunts were 5% of it. Blocking 5% of the traffic does nothing for
  the bill. When `dynamic` dominates, say so first and send the cache work to `infra-review`.

- **Status mix.** Evidence: `cut -d' ' -f9 ACCESS_LOG | sort | uniq -c | sort -rn | head -10`.
  JSON: `jq -r '.status' ACCESS_LOG | sort | uniq -c | sort -rn | head -10`.
- **Top missing paths.** Evidence: `grep ' 404 ' ACCESS_LOG | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -50`.
  JSON: `jq -r 'select(.status == 404) | .request.uri' ACCESS_LOG | sort | uniq -c | sort -rn | head -50`.
  Why: scanners ask for what your app never had. Each one still costs a request through the app.
- **Scanner-path hits.** Evidence: `grep -c -E '/[.]env|/[.]git|/[.]svn|/[.][a]ws|/[.][s]sh|wp-login|wp-admin|xmlrpc|phpmyadmin|phpinfo|/vendor/phpunit|/cgi-bin' ACCESS_LOG`.
- **`.php` on a site that serves none.** Evidence: `grep -c -E '[.]php[ ?]' ACCESS_LOG`, and the
  top ten with `grep -E '[.]php[ ?]' ACCESS_LOG | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -10`.
- **Empty or odd user agents.** The user agent is the last quoted field of the combined format, and
  an empty one is logged as `-`. Evidence: `cut -d'"' -f6 ACCESS_LOG | sort | uniq -c | sort -rn | head -20`
  (a `-` row is the empty agents), then the paths they asked for with
  `grep ' "-"' ACCESS_LOG | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -10`.
- **Floods on one endpoint.** Evidence: `grep ' POST ' ACCESS_LOG | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -20`,
  then, for the top endpoint, the busiest source IPs with `grep ' POST /PATH' ACCESS_LOG | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -10`.
  Behind Cloudflare the first field is Cloudflare's IP unless the log format uses `CF-Connecting-IP`.
  Say which. If it is Cloudflare's, count by country or ASN from the Security Events export instead.
- **Replay before you propose.** Count what each proposed rule would have matched in the window, split
  by status. For the Cloudflare GraphQL export group by path, status, method and user agent
  (`httpRequestsAdaptiveGroups`, dimensions `clientRequestPath edgeResponseStatus clientRequestHTTPMethodName userAgent`)
  and evaluate each expression against the rows by hand or with a small script the user runs. A match with
  a 200 is a false positive until proven otherwise. Matches that already got `429` or `403` show a
  weaker rule is catching the flood late.
- **No logs at all.** Ask for the Cloudflare HTTP requests export, or give the user this GraphQL
  query for "Commands for you to run" (token with Analytics Read; last 24 hours on Free):
  `httpRequestsAdaptiveGroups(limit: 50, filter: {datetime_geq: "...", edgeResponseStatus: 404}, orderBy: [count_DESC]) { count dimensions { clientRequestPath clientRequestHTTPHost } }`.
- **Reads without a token.** When the user is signed in to the dashboard on this machine, the same
  API answers on `dash.cloudflare.com` with cookies alone: `GET /api/v4/zones/{zone}/rulesets/phases/...`
  returns the phase, so the current rules can be read without asking for a token. `GET /api/v4/zones/{zone}/subscription`
  returns `rate_plan.id` as `free`, `pro`, `business` or `enterprise`, so the plan question answers
  itself and the rule pack is sized from the zone rather than from memory. GraphQL is the exception:
  `/api/v4/graphql` wants the header `x-cross-site-security: dash`, and without it the dashboard
  answers a 403 HTML page that looks like a block. Keep the session read-only; deploy still goes to
  the user.
- **What the Free plan will not read.** `clientAsn` and `clientASN` come back as an `authz` error
  ("zone does not have access to the field"), so the traffic cannot be grouped by network, and
  `firewallEventsAdaptiveGroups` is refused the same way, so rule hits are counted in Security,
  Analytics, Events instead. Verified on a Free zone in December 2026. Say so under "Inputs used /
  missing" rather than reporting an empty result as "no traffic from hosting networks".

## B. Scanner paths blocked at the edge

- **Dotfiles and VCS metadata.** Rule library rule 1. Finding: a probe of `/.env` or `/.git/HEAD` gets
  the app's own 404 (or 200) instead of a Cloudflare block. Evidence: `curl -s -o /dev/null -w '%{http_code}' https://HOST/.env`
  (one GET per URL; 403 with Cloudflare headers is covered, 404 or 200 is not). A 200 with content
  is Critical: say that the file must be rotated, never print it.
- **CMS and PHP probes on a site that does not run them.** Rule library rule 1. Finding: `wp-login`,
  `xmlrpc`, `wp-admin`, `phpmyadmin`, `phpinfo.php`, `/vendor/phpunit` reach the app. Only propose
  the WordPress paths when the repo has no WordPress, and `.php` when no route ends in `.php`.
- **Never copy a prefix from someone else's rules.** A rule that blocks `/blog/`, `/old/`, `/new/`,
  `/wp/` or `/.well-known/` is wrong for a site that has those. Check each prefix against the route
  list (section F) before it goes in. Finding (High): an existing rule that blocks a real route.
- **Case and encoding.** Scanners send `/.ENV` and `%2e%65nv`. Rules use `lower(http.request.uri.path)`.
  The path field is already URL-decoded by Cloudflare.

## C. Empty and non-browser clients

- **Empty user agent.** Rule library rule 2. Real browsers, feed readers and good bots send one.
  Finding when the logs show a steady count of `-` agents that reach pages. Exempt callers named in
  consent (partner servers, monitors) by path, not by turning the rule off.
- **First, find out which empty agent is yours.** A flat cadence on one path is a monitor, not an
  attacker. On one zone 680 of the 1,614 empty-agent requests were a 15 minute health check, and the
  challenge rule turned it into a 403 at the first run after deploy: the worker went to `incident` and
  emailed the owner every 15 minutes for 45 minutes. Cloudflare Workers `fetch` sends no `User-Agent`
  unless the code sets one, so a monitor someone deployed on Workers is the likeliest culprit. Read
  the monitoring system's status before you ship, not after it pages you.
- **Do not match on a scripting UA name** (`curl`, `python-requests`, `Go-http-client`) unless the user
  confirms none of their own tooling uses it: CI, uptime checks and cron jobs usually do.

## D. Rate limits on the endpoints that cost something

- **List the endpoints** from the route list: login, magic link, password reset, register, contact,
  newsletter subscribe, booking, checkout, comments, search. Evidence: file:line of each route.
- **App throttle and edge limit together.** A framework throttle protects the app, an edge limit
  protects the origin from the flood. Finding (High) when an endpoint that sends email or calls a
  paid API has neither.
- **Read what holds the slot first.** A zone often already has a rate limiting rule (a global burst cap,
  for example 150 requests per 10 seconds). On Free there is one slot, so a second rule cannot be added.
  Do not propose replacing it. Say the slot is taken, name the rule, and fall back to the framework
  throttle and the challenge rules. Evidence: the pasted `http_ratelimit` phase.
- **Plan limits.** Free: 1 rate limiting rule, counted per IP over 10 seconds, action Block for 10
  seconds. Pro: 2 rules, up to 1 minute. Business: 5. Say which limit the plan allows and propose the
  strictest rule that fits; do not propose 5 per minute on a plan that only counts 10 seconds. Rule
  library rule R1.

## E. Hosting networks and risky sources

- **Challenge commodity hosting ASNs on pages** (rule library rule 3). Real visitors rarely browse from
  a rented VPS; scanners do. Use the challenge action, never block: a person on a VPN still passes.
- **Never put hyperscalers in the list** (AWS, Google Cloud, Azure, Cloudflare, Fastly, Akamai edge).
  CI, your own host, webhook senders, link-preview fetchers and SaaS tools run there.
- **Always exempt** verified bots (`cf.client.bot`), the API, webhooks, feeds, `robots.txt`, `sitemap.xml`,
  `/.well-known/` and `/cdn-cgi/` from every challenge rule. Finding (High) when an existing
  challenge rule has no such exemption and the logs show those callers from a hosting network.
- **Countries** (rule library rule 4). Challenge, not block, and only on sensitive paths (login, forms), from the countries the
  logs show sending abuse to those paths. Do not challenge a country on public reading pages. Tor traffic
  has the country code `T1`.
- **Evidence for the ASN claim.** The logs do not carry ASNs. Ask for the Security Events export grouped
  by ASN, or mark the rule `(unconfirmed)` and propose it as challenge-only. On Free the ASN dimension
  is not readable through GraphQL at all (see section A), so the rule can be proposed from the
  pattern but never measured; say that in the report.

## F. The never-block list (the safety check)

Build this from the repo before writing any rule. Evidence for each: file:line.
- Every public GET route and sitemap URL: none may match a block or challenge rule.
- API prefixes and their clients, webhook endpoints (payments, GitHub, Stripe, Slack, email events),
  OAuth and magic-link callbacks, and health checks. They come from server IPs with odd agents.
- Feeds and crawler files: `feed.xml`, `rss.xml`, `sitemap.xml`, `robots.txt`, `llms.txt`.
- `/.well-known/` (certificate validation, passkeys, security.txt) and `/cdn-cgi/`.
- For each proposed rule, match it by hand against these lists and against the log: show the count of
  matches by status class (2xx, 3xx, 4xx). Any 2xx or 3xx match on a real route is a defect in the rule.

## G. Origin cannot be reached around Cloudflare

Brief here; depth is `infra-review`.
- **The platform's own domain is still public** (`*.up.railway.app`, `*.fly.dev`, `*.onrender.com`, a bare
  IP). Evidence: the domain in the repo or docs; `curl -sI https://THAT_DOMAIN/` (one request). A 200
  means every Cloudflare rule here can be skipped, and Cloudflare-only headers can be forged.
- **The app trusts a client-IP header.** Evidence: grep for `CF-Connecting-IP`, `X-Forwarded-For` in
  middleware. Trusting it is only safe when the origin is Cloudflare-only.

## H. Account-level settings (from pasted exports)

Only what the plan has. Ask for the read commands under "Commands for you to run".
- Security level, Browser Integrity Check, challenge passage time, managed ruleset on or off, and
  whether any rule or Page Rule duplicates another.
- Bot Fight Mode, when it is on. Cloudflare runs it outside the Ruleset Engine, so no custom rule,
  Skip, Bypass or Allow action exempts a caller from it, and it is documented to challenge API and
  mobile app traffic. A zone with a live API and Bot Fight Mode on has a bug waiting for the first
  mobile build. It also forces JavaScript Detections on, which needs `/cdn-cgi/challenge-platform/`
  allowed in the app's Content Security Policy; without that, the browser console shows the script
  refused and the detections quietly do nothing. Turn it off in favour of the rules in the library,
  or verify every API client and monitor against it first.
- Rule order: skip and allow rules first, block rules next, challenges last.

## I. Verifying a deployed pack (for the user to run)

- Rules take up to a minute to reach every edge location. Probe each URL several times over a minute:
  one 403 and one 404 for the same path just after a deploy is propagation, not a bug.
- Expect: scanner paths `403`; real pages, feeds and `robots.txt` `200`; an empty user agent on a page
  `403` with `cf-mitigated: challenge`; the API and webhook paths answer from the app (401, 405, 200),
  never from Cloudflare.
- Check one hostname outside the rules (an image CDN, another app on the zone) is untouched.

## J. Keeping it current

- **A weekly loop.** Last 7 days of logs, patterns the rules do not cover, a safety check against the route
  list, then deploy. Finding (Medium) when nobody owns it. Offer this skill as the loop.
- **A free slot.** Keep one custom rule slot free for the next scanner pattern.
- **A rollback line** for every rule: how to disable it in one call and in the dashboard.
- **A rule test.** Rules as code with a test that the real routes never match them and the scanner list
  always does. Finding (Low) when rules live only in the dashboard.
