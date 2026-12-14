# RayStack guide

How to use RayStack day to day.

## Install and update

Install for the coding agents on your machine. It finds them and asks, for each one, whether
to install there:

```bash
curl -fsSL https://raw.githubusercontent.com/HarunRRayhan/RayStack/main/get.sh | bash
```

Then start a new agent session. Add `-s -- --yes` after `bash` to install for every agent
found without asking (what a prompt should use, since an agent can't answer), `-s -- --agent
codex` for one agent, or `--project .` to install into the current repo. Prompts for each agent
and all supported agents are in the [README](../README.md#install).

To update after a release, type `/raystack update`, or run `~/.raystack/install.sh --update`.
That refreshes every global and project install made from `~/.raystack`.

RayStack has one front door, `/raystack` (`/rs` is the same, shorter), and two entry points behind it: `/dev` for building
and `/audit` for reviews. Type any of them with a few words and it routes you. There are three
things you can do:

1. **Start a new project**: questions, research, PRD, architecture, specs, plan, build.
2. **Work on an existing project**: fill missing docs, review the design mid-build, migrate
   part of the stack, or build the next feature.
3. **Review a codebase**: read-only reviews and scans, each a ranked report with a fix per
   finding.

## Cheat sheet

| You want to | Type |
| --- | --- |
| Start a new product | `/raystack new project` (or `/raystack project new`) |
| Add missing PRD, architecture, specs, plan to an existing repo | `/raystack project update` (or `project gaps`) |
| Check the architecture and plan against the code mid-build | `/raystack project review` |
| Move part of the project to another stack | `/raystack project migrate` |
| Refactor the code: DRY, SOLID, missing unit tests, same architecture | `/raystack project refactor` (or `/rs refactor`) |
| Build a feature or fix a bug the reviewed way | `/raystack build <what>` or `/raystack fix <what>` |
| See where a project stands | `/raystack where are we` |
| Review the architecture (MVC, CQRS, layers) | `/audit architecture` (or `/audit cqrs`, `/audit mvc`) |
| Review the frontend | `/audit frontend` |
| Find N+1 queries and slow endpoints | `/audit n+1` (or `/audit performance`) |
| Review the database | `/audit database` |
| Check reliability and availability | `/audit reliability` (or `/audit availability`) |
| Check what breaks at 10x load | `/audit scalability` |
| Check code health and tech debt | `/audit codebase` |
| Security review of the app code | `/audit security` |
| Review CI/CD and GitHub Actions | `/audit pipeline` |
| Review deploys, backups, rollback | `/audit infra` |
| Review AWS cost, security or bottlenecks | `/audit my AWS bill` (or `AWS security`, `AWS bottlenecks`) |
| Run several reviews as one job | `/audit all` or `/audit <type>` (see [Scans](#scans)) |
| Let RayStack suggest reviews for this repo | `/audit` |
| Check one page for on-page SEO and fix its structure | `/on-page` |
| Rewrite page titles and meta descriptions | `/seo-title-optimization` |
| Find orphan pages and add internal links | `/internal-linking` |
| Refresh an old post | `/blog-refresher` |
| Measure AI citations and fix the pages AI quotes | `/aeo` |
| Update RayStack to the latest release | `/raystack update` |

With a plugin install, a single skill is `/raystack:<name>`, e.g. `/raystack:frontend-review`.
With `install.sh` it is the bare name, e.g. `/frontend-review`.

## Start a new project

Run this in an empty folder (or a new repo):

```
/raystack new project
```

What happens, step by step. RayStack stops after each step for your approval.

1. **Intake.** Up to eight questions, one at a time, each with a recommended answer: what you
   are building, who it is for, the problem, what v1 must do, what it must never do, your
   limits (deadline, budget, stack you know, hosting, compliance), competitors, and how you
   will know it worked. Answer "not sure" when you are; it becomes an open item, not a guess.
2. **Project files.** `AGENTS.md`, `DECISIONS.md` and the `docs/` folders. Asks once whether
   the product is one repo or several.
3. **Research.** Notes on the market and on stack options, with a source beside every fact.
4. **PRD.** More questions, one at a time, until it can write goals, non-goals, anti-goals and
   numbered behaviours (`B-001` ...) that can each be tested.
5. **Architecture.** Settles the stack: language and framework, monolith or services, data
   store, hosting, auth/jobs/cache, repo layout. Defaults lean simple (one modular monolith,
   one relational database, a managed host). Each choice is logged with its reason.
6. **Tech specs.** One spec per area (data model, API, jobs, auth...), each naming the
   behaviours it serves.
7. **Plan.** Tasks for the first slice, each covering behaviours and naming its tests.
8. **Build.** A fresh agent builds each task and another reviews it. A ledger tracks progress,
   so a stopped build resumes where it left off. It ends in a PR, green CI and a merge.

Every answer you give lands in `DECISIONS.md` and is never asked again.

## Work on an existing project

**Fill the gaps.** In a repo that has code but no docs:

```
/raystack project update
```

It shows a table of what exists and what is missing or out of date (research, PRD,
architecture, specs, plan, decisions), then asks whether to fill all of it. It writes the
PRD from what the code does today, the architecture and specs as built, and asks you only
what code cannot tell (who it is for, goals, what it must never do). It writes documents
only, never code.

**Review the design mid-build.**

```
/raystack project review
```

Read-only. Checks the architecture, specs, plan and ledger against the code: parts the docs
name that the code lacks (and the reverse), decisions the code breaks, behaviours with no
task or test, over-design, tasks marked done with no commit. Writes
`reviews/YYYY-MM-DD-project-review.md`, and offers to replan.

**Migrate part of the stack.**

```
/raystack project migrate
```

Asks what part, to what (say, the pricing module to Rust), why, and your limits (downtime,
deadline, data). Then maps what the part does today, researches the target, and writes a
migration spec: the new part runs beside the old one, the same tests run against both, and
traffic moves in steps. The old code is deleted last. Then a plan, and the build after you
approve it.

**Build the next feature or fix a bug.** `/raystack build <feature>` or `/raystack fix <bug>`.
RayStack picks a track by size: Quick (fix, test, review, ship), Standard (spec, plan, build)
or Full (a new product).

## Review a codebase

Every review is read-only. It never edits code and never changes anything live. It writes a
report to `reviews/YYYY-MM-DD-<review>.md` with:

- an executive summary and the inputs it used or lacked;
- findings ranked Critical, High, Medium, Low, each with file:line evidence and a suggested fix;
- what it checked and found clean;
- commands for you to run when it needs something it is not allowed to run.

It offers a PDF at the end.

| Review | Looks at |
| --- | --- |
| `architecture-review` | Which pattern the code uses (MVC, layered, CQRS, hexagonal/DDD, modular monolith, microservices) and whether it is followed: fat controllers, a query side that writes, layer leaks, import cycles, god classes, shared databases between services |
| `frontend-review` | React, Next, Vue, Svelte, Angular, Inertia: component size, data fetching and waterfalls, re-renders, list keys, accessibility, forms and error states, bundle, SEO basics, unsafe HTML |
| `performance-review` | N+1 queries, unbounded queries, slow work in the request path, missing timeouts and caching, payload and bundle size |
| `database-review` | Queries, indexes, migrations, backups, connections, bloat (Postgres, MySQL, Redis, DynamoDB, SQLite) |
| `reliability-review` | Timeouts, retries, double charges and idempotency, queues and dead letters, graceful degradation, health checks, single points of failure, backups and restore, rollback, SLOs and alerts |
| `scaling-review` | What breaks first at 10x and 100x load |
| `codebase-review` | Test gaps on core paths, big files that change often, dead code, duplicated business rules, swallowed errors, outdated or abandoned dependencies |
| `app-security-review` | Authorization and IDOR, injection, secrets in code and git history, sessions, security logging, vulnerable dependencies |
| `cve-review` | Known CVEs in dependencies (osv-scanner and the ecosystem audits, with reach checked in your code), end-of-life runtimes and frameworks, base images, pinned cloud versions, vendored libraries, and whether anything opens update PRs. Image scans (`trivy`) are listed for you to run, not run |
| `cloudflare-abuse-review` | Scanner and bot traffic behind Cloudflare, read from your access logs: `.env`, `.git` and WordPress probes, empty user agents, hosting-network traffic, floods on login and forms. Checks each proposed WAF rule against your real routes and logs, then writes a rule pack (custom rules and one rate limit, sized to your plan) for you to apply |
| `pipeline-security-review` | GitHub Actions and GitLab CI, pinned actions, workflow permissions, Dockerfiles, IaC, lockfiles and supply chain |
| `infra-review` | Deploys, rollback, backups, monitoring and exposure on any platform |
| `aws-billing-review`, `aws-security-review`, `aws-bottleneck-review` | AWS spend ($/mo savings), IAM and exposure, throttling and limits |

**Live access.** Some reviews can read a live database or cloud account, only after you say
yes, and only with read-only access. Say no and they work from the code and config, marking
findings that need live data as `(unconfirmed)`. For AWS, `aws-readonly-setup` creates a
read-only profile.

**Fixing findings.** Reviews never fix. To act on a report, ask RayStack to fix it
(`/raystack fix the findings in reviews/...`). Fixes then go through the reviewed build flow.

## Check a page for search

Five skills for a site's own pages. Unlike the reviews, they edit files, so the review guard isn't on. Run them on a branch and end in a pull request you approve.

| Skill | Use it for |
| --- | --- |
| `on-page` | One page or template: server-rendered HTML, indexability, title, H1, a direct lead, question headings, a real table. Fixes the structure it finds |
| `seo-title-optimization` | Titles and meta descriptions. Uses your Search Console numbers when you have them, and says so when you don't |
| `internal-linking` | Builds the link graph with a script, lists orphan pages and money pages with few inbound links, then adds contextual links from the posts that get traffic |
| `blog-refresher` | One stale post: audit, gap analysis against what ranks, an approval step, then the rewrite |
| `aeo` | The AI answer side: harvest the questions buyers ask assistants, sample the answers, rank the cited pages, and fix the pages you control. Outreach stays with you |

Your project's own rules come first. If the repo has a marketing or brand rules file, a weekly change budget or a ban on some kind of link, the skills read it and follow it. They don't invent numbers, prices, customers or reviews, and they don't buy or swap links. The statistics quoted inside the skills are the upstream author's, and RayStack hasn't checked them. The four SEO skills are adapted from [Illyism/seo-skills](https://github.com/Illyism/seo-skills) (MIT); `aeo` is RayStack's own.

## Scans

`/audit <type>` (or `/raystack scan <type>`) runs several reviews as one job. It asks its questions once at the
start and skips reviews with nothing to look at. Each review writes its own report; when two
or more ran, it also writes one merged, ranked summary, `reviews/YYYY-MM-DD-scan-<type>.md`.

| Type | Runs |
| --- | --- |
| `security` | app security, CVEs, pipeline security, Cloudflare abuse protection, AWS security, infra |
| `performance` | performance, database, AWS bottlenecks |
| `scalability` | scaling, database |
| `reliability` | reliability, database, scaling, infra |
| `architecture` | architecture, codebase |
| `code` | codebase, architecture, frontend |
| `frontend` | frontend, performance |
| `infra` | infra, pipeline security, Cloudflare abuse protection, AWS security, AWS bottlenecks |
| `aws` | the three AWS reviews |
| `database` | database |
| `cve` | cve |
| `all` | every review that fits the repo |

## What RayStack writes

| Path | What |
| --- | --- |
| `DECISIONS.md` | Every decision, dated, with how to confirm it. Never asked twice |
| `AGENTS.md` | How agents should work in this repo |
| `docs/research/` | Dated research notes |
| `docs/prd/` | The PRD and its numbered behaviours |
| `docs/architecture/` | System overview with the Stack table |
| `docs/tech-spec/` | One spec per area, plus migration specs |
| `docs/plans/` | Plans and their ledgers |
| `reviews/` | Review and scan reports |

## Safety

- In Claude Code, reviews run behind a guard that checks cloud CLIs, database clients, deploy
  tools, package runners and scanners, and lets only their read forms through. It does not
  check other tools, the agent's file reads or repo scripts, and other agents don't enforce
  it, so give reviews read-only credentials.
- The guard stays on for the rest of the session after a review. Start a new session before
  you build or run tests.
- Scanners (gitleaks, semgrep, osv-scanner, zizmor, actionlint, hadolint) run only when you
  have installed them. RayStack never installs anything.
- Secrets: reviews are told never to open `.env` files or print secret values. That is a rule
  they follow, not something the guard enforces.
- What is checked and what isn't, read-only credentials per platform, and privacy:
  [safety.md](safety.md).

## Troubleshooting

- **"guard missing" or every command blocked:** install `jq`; the guard needs it.
- **`npm test`, `$` or a redirect is blocked after a review:** the guard stays on for the
  session. Start a new session.
- **`/raystack` is not found right after install:** start a new agent session; skills load at
  startup.
- **A command is not found:** with a plugin install, prefix skills with `raystack:`.
- **It asked the same question twice:** check `DECISIONS.md`. A settled row is never asked
  again; if it is missing there, the answer was not logged.
- **A build stopped:** run `/raystack where are we`. It resumes from the ledger.

## Words used here

| Word | Meaning |
| --- | --- |
| PRD | Product requirements document: what to build, for whom, and what it must never do |
| Behaviour, `B-001` | One numbered, testable thing the product must do. Specs, tasks and tests name them |
| Slice | One piece of a feature that can be built, tested and shipped on its own |
| Track | How much process a piece of work gets: Quick, Standard or Full |
| Ledger | The build's progress table in `docs/plans/`, so a stopped build can resume |
| Hub | The folder holding `AGENTS.md`, `DECISIONS.md` and `docs/`; a code-free hub serves several repos |
| Guard | The hook that checks shell commands during a review (Claude Code only) |
| `(unconfirmed)` | A finding drawn from code or config that needs live data to prove |
