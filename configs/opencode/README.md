# opencode

Versions the **hand-authored** parts of `~/.config/opencode/`; everything
else in that directory is runtime state the app or the herdr integration
owns and stays independent.

- `files/opencode.jsonc` → `~/.config/opencode/opencode.jsonc`: agent
  settings. LSP + formatters are on, and the `do` agent's worktrees go in
  `.worktrees/`. The `mcp` block between the BEGIN/END markers is
  **generated** from `shared/mcp.json` by `shared/render-mcp.py`. It
  contains Roblox Studio (local), alphaxiv (remote, OAuth via `/mcps`,
  pinned to `protocol: legacy` because the server rejects OpenCode's
  2026-07-28 negotiation probe), HuggingFace and **github** (remote,
  `oauth: false` + Bearer
  `{env:HF_TOKEN}` / `{env:GITHUB_PERSONAL_ACCESS_TOKEN}`), and Exa (local,
  `{env:EXA_API_KEY}`). See **Environment & secrets** below.
- `files/tui.jsonc` → `~/.config/opencode/tui.jsonc`: loads the herdr TUI
  session plugin (`herdr-tui-session.js`), which the herdr opencode
  integration installs and keeps updated.
- `files/agents/` → `~/.config/opencode/agents/`: agent definitions. Edit
  them in the repo; new panes read them at startup. Claude ports live in
  `configs/claude/files/agents/`.
- `files/skills` → `~/.config/opencode/skills/`: git symlink to
  `shared/skills`, shared with Claude Code.
- `files/AGENTS.md` → `~/.config/opencode/AGENTS.md`: git symlink to
  `shared/AGENTS.md`, shared with Claude Code (its `CLAUDE.md` imports it).

## Environment & secrets

`{env:NAME}` for MCP is resolved in the **background service**, not your
shell. The service is usually started by launchd or the desktop app, so every
credential must be persisted *for it*:

```bash
opencode service set env GITHUB_PERSONAL_ACCESS_TOKEN "<fine-grained PAT>"  # github MCP
opencode service set env HF_TOKEN "$(cat ~/.cache/huggingface/token)"       # huggingface MCP
opencode service set env EXA_API_KEY "$EXA_API_KEY"                         # exa MCP (static)
opencode service stop && opencode service start
opencode api get /api/mcp        # expect all "connected"
```

- **`github`**: a fine-grained PAT (`GITHUB_PERSONAL_ACCESS_TOKEN`). Not stored
  in `~/.env`; never use `GITHUB_TOKEN` (gh CLI `gho_` token — unsupported,
  expires, and a documented 401 cause).
- **`HF_TOKEN`**: pulled from the hf CLI; never frozen into `~/.env` (a frozen
  copy shadows the CLI's own credential).
- **Static keys** in `~/.env` (sourced from `~/.zshenv`): `EXA_API_KEY`,
  `LANGFUSE_*`, `OPENCODE_ENABLE_EXA`.
- Persisted env lives in `~/.config/opencode/service.json` (`0600`); read with
  `opencode service get env NAME`, remove with `opencode service unset env NAME`.

If a remote server reports `HTTP 400 Authorization header is badly formatted`,
the daemon is sending an empty `Bearer ` — the credential never reached it.
Rotate by re-running the relevant `service set env` line and restarting.

**Deliberately not versioned:**
- `plugins/` — `herdr-agent-state.js` is installed and overwritten by the
  herdr integration on every update; dot would fight it. Add custom
  hooks/plugins beside it instead (per its own header).
- `cli.json` / `service.json` — 0600 runtime state incl. local server
  credentials.
- `package.json` + `node_modules/` — plugin dependencies managed by the
  herdr integration.
- `herdr-opencode/`, `herdr-tui-session.js` — installed by the herdr
  integration, not by dot.
