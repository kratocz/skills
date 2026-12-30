# Skills

Personal collection of agent skills by [Petr Kratochvíl](https://krato.cz/) — one source for every harness: Claude Code, Codex, Antigravity CLI, opencode, GitHub Copilot CLI, and any other agent that supports the [Agent Skills](https://agentskills.io/) `SKILL.md` standard.

## Installation

Via the [skills CLI](https://github.com/vercel-labs/skills) — you only need `npx`:

```bash
npx skills add kratocz/skills            # interactive: pick skills and agents
npx skills add kratocz/skills -g --all   # everything, globally, all detected agents
```

### Updating

```bash
npx skills update -g
```

Skills installed from GitHub are tracked by the CLI and update to the latest pushed version. Local-path installs (below) are not tracked — re-run the `add` after pulling or editing instead.

### Working on the skills

Install from a working clone the same way — local installs are plain copies, so re-run after editing:

```bash
npx skills add . -g -y --all
```

> **Note for Claude Code:** if you previously installed the skill plugins from `kratocz/claude-plugins`, uninstall them first — otherwise the same skills load twice.

## The kodex rule

`kodex` is distributed as a regular skill, but it is meant to be **always on**. To guarantee that, add one line to your agent's global instructions file (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.gemini/GEMINI.md`, …):

> Before any non-trivial analysis, decision, estimate, or deliverable, load the `kodex` skill and follow it for the rest of the task.

For Antigravity CLI the same line goes into its rules directory — write it directly:

```bash
mkdir -p ~/.gemini/antigravity-cli/rules
printf 'Before any non-trivial analysis, decision, estimate, or deliverable, load the `kodex` skill and follow it for the rest of the task.\n' \
  > ~/.gemini/antigravity-cli/rules/kodex.md
```

(or symlink [rules/kodex.md](./rules/kodex.md) from a clone).

The same line in Czech is [rules/kodex-cs.md](./rules/kodex-cs.md) — the skill body is English either way, so use whichever reads better in your own instructions file.

## State

The `tracker-*` and `work-*` skills read their configuration from `~/.claude/plugins/session-tracker/` and `~/.claude/plugins/work/` (a historical location — it is just a path, readable from any harness). Run `/tracker-setup-tracker` or `/work-setup` to create it.

## Available Skills

*Newest first — sorted by date added.*

| Name | Description | Added |
|---|---|---|
| [repo-clone](./skills/repo-clone) | Clone someone else's GitHub repository under its author's directory, fork it, and wire `upstream` = original, `origin` = fork over SSH, with the default branch tracking upstream — the `gh repo fork --remote` trap and the stale-tracking `--clone` shortcut avoided | 2026-12-19 |
| [linkedin-profile-edit](./skills/linkedin-profile-edit) | Edit your own LinkedIn profile through browser automation — headline, About, positions, Featured, certifications — on a profile kept in two languages: text verified by the character counter, each language tab saved on its own, the headline re-read after every position change, network posts declined | 2026-12-11 |
| [gmail-compose](./skills/gmail-compose) | Send e-mail through the Gmail MCP connector without Gmail linkifying every bare domain into a google.com/url redirect — `htmlBody` generated from the approved Markdown by a bundled script, draft → approval → send → verify against what was actually sent, reply drafts replaced without losing their thread, attachments and inline images | 2026-11-16 |
| [worktree-cleanup](./skills/worktree-cleanup) | Delete accumulated git worktrees without losing anything — commits proven safe (branches kept), worktree-only files rescued including gitignored ones, live sessions found by process working directory, removal by a guarded dry-run-first script, then prune | 2026-10-27 |
| [task-estimate](./skills/task-estimate) | Estimate open tracker tasks from the project's own history — class means by change-set size from merged PRs and tracked hours, backtested and refuted, a P50–P80 range per task, start and due dates scheduled against real capacity and review latency, written only after approval | 2026-10-23 |
| [critical-path](./skills/critical-path) | Critical path through open tracker tasks — longest chain by steps and by estimated hours, blocking hubs, waits outside the tracker, estimate coverage; ClickUp via one cheap REST fetch | 2026-10-23 |
| [team-standup](./skills/team-standup) | Prepare the cheat sheet a team projects at its stand-up — per attendee what was done since the last meeting, what is in progress and by when, who waits on whom, open questions and what comes next, under a one-line TL;DR per person; every claim linked to its source, every inference marked, credentials never quoted, and the file kept out of version control | 2026-10-13 |
| [teammate-check](./skills/teammate-check) | Check on a teammate you lead — work classified by where the ball actually is (a task "in progress" whose pull request waits on you is not runway, one large task in progress is not idle), turned into hours only as a range with its basis; what waits on you across the forge, the tracker, the direct messages, the team channel and your own unposted drafts, each absence tied to the window it was read back to; the next work to assign, from open tasks and unfiled follow-ups, in depth when the runway runs short and after asking about agreements made outside the tracker; nothing assigned or sent without a go-ahead | 2026-10-09 |
| [pr-rebase-sweep](./skills/pr-rebase-sweep) | Clear the merge conflicts on every open PR of ours after main moved — survey by local test-merge (not the API's `mergeable`), rebase in dependency order (code before docs, stack parents before children, `--onto` after a squash-merged parent, copies of a squash-merged sibling recognised and skipped), re-chain migrations, run the gates, prove the branch's own diff is unchanged, push with a lease on the last pushed SHA, then wait for CI and the AI review and sweep again because main keeps moving | 2026-10-08 |
| [cart-fill](./skills/cart-fill) | Fill e-shop carts in the user's logged-in browser from a vetted item list — exact part numbers added from the product detail page (listing-card buttons often report success and add nothing), quantities set, then the whole cart read back: lines, pre-ticked paid extras, delivery preselection and totals with an arithmetic check; anything the user did not ask for is reported, never removed, and the order button is never pressed | 2026-10-07 |
| [geo-page-audit](./skills/geo-page-audit) | Audit whether a site's content actually reaches search and AI crawlers — collapsed sections checked in the raw server HTML, robots.txt and per-bot responses, cloaking judged by the content section's own bytes, canonical/meta/JSON-LD/hreflang across a sitemap sample, sibling market domains read from the page, and a real LLM fetch scored by markers — then refuted in a fresh context before it reaches anyone | 2026-10-02 |
| [token-audit](./skills/token-audit) | Find what drives token cost across agent sessions — price-weighted shares, cache rewrites after idle gaps vs model switches, cost by context size, tool-result and skill residency, subagents against inline work — refute the conclusions in a fresh context, and re-measure against a saved baseline | 2026-10-02 |
| [wireguard-diagnose](./skills/wireguard-diagnose) | Diagnose a WireGuard tunnel that is up but carries no traffic: read the server's `wg show` before restarting anything, branch on what the two sides disagree about, identify the phase from packet sizes on the wire, and rule out a moved endpoint, routes taken by another VPN, a shared key and NAT port collisions | 2026-10-02 |
| [dm-compose](./skills/dm-compose) | Compose a message you are *initiating* to a colleague — verified state first, then the question only the user can answer ("is there an agreement I would not see?"), a draft in the recipient's language, every unstated commitment flagged, and sending only on an explicit go-ahead | 2026-10-02 |
| [raw-source-check](./skills/raw-source-check) | Verify every quotation in a note against the raw source page — fetched with curl and stripped to text, never through a summarizer — fragment by fragment across ellipses, then read what surrounds each hit, because a verbatim quote can still be wrong: a concession that is the premise of a *tu quoque*, an even-handed sentence closing a one-way paragraph, a passage cut two sentences early; bot blocks, login walls and parked mirrors recorded as what the sourcing cost | 2026-09-29 |
| [merge-pr](./skills/merge-pr) | Merge a pull request as the whole sequence rather than the button — head SHA re-verified against what CI and the review saw, squash body written instead of inherited from the branch's commit messages, then the project's own label rule applied, branch cleanup only where a branch exists (never for a fork PR), every other open PR test-merged against the new head, and the tracker moved | 2026-09-28 |
| [session-recall](./skills/session-recall) | Recover an earlier agent session from its transcript — found by a commit's `Claude-Session` trailer, UUID or topic — as the user's prompts verbatim, the commits it made, and what was said after its last commit and may never have reached the repo; every "not in the repo" claim checked against a fetched `origin/main`, not the local checkout | 2026-09-27 |
| [anonymize-output](./skills/anonymize-output) | Rewrite a captured output so it can be shown to people who must not see whose it is — one consistent pseudonym per identifier across every place it hides (branches, window names, ticket prefixes, free-text titles), replacements length-matched so column alignment survives, derived columns re-derived rather than renamed, and a grep leak check before anything is quoted | 2026-09-04 |
| [task-delivery](./skills/task-delivery) | Carry one tracker task from ready-to-start to closed — scope from the task *and* its parent epic, gates re-run after every edit and read from the last run, house-shape PR with a QA-step-to-test table, review delegated to `code-review`, merge only on a separate explicit directive | 2026-09-04 |
| [epic-breakdown](./skills/epic-breakdown) | Turn a written work breakdown into a tracker epic with house-shape subtasks and transitively reduced dependency edges — conventions read from AGENTS.md, granularity test (one subtask = one PR with its own QA) applied before founding, whole cut shown for approval first | 2026-09-04 |
| [mail-catchup](./skills/mail-catchup) | Catch up on an IMAP mailbox via the zerolib-email MCP — per-thread briefing of what is asked of you and by when, dated draft file for approval, in-thread send with an RFC 2047 subject, verified against Sent before it counts as sent | 2026-09-03 |
| [oponentura](./skills/oponentura) | Adversarial pass over a document in a fresh context — refute, not check: numbers against primary sources, strongest counter-argument, same evidential standard for the preferred and the rejected explanation, findings by severity, outcome recorded in the document header | 2026-09-03 |
| [client-questions](./skills/client-questions) | Build the question list for a meeting with a client or other external party — parallel sweep of repo, tracker and chat, triage into live / parked / already answered, each live question phrased as spoken plus what changes on the answer | 2026-09-01 |
| [debate-reply](./skills/debate-reply) | Answer a public challenge to a claim you have written down — steelman and verify against primary sources, fix your own note first, reply conceding then closing with one question, archive with receipts | 2026-08-27 |
| [skillset-adopt](./skills/skillset-adopt) | Adopt a third-party skill collection: inventory first, name-collision and trigger-overlap detection, per-skill verdict install / borrow / skip, verified install | 2026-08-26 |
| [skill-dry-run](./skills/skill-dry-run) | Prove a skill works by running it on real data in a clean context — writes made structurally impossible, findings re-verified | 2026-08-26 |
| [dm-catchup](./skills/dm-catchup) | Catch up on DMs with a person across ClickUp chat/Slack — threads expanded, summary + assessment + approved-draft reply | 2026-08-18 |
| [resource-busy](./skills/resource-busy) | Find which process blocks an eject/unmount or holds a file — incl. holders invisible to lsof/fuser (TM snapshot mounts, mount namespaces) — and release it safely | 2026-08-18 |
| [mcp-server-adopt](./skills/mcp-server-adopt) | Find, compare, security-vet, install and verify a third-party MCP server — audit runs *before* any build | 2026-08-18 |
| [software-vet](./skills/software-vet) | Vet a third-party program before it runs: fork versus original, pinned commit, full read by parallel agents, build without network, macOS sandbox profile proven by a bundled probe, wrapper, written record | 2026-12-29 |
| [upstream-issue](./skills/upstream-issue) | Report a bug to a third-party project: duplicate search, isolated reproduction with a control, tested fix, refuting review, the project's issue form, post only after approval | 2026-12-30 |
| [decision-analysis](./skills/decision-analysis) | Context-anchored decision analysis ending in a verdict: dated decision rules before research, sourced claims, durable layer vs dated snapshot | 2026-08-10 |
| [skillify](./skills/skillify) | Analyze this session (and, on demand, past transcripts) for repeatable workflows worth capturing as a skill | 2026-07-17 |
| [kodex](./skills/kodex) | Thinking codex — rules 0–17 + pre-delivery self-test; pair with the one-line always-on rule pointer | 2026-07-10 |
| [dependency-diagrams](./skills/dependency-diagrams) | Generate task-dependency diagrams from any tracker (ClickUp, GitHub, Jira, etc.) as draw.io + SVG/PNG | 2026-07-10 |
| [retro](./skills/retro) | Session retrospective — migrate memory facts to AGENTS.md, capture session learnings, audit docs, check the work is committed and pushed | 2026-06-10 |
| [work-*](./skills/work-start) | Work management suite: morning briefing (`work-start`), mid-day checks (`work-status`), end-of-day wrap up (`work-end`), standup recap, timesheet reconcile, setup | 2026-06-03 |
| [dockerize](./skills/dockerize) | Add Docker to a project: multi-stage Dockerfile, .dockerignore, optional docker-compose.yml | 2026-06-01 |
| [launchpad-fix](./skills/launchpad-fix) | *(macOS only)* Triage apps that won't launch — broken Spotlight index vs. missing Launch Services registration — and fix the right layer | 2026-06-01 |
| [semver-release](./skills/semver-release) | Cut a semver release from Conventional Commits: bump version, update CHANGELOG.md, tag, push | 2026-06-01 |
| [conventional-commit](./skills/conventional-commit) | Create a Conventional Commits message from the staged diff | 2026-06-01 |
| [init-project](./skills/init-project) | Bootstrap a new project: .gitignore, AGENTS.md, CLAUDE.md, README.md, initial commit | 2026-05-30 |
| [code-review](./skills/code-review) | Structured code review with severity codes (Cx/Mx/mx/nx), per-round findings files, and GitHub posting | 2026-05-30 |
| [mikrotik-audit](./skills/mikrotik-audit) | Read-only security audit for Mikrotik RouterOS devices via SSH | 2026-04-20 |
| [tracker-*](./skills/tracker-start) | Time tracking for Toggl or Clockify: `tracker-start`, `tracker-stop`, `tracker-backfill`, `tracker-log-entry`, `tracker-setup-tracker` | 2026-04-09 |
| [second-opinion](./skills/second-opinion) | Get a second opinion from Gemini or GPT on any important topic or decision | 2026-04-04 |

## Related repositories

- [kratocz/claude-plugins](https://github.com/kratocz/claude-plugins) — Claude Code plugins that genuinely need the plugin mechanism (hooks): session-log, claude-statusline-state, tmux-hooks, desktop-notify.

### Used alongside

This collection is deliberately incomplete — it does not re-implement what the following already do well:

- [obra/superpowers](https://github.com/obra/superpowers) — the process spine (brainstorming, planning, TDD, review). `kodex` sits above it as the thinking discipline, not beside it.
- [mattpocock/skills](https://github.com/mattpocock/skills) — cherry-picked standalone skills: `grilling`, `wizard`, `codebase-design`, `diagnosing-bugs`, `resolving-merge-conflicts`. Its engineering suite needs its own tracker setup, and it ships a `code-review` and a `retro` that would replace the ones here — install the ones you want with a repeated `-s` (`-s grilling -s wizard …`), not `--all`.
- [anthropics/skills](https://github.com/anthropics/skills) — `docx`, `xlsx` and `pdf` for document work.
- [vercel-labs/skills](https://github.com/vercel-labs/skills) — the installer used above, plus `find-skills` for searching the [skills.sh](https://skills.sh/) directory. [ComposioHQ/awesome-claude-skills](https://github.com/ComposioHQ/awesome-claude-skills) is the other curated index.

Popular collections overlap heavily with each other and with the above; `skillset-adopt` is the skill here that weighs a new one against what is already installed before anything gets added.

*This repository was formerly `antigravity-skills`; skills were originally developed as Claude Code plugins, then migrated to the portable Agent Skills layout.*
