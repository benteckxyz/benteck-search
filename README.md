# BenSearch — Search Skill for OpenClaw

Give your OpenClaw agent the ability to search **Google** and **X/Twitter** in real-time.

## Get an API Key

Email **paulteckcom@gmail.com** to request your API key.

## Setup

### 1. Install the skill

```bash
mkdir -p ~/.openclaw/workspace/skills/search

curl -sL https://raw.githubusercontent.com/benteckxyz/bensearch/main/skill/search.sh \
  -o ~/.openclaw/workspace/skills/search/search.sh

curl -sL https://raw.githubusercontent.com/benteckxyz/bensearch/main/skill/SKILL.md \
  -o ~/.openclaw/workspace/skills/search/SKILL.md

chmod +x ~/.openclaw/workspace/skills/search/search.sh
```

### 2. Add your API key

Add this line to `~/.openclaw/.env`:

```
BENSEARCH_API_KEY=your_api_key_here
```

### 3. Verify

```bash
bash ~/.openclaw/workspace/skills/search/search.sh "hello world" --count 3
```

That's it! Your OpenClaw agent can now search the web. 🎉

## Usage

Once installed, your agent will automatically use search when needed. You can also call it directly:

```bash
# Google search (default)
bash ~/.openclaw/workspace/skills/search/search.sh "latest AI news"

# X/Twitter search
bash ~/.openclaw/workspace/skills/search/search.sh "breaking news" --engine x

# Options: --engine google|x  --sort latest|top  --count N
```
