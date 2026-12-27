# pi

Versions the **hand-authored** parts of pi's user config (`~/.pi/agent/`).
It is standalone: `dot apply pi` works on a machine with no other agent
installed. Shared content (`AGENTS.md`, skills, MCP servers) comes from
`shared/` (see `shared/README.md`); model prefs and runtime state stay
independent.

- `files/AGENTS.md` → `~/.pi/agent/AGENTS.md` (git symlink to
  `shared/AGENTS.md`). pi reads it as the user-level context file.
- `files/skills/<name>` → `~/.pi/agent/skills/<name>`, one manifest line
  per skill (git symlink to `shared/skills`). Per-skill links leave
  `exa-search`, `git-changes`, and anything else in `~/.pi/agent/skills/`
  alone.
- `files/agents/` → `~/.pi/agent/agents/`. The same `do`, `focus`,
  `critique`, and `review` prompts as Claude Code, in pi subagent
  frontmatter (`name`, `description`, `tools`).
  - `critique`, `review`, and `focus` get `tools: read, grep, find, ls,
    bash` — no `edit`/`write`; `do` has the full default tool set.
  - `focus` is a planning persona for a subagent here; pi has no primary
    agent flag, so use it on demand or keep planning in the main session.
- `files/extensions/subagent/` → `~/.pi/agent/extensions/subagent/`:
  pi's bundled subagent extension (`index.ts`, `agents.ts` from
  `examples/extensions/subagent` of the installed pi package). It reads
  `~/.pi/agent/agents/*.md` and registers the `subagent` tool (single,
  parallel, chain). Models are omitted so children inherit the session.
- `files/mcp.json` → `~/.pi/agent/mcp.json`. **Generated** by
  `shared/render-mcp.py`; don't edit it. Contains Roblox Studio (stdio),
  alphaxiv (HTTP, OAuth via `/mcp login`), HuggingFace and **github**
  (HTTP, Bearer via `!command` helper). `mac-work` gets `mcp-work.json`
  (none), like opencode and Claude Code.
- `files/bin/` → `~/.config/dot/pi/bin/`
  - `mcp-bearer.sh VAR` prints `Bearer <token>` for the MCP `Authorization`
    header `!command`. Token sources: `$VAR`, then keychain
    `dot-mcp-VAR`, then the OpenCode daemon env (optional). On a pi-only
    machine: `security add-generic-password -U -a "$USER" -s
    dot-mcp-GITHUB_PERSONAL_ACCESS_TOKEN -w`.

**Deliberately not versioned:**
- `settings.json`: pi rewrites it (`/settings`, model cycling), so a symlink
  would sit permanently "modified".
- `auth.json`, `models-store.json`, `sessions/`, `npm/`, `install/`, `bin/`:
  owned by pi.
- the `~/.pi/agent/skills/` and `extensions/` entries dot didn't install
  (`exa-search`, `git-changes`, `exa.ts`, `pdf/`, `image-model-router.ts`,
  `herdr-agent-state.ts`, `rex-status.ts`).
