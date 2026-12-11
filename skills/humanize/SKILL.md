---
name: humanize
description: Rewrite AI-sounding prose so it reads like a person wrote it. Use on blog drafts, READMEs, docs and release notes, or when text has AI tells (em dashes, triads, hedging, stacked adjectives, corporate tone).
---

# Humanize

Rewrite the text so a person could have typed it. Keep the meaning.

## Steps

1. Look for a voice file: `.raystack/voice.md` at the repo root, else `~/.raystack/voice.md`. The repo file wins. If found, read it. Its rules override the checklist wherever they conflict.
2. If the caller passed a voice file path or "neutral voice", use it and don't ask. No voice file: use [the checklist](references/checklist.md) alone. Never borrow another author's voice.
3. Asked to find what needs humanizing, or to "check the score"? Run `python3 scripts/score.py FILE...` (the script sits next to this file) before editing. It prints tells per 1,000 words and a verdict: `clean` (under 6, leave it alone), `judgment` (6 to 8) or `humanize` (over 8). Only edit the files that need it.
4. Rewrite in place. Keep the facts, numbers, code blocks, commands, paths and links exactly as they are. Don't add claims.
5. Check the rewrite: save a copy before editing, then run `python3 scripts/score.py --compare BEFORE AFTER`. It fails if frontmatter, code, tables, figures, links, headings tags or numbers changed, or an em dash appeared. Fix that before reporting.
6. Report the number of edits you made, the score before and after, and anything you left alone on purpose.

## If you need to ask

Use the host's question tool (AskUserQuestion in Claude Code). Ask in plain text only when the agent has no question tool.

## Don't

- Flatten a document that already has a voice. Match it.
- Delete real information to hit a shorter length.
- End with a summary paragraph.
