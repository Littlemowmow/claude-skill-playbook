#!/usr/bin/env bash
#
# install.sh — pull every confirmed skill source into ~/.claude/skills and wire
# the symlinks. Plugins (superpowers, claude-mem, official) are added via the
# Claude Code /plugin command — see the printed instructions at the end.
#
# Safe to re-run: existing clones are pulled, existing symlinks are refreshed.

set -euo pipefail

SKILLS_DIR="${HOME}/.claude/skills"
mkdir -p "${SKILLS_DIR}"
cd "${SKILLS_DIR}"

# --- helper: clone if missing, else pull -------------------------------------
clone_or_pull() {
  local url="$1" dir="$2"
  if [ -d "${dir}/.git" ]; then
    echo "↻ updating ${dir}"
    git -C "${dir}" pull --ff-only || echo "  (skip pull for ${dir})"
  else
    echo "⬇ cloning ${dir}"
    git clone --depth 1 "${url}" "${dir}"
  fi
}

# --- helper: make a symlink (overwrite if it already exists) ------------------
link() {
  local target="$1" linkname="$2"
  if [ -e "${target}" ]; then
    ln -sfn "${target}" "${linkname}"
    echo "🔗 ${linkname} -> ${target}"
  else
    echo "⚠ skip symlink — target missing: ${target}"
  fi
}

echo "==> Installing confirmed skill repos into ${SKILLS_DIR}"

# 1. BuilderIO core (efficient-fable/frontier, stay-within-limits, recaps,
#    visual-plan, visual-recap). Ships skill folders; clone into a holding dir
#    and link each one out so Claude sees them at the top level.
clone_or_pull "https://github.com/BuilderIO/skills.git" "builderio-skills"
for s in efficient-fable efficient-frontier stay-within-limits quick-recap visual-plan visual-recap; do
  # adjust the inner path if BuilderIO reorganizes; common layouts handled below
  if [ -d "builderio-skills/${s}" ]; then
    link "${SKILLS_DIR}/builderio-skills/${s}" "${SKILLS_DIR}/${s}"
  elif [ -d "builderio-skills/skills/${s}" ]; then
    link "${SKILLS_DIR}/builderio-skills/skills/${s}" "${SKILLS_DIR}/${s}"
  else
    echo "⚠ couldn't locate BuilderIO skill '${s}' — check the repo layout"
  fi
done

# 2. impeccable — production frontend craft
clone_or_pull "https://github.com/pbakaus/impeccable.git" "impeccable"
link "${SKILLS_DIR}/impeccable/.claude/skills/impeccable" "${SKILLS_DIR}/impeccable-skill"

# 3. ui-ux-pro-max — UI/UX decision database
clone_or_pull "https://github.com/nextlevelbuilder/ui-ux-pro-max-skill.git" "ui-ux-pro-max-skill"
link "${SKILLS_DIR}/ui-ux-pro-max-skill/.claude/skills/ui-ux-pro-max" "${SKILLS_DIR}/ui-ux-pro-max"

# 4. taste-skill — anti-slop landing/portfolio design
clone_or_pull "https://github.com/leonxlnx/taste-skill.git" "taste-skill"
link "${SKILLS_DIR}/taste-skill/skills/taste-skill" "${SKILLS_DIR}/design-taste-frontend"

# 5. huashu-design — prototypes + design direction
clone_or_pull "https://github.com/alchaincyf/huashu-design.git" "huashu-design"

echo
echo "==> Skill repos installed."

# --- MCP servers -------------------------------------------------------------
# Playwright MCP: live browser control for QA/testing sub-agents.
echo
echo "==> Registering Playwright MCP (user scope)"
if command -v claude >/dev/null 2>&1; then
  claude mcp add --scope user playwright -- npx @playwright/mcp@latest \
    && echo "✓ playwright MCP added — run 'claude mcp list' to confirm" \
    || echo "⚠ 'claude mcp add' failed (already added?) — check 'claude mcp list'"
else
  echo "⚠ 'claude' CLI not on PATH — add Playwright MCP manually:"
  echo "    claude mcp add --scope user playwright -- npx @playwright/mcp@latest"
fi
echo
cat <<'PLUGINS'
==> Now add the PLUGINS from inside Claude Code (these are NOT git clones):

    /plugin marketplace add obra/superpowers
    /plugin install superpowers@superpowers

    /plugin marketplace add thedotmack/claude-mem
    /plugin install claude-mem@claude-mem

    /plugin marketplace add anthropics/claude-plugins-official
    /plugin install figma@claude-plugins-official
    /plugin install vercel@claude-plugins-official
    /plugin install frontend-design@claude-plugins-official
    /plugin install feature-dev@claude-plugins-official
    /plugin install security-guidance@claude-plugins-official
    /plugin install swift-lsp@claude-plugins-official

==> Finally, install the brain:

    cp CLAUDE.md ~/.claude/CLAUDE.md

    Then restart Claude Code. It should greet you as Mr. Faraaz and confirm
    the efficiency skills are loaded.

NOTE: gstack, loki-mode, ios-simulator, ffuf, and sidequest skills are NOT
installed by this script — their sources are unconfirmed. See SOURCES.md ⚠.
PLUGINS
