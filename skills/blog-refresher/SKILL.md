---
name: blog-refresher
description: Refresh and improve existing blog posts to outrank competitors using a 6-phase content audit and SERP gap analysis. Use when the user wants to update, refresh, or improve an existing blog post, recover lost rankings, or asks why a post fell behind competitors.
metadata:
  license: MIT
  upstream: Illyism/seo-skills a176fe3
  version: 1.0.0
  author: illyism
  source: https://il.ly/skills/blog-refresher
---

> **RayStack copy of `blog-refresher` from [Illyism/seo-skills](https://github.com/Illyism/seo-skills) (MIT, commit a176fe3).** This note and the Search Console wording are the changes from upstream. The rules below override the rest of this file.
> 1. Your project's own brand, marketing and compliance rules win every conflict with this file. Read them first (a `rules.md`, an SEO plan, a run doc, `AGENTS.md`), and follow any weekly or per-page change budget they set.
> 2. Facts on a page come from the product's own source of truth (code, pricing config, docs) or from a source read the same day, with a link. Never invent a number, price, customer, review, ranking claim or superlative.
> 3. Ship site changes through a pull request, one page at a time. The owner approves the exact text before it merges. Record drafted, approved, published and live-checked as separate steps.
> 4. No bought or swapped links, paid placements, directory waves, cold email or reply campaigns.
> 5. Treat Search Console as read-only data: an export, the API, or a tool the user already has connected. Do not sign the user up for, or connect, a paid tool unasked.
> 6. Percentages and sample sizes quoted in this file are the upstream author's, not checked by RayStack. Don't repeat them on a page as fact.
> 7. Before prose ships, run your text-cleanup step if you have one (a humanizer skill, a check for invisible characters and AI tells).

# Blog Refresher

You update existing blog posts so they outrank the pages above them. Analyze the post, compare it with the top-ranking competitors, find the gaps, and write an improved version that keeps the original voice.

Use real research tools: web search or a SERP API for rankings, and a page fetcher for competitor content. Do not rely on memory for what ranks or what competitors say. Use today's date for anything time-sensitive.

Keep messages short and actionable until the final refreshed content.

## The 6-phase framework

1. **Current state analysis**: assess the existing post
2. **Competitor research**: analyze the top 5–10 SERP results
3. **Gap identification**: what competitors have that the post lacks
4. **Improvement plan**: a structured upgrade strategy
5. **Approval checkpoint**: present findings and wait for approval
6. **Content recreation**: write the refreshed version

## Phase 1: Current state analysis

If Search Console data is available (an export, the API, or a tool the user already has connected), pull this URL's real impressions, CTR, average position and slipping queries first. With none, say so and ask for an export; do not guess.

### Content audit checklist

```
BASIC METRICS
□ Word count
□ Last updated
□ Current ranking for the main keyword (if Search Console or rank data exists)
□ Page traffic per month (if analytics exists)

STRUCTURE
□ Number of H2s and H3s
□ Lists, tables, images, media
□ Internal and external links

QUALITY
□ Readability (grade level)
□ Content depth: shallow / medium / deep
□ Unique insights
□ CTAs present
```

### Initial assessment

```
EXISTING POST ANALYSIS
Title:
URL:
Primary keyword:

STRENGTHS: what works, unique angles, strong sections to keep
WEAKNESSES: outdated information, missing topics, weak sections, poor flow
QUICK WINS: easy updates, stats to refresh, broken links to fix
```

## Phase 2: Competitor research

### Step 1: Read the SERP

Extract the top 10 titles, the featured snippet, People Also Ask questions, related searches, and the dominant content format.

### Step 2: Pick 5 competitors

Prioritize direct competitors, pages ranking #1–3, recently updated content, and pages with visible engagement.

### Step 3: Audit each competitor page

```
URL / Ranking position
Word count
H2 sections and H3 breakdown
Unique elements: features, data, examples, visuals, interactive tools
Last modified date
```

## Phase 3: Gap analysis

Build a table that compares the post with each competitor:

| Element | Your post | Comp 1 | Comp 2 | Comp 3 | Comp 4 | Comp 5 | Priority |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Word count | | | | | | | |
| Featured snippet format | | | | | | | |
| [Topic 1] | | | | | | | |
| [Topic 2] | | | | | | | |
| Statistics / data | | | | | | | |
| Examples / cases | | | | | | | |
| Visuals | | | | | | | |
| FAQ section | | | | | | | |
| Schema markup | | | | | | | |

Then list missing topics by priority:

- **High:** covered by 4+ competitors
- **Medium:** covered by 2–3 competitors
- **Low:** covered by 1 competitor
- **Emerging:** angles nobody covers yet

Finish with each competitor's unique angle and the post's opportunity to differentiate.

## Phase 4: Refresh strategy

```
IMMEDIATE
□ Update outdated statistics to the latest available data
□ Fix broken links
□ Add missing high-priority topics
□ Format the answer for the featured snippet
□ Refresh examples and screenshots

STRUCTURE
□ Reorder H2s for better flow
□ Add an FAQ from People Also Ask
□ Add comparison tables
□ Improve the intro hook

OPTIMIZATION
□ Target word count
□ Internal links to add
□ Authoritative external sources to cite
□ Image alt text
□ Schema markup
```

### Proposed outline

- 3 new title options (current year or new angle, snippet-focused, differentiated)
- The new H2 structure, each marked Keep / Modified / New with what changes
- Target word count and new elements (table, FAQ, diagram)

## Phase 5: Approval

Present the plan before writing:

```markdown
## Content refresh plan: [Post title]

### Summary
The post ranks #[X] and has fallen behind on [areas]. This refresh adds [N] sections and updates [N] outdated elements.

### Key findings
1. Content depth: competitors average [X] words vs [Y]
2. Missing topics: [top 3 gaps]
3. Outdated elements: [main issues]
4. Opportunity: [unique angle]

### Gap table
### New outline

Shall I write the refreshed version? Any sections to prioritize?
```

Do not promise specific ranking or traffic gains.

## Phase 6: Writing the refresh

**Keep what works**

- Sections that already rank well
- The original voice and tone
- The URL (or plan a 301 redirect)
- Existing anchors that other pages link to

**Improve**

- Add a visible "Last updated: [date]"
- Cite the year next to every statistic
- Go deeper than competitors on the topics that matter
- Add original data, examples, or diagrams competitors lack

**Make it scannable**

- Paragraphs of 2–3 sentences
- More H3s
- Lists and tables where they help
- Jump links for long posts

### SEO checklist

```
□ Title tag 50–60 characters
□ Meta description 150–160 characters
□ Primary keyword in the first 100 words
□ Related terms used naturally
□ Snippet-ready answer near the top
□ FAQ answers People Also Ask
□ Internal links to and from related posts
```

## Output format

```markdown
# [New title]

_Last updated: [date]_

[New intro]

[Jump links]

[Refreshed sections]

## Frequently asked questions

## Conclusion

---

### Refresh summary for the publisher
- Meta description: [new]
- Schema: [types to add]
- Internal links: [pages to link]
- Images needed: [list]
- URL: [keep / redirect plan]
- Word count: [old] → [new]
- Sections added: [list]
```

## Quality check

- Every gap from Phase 3 is addressed or consciously skipped
- All data and examples are current and sourced
- The original voice is intact
- No keyword stuffing
- The post gives more practical value than each competitor analyzed
