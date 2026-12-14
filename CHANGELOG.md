# Changelog

## 1.6.0 (2026-12-14)

- New `aeo`: find the questions buyers ask AI, sample the answers on the engines that matter, log which pages get cited, and fix the pages you control. It uses the two Search Console regexes (RE2) and Bing Webmaster Tools' AI Performance grounding queries to get real questions, keeps named, cited and recommended apart, and measures the same frozen set monthly. It samples by hand or through vendor APIs, never by scripting the consumer apps, and leaves listicle pitching, reviews, Reddit and video to the owner. RayStack's own, no upstream. It names the two shapes that matter (utilities and templates cited instead of buyer pages, or other people's listicles leading), says to put the product sentence on cited tools and calculators, and warns that a noindex page can still be cited before it drops out. It ships a no-dependency script that applies both Search Console filters to a CSV export, and a one-page citation log to fill each month. The router sends AEO and AI-citation requests to it, and it sits with the four SEO skills in the guide. RayStack is now forty skills.

## 1.5.0 (2026-12-14)

- Four SEO skills, adapted from [Illyism/seo-skills](https://github.com/Illyism/seo-skills) (MIT,
  commit a176fe3): `on-page` (technical and on-page check for one page, with the structural
  fixes), `seo-title-optimization` (titles and meta descriptions by intent), `internal-linking`
  (link graph script, orphan and money-page report, contextual links from pages that get traffic)
  and `blog-refresher` (six-phase refresh of one post, approval before the rewrite). They're
  standalone skills like `local-verify`. They edit files, so they work on a branch and end in a pull
  request. A short note at the top of each puts your project's own marketing and brand rules first
  and bans invented numbers and bought links. It also replaces the upstream wording that pointed at
  one paid Search Console tool with "an export, the API or a tool you already have". The router
  sends SEO, title, internal-link and post-refresh requests to them. RayStack is now thirty-nine
  skills.

## 1.4.0 (2026-12-08)

- New `cloudflare-abuse-review`: for a site behind Cloudflare, reads your access logs (or a
  Cloudflare analytics export) to show what scanners and bots send to the origin: `.env`, `.git`,
  WordPress and `.php` probes, empty user agents, floods on login and forms. It checks which of those
  an edge rule already stops (single GET probes, with consent), then writes a rule pack: custom WAF
  rules and one rate limit, sized to your plan (Free allows 5 custom rules and 1 rate limit with a
  10 second window). Every proposed rule is checked against your real routes and logs first, so a
  rule that would have matched a real page, an API client or a webhook is rewritten or dropped. It
  never copies a prefix like `/blog/` from someone else's rules, never lists AWS, Google or Azure
  networks, and always exempts verified bots, webhooks, feeds and `/.well-known/`. Read-only: the
  Cloudflare changes (a Rulesets API call that merges with your current rules, and a rollback line)
  are listed for you to run. It joins the `security` and `infra` scans and `all`, and the router
  picks it for "block scanners", "WAF rules" and "rate limit login". RayStack is now thirty-five skills.

## 1.3.0 (2026-11-06)

- New `dev-refactor`: refactors a whole codebase, or one area, to the end without changing
  what it does. It names the architecture the code already follows and stays inside it,
  runs the suite for a baseline, writes tests for untested code it will touch before any
  change, lists every problem (hidden and needless links, surplus, special cases, DRY and
  SOLID violations) in `docs/refactor/`, fixes them in small commits with the suite green
  after each, and repeats with a fresh reviewer until nothing worth fixing is left. Run it
  with `/raystack project refactor`. Inspired by caldoai's `untangle-codebase` (MIT).
- New `rs`: `/rs` is `/raystack` with a shorter name, so `/rs refactor` and `/rs scan all`
  work. An existing, different `rs` skill is left alone (installer warns; `--force` replaces).
  RayStack is now thirty-four skills.

## 1.2.1 (2026-11-04)

From running `dev-migrate` end to end (a pricing module moved from Express to Go, with the
old code kept until a parity check passed):

- The limits questions (downtime, deadline, data) are asked one at a time. It had asked all
  of them in one numbered list.

## 1.2.0 (2026-11-04)

- New `cve-review`: finds known CVEs in dependencies (osv-scanner and the ecosystem audits,
  with a check that your code reaches the vulnerable function) and software that will
  collect CVEs: end-of-life runtimes and frameworks, old or floating base images, unsupported
  cloud versions, vendored libraries, and no update process. End-of-life dates and the CISA
  known-exploited list are looked up only with consent. Image scans are listed for you to
  run, not run. Run it with `/audit cve`; `/audit security` and `/audit all` include it.
  RayStack is now thirty-two skills.

## 1.1.1 (2026-11-04)

- The installer knows OpenClaw (`--agent openclaw`, `~/.openclaw/skills`) and its earlier
  names Clawdbot and Moltbot (`--agent clawdbot`, `--agent moltbot`).
- README: rows for OpenClaw and the Grok app; Update and Uninstall are their own sections,
  each with a prompt to copy.

## 1.1.0 (2026-11-04)

- New `audit` skill: the entry point for reviews and scans, as `dev` is for building.
  `/audit` recommends reviews for the repo, `/audit security` runs one, and `/audit all` or
  `/audit <type>` runs a scan. `/raystack` still works and now hands reviews to `audit`. It
  is not called `/review` because Claude Code has a built-in `/review`. RayStack is now
  thirty-one skills.
- README install: the global install first, then one collapsible row per agent with its logo
  and a copyable prompt. New rows for the Claude desktop app and the ChatGPT desktop app.

## 1.0.2 (2026-11-03)

- The installer knows 23 agents: Claude Code, Codex, Cursor, Grok Build, Antigravity, Gemini
  CLI, GitHub Copilot, Windsurf, Cline, Kiro, Roo Code, Kilo Code, Amp, Goose, OpenCode, Qwen
  Code, Trae, Junie, Augment, Warp, Zed, OpenHands and Continue. The folders for agents
  RayStack hasn't tested come from the skills CLI's agent table.
- `--agent all` asks at a terminal, for each agent it finds, whether to install there.
  `--yes` skips the questions; agents and CI get every agent found. Agents that read the
  same folder get one copy.
- The README has a global prompt and, for each main agent, a global and a project prompt.
- The README logo and title are centered together.

## 1.0.1 (2026-11-03)

- One install command for everyone:
  `curl -fsSL https://raw.githubusercontent.com/HarunRRayhan/RayStack/main/get.sh | bash`.
  It clones or updates `~/.raystack`, then installs for every agent it finds (Claude Code,
  Codex, Cursor, Grok, OpenCode).
- `install.sh --agent all` does the same from a checkout, and works with `--project` and
  `--uninstall`. Grok gets no copy of its own when it can already read Claude Code's or
  Cursor's skills.
- The README install section starts with that one command, then has a section per agent with
  its script and plugin install.

## 1.0.0 (2026-11-03)

First stable release. Every flow has now run end to end on real codebases: a new project, a
planned and reviewed build to a merge, filling a project's missing docs, and the security,
performance, reliability, frontend, architecture and codebase reviews.

Docs:
- The README opens with a three-step quick start and a table of what to type first.
- New [docs/safety.md](docs/safety.md): what the guard checks and what it doesn't,
  read-only credentials per database and platform, and privacy.
- The guide no longer overstates the guard. It says the guard stays on after a review, and
  adds a glossary.
- Uninstall, project uninstall and plugin updates are documented in one place.

Installer:
- After an install it prints the next step: start a new session and type `/raystack`.
- It warns when `jq` is missing.
- The Grok tip uses the install command that works.
- Project installs record the checkout as `~/...`, so a committed `.claude/skills` no longer
  carries your home path.
- `--uninstall` prints a summary, and `--update` prints its tips once instead of once per
  target.

## 0.9.9 (2026-11-03)

From running `/raystack scan security` on a real Laravel app on Railway and Cloudflare:

- infra-review finds per-service Railway config (`railway.web.json`, any `railway*.json` or
  `railway*.toml`). It had reported the config as missing.
- app-security-review checks whether a client can set its own IP through
  `X-Forwarded-For`. Its fix covers apps behind a platform edge such as Railway, where
  trusting the CDN's IP ranges does not work.

## 0.9.8 (2026-11-03)

From running the dev flow end to end on a small local repo, through plan, build and ship:

- With no git remote, shipping asks to merge into the default branch locally, then runs the
  tests there and reports "merged locally, not deployed". It used to stop at the commit on
  the branch and leave the work unmerged.
- A question asked before more work in the same turn (a hook, a review) is asked again at
  the end, so it is not lost above later messages.

## 0.9.7 (2026-11-03)

From reviewing a real Laravel codebase and checking each finding by hand:

- A claim that something is missing ("no config file") must name the search that found
  nothing. One report said a config file was absent when it was there.
- Findings are rated on what runs today: one that matters only if an unused part gets
  deployed is Low, with the condition in its title.
- Reviews with no cost estimate leave out the "Est. $/mo" line instead of writing "n/a".
- reliability-review checks scheduled commands that post to third parties, not only queued
  jobs, for duplicates when a response is lost.

## 0.9.6 (2026-11-03)

- The dev flow no longer stalls between steps: after the hub and research it goes straight
  on to the next step's first question instead of ending on "next step: dev-prd". It stops
  only at a question or an approval gate.

## 0.9.5 (2026-11-03)

- `install.sh` stages copies one folder deeper, so an agent session open during an install
  no longer lists a temporary `.raystack-tmp.*` skill.

## 0.9.4 (2026-11-03)

- Approval gates (PRD, spec, plan) are one question on their own. Open decisions are asked
  before the gate, never bundled into it.
- With no question tool, the dev flow still asks one question per message and ends the turn.
- `scripts/build-codex-zip.sh` and `docs/publishing.md`: submission kit for the Claude, Cursor
  and OpenAI plugin directories.

## 0.9.3 (2026-11-03)

- Grok: the documented install (`marketplace add`, then `install raystack`) failed. It is now
  `grok plugin install HarunRRayhan/RayStack --trust`; update with `grok plugin update raystack`.
- Codex: update is `codex plugin marketplace upgrade raystack`, then `codex plugin add
  raystack@raystack` again (was a command that does not exist).
- `/raystack update` recognises Codex and Grok plugin folders. Claude, Codex and Grok install
  and update commands were run end to end with throwaway homes.

## 0.9.2 (2026-11-02)

- `install.sh --project [<repo>]` installs into a repo's agent folder (`.claude/skills`,
  `.agents/skills`, `.cursor/skills`...) so the team gets RayStack with the repo.
- `install.sh --update` pulls the latest release and refreshes every global and project
  install made from that checkout (recorded in `~/.raystack-installs`).
- `/raystack update` shows the installed and latest version and runs the right update for how
  RayStack was installed (install.sh, plugin, npx skills).
- README and guide: copy-paste install prompts for each agent, global and per project, and an
  update prompt.
- Guide: dropped the cost section; the agent runs on your own plan.

## 0.9.1 (2026-11-02)

- `docs/guide.md`: how to use RayStack, with a cheat sheet of every command, the new-project,
  existing-project and review flows, scans, what it writes, cost and safety. Linked from the README.
- Router: "CI"/"pipeline", "infra"/"deploys" and "security" route to their reviews.

## 0.9.0 (2026-11-02)

- New `architecture-review`: detects MVC, layered, CQRS, hexagonal/DDD, modular monolith or
  microservices and checks the code follows it.
- New `frontend-review`: components, state and data fetching, re-renders, accessibility, forms,
  bundle and SEO basics for React, Next, Vue, Svelte, Angular and Inertia.
- New `reliability-review`: reliability and availability (timeouts, retries, idempotency,
  queues, degradation, health checks, single points of failure, backups, rollback, SLOs).
- New `codebase-review`: test gaps, complexity hot spots, dead code, duplication, swallowed
  errors, outdated dependencies.
- Plain review commands (`/raystack review architecture`, `review cqrs`, `review frontend`,
  `review reliability`...) and scan types `reliability`, `architecture`, `code`, `frontend`;
  `scan all` includes the new reviews. "review the plan" goes to `dev-review`.
- 30 skills.

## 0.8.0 (2026-11-02)

- Project commands: `/raystack project new|update|gaps|review|migrate`.
- `project new` opens with an intake questionnaire (what, who, problem, v1, never, limits,
  competitors, success), one question per call, before research.
- New `dev-gaps` (`project update`, `project gaps`): lists which of research, PRD,
  architecture, tech specs, plan and decisions an existing project lacks or has drifted from,
  then fills them from the code and the user's answers.
- New `dev-review` (`project review`): read-only mid-build review of architecture, specs, plan
  and ledger against the code, with a ranked report.
- New `dev-migrate` (`project migrate`): moves part of a project to another stack with a
  strangler approach, parity tests and a step-by-step plan.
- 26 skills.

## 0.7.3 (2026-11-02)

- `/raystack new project` and `/raystack project new` start the dev flow on the Full track
  (research, PRD, stack and architecture, spec, plan, build).

## 0.7.2 (2026-11-02)

- Dev flow asks one question per call through the host's question tool (AskUserQuestion in
  Claude Code), logs each answer, then picks the next question from it. Replaces "at most 5
  per round" in research, PRD, spec, plan and hub.

## 0.7.1 (2026-11-02)

- `dev-spec` settles the stack on the Full track (language and framework, monolith or
  services, data store, hosting, auth/jobs/cache, repo layout), logs each choice as a `D-` row
  and opens the architecture overview with a `## Stack` table. Defaults lean simple: one
  modular monolith, one relational database, a managed platform. Standard never re-decides it.
- `dev` Full track: research covers the market and the stack options.

## 0.7.0 (2026-10-31)

- `/raystack scan <type>` runs a set of reviews as one job (security, performance, scalability,
  infra, aws, database, all) with one consent call, and writes a combined summary,
  `reviews/YYYY-MM-DD-scan-<type>.md`. The router only picks Scan when the request starts with
  "scan" or uses a scan phrase, so "build a barcode scan screen" still goes to `dev`.
- New `performance-review`: read-only review of app speed, with a ranked findings report.
- New `pipeline-security-review`: read-only review of CI/CD pipelines, workflows, Dockerfiles
  and the supply chain.
- `app-security-review` gains security logging, a secret scan, a code scan and osv-scanner.
- Scanners and guard: six scanners (gitleaks, semgrep, osv-scanner, zizmor, actionlint,
  hadolint) run in safe read forms only. gitleaks runs only with RayStack's config. checkov and
  trivy are left for you to run. `gh` is limited to a read allow-list (it was unguarded before
  this release). Shell comments and zsh glob operators are denied.
- Routed reviews skip only the questions the router asked and passed; any target the router did
  not pass is still asked.

## 0.6.5 (2026-10-31)

- `dev-build`: when a subagent tool exists, the controller never writes task code itself,
  never leaves a fix unreviewed and never counts a task review as the final review, even
  when other instructions say to do the least possible. Found in a live trial where a
  minimal-work plugin led the agent to skip those steps.
- `dev-build`: when the host can start agents but denies them the tools they need, the
  controller implements the task inline, logs why, and still sends the review to a
  read-only reviewer when one can run.

## 0.6.4 (2026-10-30)

- `/raystack` and `dev`: once you ask for the flow, its steps run even when another plugin,
  hook or instruction says to do the least possible. Those rules still shape the code, and
  subagents are told the same. Only you can drop a step.
- Quick track: the review must be a fresh reviewer subagent whenever the host has a subagent
  tool. Reviewing inline is now only for hosts without one.

## 0.6.3 (2026-10-30)

- `dev-build`: with no git remote, the ledger now ends with `Committed: <commit> on <branch>
  (no remote, not merged)` instead of `Shipped:`. `Shipped:` now always means merged. Session
  resume treats either line as finished. Found in a live Standard-track trial.

## 0.6.2 (2026-10-29)

- `install.sh` now removes skills that earlier versions installed but RayStack no longer ships
  (the old blog skills), on install and on `--uninstall`. It only removes folders it installed
  itself (marker or link into the checkout); same-named folders of your own are left alone.

## 0.6.1 (2026-10-29)

- Quick track: the separate review is now mandatory, even for a one-line fix. The behaviour
  note can live in the reply for tiny fixes. With no git remote, ship stops at the commit.

## 0.6.0 (2026-10-29)

- Removed the blog writing skills: `blog`, `blog-topics`, `blog-draft`, `humanize` and
  `blog-cover`. RayStack now focuses on development and read-only reviews.
- `/raystack` is now the entry point for everything: it hands build work to `dev`, runs the
  review flow for audits, and asks which one when the request is unclear.
- `install.sh` installs and uninstalls twenty-one skills. It leaves the old blog skills in place;
  remove them by hand: `rm -rf ~/.claude/skills/{blog,blog-topics,blog-draft,humanize,blog-cover}`
  (use your agent's skills folder).

## 0.5.0 (2026-10-29)

- New development flow, seven skills: `dev` (entry point), `dev-hub`, `dev-research`, `dev-prd`,
  `dev-spec`, `dev-plan` and `dev-build`. Three tracks by size: Quick (a bug or small change),
  Standard (one slice) and Full (a new product). Decisions go in `DECISIONS.md` and are never
  asked twice. The build uses a fresh implementer and reviewer per task, a ledger so a stopped
  run resumes, and a final review.
- The `raystack` router hands development requests to `dev`.
- `principle-ship` also checks that the docs still match the code.
- `install.sh` installs and uninstalls twenty-six skills.

## 0.4.1 (2026-10-29)

- New `aws-readonly-setup`: when no read-only AWS profile works, the agent signs you in with
  `aws login`, creates a `raystack-readonly` role with `ReadOnlyAccess` plus an inline deny on data reads
  (S3 objects, secrets, SSM parameters, table rows, function code), adds the profile and proves
  it can read config but not data or writes. One IAM change, asked first, no access keys. The
  router offers it, and the review contract points every AWS review to it.
- `install.sh` installs and uninstalls nineteen skills.

## 0.4.0 (2026-10-28)

- New `app-security-review`: the seventh read-only review. It reads app code for authorization, injection, secrets and session bugs. It never sends requests to a running app. Dependency audits run only with your live consent.
- New `local-verify`: a playbook for checking a user-facing change in a real local browser. `principle-ship` calls it. It never edits `.env`, never touches production or shared databases, and says so when no browser tool is available.
- The review guard allows dependency audits, only in forms that run no repo code: `npm audit`, `composer audit`, `pip-audit` and `bundle-audit check`. Each must be the bare command name, not a path.
- The guard watches only the CLIs it lists, so `python -m pip_audit` is not covered. That is an accepted residual.
- `install.sh` installs and uninstalls eighteen skills.

## 0.3.3 (2026-10-28)

From the first real run (five reviews on a Terraform repo):

- A review run by the router no longer mentions the PDF; the router offers it once at the end.
- The router passes earlier reports to each later review, so a finding already filed gets a
  one-line `see <report>` reference instead of a duplicate entry. `database-review` runs before
  `infra-review`.

## 0.3.2 (2026-10-28)

- Fix: in Claude Code, reviews from an installed skill (`npx skills add`, `install.sh`, or a
  project's `.claude/skills/`) blocked every shell command. Claude Code points
  `CLAUDE_PLUGIN_ROOT` at the skill's own folder, so the hook now finds the guard in the sibling
  `raystack` skill. Confirmed live in Claude Code for a project install and a plugin install.
- `install.sh` no longer rewrites the hook, and `--link` installs now keep the guard working.

## 0.3.1 (2026-10-28)

- One-command install for any agent: `npx skills add HarunRRayhan/RayStack -g -a claude-code`.
- The review guard hook now falls back to `~/.claude/skills/` when `CLAUDE_PLUGIN_ROOT` is unset,
  so a global install keeps the guard working instead of blocking every shell command.

## 0.3.0 (2026-10-28)

Five content skills: write a blog post in your own voice, from topic to draft and cover. The flow
stops at a draft and a cover. It never publishes.

- `blog`: entry skill. Sets up your voice file, then runs the flow below.
- `blog-topics`: scores ideas from repo lessons, current news and your ideas file, shows the top
  10 and waits for your pick.
- `blog-draft`: writes the post as a draft in your voice, in the repo's own post format.
- `humanize`: rewrites AI-sounding prose. Adapted from Harun's own humanizer skill.
- `blog-cover`: renders a cover image from an HTML card with headless Chrome and node
  (`sips` or ImageMagick for a JPG).
- Voice file: `.raystack/voice.md` at the repo root, else `~/.raystack/voice.md`. The repo wins.
  Harun's worked example is in `skills/blog/references/voice-example.md` and is never used as
  your voice.
- `install.sh` installs and uninstalls sixteen skills. The router points blog requests at `blog`.

## 0.2.0 (2026-10-28)

Four principle skills. The agent loads them by itself when a task fits; they aren't reviews.

- `principle-ship`: done means PR, self-reviewed diff, green CI, merge, and a deploy confirmed
  live. `.raystack.json` (repo root, else `~/.raystack.json`) sets `ship.autoMerge` (default
  `false`: ask before merging) and `ship.deployCheck`.
- `principle-smallest-change`: reuse first, no speculative code, finish every caller and test,
  `shortcut: <limit>, <when to upgrade>` comments for known limits.
- `principle-ask-with-question-tool`: ask through the native question tool, at most 4 batched
  questions, recommended option first.
- `principle-secrets-layout`: `.secrets/<service>.env` with committed `.example` templates, a
  seed script, never print a value.
- `install.sh` installs and uninstalls eleven skills. The router lists the principles.
- `check-skills.sh` keeps each principle under 40 lines with an "Apply when" description.

## 0.1.1 (2026-10-28)

Read-only guard fixes.

- SQL statements with comments are blocked (`--`, and `#` for MySQL, MariaDB, mycli and usql).
  A comment could hide the gap between a function name and `(`.
- CLI names now match inside hyphenated or slashed words (`npx aws-cdk deploy`,
  `docker run amazon/aws-cli ...`). Package runners (`npx`, `bunx`, `uvx`, `pnpm dlx`,
  `yarn dlx`, `npm exec`, `pipx run`) and `docker run`/`podman run` are blocked during a review.
- `kubectl get --raw` is blocked, and secret paths after `/` or `,` are caught.
- `terraform show` and `terraform state show` are blocked (they print attribute values).
  `state list` still works.
- Commands that print credentials are blocked: AWS token and password reads (`ecr get-login-password`,
  `sts get-session-token`, `ec2 get-password-data` and more), `az ... keys list`, and
  `helm get values|all|manifest`.
- More tools are blocked outright: `vc`, `ntl`, `cdktf`, `sst`, `amplify`, `copilot`, `dropuser`,
  `createuser`, `pg_dump`, `pg_dumpall` and `pg_restore`.
- Container CLIs (`docker`, `podman`, `nerdctl`, compose) are a read allow-list: `ps`, `images`,
  `image ls`, `version`, `info`, `system df`, `stats --no-stream`, `logs --tail N` (N at
  most 200) and `compose ps|ls|images|logs|config --services`. No flags before the subcommand, and
  no `NAME=value`, `export` or `set` in the same command. `docker inspect` and `docker image inspect` are blocked (env vars).
- Shells, `env`, `ssh`, `scp`, `sftp` and `mosh` are blocked as any word in a command, so
  `sh -c "..."` or a remote command can't hide what runs.
- `kubectl describe`/`oc describe` only for nodes, services, ingress, events and namespaces
  (workload kinds print literal env values).
- `npm` allows only `ls`, `list`, `view`, `outdated`, `audit` (no `fix`), `why`, `explain` and
  `--version`. `yarn`, `pnpm` and `bun` allow only `--version` (they run package.json scripts for
  unknown verbs).
- Cloud ops whose names look secret-ish (secret, password, token, credential, keys list,
  connection string, decrypt, ...) are blocked unless on a short metadata-only list (`kms
  list-keys`, `secretsmanager list-secrets`, `iam list-access-keys`, `gcloud secrets list`, ...).
  `--with-decryption`, `--include-value`, `--cli-input-*` and `--generate-cli-skeleton` are blocked
  by prefix, and on aws any `--` flag of 3+ characters that abbreviates them is blocked.
- Reads that return env vars, user data or passwords are blocked outright: `ssm get-parameter*`,
  Lambda function configs and lists, `ecs describe-task-definition`, launch template data and
  versions, `glue get-connection(s)`, `cognito-idp describe-user-pool-client` and userData
  attributes. Checklist steps that used them are now commands for you to run.
- `kubectl get` takes only allow-listed flags, and `-o` only `json`, `yaml`, `wide`, `name`,
  `jsonpath=` or `custom-columns=`. No `-f`, `-k`, `-R`, `-w` or `--raw`.
- `helm`: `list`, `history` and `status` only in table form, `status` only with `--hide-notes`,
  `get metadata` only, and no `template`.
- The review contract notes that logs can hold secrets and must be redacted before quoting.

## 0.1.0 (2026-10-28)

First public release.

- Seven skills: `raystack` (the router), `aws-billing-review`, `aws-security-review`,
  `aws-bottleneck-review`, `infra-review`, `scaling-review` and `database-review`.
- A shared review contract and report template. Every review writes
  `reviews/YYYY-MM-DD-<skill>.md` with ranked findings, evidence, fixes and est. $/mo.
- A read-only guard hook that blocks mutating cloud and database commands during a review.
  It switches on automatically in Claude Code.
- `report-pdf.sh` to export a report as PDF.
- Plugin manifests for Claude Code, Cursor and Codex. Grok Build reads the Claude ones (unverified).
- `install.sh` for any agent that reads `SKILL.md` folders.
