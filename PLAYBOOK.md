# The Playbook — how to actually drive this

The skills are tools. This is the doctrine for using them. Read it once, then
keep it next to you for the first week.

---

## 1. The mental model: you are a team lead, not a typist

The single biggest upgrade in how you work with Claude is to stop treating it as
a thing that does one task at a time, and start treating it as a **lead engineer
who has a team of cheaper engineers under it.**

- The lead (the expensive model — Opus, or Fable) is for **judgment**:
  architecture, what matters, what's risky, resolving ambiguity, and the final
  sign-off.
- The team (sub-agents) is for **volume**: reading 40 files, scanning a repo,
  making the same edit in 12 places, running the test suite, taking screenshots.

You pay a premium for the lead's tokens. Wasting them on grunt work the team
could do is the one mistake to never make.

---

## 2. efficient-frontier — the orchestration engine

`efficient-frontier` (and its twin `efficient-fable` for Fable models) is loaded
at the start of every session. Here's what it actually makes you do:

**Step 1 — split the work.**
- *Frontier-only* (keep): architecture, prioritization, ambiguity, risk,
  synthesis, final review.
- *Delegable* (push down): research scans, repo inventory, search, docs
  extraction, browser/test passes, log reduction, narrow coding, mechanical
  edits.

**Step 2 — write a handoff packet per slice.** The sub-agent never saw your
conversation. So the packet spells out everything:

```
Repo path:        ~/Developer/<project>
Objective:        <one sentence>
Scope:            <exactly what to touch>
Out of scope:     <what NOT to touch>
Look at:          <files / search targets>
Return format:    <compact, structured — findings + files + commands + risk>
Verify with:      <exact commands>
Stop if:          live code ≠ assumption | a check fails twice | needs files
                  outside scope | can't produce evidence
```

**Step 3 — fan out in parallel.** Independent slices launch as a swarm *in one
message* so they run concurrently. Cap each wave at ~3 agents unless told
otherwise (that's the budget guardrail talking).

**Step 4 — demand compact returns.** Not a wall of text. Findings, changed
files, commands run, residual risk, stop conditions hit, and the decisions left
for you.

**Step 5 — review centrally.** Sub-agent output is *evidence*, not a verdict.
Reopen the high-risk files yourself. If two agents disagree, you break the tie.

---

## 3. Agent swarms — when and how to fan out

**Fan out when:** you have 2+ independent pieces of work with no shared state and
no sequential dependency. Examples:
- "Audit these 5 areas of the codebase" → 5 agents, one per area.
- "Find every place X is used and summarize" → swarm by directory.
- "Read these 6 docs and extract the API surface" → one agent per doc.

**Do NOT fan out when:**
- Your next move depends on the result (don't delegate the blocker).
- Two agents would edit the same files (write conflicts).
- The task is small enough that the dispatch overhead isn't worth it.

**Scale tiers:**
1. **A few agents (2–3):** the everyday case. One message, multiple agent calls.
2. **A deterministic workflow:** for big, repeatable fan-out — audits,
   migrations, broad sweeps, "review every changed file." This pipelines work
   across many agents with verification stages, instead of you driving each one
   by hand. Reach for it when the work is large and the structure is known.

**The discipline that makes swarms safe:** every agent gets stop conditions, no
two agents touch the same files, and you inspect the risky evidence yourself
before declaring done.

---

## 4. stay-within-limits — don't torch the budget

Parallel swarms burn tokens fast. The budget skill is the counterweight:

- Check usage **between waves**, not mid-flight (interrupting in-flight agents
  loses work).
- If the active **5-hour** or **weekly** window is at or above **95%**, stop
  launching new work and schedule a clean resume for when the window clears.
- On resume, re-check the real window — don't trust elapsed wall-clock alone.
- The active-block check in Claude Code:
  ```sh
  npx -y ccusage@latest blocks --active --json
  ```

The trade you're managing: parallelism is fast but expensive. Swarm hard, then
breathe and check the meter.

---

## 5. superpowers — process before implementation

The `superpowers` plugin enforces one rule: **if a skill might apply (even 1%),
invoke it before you respond** — including before clarifying questions.

Order of operations when several could apply:
1. **Process skills first** — they decide *how* you approach the task:
   - `brainstorming` before any new feature / "let's build X."
   - `systematic-debugging` before proposing any bug fix.
   - `writing-plans`, `test-driven-development`,
     `verification-before-completion` at the right moments.
2. **Implementation skills second** — frontend, design, domain-specific.

"Let's build X" → brainstorm, *then* build. "Fix this bug" → debug
systematically, *then* patch. Never skip the process skill because the
instruction only said "add X."

---

## 6. Design skills — initiate, don't deliberate

Any design-type product (UI, landing page, dashboard, component, mobile,
prototype, slides, branding, redesign, "does this look good") is a **skill
trigger**. Pick the lead skill and fire it *before* producing output:

- **Exploring / direction unclear** → `huashu-design` or `ui-ux-pro-max`.
- **Landing / portfolio / marketing** → `design-taste-frontend` (+ `ui-ux-pro-max`
  for palette & type).
- **Product UI craft / polish** → `impeccable` (+ `ui-ux-pro-max` database).
- **Prototype / animation / slides** → `huashu-design`.
- **Design review / audit** → `impeccable` audit and/or `huashu-design` 5-dim.

Default entry point when unsure: `ui-ux-pro-max` (the broad decision layer),
then compose the others. Design skills run **on top of** the session-start and
visual-plan mandates, never instead of them.

---

## 7. visual-plan — no plan ships as plain text

After any plan — plan-mode exit, written implementation plan, `/plan-*` skill,
roadmap, design doc — invoke `visual-plan` and produce the visual version before
execution starts. A plan isn't "delivered" until its visual form exists. This is
non-negotiable and it's the last gate before you start building.

---

## 8. A full session, start to finish (the shape to copy)

```
1.  Session opens.
    → Invoke efficient-frontier + stay-within-limits. Confirm loaded.
2.  Read the request. Does a process skill apply? (brainstorm? debug?)
    → If yes, invoke it first.
3.  Split the work: what's frontier-only, what's delegable.
4.  Delegable + independent? → write handoff packets → dispatch a swarm
    (one message, ≤3 agents, each with stop conditions).
5.  Frontier-only work → do it yourself: architecture, priorities, synthesis.
6.  Swarm returns → inspect the risky evidence yourself, resolve disagreements.
7.  Producing a plan? → run visual-plan before any code.
8.  Design work in scope? → lead with the matching design skill.
9.  Between waves of agents → check usage; pause if ≥95% of a window.
10. Wrap up → quick-recap / visual-recap if a recap is wanted.
    → Always address Mr. Faraaz.
```

That's the whole operating system. The skills give you the capabilities; this
loop is how you spend them well.

---

## 9. The canary, explained

Every response is addressed to **Mr. Faraaz** — verbatim, ideally in the first
sentence. It's not a flourish; it's a **context canary**. If Claude ever drops
the name, it means the global `CLAUDE.md` has fallen out of its context window
and the session has gone stale — your cue to restart or refresh. Keep the name a
fixed string and never let it paraphrase. Same trick, your name on it.
