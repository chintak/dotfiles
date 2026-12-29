# shared

Agent config written **once** and installed into every coding-agent
package (`opencode`, `claude`, `pi`, `pi-roam`). Nothing here is applied directly. Each
package pulls it in, and its store copy holds real files, so either package
installs alone on a new machine.

| Source | How packages use it |
|--------|---------------------|
| `AGENTS.md` | git symlink `configs/<pkg>/files/AGENTS.md → ../../../shared/AGENTS.md`. OpenCode reads `~/.config/opencode/AGENTS.md`. Claude Code reads `~/.claude/CLAUDE.md`, which is just `@AGENTS.md`. pi reads `~/.pi/agent/AGENTS.md`. Pi Roam reads `~/.config/pi/AGENTS.md` (the machine's global AGENTS.md). Tool-specific notes live in labelled sub-bullets, not in separate files. |
| `skills/` | git symlink `configs/<pkg>/files/skills → ../../../shared/skills`. OpenCode links the whole dir. Claude, pi and pi-roam link one `<agent-dir>/skills/<name>` per skill, because other tools also write into those dirs (pi-roam's are `~/.config/pi/skills/<name>`). **Adding a skill means adding a `file = skills/<name>\|~/.claude/skills/<name>` line to `configs/claude/manifest`, a `file = skills/<name>\|~/.pi/agent/skills/<name>` line to `configs/pi/manifest`, and a `file = skills/<name>\|~/.config/pi/skills/<name>` line to `configs/pi-roam/manifest`.** |
| `mcp.json` | tool-neutral server list, rendered by `render-mcp.py` into the generated block of `configs/opencode/files/opencode.jsonc`, `configs/claude/files/mcp.json`, `configs/pi/files/mcp.json`, and `configs/pi-roam/files/mcp.json`. Commit the rendered output. |

## mcp.json fields

- `command`: stdio argv (OpenCode `local`, Claude `stdio`).
- `url`: remote server (OpenCode `remote`, Claude `http`).
- `bearer`: the env var holding an `Authorization: Bearer` token.
  - OpenCode: `oauth: false` + `{env:VAR}`, resolved by the daemon.
  - Claude: a `headersHelper` running `mcp-bearer.sh VAR`. It tries env →
    keychain `dot-mcp-VAR` → the OpenCode daemon env, if installed.
  - pi: an `Authorization` header value `!~/.../pi/bin/mcp-bearer.sh VAR`
    (pi runs `!command` values through the shell and uses stdout); same lookup.
  - pi-roam: bridged over stdio. Its own `mcp.json` (Pi's `pi-file-config.ts`)
    refuses `headers`/`oauth`/`env` and takes `url` or `command`/`args` only,
    and GitHub's OAuth server has no dynamic client registration — so a
    bearer server renders as `npx mcp-remote … --header-command
    ~/.config/dot/pi-roam/bin/mcp-headers.sh VAR --no-oauth`: the header comes
    from pi-roam's `mcp-bearer.sh` (same env → keychain → OpenCode daemon
    lookup), never the file or the process arguments.
- `pi_roam`: `{command: [...]}` override of what the pi-roam target renders
  (the stdio bridge above); a server without it renders `url` or
  `command`/`args`.
- `env`: `{VAR: VAR}` passthrough (`{env:VAR}` in OpenCode, `${VAR}` in pi).
- `only`: limit a server to some targets. `huggingface` is
  `opencode`+`pi`+`pi-roam` (Claude Code gets it as a claude.ai connector),
  `exa` is `opencode`-only (Claude Code has the connector, pi has the Exa
  extension).
- `protocol`: OpenCode MCP protocol negotiation (`legacy` | `auto` |
  `2026-07-28`); ignored by Claude, pi and pi-roam.
- `comment`: rendered as a `//` comment above the OpenCode entry.

## Workflow

```bash
$EDITOR shared/mcp.json && shared/render-mcp.py   # or AGENTS.md / skills/
zsh test/shared-sync.zsh                          # links, skill list, render freshness
dot bump opencode minor && dot bump claude minor && dot bump pi minor && dot bump pi-roam minor  # every package ships the change
dot apply opencode claude pi pi-roam
```
