---
description: Mark this session as done - prefix the session and cmux workspace title with "DONE:", summarise the outcome in the workspace description and colour the workspace green
---

1. Write a workspace description from the conversation: one plain-text line of at most 140 characters summarising the outcome of the work. No prefix, quotes or trailing punctuation. If there is nothing to go on, omit the description argument.
2. Run `~/.config/opencode/scripts/mark.sh DONE Green "" "<description>"` with the shell tool. It replaces any existing prefix such as `STORY:` or `BLOCK:` with `DONE:`, renames the cmux workspace and this session, sets the workspace description and sets the workspace colour to green. Report the resulting title and description, or the error if it fails. Do nothing else.
