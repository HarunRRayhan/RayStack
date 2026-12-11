#!/usr/bin/env python3
"""Score prose for AI tells, and check that a rewrite left the protected parts alone.

  score.py FILE...                  tells per 1,000 words, one line per file
  score.py --compare BEFORE AFTER   exit 1 if code, links, figures, headings, numbers or
                                    frontmatter changed, or a new em dash appeared

Reads Markdown or HTML posts (with or without frontmatter). Code blocks, inline code,
tables and figures are left out of the count. Standard library only.
"""
import re
import sys
import collections

EM = chr(0x2014)
CORP = (r"leverag\w*|utiliz\w*|facilitat\w*|empower\w*|streamlin\w*|unlock\w*|delv\w*|robust\w*|"
        r"seamless\w*|cutting-edge|game-chang\w*|elevat\w*|harness\w*|landscape|testament|crucial|"
        r"pivotal|tapestry|ever-evolving|deep dive|dive deep")
HEDGE = (r"it'?s worth noting|it is worth noting|in essence|at its core|simply put|ultimately|in summary|"
         r"in conclusion|to conclude|not just [^.<]{1,60}, but|more than just|let'?s dive|moving on to|"
         r"blazing|super simple|just works")
SPELLED = (r"do not|does not|did not|is not|are not|cannot|can not|will not|would not|should not|it is|"
           r"that is|you will|you are|you have|i have|i am|i will|we are|we have|there is|they are|"
           r"what is|let us")
CONTRACTION = r"\b\w+['\u2019](?:s|t|re|ve|ll|d|m)\b"
PROTECTED = r"<(pre|code|figure|table)\b.*?</\1>|```.*?```|`[^`\n]+`"


def split(text):
    m = re.match(r"(---\n.*?\n---\n)(.*)", text, re.S)
    return (m.group(1), m.group(2)) if m else ("", text)


def prose(body):
    body = re.sub(PROTECTED, " ", body, flags=re.S)
    return re.sub(r"<[^>]+>", " ", body)


def score(path):
    text = open(path, encoding="utf-8").read()
    _, body = split(text)
    p = prose(body)
    words = max(len(p.split()), 1)
    c = {
        "em": len(re.findall(EM + "|&mdash;|&#8212;", p)),
        "corp": len(re.findall(r"\b(?:%s)\b" % CORP, p, re.I)),
        "hedge": len(re.findall(r"(?:%s)" % HEDGE, p, re.I)),
        "spelled": len(re.findall(r"\b(?:%s)\b" % SPELLED, p, re.I)),
        "contr": len(re.findall(CONTRACTION, p)),
        "triad": len(re.findall(r"\b\w+, \w+,? and \w+\b", p)),
    }
    weighted = c["em"] * 3 + c["corp"] * 2 + c["hedge"] * 3 + c["spelled"] + c["triad"] * 0.5
    return words, c, round(weighted / words * 1000, 1)


def verdict(s):
    return "clean" if s < 6 else "judgment" if s <= 8 else "humanize"


def protected_parts(text):
    fm, body = split(text)
    parts = {"frontmatter": [fm]}
    for tag in ("pre", "code", "figure", "table"):
        parts[tag] = re.findall(r"<%s\b.*?</%s>" % (tag, tag), body, re.S)
    parts["fenced code"] = re.findall(r"```.*?```", body, re.S)
    parts["links"] = re.findall(r"<a\b[^>]*>.*?</a>|\]\([^)]*\)", body, re.S)
    parts["images"] = re.findall(r"<img\b[^>]*>|!\[[^\]]*\]", body)
    parts["headings"] = re.findall(r"<h[1-6][^>]*>.*?</h[1-6]>", body, re.S) + re.findall(r"^#{1,6} .*$", body, re.M)
    kept = re.sub(PROTECTED, " ", body, flags=re.S)
    parts["numbers"] = sorted(collections.Counter(re.findall(r"\d[\d,.]*", kept)).items())
    return parts


def compare(before, after):
    a, b = open(before, encoding="utf-8").read(), open(after, encoding="utf-8").read()
    pa, pb = protected_parts(a), protected_parts(b)
    bad = [k for k in pa if pa[k] != pb[k]]
    ems = lambda t: t.count(EM) + t.count("&mdash;")
    if ems(b) > ems(a):
        bad.append("new em dash")
    return bad


def main(argv):
    if len(argv) == 4 and argv[1] == "--compare":
        bad = compare(argv[2], argv[3])
        print("protected parts unchanged" if not bad else "CHANGED: " + ", ".join(bad))
        return 1 if bad else 0
    if len(argv) < 2 or argv[1].startswith("-"):
        print(__doc__)
        return 2
    print("%-9s %7s %3s %4s %5s %7s %5s %5s  %s" % (
        "verdict", "per1kw", "em", "corp", "hedge", "spelled", "contr", "triad", "file"))
    for f in argv[1:]:
        words, c, s = score(f)
        print("%-9s %7s %3d %4d %5d %7d %5d %5d  %s" % (
            verdict(s), s, c["em"], c["corp"], c["hedge"], c["spelled"], c["contr"], c["triad"], f))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
