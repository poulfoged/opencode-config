---
description: Mark this session as an investigation (INVESTIGATE: prefix, amber workspace) and optionally start investigating a topic given as the prompt
agent: plan
---

1. Deduce a good short title.
   - Deduce the title from the topic below. If the topic is empty, deduce it from the conversation so far. If there is nothing to go on, omit the title argument so the current title is kept.
   - The title is 3–7 words in sentence case and says what is being investigated. Leave out the `INVESTIGATE:` prefix, any ticket key (the script keeps an existing one), quotes and trailing punctuation.
   - Also write a workspace description: one plain-text line of at most 140 characters saying what question is being investigated and its scope. No prefix, quotes or trailing punctuation. If there is nothing to go on, omit the description argument.
2. If the topic below is not empty, run `~/.config/opencode/scripts/investigate.sh "<title>" "<topic>" "<description>"` with the shell tool. In a git repository it creates a worktree `~/work/investigate-<slug>/<repo>` on branch `investigate/<slug>` from the fresh default branch and starts this command again in a new cmux workspace inside that worktree. It does nothing when not in a git repository, when already in a linked worktree, or without a cmux workspace.
   - If the output starts with `RELAUNCHED:`, stop. Tell the user the investigation continues in the new workspace and this one closes shortly. Do nothing else.
   - If the output contains `could not create worktree` or `skipped worktree`, stop. Quote the `investigate:` warning lines and tell the user no worktree was created, so this session is still in the original checkout. Do nothing else.
   - Otherwise continue, and quote any `investigate: warning:` lines in your reply.
3. Run `~/.config/opencode/scripts/mark.sh INVESTIGATE Amber "<title>" "<description>"` with the shell tool. It replaces any existing prefix such as `STORY:` or `BLOCK:` with `INVESTIGATE:`, renames the cmux workspace and this session, sets the workspace description and sets the workspace colour to amber.
   - On success, report the resulting title and description, plus the `Repo:` and `Branch:` lines when this session is in an investigation worktree.
   - On failure (non-zero exit), start your reply with `⚠️ mark.sh failed:` followed by the full error output. Do this before anything else.
   - `mark.sh` also prints `mark: warning: ...` lines to stderr and still exits 0 when only part of the marking failed, such as the workspace rename, colour or description. Quote any warnings in your reply as well.
4. If the topic below is not empty, start investigating it now. Research and discuss only, and make no code changes.

Topic: $ARGUMENTS
