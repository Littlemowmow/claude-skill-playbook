# Skill Sources — the full manifest

Everything you need to pull, grouped by family. Run `install.sh` to do all of it
automatically, or follow the per-source commands here by hand.

There are two install mechanisms:

- **Skills** = git repos cloned into `~/.claude/skills/` (some need a symlink so
  Claude finds the inner skill folder).
- **Plugins** = added through Claude Code's plugin **marketplaces**, then
  installed by name. Marketplaces are GitHub repos; you add the repo once, then
  install plugins from it.

---

## ✅ Confirmed — the core stack (these are the ones the CLAUDE.md mandates)

### 1. BuilderIO/skills — orchestration + planning core
- **Repo:** https://github.com/BuilderIO/skills
- **Gives you:** `efficient-fable`, `efficient-frontier`, `stay-within-limits`,
  `quick-recap`, `visual-plan`, `visual-recap`
- **Install:** clone into `~/.claude/skills/` (it ships skill folders directly).

### 2. pbakaus/impeccable — production frontend craft
- **Repo:** https://github.com/pbakaus/impeccable
- **Gives you:** `impeccable` (design / redesign / audit / polish / animate /
  token extraction — ~23 sub-commands)
- **Symlink:** `~/.claude/skills/impeccable-skill` → `impeccable/.claude/skills/impeccable`

### 3. nextlevelbuilder/ui-ux-pro-max-skill — UI/UX decision database
- **Repo:** https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
- **Gives you:** `ui-ux-pro-max` + sub-skills (`design`, `design-system`,
  `brand`, `ui-styling`, `banner-design`, `slides`)
- **Symlink:** `~/.claude/skills/ui-ux-pro-max` → `ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max`

### 4. leonxlnx/taste-skill — anti-slop landing / portfolio design
- **Repo:** https://github.com/leonxlnx/taste-skill
- **Gives you:** `design-taste-frontend` (marketing surfaces, non-templated UIs)
- **Symlink:** `~/.claude/skills/design-taste-frontend` → `taste-skill/skills/taste-skill`

### 5. alchaincyf/huashu-design — prototypes + design direction
- **Repo:** https://github.com/alchaincyf/huashu-design
- **Gives you:** `huashu-design` (HTML hi-fi prototypes, animations, slides,
  variant exploration, 5-dimension review)
- **Install:** clone into `~/.claude/skills/`.

---

## ✅ Confirmed — plugins (added via marketplace)

### 6. obra/superpowers — process discipline (brainstorm / debug / TDD / plans)
- **Marketplace repo:** https://github.com/obra/superpowers
- **Plugin:** `superpowers`
- **Install (in Claude Code):**
  ```
  /plugin marketplace add obra/superpowers
  /plugin install superpowers@superpowers
  ```

### 7. thedotmack/claude-mem — persistent memory
- **Marketplace repo:** https://github.com/thedotmack/claude-mem
- **Plugin:** `claude-mem`
- **Install:**
  ```
  /plugin marketplace add thedotmack/claude-mem
  /plugin install claude-mem@claude-mem
  ```

### 8. anthropics/claude-plugins-official — official plugin marketplace
- **Marketplace repo:** https://github.com/anthropics/claude-plugins-official
- **Plugins in use:** `figma`, `vercel`, `frontend-design`, `feature-dev`,
  `security-guidance`, `swift-lsp`
- **Install:**
  ```
  /plugin marketplace add anthropics/claude-plugins-official
  /plugin install figma@claude-plugins-official
  /plugin install vercel@claude-plugins-official
  /plugin install frontend-design@claude-plugins-official
  /plugin install feature-dev@claude-plugins-official
  /plugin install security-guidance@claude-plugins-official
  /plugin install swift-lsp@claude-plugins-official
  ```
  > Exact plugin names can drift; if one 404s, run `/plugin marketplace add` then
  > browse the marketplace with `/plugin` and install interactively.

---

## ✅ Confirmed — MCP servers

MCP servers are a third mechanism (not skills, not plugins). They give Claude
live tools — a browser, a database, an API. They're registered with `claude mcp
add` or via a project `.mcp.json`.

### 9. Playwright MCP — live browser control for QA / testing
- **Repo:** https://github.com/microsoft/playwright-mcp
- **Package:** `@playwright/mcp` (npm, run via `npx`)
- **Gives you:** a real browser Claude can drive — navigate, click, fill forms,
  screenshot, assert page state, run end-to-end QA flows. This is the muscle
  behind the "delegate browser/test passes to sub-agents" half of the playbook.
- **Install — user scope (available in every project):**
  ```bash
  claude mcp add --scope user playwright -- npx @playwright/mcp@latest
  ```
- **Or — project scope (commit an `.mcp.json` to a repo):** use the template at
  [`mcp/.mcp.json`](mcp/.mcp.json) in this repo — copy it to a project root.
- **Verify:** run `claude mcp list` and confirm `playwright` shows `connected`.
  First run downloads the browser; if it fails, run `npx playwright install`.

> Headless by default. Add `--headed` after `@latest` in the args if you want to
> watch the browser, or `--isolated` for a fresh profile each run.

---

## ⚠️ Verify before relying on these (sources inferred, not confirmed)

The inventory found these installed, but couldn't confirm the exact public repo.
Don't blind-clone a guessed URL — confirm with the original owner first.

| Skill | Best-guess source | Status |
|---|---|---|
| `gstack` (browse, codex, ship, design-review, investigate, canary, land-and-deploy, make-pdf, office-hours, etc. — the big `(gstack)` family) | gstack CLI / its own marketplace | Installed via the gstack tool, not a plain skill clone. Confirm the install command with the owner. |
| `loki-mode` + `loki-mode-skills` | npm `loki-mode` (conorluddy) | Installed via npm + symlink. Verify package name. |
| `ios-simulator-skill` | conorluddy/xc-mcp (inferred) | iOS sim testing/automation. Unconfirmed repo. |
| `sidequest-design-reviewer` | local / project-specific | Looks bespoke to a private project — probably not portable. |
| `ffuf-skill` | local / custom | Security fuzzing wrapper; origin unknown. |

> Rule of thumb: ship the ✅ confirmed stack first. Add the ⚠️ ones only after the
> owner hands you the real install command. Honest gaps beat broken clones.

---

## Where things land

```
~/.claude/
├── CLAUDE.md                          # the brain (from this repo)
└── skills/
    ├── efficient-frontier/            # BuilderIO/skills
    ├── efficient-fable/
    ├── stay-within-limits/
    ├── quick-recap/
    ├── visual-plan/
    ├── visual-recap/
    ├── impeccable/                    # pbakaus/impeccable (clone)
    ├── impeccable-skill ->            # symlink into impeccable
    ├── ui-ux-pro-max-skill/           # nextlevelbuilder/ui-ux-pro-max-skill (clone)
    ├── ui-ux-pro-max ->               # symlink
    ├── taste-skill/                   # leonxlnx/taste-skill (clone)
    ├── design-taste-frontend ->       # symlink
    └── huashu-design/                 # alchaincyf/huashu-design (clone)

Plugins (superpowers, claude-mem, figma, vercel, …) live under ~/.claude/plugins
and are managed by /plugin, not by cloning into skills/.
```
