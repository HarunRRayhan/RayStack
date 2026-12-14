---
name: seo-title-optimization
description: Rewrite and audit SEO page titles, title tags, MDX frontmatter titles, H1 alignment, and bulk title improvements. Use when the user mentions titles, title tags, SERP titles, metadata titles, SEO titles, CTR, truncation, or asks to improve titles across pages.
metadata:
  license: MIT
  upstream: Illyism/seo-skills a176fe3
  version: 1.0.0
  author: illyism
  source: https://il.ly/skills/seo-title-optimization
---

> **RayStack copy of `seo-title-optimization` from [Illyism/seo-skills](https://github.com/Illyism/seo-skills) (MIT, commit a176fe3).** This note and the Search Console wording are the changes from upstream. The rules below override the rest of this file.
> 1. Your project's own brand, marketing and compliance rules win every conflict with this file. Read them first (a `rules.md`, an SEO plan, a run doc, `AGENTS.md`), and follow any weekly or per-page change budget they set.
> 2. Facts on a page come from the product's own source of truth (code, pricing config, docs) or from a source read the same day, with a link. Never invent a number, price, customer, review, ranking claim or superlative.
> 3. Ship site changes through a pull request, one page at a time. The owner approves the exact text before it merges. Record drafted, approved, published and live-checked as separate steps.
> 4. No bought or swapped links, paid placements, directory waves, cold email or reply campaigns.
> 5. Treat Search Console as read-only data: an export, the API, or a tool the user already has connected. Do not sign the user up for, or connect, a paid tool unasked.
> 6. Percentages and sample sizes quoted in this file are the upstream author's, not checked by RayStack. Don't repeat them on a page as fact.
> 7. Before prose ships, run your text-cleanup step if you have one (a humanizer skill, a check for invisible characters and AI tells).

# SEO title optimization

Improve page titles for rankings and click-through rate.

## Core rule

Treat the SERP as the brief. Identify the target query, study what already ranks when possible, then write the clearest title that matches the page and search intent.

## Title Formula

Start with:

```text
Primary keyword + modifier / benefit + brand
```

Examples:

- `Client Portal Software for Accountants`
- `Best AI Presentation Makers in 2026`
- `SEO Title Generator: Write Better Titles in 2026`
- `Emergency Plumber Dublin - 24/7 Same-Day Service`

## Checklist

For each title:

- Put the primary query near the front.
- Align `title`, meta description, H1, and URL slug around the same topic.
- Match the page type: pricing, support, docs, login, product, comparison, review, guide, pillar, definition, how-to, or listicle.
- Keep the important words visible before truncation.
- Use 40-55 characters as the ideal range when possible.
- Prefer human clarity over keyword stuffing.
- Make every title unique.
- Mirror SERP patterns when useful: `best`, `top`, numbers, year, comparison terms.
- Avoid useless titles like `Home`, `About`, `Products`, or vague category labels.
- Avoid changing slugs just to match temporary numbers or years.

## Blog Post Title Patterns

Use Semrush-style post templates to match the title to search intent:

- **Beginner guide:** use for beginners or new concepts. Pattern: `Beginner's Guide to [Topic]` or `[Topic]: What It Is & How to Use It`.
- **Pillar post:** use for broad evergreen topics. Pattern: `The Complete Guide to [Topic]`, `How to [X] (Basics, Tips & Resources)`, or `Everything You Need to Know About [Topic]`.
- **Definition post:** use for "what is" intent. Pattern: `What Is [Term]?` or `What Is [Term] & How to [Use It]`.
- **How-to post:** use for task intent. Pattern: `How to [Task]`, `How to [Task] Without [Obstacle]`, or `How to [Task] Like an Expert`.
- **Listicle:** use for rankings, curated tools, or summarized tips. Pattern: `10 [Things] to [Benefit]` or `[Number] Best [Tools/Ideas] for [Audience] in [Year]`.
- **Checklist:** use for task lists. Pattern: `[Topic] Checklist: [Number] Tips to [Outcome]`.
- **Comparison:** use for vs intent. Pattern: `[A] vs [B]: [Decision/Outcome]`.
- **Error/problem:** use for troubleshooting intent. Pattern: `What Does [Error] Mean?` or `How to Fix [Problem]`.

Pick one template per page. Do not mix title formats unless the SERP clearly does.

Useful modifiers: `Best`, `Top`, `Complete`, `Beginner's Guide`, `Examples`, `Template`, `Free`, `2026`, `Essential`.

Avoid hype-heavy modifiers unless the SERP supports them: `Shocking`, `Unbelievable`, `Jaw-dropping`, `Guaranteed`.

## Workflow

1. Pull real impressions, CTR, and average position first from Search Console data (an export, the API, or a tool the user already has connected; with none, say so and ask for an export), and prioritize high-impression URLs trailing position CTR benchmarks.
2. Identify the primary keyword from GSC queries or infer it from the page, slug, H1, and content.
3. Determine search intent: informational, commercial, transactional, local, comparison, pricing, support, docs, login, beginner guide, pillar, definition, how-to, or listicle.
4. If SERP/title data is available, compare top-ranking titles for repeated structures, modifiers, length, and wording.
5. Choose the post/page title pattern that best matches the intent.
6. Draft 3-5 title options.
7. Pick the title that is accurate, concise, and most likely to earn the click.
8. If editing files, update frontmatter `title` and only adjust H1/meta/slug when the user asked or the mismatch is clearly harmful.
9. For bulk work, return a before/after table and explain the pattern used.

## Common Fixes

**Too vague**

```text
Home
```

Becomes:

```text
AI Customer Support Chatbot for SaaS Teams
```

**Too bloated**

```text
The Ultimate Complete Guide to the Many Benefits of Digital Signage for Businesses
```

Becomes:

```text
8 Digital Signage Benefits for Businesses
```

**Wrong page intent**

```text
Plans for Growing Teams
```

Becomes:

```text
Client Portal Pricing
```

## Bulk Rewrite Output

When auditing multiple pages, use this format:

```markdown
| Page       | Current title | Suggested title                          | Why                                 |
| ---------- | ------------- | ---------------------------------------- | ----------------------------------- |
| `/example` | `Home`        | `Client Portal Software for Accountants` | Adds main query and product clarity |
```

Keep explanations short. The output should help the user approve or edit quickly.
