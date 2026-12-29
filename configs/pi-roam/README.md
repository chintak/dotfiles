# pi-roam

Versions the **hand-authored** parts of the Pi Roam app's agent config
(`~/.config/pi/`). It is standalone and opt-in: the manifest's `when` gate
skips it on a machine where Pi Roam isn't installed (state
`inapplicable`), so profiles can list it safely. Shared content
(`AGENTS.md`, skills, MCP servers) comes from `shared/` (see
`shared/README.md`); Pi Roam's runtime and stores live under
`~/Library/Application Support/Pi/` and stay independent.

- `files/AGENTS.md` → `~/.config/pi/AGENTS.md` (git symlink to
  `shared/AGENTS.md`). `~/.config/pi` is the machine's global folder for
  AGENTS.md files; Pi Roam's prompt plugin reads the global file from
  there for every session.
- `files/skills/<name>` → `~/.config/pi/skills/<name>`, one manifest line
  per skill (git symlink to `shared/skills`). Pi Roam offers them as Home
  folder skills (`~/.config/pi/skills` and `~/.agents/skills`);
  per-skill links leave `rex` and anything else there alone.
- `files/mcp.json` → `~/.config/pi/server/default/mcp.json`. This is Pi
  Roam's own ("This Pi's") `mcp.json` — each entry becomes an MCP server
  thing at Global, kept in step with the file by the mcp plugin.
  **Generated** by `shared/render-mcp.py`; don't edit it. The file is a
  closed root with `mcpServers` only, and the plugin refuses
  `headers`/`oauth`/`env` (entries are `url`, or `command` + `args`), so
  the renderer drops the dotfile bearer tokens on this target:
  - `roblox-studio` — stdio program (the Roblox Studio app on this Mac).
  - `alphaxiv` — HTTP, OAuth sign-in through the server's Sign in card in
    the app.
  - `huggingface` — HTTP, connects anonymously (no bearer on this route).
  - `github` — HTTP, OAuth sign-in through the server's Sign in card.
  `mac-work` gets `mcp-work.json` (`{"mcpServers": {}}`), like opencode,
  Claude Code and pi.
- `when` (manifest) — `mac` only in practice (Pi Roam's app is
  `/Applications/Pi Roam.app` or `~/Applications/Pi Roam.app`); the path
  `~/.config/pi/server/default` uses the Pi name `default` as
  `PI_ROAM_PI_DIRS` reports it.

**Deliberately not versioned:**
- the rest of `~/.config/pi/server/default/` (models, keybindings and
  other config the app rewrites).
- `~/Library/Application Support/Pi/` — runtime, stores, plugins.
- sign-ins: MCP OAuth tokens are kept in Pi Roam's Secrets, never in
  `mcp.json`.
- `~/.config/pi/skills/` entries dot didn't install, and `~/.agents/`.
