---
name: neovim-handoff
description: Use when the user asks to hand work off in Neovim, including an MR, a code change and its test, or investigation findings. Open the configured editor with a named quickfix list and a Sidekick fork of the originating chat.
---

# Neovim handoff

Use the locations already found in the investigation. Put them in the order the user should visit them. Give each entry a short label that explains what they will find there. The source can be an LSP query, an AST search, a diff, or a manual inspection.

## Prepare the findings

Create a private temporary directory with `mktemp -d`. Write a UTF-8 JSON file called `findings.json` there. Use absolute filenames, 1-based lines, and 1-based byte columns. Use column 1 for a line-only finding. For example, one finding in a list looks like this.

```json
{"title":"Lua LSP setup functions","items":[{"filename":"/path/to/lua/config/lsp.lua","lnum":25,"col":1,"text":"M.setup_lazydev()"}]}
```

Choose the agent that is conducting the investigation. Capture its exact session ID in the source checkout before opening Rex. Set these two shell variables in the command that launches the handoff.

| Origin | `handoff_agent` | `handoff_thread` |
| --- | --- | --- |
| Claude Code | `claude` | Use `$CLAUDE_CODE_SESSION_ID` from the current Claude Bash tool. Claude also supplies the current ID in this skill text as `${CLAUDE_SESSION_ID}`. |
| Codex | `codex` | Use `$CODEX_THREAD_ID` from the current Codex shell. |

If the ID is missing, obtain it from the originating session before launching. Several conversations can share a checkout. An explicit ID keeps their histories separate, even when one agent was launched from the other.

## Open the editor

For a new handoff, open a named tab in the user's visible terminal. With Rex, use the installed Rex skill to identify the session and select the tab. If `rex` is missing from PATH on macOS, check `/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex`.

The following zsh command assumes `rex_cli` holds the Rex executable, `rex_session` identifies the destination, `project_dir` is the investigated checkout, and `handoff_dir` holds the JSON file. Use the user's configured Neovim profile (`kickstart.nvim` on this machine). Keep the returned block ID for verification.

```zsh
skill_dir="$HOME/.agents/skills/neovim-handoff"
"$rex_cli" window new -s "$rex_session" 'Code handoff' -c "$project_dir" --json \
  --env NVIM_APPNAME="${NVIM_APPNAME:-kickstart.nvim}" \
  --env NVIM_HANDOFF_FINDINGS="$handoff_dir/findings.json" \
  --env NVIM_HANDOFF_AGENT="${handoff_agent:?set the originating agent}" \
  --env NVIM_HANDOFF_THREAD="${handoff_thread:?identify the source conversation}" \
  --env NVIM_HANDOFF_SCRIPT="$skill_dir/scripts/open.lua" \
  -- "$(command -v nvim)" --listen "$handoff_dir/nvim.sock" \
  -c 'lua dofile(vim.env.NVIM_HANDOFF_SCRIPT)'
```

The helper opens the first finding, displays the quickfix list, and starts the matching Sidekick tool. Claude Code uses `claude --resume <session-id> --fork-session`. Codex uses `codex fork <thread-id>`. Both create a writable branch of the source conversation. If Codex offers a checkout choice, keep the editor's checkout unless the user requested a worktree.

## Verify the handoff

```zsh
nvim --server "$handoff_dir/nvim.sock" --remote-expr \
  'string([$NVIM_APPNAME, $MYVIMRC, getqflist({"title":1,"size":1,"winid":1}), execute("clist")])'
"$rex_cli" capture -b "$block_id" --trim
```

Confirm that the running editor reports the requested profile and its init file. Match the title, filenames and line numbers in `:clist` against the findings and check that the quickfix window ID is positive. Verify that Sidekick shows a writable fork in the same checkout. Bring the tab to the foreground and leave the editor running. Tell the user where to take over.

When continuing an existing handoff, check the live editor before launching another fork. A hidden Sidekick terminal can still hold the writable chat. Show and focus that session. If Sidekick's window displays a source buffer after `:show()`, restore its terminal with `vim.api.nvim_win_set_buf(session.win, session.buf)`. If an older Codex handoff resumed the original chat and the CLI shows the read-only screen, use the displayed `f fork` action when a fork is wanted.
