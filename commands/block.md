---
description: Mark this session as blocked - prefix the session and cmux workspace title with "BLOCK:", describe the blocker in the workspace description and colour the workspace red
---

1. Write a workspace description from the conversation: one plain-text line of at most 140 characters saying what the work is and what it is blocked on. No prefix, quotes or trailing punctuation. If there is nothing to go on, omit the description argument.
2. Run `~/.config/opencode/scripts/mark.sh BLOCK Red "" "<description>"` with the shell tool. It replaces any existing prefix such as `STORY:` or `BLOCK:` with `BLOCK:`, renames the cmux workspace and this session, sets the workspace description and sets the workspace colour to red. Report the resulting title and description, or the error if it fails. Do nothing else.
