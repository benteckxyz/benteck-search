---
name: search
description: Search the internet via BenSearch platform — supports Google (--engine google) and X/Twitter (--engine x). Use when user asks to search the web, find latest news, search Google, search X/Twitter, or look up anything online. Default engine is Google.
---

# Search — Unified Web Search (BenSearch)

Search Google or X/Twitter via BenSearch platform with Chrome extension workers.

## Prerequisites

1. **BenSearch Bridge** running (self-hosted or at `https://search.benteck.xyz`)
2. **Chrome extension** loaded with at least 1 window open (each window = 1 worker)
3. Relevant tabs open in Chrome (google.com / x.com, logged in)

## Usage

```bash
# Google search (default)
bash ~/.openclaw/workspace/skills/search/search.sh "bitcoin price today"

# X/Twitter search
bash ~/.openclaw/workspace/skills/search/search.sh "bitcoin price today" --engine x

# X with sort options: latest (default), top, people, media
bash ~/.openclaw/workspace/skills/search/search.sh "Iran war" --engine x --sort latest --count 10

# Limit results
bash ~/.openclaw/workspace/skills/search/search.sh "Vietnam news" --engine google --count 5
```

## Output

**Google:** JSON object with `organic[]`, `featuredSnippet`, `peopleAlsoAsk[]`
- Each organic: `title`, `url`, `snippet`, `date`, `displayUrl`, `position`

**X/Twitter:** JSON array of tweets
- Each tweet: `author`, `handle`, `text`, `timestamp`, `url`, `metrics` (likes/retweets/replies/views), `media[]`, `verified`

## Notes
- For **breaking news / realtime**: use `--engine x`
- For **web articles / research**: use `--engine google`
- Bridge health check: `curl https://search.benteck.xyz/api/v2/health`
- API key: set `BENSEARCH_API_KEY` in `~/.openclaw/.env`
