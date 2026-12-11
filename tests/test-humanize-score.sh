#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
. tests/lib.sh
S=skills/humanize/scripts/score.py
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

cat > "$T/before.md" <<'POST'
---
title: "Deploys"
publishedAt: "2026-01-01T00:00:00.000Z"
---

<p>It is worth noting that we do not leverage a robust pipeline. It is a seamless deploy, and it cannot fail.</p>
<h2>Why it ships fast</h2>
<pre><code>make deploy --env=prod</code></pre>
<p>Read <a href="https://example.com/docs">the docs</a>. It takes 40 seconds.</p>
POST
sed -e 's/It is worth noting that we do not leverage a robust pipeline\. It is a seamless deploy, and it cannot fail\./Our pipeline is short. It rarely fails./' "$T/before.md" > "$T/after.md"
sed -e 's/Why it ships fast/Why it ships faster/' "$T/after.md" > "$T/heading.md"
sed -e 's/40 seconds/45 seconds/' "$T/after.md" > "$T/numbers.md"
sed -e 's/make deploy/make ship/' "$T/after.md" > "$T/code.md"
sed -e 's/Our pipeline is short\./Our pipeline is short \xe2\x80\x94 really./' "$T/after.md" > "$T/dash.md"

python3 "$S" "$T/before.md" | grep -q '^humanize' && pass "dirty post scores humanize" || fail "dirty post not flagged"
python3 "$S" "$T/after.md" | grep -q '^clean' && pass "rewritten post scores clean" || fail "rewritten post not clean"
python3 "$S" --compare "$T/before.md" "$T/after.md" >/dev/null && pass "prose-only rewrite passes compare" || fail "prose-only rewrite rejected"
python3 "$S" --compare "$T/after.md" "$T/numbers.md" >/dev/null && fail "changed number not caught" || pass "changed number caught"
python3 "$S" --compare "$T/after.md" "$T/heading.md" >/dev/null && fail "changed heading text not caught" || pass "changed heading text caught"
python3 "$S" --compare "$T/after.md" "$T/code.md" >/dev/null && fail "changed code not caught" || pass "changed code caught"
python3 "$S" --compare "$T/after.md" "$T/dash.md" >/dev/null && fail "new em dash not caught" || pass "new em dash caught"
exit "$FAILED"
