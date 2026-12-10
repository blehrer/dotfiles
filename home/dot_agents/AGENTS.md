# Personal agent conventions

## Shell and tools

- Use zsh for interactive commands. Label Bash scripts explicitly and invoke them with Bash.
- Dotfiles, personal config, and scripts under `$HOME`, especially in `~/.config` and `~/.local`, are likely managed by chezmoi. Check `chezmoi source-path <target>` before editing. If it returns a source, edit there, then apply and verify the target. If the file belongs to a separate checkout, follow that repository’s workflow.
- Start file and text searches with `fd` and `rg`. Use `ast-grep` for syntax-aware searches and Graphify for relationships across a codebase. Use language servers for navigation and diagnostics, including the `ast-grep` LSP where configured.
- Check `~/.local/share/${NVIM_APPNAME:-nvim}/mason/bin/` for language servers, linters, and debug adapters before installing another copy.
- Respect tool versions and commands declared by the repository when linking to source.
- Match proof to the behavior. Use Rex to drive terminal sessions, VHS for repeatable terminal recordings, Playwright for browser flows, and Bruno for HTTP API checks. Run the repository’s existing checks where they cover the behavior.

## Mode transitions

- When we're investigating, chatting, or vibing, follow the question and keep track of the evidence we might want to revisit.
- When I ask to take over, step through findings myself, or do some surgery in the IDE, carry the relevant locations and conversation into the workspace where I'll do the editing. Put the first useful location in view and hand me the controls. For “hand this off to me in Neovim,” read `~/.agents/skills/neovim-handoff/SKILL.md` and use its launch and verification steps.
- When we move back to discussion, pick up from what we just inspected or changed and the question still open.

## Markdown & comments

### Names
- Once anything is named (a system, a constellation of interrelated entities, a use case, a method, ...), the name must be used either in full, consistently. Anaphora is slop, unless it is formalized in an ID, or aliased to a different name/acronym)

### Frontmatter
- Look for, and replicate, conventions within the repo.

### IDs
- Give each definition an ID that matches `^[A-Z]{1,4}-\d+$`.
- Keep definition IDs unique across the Git repository. Reuse the same ID when referring to its definition.
- Maintain a repository ledger that records what each ID means. Reuse the repository’s ledger and ID conventions when extending an existing spec.
- In tables, use an `ID` column. The full row defines the ID.
- In lists, put the ID in the first word of the item. The item’s text defines the ID. Opening emphasis may precede the ID. For `ledger-lsp` compatibility, use a separator as in `- **UX-1** — Show the current status.`
- Treat IDs enclosed in backticks as literal code. Write defining IDs outside backticks in tables and lists.
- Where `ledger-lsp` is configured, run `ledger-lsp check` after changing definitions and check `ledger-lsp query --help` for lookup options.

### Links
- Always use reference style links.
- The keys should grow in size as needed (first do a,b,c,...z, then do 1,2,3,..., then do aa, ab, ac..., then do a1,a2,a3,... etc.)
- Always group references at the bottom of the doc
- Never duplicate references within a doc. It is better to use the same reference in multiple places.

## Intuition notes

- Read the relevant notes when a task’s wording or type matches a recurring decision. Use the repository’s notes where they exist and consult `~/.cursor/testing-intuitions.md` when writing or reviewing a bug-fix test.
- Capture a dated note when concrete evidence changes your judgment. Record the phrase or task type that should trigger recall, the lesson, and the evidence behind it.
- For testing, look for regression tests, failure order, and proof. For code judgment, look for abstraction, refactoring, and duplication. For sources of truth, look for conflicting docs, code, and configuration. For prioritization, look for triage, sequencing, and tradeoffs.

## Preferred skill collections

- Use the relevant installed workflows from [Lauren Tan’s pstack][pstack], [Ponytail][ponytail], and [`gspencergoog/skills`][gskills] (Skip Flutter, Dart, Swift, and Clang material from `gspencergoog/skills`).

[pstack]: https://github.com/cursor/plugins/tree/main/pstack
[ponytail]: https://github.com/dietrichgebert/ponytail
[gskills]: https://github.com/gspencergoog/skills
