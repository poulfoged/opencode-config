---
description: Mark this session as a PR - prefix the session and cmux workspace title with "PR:", describe the PR in the workspace description and colour the workspace aqua
---

1. Write a workspace description from the conversation: one plain-text line of at most 140 characters saying what the PR does, with the PR link or branch name if known. No prefix, quotes or trailing punctuation. If there is nothing to go on, omit the description argument.
2. Run `~/.config/opencode/scripts/mark.sh PR Aqua "" "<description>"` with the shell tool. It replaces any existing prefix such as `STORY:` or `BLOCK:` with `PR:`, renames the cmux workspace and this session, sets the workspace description and sets the workspace colour to aqua. Report the resulting title and description, or the error if it fails. Do nothing else.
