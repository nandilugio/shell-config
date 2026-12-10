---
description: Rename this tmux session after this Claude session's title
---
Rename the tmux session this Claude session runs in after this Claude session's title (the one set with `/rename`). Run this as is, in one Bash call:

```bash
f=$(ls ~/.claude/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl 2>/dev/null | head -1)
t=$(grep -o '"customTitle":"[^"]*"' "$f" 2>/dev/null | tail -1 | cut -d'"' -f4 | tr '.:' '__')
[ -n "$TMUX" ] || { echo "not inside tmux"; exit 1; }
[ -n "$t" ] || { echo "this session has no title; set one with /rename"; exit 1; }
tmux rename-session -t "$(tmux display-message -p -t "$TMUX_PANE" '#S')" "$t"
```

If it succeeds, no output is needed. If it fails, tell me what it printed.
