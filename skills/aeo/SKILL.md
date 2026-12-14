---
name: aeo
description: Find the questions buyers ask AI, measure which pages AI answers cite, and fix the pages you control so your product is named and quoted. Use for "AEO", "AI answer engine optimization", "AI visibility", "get cited by ChatGPT", "which pages does AI cite", "why does ChatGPT recommend a competitor", "GEO", or "AI citations".
metadata:
  license: MIT
  version: 1.0.2
  author: Harun R. Rayhan
---

> **Read your project's rules first.** Brand, marketing, legal and compliance files win every conflict with this one, as does a weekly change budget. Where a rule and this file disagree, the rule decides.
> 1. Facts on a page come from the product's own source of truth (code, pricing config, docs) or from a source read that day, with a link. Never invent a number, price, customer, review or superlative.
> 2. Ship site changes through a pull request, one page at a time. The owner approves the exact text before it merges. Record drafted, approved, published and live-checked as separate steps.
> 3. Outreach, posting, reviews, directory submissions, community replies and demos are the owner's work, under their accounts and their name. Do not draft a promotional reply, do not astroturf, do not offer anything for a rating.
> 4. Sample answers by hand in the vendor's app or through the vendor's API. Never script the consumer web app of ChatGPT, Claude, Copilot or Perplexity.
> 5. Ratios from other people's posts (review sites in N answers, videos under N views) are claims, not evidence. Repeat them as claims or not at all.

# AEO: being named and cited by AI answers

Work in this order: collect the questions, sample the answers, rank the pages that get cited, then fix what you control. Visibility comes from pages other people trust, so most of the work is measuring, and the rest is making your own pages quotable.

## 1. Tell named, cited and recommended apart

- **Named**: the answer says your product's name.
- **Cited**: a page of yours is used as a source, whether or not the name is spoken.
- **Recommended**: the answer tells the reader to pick you.

Measure all three separately. A site can be cited constantly and never named, and that is a page problem, not a visibility win.

## 2. Collect the questions buyers actually ask

You need about 50 that sound like someone about to buy. Use the sources you already have, in this order.

- **Google Search Console, questions**: add a query filter, choose Custom (regex), and use `^(who|what|when|where|why|how|which|can|should|does|is|are)\b`. Sort by impressions. Search Console uses RE2 syntax and the match is partial unless anchored ([Google's filter docs](https://support.google.com/webmasters/answer/17011165)).
- **Google Search Console, conversational queries**: `^(\S+\s){6,}\S+$` returns queries of seven words or more, the shape people use when they talk to an assistant.
- **Bing Webmaster Tools, AI Performance**: shows "grounding queries", the phrases the AI searched when it cited you, with per-page citation counts and a trend, across Microsoft Copilot and Bing AI summaries. Read it before the GSC regexes when the site is small ([Microsoft's announcement](https://blogs.bing.com/webmaster/2026/2/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview/)).
- **Support and sales mail**: 20 real threads, read for the questions asked before buying. Strip names and account details.
- **Competitor reviews**: the 1 and 2 star reviews on the review sites your category uses, read for what broke and what the buyer expected. Reading is fine; seeding reviews is not.
- **A persona prompt**: "Act as a [buyer] about to buy [category]. List the questions you would ask an assistant first." Use it to fill gaps, and mark those questions as synthetic.

With a Search Console export, `scripts/gsc-questions.mjs queries.csv` applies both filters and prints the two lists with impressions and clicks, highest first. It reads the CSV only, needs no key, and takes `--json` for a machine-readable copy.

Rules that keep the set honest:

- Freeze the set once chosen and keep the date. A moved set cannot be compared with the old one.
- Do not let brand-named questions ("is X legit", "X pricing") into the same set as category questions. They answer a different question.
- Cap the "X vs Y" questions. A dozen competitors is a dozen pages, not a dozen questions.
- If a free source returns too little to reach 50, say so and use the rest from mail and reviews. Do not pad the set with invented searches.

## 3. Sample the answers

- Run each question on the engines that matter for your buyers, at least ChatGPT, Perplexity, Claude and Copilot or Bing. Use a logged-out session or a temporary chat, because a signed-in assistant remembers the brand and skews the answer.
- Ask each question 3 to 5 times. The cited list changes between runs.
- Perplexity shows the sources it used; Copilot's sources are in the Bing AI Performance report. For the others, read the answer and its links, or use the vendor API and keep the citation fields.
- Record one row per run: date, engine, question id, brands named (in order), every cited URL, and whether the answer recommended a product. Do not store the answer text beyond what you need to judge it.
- Copy `references/citation-log.md` into the project and keep the run rows, the monthly summary and the Bing table there. One page, filled in, beats a long report.

If there is no access to an engine (a login wall, a plan limit), mark it "not sampled" and say so in the report. Do not describe a guess as a sample.

## 4. Rank the pages that get cited

Count how often each URL appears across all runs, then split the list into piles:

| Pile | What to do with it |
| --- | --- |
| Your own pages | The only pile you can change today. Fix the page, then re-sample it |
| Competitor pages | Read them for the questions they answer and the shape they use. Never copy their claims |
| "Best X" listicles and directories | The owner's outreach, if and when the owner lifts the hold. Keep the list for them |
| Review sites | Fill in your own profile completely, if the owner has approved it. Never buy or reward reviews |
| Forums and video | The owner's work, in their name. A planted comment gets caught and costs the brand |

Keep the citation counts and the date. A page cited twice in 40 runs is a hint, not a result.

### Read the shape, not just the ranking

Two shapes mean two different jobs.

- **Utilities and templates lead** (calculators, converters, city or "hosting in X" pages) while the buyer pages are not cited. The citations are accidental: the engine matched a page to a query, not to a buying decision. Do not delete the utilities. Give each cited one the same product sentence and one link into the product, then check next month whether the name starts appearing beside the citation.
- **Other people's listicles and review pages lead.** That is an outreach problem, and outreach belongs to the owner. Keep the list, rank it, hand it over.

A brand can be cited hundreds of times and named almost never. That gap is the finding to report, more than any single number.

## 5. Fix what you control

- **Answer in the first two sentences.** Put the direct answer in the page title and the opening, before the story.
- **One sentence about the product, word for word, everywhere.** The site, the GitHub org, the listing profiles and the docs use the same sentence. AI repeats whichever version it finds.
- **Put that sentence on the pages that earn citations but sell nothing.** Tools, calculators, converters and templates are often the page an answer quotes. One honest sentence and one link into the product, no more.
- **Real prices on a pricing page.** An assistant will quote a price whether or not you publish one. Publish yours so the quote is yours.
- **Tables as real HTML text.** Never an image of a table. A model can quote a table it can read.
- **A `/vs/` page for each real competitor, plus an alternatives page.** Say where the other product wins and open with "Pick them if / Pick us if". Honest pages get quoted; a page that ranks itself first and lists no flaws invites the reader to distrust it.
- **A visible Q&A block** built from the questions in step 2, answered in a sentence each.
- **One page per question, not 50 templated pages.** Scaled near-duplicate pages are a spam risk.

`on-page` is the checklist for the structural part. `internal-linking` is how the new page gets found.

## 6. Fix what AI gets wrong about you

Ask each engine the branded questions by hand, once, then monthly:

- "What is [brand]?"
- "Is [brand] legit?"
- "[brand] pricing"
- "[competitor] vs [brand]"
- "Which companies do you recommend for [problem], and why?"

When an answer is wrong, find the page it cited. Fix your own page if the page is yours. If the cited page belongs to someone else, add it to the owner's list: only the owner asks a third party to correct a fact.

## 7. Check the crawlers can read you

- `robots.txt` allows `Googlebot`, `Bingbot`, `OAI-SearchBot`, `PerplexityBot`, `GPTBot` and `ClaudeBot` for the pages you want cited. Blocking the search-behaviour crawlers keeps you out of the answers; blocking only the training crawlers does not.
- Fetch the page with each bot's user agent and confirm a 200 with the text in the raw HTML. Agents do not run JavaScript for you.
- Check the CDN and WAF. A rule that blocks "AI" or a broad user-agent match can remove the search crawlers too. On Cloudflare, AI Crawl Control blocks per crawler and writes a WAF rule, and its bot list is grouped by search, agent and training behaviour ([Cloudflare docs](https://developers.cloudflare.com/ai-crawl-control/)).
- **Indexability and citations are not the same thing.** A `noindex` page can still be quoted for a while and then drops out. Before setting `noindex` on a page that earns AI citations or traffic, record the trade in the report. The decision belongs to the site owner, especially during a search recovery.
- `llms.txt` is optional. No vendor documents reading it, so add it only if the project already has one.

## 8. Prove it, then report

Re-run the same frozen set every month. Report, with the date and the sample size:

| Measure | How |
| --- | --- |
| Named rate | answers naming the brand / answers sampled, per engine |
| Cited rate | answers citing a page of yours / answers sampled, per engine |
| Recommended | of the named answers, how many recommend you |
| Top cited pages | count per URL, with the change since last month |
| Grounding queries | the Bing AI Performance list, when the owner can read it |

Do not claim a lift before four weeks and a few hundred answers. One good answer is an anecdote.

Fill `references/citation-log.md` as you go. It is the report: the run rows, the monthly summary, the Bing table and three lines on what the pattern says. Summarize from it; do not rewrite it in prose.

## Output

Return a short table, not an essay:

```markdown
| Question set | Engines sampled | Runs | Named | Cited | Recommended | Top cited page |
| --- | --- | --- | --- | --- | --- | --- |
| 50 questions, frozen 2026-01-01 | ChatGPT, Perplexity, Copilot | 150 | 6 (4%) | 22 (15%) | 2 | /blog/cost-comparison (18) |
```

Then a ranked list: the three pages to fix first, each with the question it should answer and the change, and the owner-only items kept separate.
