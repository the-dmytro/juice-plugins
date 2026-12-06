# Juice plugins

[Juice](https://tryjuice.ai) (a taste model for designing websites, app screens, emails and slides) packaged as a plugin marketplace for **Claude Code**, **Codex / ChatGPT** and **Grok Build** (formerly Cursor), with an install script for **Mistral Vibe**. Add the repo once and install or update Juice through each tool's own plugin system. No zip downloads.

One repository serves every tool. Each tool reads its own marketplace file:

| Tool | Marketplace file | Plugin |
| --- | --- | --- |
| Claude Code / Claude desktop | `.claude-plugin/marketplace.json` | `plugins/claude/juice` |
| Codex (CLI, app, ChatGPT) | `.agents/plugins/marketplace.json` | `plugins/chatgpt/juice` |
| Grok Build (formerly Cursor) | `.cursor-plugin/marketplace.json` | `plugins/chatgpt/juice` |
| Mistral Vibe | none; `scripts/install-vibe.sh` copies the plugin | `plugins/chatgpt/juice` |

The two variants share the same MCP server (`https://api.tryjuice.ai/mcp`) and assets. They differ only in `skills/juice/SKILL.md`: the Claude variant renders designs as Claude Artifacts, and the ChatGPT variant writes them into the project. Grok Build and Vibe use the ChatGPT variant, since neither can show Claude Artifacts.

## Install

### Claude Code

```
/plugin marketplace add the-dmytro/juice-plugins
/plugin install juice@juice-plugins
```

Or from a shell:

```sh
claude plugin marketplace add the-dmytro/juice-plugins
claude plugin install juice@juice-plugins
```

### Codex / ChatGPT

```sh
codex plugin marketplace add the-dmytro/juice-plugins
codex plugin add juice@juice-plugins
```

In the Codex app, Juice also appears in the plugin directory under the **Juice** marketplace once the marketplace is added.

### Grok Build (formerly Cursor)

Import `https://github.com/the-dmytro/juice-plugins` as a marketplace (Dashboard, Plugins & MCPs, Team marketplaces, Import from a repository), then install **juice**. The marketplace keeps Cursor's `.cursor-plugin/` file names.

### Mistral Vibe

Vibe has no plugin marketplace. It loads plugin folders from `~/.vibe/plugins`, so clone the repo and copy the plugin there:

```sh
git clone https://github.com/the-dmytro/juice-plugins
juice-plugins/scripts/install-vibe.sh
```

Pass `--project DIR` to install into `DIR/.vibe/plugins` instead. In Vibe, run `/reload-plugins`, then `/mcp login juice`. To update, `git pull` and run the script again; it only replaces a copy it installed itself.

The first time the agent calls Juice, a browser window opens Juice's OAuth screen. Sign in and authorize; you don't need an API key.

## Updating

When tryjuice.ai ships a new zip:

```sh
scripts/sync-from-zip.sh claude  ~/Downloads/juice-claude.zip
scripts/sync-from-zip.sh chatgpt ~/Downloads/juice-chatgpt.zip
```

Bump `version` in `.claude-plugin/marketplace.json` and `.cursor-plugin/marketplace.json` if the plugin version changed, then commit and push. Users pick up the change with:

```sh
claude plugin marketplace update juice-plugins
```

```sh
codex plugin marketplace upgrade juice-plugins
```

Grok Build re-indexes the marketplace from the repository (or automatically with auto refresh). For Vibe, rerun `scripts/install-vibe.sh` after `git pull`.

## Layout

```
.claude-plugin/marketplace.json     Claude Code marketplace
.agents/plugins/marketplace.json    Codex marketplace
.cursor-plugin/marketplace.json     Grok Build (Cursor) marketplace
plugins/claude/juice/               Claude variant (vendored as shipped by tryjuice.ai)
plugins/chatgpt/juice/              ChatGPT/Codex variant (vendored as shipped by tryjuice.ai)
scripts/sync-from-zip.sh            Refresh a variant from a downloaded zip
scripts/install-vibe.sh             Install the ChatGPT variant into Mistral Vibe
```

Each plugin folder is kept as the vendor ships it (Claude `.claude-plugin/plugin.json`, portable Agent Plugins `plugin.json` with the `com.openai` extension that Codex reads, Cursor manifest, and MCP configs). The only change is that the vendor's per-plugin `marketplace.json` is removed, because the marketplace now lives at the repo root.
