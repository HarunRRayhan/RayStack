#!/usr/bin/env bash
# Each review skill links the shared contract, its checklist and the guard hook.
# The entry skill names all nine reviews and the scan types. The router hands development to dev.
cd "$(dirname "$0")/.." || exit 1
# shellcheck source=/dev/null
. ./tests/lib.sh

REVIEWS=(aws-billing-review aws-security-review aws-bottleneck-review infra-review scaling-review database-review app-security-review performance-review pipeline-security-review architecture-review frontend-review reliability-review codebase-review cve-review cloudflare-abuse-review)
CONTRACT='../raystack/references/review-contract.md'
# shellcheck disable=SC2016  # literal text expected in the frontmatter
HOOK='for f in "${CLAUDE_PLUGIN_ROOT}/skills/raystack/hooks/readonly-guard.sh" "${CLAUDE_PLUGIN_ROOT}/../raystack/hooks/readonly-guard.sh" "$HOME/.claude/skills/raystack/hooks/readonly-guard.sh"; do [ -x "$f" ] && exec "$f"; done; echo "RayStack review is read-only: guard missing" >&2; exit 2'

check() { # check <description> <command...>
  local d=$1; shift
  if "$@"; then pass "$d"; else fail "$d"; fi
}

check "guard hook exists" test -f skills/raystack/hooks/readonly-guard.sh

for s in "${REVIEWS[@]}"; do
  f="skills/$s/SKILL.md"
  if [ ! -f "$f" ]; then fail "missing $f"; continue; fi
  check "$s links the contract" grep -qF "$CONTRACT" "$f"
  check "$s contract path resolves" test -f "skills/$s/$CONTRACT"
  check "$s links references/checklist.md" grep -qF 'references/checklist.md' "$f"
  check "$s checklist exists" test -f "skills/$s/references/checklist.md"
  check "$s has the guard hook command" grep -qF "$HOOK" "$f"
done

# app-security-review carries its finding bar and its code-only and audit-skip rules.
app=skills/app-security-review/SKILL.md
if [ -f "$app" ]; then
  check "app-security-review needs a concrete exploit" grep -qF 'concrete exploit' "$app"
  check "app-security-review has Worth hardening" grep -qF 'Worth hardening' "$app"
  check "app-security-review never sends requests" grep -qF 'never sends requests' "$app"
  check "app-security-review skips audits with no lockfile" grep -qF 'no lockfile' "$app"
fi

# scanner rules (contract) and app-security extensions
rc=skills/raystack/references/review-contract.md
for t in Scanners 'never install' '--redact' checkov; do
  check "contract contains: $t" grep -qF -- "$t" "$rc"
done
sc=skills/raystack/references/scanners.md
check "scanners.md exists" test -f "$sc"
check "contract links scanners.md" grep -qF 'references/scanners.md' "$rc"
check "app-security SKILL links scanners.md" grep -qF 'raystack/references/scanners.md' "$app"
check "app-security checklist links scanners.md" grep -qF 'raystack/references/scanners.md' skills/app-security-review/references/checklist.md
for t in '--metrics off' 'osv-scanner scan --no-call-analysis=go -r --format json .' 'zizmor --offline' 'brew install gitleaks semgrep osv-scanner zizmor actionlint hadolint' 'command not found' 'realpath' 'zizmor --offline .' 'hadolint Dockerfile' "grep -rl '[g]itleaks:allow'" '| jq'; do
  check "scanners.md contains: $t" grep -qF -- "$t" "$sc"
done
for t in osv-scanner 'Blind spot'; do
  check "app-security-review contains: $t" grep -qF -- "$t" "$app"
done
check "app-security-review is 120 lines or fewer" test "$(wc -l < "$app")" -le 120
# gitleaks dir reads ignored files too: only tracked hits count, in a form the guard allows.
for f in "$sc" skills/app-security-review/references/checklist.md; do
  check "$(basename "$f"): gitleaks hits filtered to tracked files" grep -qF 'git ls-files -- .' "$f"
done
check "scanners.md: findings exit non-zero, not a failure" grep -qF 'not a failure' "$sc"
check "scanners.md: osv-scanner offline is not clean" grep -qF 'Offline,' "$sc"
check "app-security-review: osv and npm/composer counted once" grep -qF 'count a package once' "$app"
# Contract lists every tokenizer rule agents hit: ^, # anywhere, gh as a monitored name.
# shellcheck disable=SC2016  # backticks are literal
for t in '< > { } ^`' 'unquoted `#` anywhere' "git show 'HEAD^'" "'[g]h-pages'" 'Scanner names and `gh` are monitored'; do
  check "contract contains: $t" grep -qF -- "$t" "$rc"
done
check "README names the scanners the guard checks" grep -qF 'The six' README.md
for t in 'Security logging' 'Secret scan' 'Code scan'; do
  check "app-security checklist contains: $t" grep -qF -- "$t" skills/app-security-review/references/checklist.md
done

# performance-review: same shape as the other reviews, with its own checklist items.
pf=skills/performance-review/SKILL.md
pc=skills/performance-review/references/checklist.md
if [ -f "$pf" ]; then
  check "performance-review is 120 lines or fewer" test "$(wc -l < "$pf")" -le 120
  for t in database-review scaling-review aws-bottleneck-review; do
    check "performance-review names $t" grep -qF -- "$t" "$pf"
  done
else
  fail "missing $pf"
fi
if [ -f "$pc" ]; then
  for t in 'N+1' pagination timeout cache memory payload bundle; do
    check "performance checklist contains: $t" grep -qiF -- "$t" "$pc"
  done
else
  fail "missing $pc"
fi
check "scaling checklist names performance-review" grep -qF 'performance-review' skills/scaling-review/references/checklist.md

# pipeline-security-review: same shape as the other reviews; CI, containers, IaC, supply chain.
ps=skills/pipeline-security-review/SKILL.md
psc=skills/pipeline-security-review/references/checklist.md
if [ -f "$ps" ]; then
  check "pipeline-security-review is 120 lines or fewer" test "$(wc -l < "$ps")" -le 120
  for t in zizmor actionlint hadolint osv-scanner checkov trivy aws-security-review infra-review app-security-review \
    'raystack/references/scanners.md' 'reviews/YYYY-MM-DD-pipeline-security-review.md' 'Worth hardening' 'Commands for you to run' \
    'gh api repos/OWNER/REPO/branches/BRANCH/protection'; do
    check "pipeline-security-review contains: $t" grep -qF -- "$t" "$ps"
  done
  for t in 'not logged in (exit 4)' 'not GitHub'; do
    check "pipeline-security-review: gh fallback for $t" grep -qF -- "$t" "$ps"
  done
else
  fail "missing $ps"
fi
if [ -f "$psc" ]; then
  for t in pull_request_target workflow_run 'github.event.pull_request.head' 'permissions:' write-all '[0-9a-f]{40}' \
    'self-hosted' 'token.actions.githubusercontent.com:sub' '.gitlab-ci.yml' USER latest ARG \
    '(curl|wget)[^|]*[|]' issue_comment 'workflow_run)[^ ]*' 'canonical: false' \
    'npm ci' Dependabot Renovate 'branch protection' aws-security-review; do
    check "pipeline checklist contains: $t" grep -qF -- "$t" "$psc"
  done
  # Each grep the checklist gives, with the line it must catch and the line it must not.
  # shellcheck disable=SC2016  # ${{ }} and $( ) are sample text
  while IFS=$'\t' read -r fl re yes no; do
    check "pipeline checklist has grep: $re" grep -qF -- "$re" "$psc"
    check "grep $re catches: $yes" grep -q"$fl"E -- "$re" <<< "$yes"
    check "grep $re skips: $no" test -z "$(grep "-$fl"E -- "$re" <<< "$no" | grep -viE -- '--checksum=')"
  done <<'ROWS'
s	pull/[^/]*/head	git fetch origin pull/${{ github.event.issue.number }}/head	git fetch origin main
s	subjects *= *[[][^]]*[*]	  subjects = ["org/app:*"]	  subjects = ["repo:org/app:ref:refs/heads/main"]
x	 *kind: *"?Secret"? *(#.*)?	  kind: "Secret" # creds	kind: SecretProviderClass
i	^ *ADD +(--[^ ]+ +)*([[] *")?https?://	  add ["https://x.example/a.sh", "/a.sh"]	ADD --checksum=sha256:ab https://x.example/a.tgz /a.tgz
w	(curl|wget)[^|]*[|] *(tee +[^|]*[|] *)?(sudo +(-[A-Za-z]+ +)*)?(ba|z)?sh	curl -fsSL https://x.example/i | tee i.sh | sh	curl -fsSL https://x.example/i | sha256sum
s	"canonical" *: *false	"canonical": false	"canonical": true
ROWS
else
  fail "missing $psc"
fi

entry=skills/raystack/SKILL.md
aud=skills/audit/SKILL.md
if [ -f "$entry" ] && [ -f "$aud" ]; then
  for s in "${REVIEWS[@]}"; do
    check "audit names $s" grep -qF "$s" "$aud"
  done
  # shellcheck disable=SC2016  # literal backticks
  check "raystack hands reviews to audit" grep -qF '`audit`' "$entry"
  check "audit is 120 lines or fewer" test "$(wc -l < "$aud")" -le 120
  check "raystack is 120 lines or fewer" test "$(wc -l < "$entry")" -le 120
  # shellcheck disable=SC2016  # literal backticks, not a command substitution
  check "raystack names dev" grep -qF '`dev`' "$entry"
else
  fail "missing $entry"
fi

# scan: the router names the command, every type, the summary skill name and the skipped list.
# shellcheck disable=SC2016  # literal backticks
if [ -f "$aud" ]; then
  for t in 'scan <type>' 'scan-<type>' skipped security performance scalability infra aws database all; do
    check "raystack scan contains: $t" grep -qF -- "$t" "$aud"
  done
  scans=skills/raystack/references/scans.md
  check "audit links scans.md" grep -qF 'raystack/references/scans.md' "$aud"
  check "scans.md exists" test -f "$scans"
  for t in 'security-review*' 'aws-bottleneck-review*' 'database-review*' 'infra-review*' 'one merged entry' 'see <report>' 'skipped'; do
    check "scans.md contains: $t" grep -qF -- "$t" "$scans"
  done
  for s in "${REVIEWS[@]}"; do
    check "scans.md names $s" grep -qF "$s" "$scans"
  done
  # B-003/B-004: one consent call per scan, type asked with `all` recommended, review pick skipped.
  for t in '`all` (Recommended)' 'missing or unknown' 'Skip step 2' 'ONE question-tool call' \
    'Network scanners' 'Targets' 'Only offer AWS setup when AWS signals' 'Pass the answers to every review' \
    'listed as skipped' 'Scaling signals' 'not findings'; do
    check "scans.md contains: $t" grep -qF -- "$t" "$scans"
  done
  check "scans.md all row has a full run order" grep -qE '^\| all \| `app-security-review\*`.*`scaling-review\*`.*`aws-billing-review\*`' "$scans"
  check "router: type and consent come from scans.md" grep -qF 'Type and consent' "$aud"
  check "router: scan skips no step it still claims" bash -c '! grep -qF "reuses steps 1 to 4" "$1"' _ "$aud"
  check "router: full audit and check everything mean all" grep -qE '"full audit", "check everything".*`all`' "$aud"
  check "router: ledger only when not clearly a review or scan" grep -qF 'not clearly a review or scan' "$entry"
  check "router: scan rule comes before the ledger rule" test "$(grep -n 'The request starts with "scan"' "$entry" | cut -d: -f1)" -lt "$(grep -n 'unfinished ledger' "$entry" | cut -d: -f1)"
  check "router: live access offers at most 2 profiles" grep -qF 'at most 2' "$aud"
  check "router: no-signals fallback is not for scans" grep -qF 'not in a scan' "$aud"
  check "router: routed consent covers scanners and targets" grep -qF 'scanners, targets' "$aud"
  contract=skills/raystack/references/review-contract.md
  # A routed review skips only what the router asked and passed; unpassed targets are still asked.
  check "contract: routed review skips only what was answered" grep -qF 'skip only the questions it answered' "$contract"
  check "contract: routed review still asks unpassed targets" grep -qF 'still ask what it did not pass' "$contract"
  check "contract: routed review no longer skips targets wholesale" bash -c '! grep -qF "target and scanner questions" "$1"' _ "$contract"
  check "router: review skips only the questions answered" grep -qF 'skips only the questions answered here' "$aud"
  # In a scan, reviews ask nothing: safe defaults, listed, findings unconfirmed.
  for f in "$contract" "$scans" "$aud"; do
    check "$(basename "$f") names the scan phrase" grep -qF 'part of a raystack scan' "$f"
  done
  for f in "$contract" "$scans"; do
    check "$(basename "$f"): scan assumes the safe default" grep -qF 'safe default' "$f"
  done
  check "scans.md: assumptions go under Inputs used / missing" grep -qF 'Inputs used / missing' "$scans"
  check "scans.md: Targets offers found targets plus None" grep -qF 'plus "None"' "$scans"
  check "scans.md: pipeline review starred in security" grep -qE '^\| security \|.*`pipeline-security-review\*`' "$scans"
  check "scans.md: pipeline review starred in infra" grep -qE '^\| infra \|.*`pipeline-security-review\*`' "$scans"
  check "scans.md: a lockfile alone runs the pipeline review" grep -qF 'lockfile alone' "$scans"
  check "scans.md: question 3 owns app-security audits in a scan" grep -qF "app-security-review's dependency audits" "$scans"
  check "router: live access covers audits only outside a scan" grep -qF 'in a scan, scans.md question 3 asks instead' "$aud"
  check "router: first match wins in step 0" grep -qF 'first match wins' "$entry"
  check "router: scan and fix goes to Scan" grep -qF '"scan and fix"' "$aud"
  check "router: wrap-up offers dev to fix scan findings" grep -qF 'offer `dev` to fix' "$aud"
  check "router: bare rule comes before the ledger rule" test "$(grep -n 'Bare `/raystack`' "$entry" | cut -d: -f1)" -lt "$(grep -n 'unfinished ledger' "$entry" | cut -d: -f1)"
  check "database-review: Targets needs live access Yes too" grep -qF 'only when live access was also Yes' skills/database-review/SKILL.md
  for s in database-review infra-review performance-review pipeline-security-review app-security-review architecture-review frontend-review reliability-review codebase-review; do
    check "$s skips what the router passed" grep -qF 'unless the router passed' "skills/$s/SKILL.md"
  done
  check "scans.md: a scan that runs nothing writes no summary" grep -qF 'If no review runs' "$scans"
  check "scans.md: scan aws offers AWS setup" grep -qF 'or the type is aws' "$scans"
  for t in '"scan"' '"scan all"' 'performance' 'N+1' 'CI/CD security' 'GitHub Actions security'; do
    check "router description triggers on $t" bash -c 'sed -n 3p "$1" | grep -qF -- "$2"' _ "$entry" "$t"
  done
  check "router routes update to update.md" grep -qF 'references/update.md' skills/raystack/SKILL.md
check "update.md exists" test -f skills/raystack/references/update.md
for c in 'install.sh --update' 'claude plugin update raystack@raystack' 'source='; do
  check "update.md covers $c" grep -qF -- "$c" skills/raystack/references/update.md
done
for c in 'get.sh | bash' '--agent all' '--project .' 'install.sh --update' '### Agents' '--uninstall'; do
  check "README install covers $c" grep -qF -- "$c" README.md
done
check "README links the guide" grep -qF "docs/guide.md" README.md
for c in "project new" "project update" "project review" "project migrate" "audit cqrs" "audit reliability" "scan <type>" "/audit all"; do
  check "guide covers $c" grep -qF -- "$c" docs/guide.md
done
check "router is 120 lines or fewer" test "$(wc -l < "$entry")" -le 120
  check "CHANGELOG 0.7.0 notes routed reviews skip only what was asked" grep -qF 'skip only the questions the router asked' CHANGELOG.md
  check "scans.md has no em-dash" bash -c '! grep -q "—" "$1"' _ "$scans"
  check "router has no em-dash" bash -c '! grep -q "—" "$1"' _ "$entry"
fi

# local-verify never touches .env, uses throwaway data, and does not fake a browser check.
lv=skills/local-verify/SKILL.md
if [ -f "$lv" ]; then
  check "local-verify never edits .env" grep -qF "Never edit, replace, back up or write \`.env\`" "$lv"
  check "local-verify uses a throwaway database" grep -qF 'throwaway' "$lv"
  check "local-verify starts nothing without a browser tool" grep -qF 'no browser tool, say so, start nothing and claim nothing' "$lv"
  check "local-verify stops only the server it started" grep -qF 'stop only the server you started' "$lv"
  check "local-verify gives every setup command the overrides" grep -qF 'Every setup command gets the overrides' "$lv"
else
  fail "missing $lv"
fi
check "principle-ship names local-verify" grep -qF 'local-verify' skills/principle-ship/SKILL.md
check "principle-ship checks docs still match" grep -qF 'docs still match' skills/principle-ship/SKILL.md

# aws-readonly-setup: deny-data policy exists, parses, and denies the data reads the skill proves
ars=skills/aws-readonly-setup
check "aws-readonly-setup links its deny policy" grep -qF 'deny-data-policy.json' "$ars/SKILL.md"
check "deny-data policy is valid JSON" jq -e '.Statement[0].Effect == "Deny"' "$ars/deny-data-policy.json"
for a in 's3:GetObject*' secretsmanager:GetSecretValue 'ssm:GetParameter*' kms:Decrypt 'rds-data:*'; do
  # shellcheck disable=SC2016  # $a is a jq variable
  check "deny-data policy denies $a" jq -e --arg a "$a" '.Statement[0].Action | index($a)' "$ars/deny-data-policy.json"
done
# dev flow: shared contract, principles and the router
dc=skills/dev/references/dev-contract.md
if [ -f "$dc" ]; then
  for h in Decisions 'IDs and EARS' Ledger Subagents Questions 'Session start'; do
    check "dev-contract has H2 $h" grep -qxF "## $h" "$dc"
  done
  for t in 'ID | Date | Decision | Status | Supersedes | How to confirm' 'never asked again' 'Superseded by' \
    todo in-progress 'done' done-with-concerns needs-context blocked WHEN 'THE SYSTEM SHALL' B-001 'inline review' 'one question' 'Shipped:' 'Committed:' 'least possible'; do
    check "dev-contract contains: $t" grep -qF -- "$t" "$dc"
  done
  check "dev-contract links the reviewer checklist" grep -qF '../../dev-build/references/reviewer.md' "$dc"
  check "dev-contract reviewer path resolves" test -f skills/dev/references/../../dev-build/references/reviewer.md
else
  fail "missing $dc"
fi
dp=skills/dev/references/principles.md
if [ -f "$dp" ]; then
  check "principles has 11 numbered items" test "$(grep -cE '^[0-9]+\. ' "$dp")" -eq 11
  check "principles has a reviewer rubric" grep -qxF '## Reviewer rubric' "$dp"
  check "principles points to principle-smallest-change" grep -qF 'principle-smallest-change' "$dp"
  check "principles replaces SOLID" grep -qF 'replaces SOLID' "$dp"
else
  fail "missing $dp"
fi
dv=skills/dev/SKILL.md
if [ -f "$dv" ]; then
  for t in Quick Standard Full replan 'no PRD' ledger 'references/dev-contract.md' 'Shipped:' pointer 'hub path' '../dev-hub/assets/DECISIONS.md' Analyze 'Always review it, even for one line' 'fresh reviewer subagent' 'never to the flow'; do
    check "dev contains: $t" grep -qF -- "$t" "$dv"
  done
  check "dev DECISIONS asset resolves" test -f skills/dev/../dev-hub/assets/DECISIONS.md
  check "dev is 120 lines or fewer" test "$(wc -l < "$dv")" -le 120
else
  fail "missing $dv"
fi
# dev-hub: skill and template assets
hv=skills/dev-hub/SKILL.md
if [ -f "$hv" ]; then
  for t in '## RayStack dev flow' 'never overwrites' '@AGENTS.md' 'git init' 'no remote' 'single-repo' 'hub mode'; do
    check "dev-hub contains: $t" grep -qF -- "$t" "$hv"
  done
  check "dev-hub is 120 lines or fewer" test "$(wc -l < "$hv")" -le 120
  check "dev-hub contract path resolves" test -f "skills/dev-hub/../dev/references/dev-contract.md"
  check "dev-hub links the contract" grep -qF '../dev/references/dev-contract.md' "$hv"
else
  fail "missing $hv"
fi
for a in AGENTS.md DECISIONS.md AGENTS-pointer.md; do
  [ -f "skills/dev-hub/assets/$a" ] || fail "missing skills/dev-hub/assets/$a"
done
check "hub DECISIONS has the columns line" grep -qF '| ID | Date | Decision | Status | Supersedes | How to confirm |' skills/dev-hub/assets/DECISIONS.md
check "hub AGENTS has no one-at-a-time rule" bash -c '! grep -qF "one at a time" skills/dev-hub/assets/AGENTS.md'
check "PRD template is project-neutral" bash -c '! grep -qF skills/dev/ skills/dev-prd/assets/PRD.md'
check "hub AGENTS has reading order" grep -qF 'Read in this order' skills/dev-hub/assets/AGENTS.md
# dev-research and dev-prd
for sk in dev-research dev-prd; do
  f=skills/$sk/SKILL.md
  if [ -f "$f" ]; then
    check "$sk is 120 lines or fewer" test "$(wc -l < "$f")" -le 120
    check "$sk contract path resolves" test -f "skills/$sk/../dev/references/dev-contract.md"
    check "$sk links the contract" grep -qF '../dev/references/dev-contract.md' "$f"
  else
    fail "missing $f"
  fi
done
for t in 'source beside every fact' unverified; do
  check "dev-research contains: $t" grep -qF -- "$t" skills/dev-research/SKILL.md
done
for t in 'NEEDS CLARIFICATION' 'one question per call' 'DECISIONS.md'; do
  check "dev-prd contains: $t" grep -qF -- "$t" skills/dev-prd/SKILL.md
done
prd=skills/dev-prd/assets/PRD.md
for t in '## Goals' '## Non-goals' '## Anti-goals' '## Behaviour contract' 'THE SYSTEM SHALL' 'B-001'; do
  check "PRD template contains: $t" grep -qF -- "$t" "$prd"
done
# dev-spec and dev-plan
for sk in dev-spec dev-plan; do
  f=skills/$sk/SKILL.md
  if [ -f "$f" ]; then
    check "$sk is 120 lines or fewer" test "$(wc -l < "$f")" -le 120
    check "$sk contract path resolves" test -f "skills/$sk/../dev/references/dev-contract.md"
    check "$sk links the contract" grep -qF '../dev/references/dev-contract.md' "$f"
  else
    fail "missing $f"
  fi
done
for t in 'Serves:' '## Complexity' 'docs/principles.md' '## Behaviours' '## Stack' 'modular monolith' 'Data store' 'Hosting and deploy'; do
  check "dev-spec contains: $t" grep -qF -- "$t" skills/dev-spec/SKILL.md
done
for t in analyze 'NEEDS CLARIFICATION' 'Every task covers' 'vertical slice'; do
  check "dev-plan contains: $t" grep -qF -- "$t" skills/dev-plan/SKILL.md
done
for t in 'Covers:' 'Tests:' '## Analyze'; do
  check "plan template contains: $t" grep -qF -- "$t" skills/dev-plan/assets/plan.md
done
# dev-build: skill, its two prompt templates and the contract link
bv=skills/dev-build/SKILL.md
if [ -f "$bv" ]; then
  for t in ledger converge 'inline review' 'cost if wrong' 'final review' principle-ship 'docs still match' 'fix rounds' done-with-concerns 'Shipped:' 'Committed:' 'inline whole-branch' 'never write task' 'count a task'; do
    check "dev-build contains: $t" grep -qF -- "$t" "$bv"
  done
  check "dev-build writes Shipped only after merge" grep -qF 'confirms the merge' "$bv"
  check "dev-build is 120 lines or fewer" test "$(wc -l < "$bv")" -le 120
  check "dev-build contract path resolves" test -f "skills/dev-build/../dev/references/dev-contract.md"
  check "dev-build links the contract" grep -qF '../dev/references/dev-contract.md' "$bv"
  for r in implementer reviewer; do
    check "dev-build links references/$r.md" grep -qF "references/$r.md" "$bv"
    check "dev-build references/$r.md exists" test -f "skills/dev-build/references/$r.md"
  done
else
  fail "missing $bv"
fi
for t in weakened B-; do
  check "dev-build reviewer contains: $t" grep -qF -- "$t" skills/dev-build/references/reviewer.md
done
check "dev-build implementer contains: needs-context" grep -qF needs-context skills/dev-build/references/implementer.md
# router: scan wins only as the command word or a scan phrase; it comes before the build line
rt=skills/raystack/SKILL.md
check "router: scan rule needs scan as the command word" grep -qF 'The request starts with "scan"' "$rt"
check "router: scan rule lists the scan phrases" grep -qF '"security scan", "performance scan", "scan and fix", "full audit", "check everything"' "$rt"
check "router: scan elsewhere does not win" grep -qF '"scan" elsewhere in a request' "$rt"
check "router: scan line comes before the build line" test "$(grep -n 'The request starts with "scan"' "$rt" | head -1 | cut -d: -f1)" -lt "$(grep -n 'Words about making or changing' "$rt" | head -1 | cut -d: -f1)"
# project commands: dev-gaps, dev-review, dev-migrate, intake
for sk in dev-gaps dev-review dev-migrate dev-refactor; do
  f=skills/$sk/SKILL.md
  check "$sk is 120 lines or fewer" test "$(wc -l < "$f")" -le 120
  check "$sk links the contract" grep -qF '../dev/references/dev-contract.md' "$f"
done
check "dev-review has the read-only guard" grep -qF 'readonly-guard.sh' skills/dev-review/SKILL.md
check "dev-review writes project-review report" grep -qF 'reviews/YYYY-MM-DD-project-review.md' skills/dev-review/SKILL.md
check "dev-migrate uses parity tests" grep -qF '## Parity tests' skills/dev-migrate/SKILL.md
check "dev-refactor runs tests first" grep -qF "## 3. Safety net first" skills/dev-refactor/SKILL.md
check "dev-refactor keeps a log" grep -qF "docs/refactor/YYYY-MM-DD-log.md" skills/dev-refactor/SKILL.md
check "dev-refactor stays in the architecture" grep -qF "dev-migrate" skills/dev-refactor/SKILL.md
check "rs hands off to raystack" grep -qF "../raystack/SKILL.md" skills/rs/SKILL.md
check "dev-gaps lists drift" grep -qF 'Drifted means' skills/dev-gaps/SKILL.md
check "intake asks one question per call" grep -qF 'one question per call' skills/dev/references/intake.md
for v in new update gaps review migrate refactor; do
  check "router names project $v" grep -qF "$v" <(grep -F 'project new|update|gaps|review|migrate|refactor' skills/raystack/SKILL.md)
done
for s in dev-gaps dev-review dev-migrate dev-refactor references/intake.md; do
  check "dev maps project command to $s" grep -qF "$s" skills/dev/SKILL.md
done
for v in reliability architecture code frontend; do
  check "scans.md has type $v" grep -qE "^\| $v \|" "$scans"
done
for r in architecture-review frontend-review reliability-review codebase-review; do
  check "audit names $r" grep -qF "$r" skills/audit/SKILL.md
  check "scan all includes $r" grep -qF "\`$r*\`" <(grep -E '^\| all \|' "$scans")
done
check "router is 120 lines or fewer" test "$(wc -l < "$rt")" -le 120
exit "$FAILED"
