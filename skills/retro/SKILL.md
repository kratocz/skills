---
name: retro
description: Session retrospective — turn this session's learnings into durable improvements. Migrates memory facts to AGENTS.md, captures session learnings, audits project *.md docs for staleness, cleans stale memories, proposes new or improved skills, hooks, and permission allowlist entries, learns from blocked or guardrail-gated actions, and closes by checking that the session's work is committed and pushed. Use when the user says "/retro", "retrospektiva", "udělej retro", or asks to consolidate what was learned in this session.
version: 0.8.2
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, Agent, Task, AskUserQuestion, Skill
license: MIT
---

# Retro

Run a retrospective of the current session and turn its experience into durable
improvements of the agent environment: the project's `AGENTS.md`, persistent
memory, project docs, skills, hooks, and permission settings.

Respond in the language the user has been using in this session.

Hard rules, valid for the whole skill:

- **Interactive by default.** Nothing is changed without the user approving the
  specific item (Phase 2). Analysis (Phase 1) is read-only.
- **AGENTS.md is committed and shared.** Never migrate personal data,
  credentials, tokens, or machine-local facts (absolute paths outside the
  project, home network IPs, private hostnames) into repo files. When in doubt,
  ask.
- **Never invent findings.** An area with nothing to report is skipped
  silently. A short or trivial session may legitimately produce an empty
  retro — say so honestly.
- **Never commit or push automatically** — unless the project's knowledge file (`AGENTS.md`/`CLAUDE.md`) explicitly instructs committing and pushing every change without asking; then follow it, commit by path and report the SHA. Otherwise offer a commit (and a push) at the end; the user decides.
- **Memory may be shared with parallel sessions, and it is not in git.**
  Several agents can run against one project at once, all writing the same
  memory directory: concurrent writes overwrite each other instead of merging,
  and nothing records what was lost. Before deleting, compacting or rewriting
  a memory file, check whether other sessions are live (list the agents) and
  say what you are about to touch; do surgical edits to single entries rather
  than rewriting a whole file. Corollary worth acting on: **a fact that must
  survive belongs in the repo, not in memory** — the repo is versioned, merged
  and reviewable. Real case (2026-08-23): one session's retro compacted away
  two notes another session had written an hour earlier, in good faith, because
  they read as stale filler.

## Phase 0 — Gather context

Most reads below are independent: `pwd`, the branch, `git fetch`, the memory
directory (step 2) and the environment map (step 4) can go out together in one
message. Only what depends on the integration branch waits — the fast-forward
check, and reading the target file — until `git fetch` has finished.

0. **Confirm where you are, and that it is current.** Run `pwd` and
   `git branch --show-current` — the shell's working directory can differ from
   the one the environment reports (seen 2026-09-03: the first command ran in
   a nested worktree, the next one in the main checkout). Then `git fetch` and
   compare against the integration branch (`origin/main` or the repo's
   equivalent). If the checkout is clean and strictly behind it
   (`git merge-base --is-ancestor HEAD origin/main`), fast-forward with
   `git merge --ff-only origin/main` **before** reading the target file —
   otherwise the retro writes onto a stale copy and later has to merge against
   another session's retro (that was the case that day: 7 doc-only commits
   behind). If the checkout has local work or has diverged, leave it alone,
   read the target file from `origin/main` (`git show origin/main:AGENTS.md`)
   and say so in the summary.

   **One case looks diverged and is not: a task worktree whose branch was
   squash-merged.** After a squash the branch's commits are not ancestors of
   `origin/main`, so `merge-base --is-ancestor` says diverged and Phase 0 step 3
   would send you to a fresh worktree — but the work is already on `main` under
   one new SHA and the branch is dead. Confirm that shape before treating it as
   real divergence: the tree is clean, the PR reads `MERGED`, and its merge
   commit is on `origin/main`. Then back the branch up (`git branch
   backup/<name>`) and `git reset --hard origin/main` in place. This matters
   more than tidiness on a machine already carrying many worktrees of one repo —
   one session met 28 of them, and adding a 29th to hold three paragraphs of
   docs is how that number got there.

1. **Resolve the target knowledge file** (where learnings get written):
   - If `AGENTS.md` exists in the project root → that's the target.
   - Else if `CLAUDE.md` exists and contains real content (more than a
     redirect such as "See AGENTS.md" or an import line `@AGENTS.md`) → target
     `CLAUDE.md`.
   - Else ask the user whether to create `AGENTS.md` (minimal skeleton:
     project overview, structure, commands, conventions). If declined, areas
     A and B run in report-only mode (findings shown, nothing written).

   **A fork of someone else's upstream has no writable target.** When the
   checkout is a fork whose `origin` is another project (`git remote -v`), its
   `AGENTS.md` belongs to that project's maintainer: writing session learnings
   into it means opening a PR to a stranger, not recording a note. Run areas A
   and B report-only there, and route each finding by who it serves — a fact
   about the project's own conventions becomes an upstream docs PR the user
   approves separately; a fact about how *you* work with that project stays in
   memory; a fact about the user's machine or shell goes to the user's global
   `CLAUDE.md`. Area C behaves the same way: its findings are upstream's to
   fix, so present them as PR candidates, never as local edits to apply.

2. **Read memory.** Your file-based memory directory (path given in your
   system prompt, `.../projects/<project-slug>/memory/`): read `MEMORY.md`
   and every memory file it indexes. If the directory is missing or empty,
   areas A and D are skipped.

   **Large memory sets (roughly more than 40 files or 100 KB): delegate the
   reading.** Dump every indexed file with its mtime into one scratch file
   (`for f in …; do echo "######## $f ($(stat -f %Sm -t %F $f))"; cat $f; done`)
   — in a worktree-isolated session write that loop as a small Python script
   in the scratchpad and run it as one plain command, because the isolation
   guard refuses an inline `for` loop with `$(…)` as a path it cannot verify
   (2026-09-24, cost one round). The same guard also refuses a heredoc piped
   into an interpreter and any compound line that chains `cd`, loops or several
   commands together with `git` — under isolation keep every `git` call a
   single plain command, and put anything longer in a script file run as one
   command (2026-09-29, four refusals in one session). Note the guard reads the
   whole command *as text*, so a heredoc is refused merely for **mentioning**
   the word in its content — prose like "gitignore" in a paragraph you are
   writing is enough, with no command anywhere. Write such a script with the
   file-writing tool (which skips this validation) and run it as
   `python3 /tmp/<name>.py`; keep it out of the scratchpad when that path
   itself contains the word (2026-09-30) —
   and dispatch ONE read-only subagent on the mid model tier (e.g. Claude
   Sonnet, OpenAI Terra) with that path, the target knowledge file, and the
   session facts. When area C's docs-audit subagent will run as well, start
   the two together in one message once the dump is written: they read
   different material and neither needs the other's result. Brief the memory
   subagent with the area A and D rules below verbatim, tell it to verify every claim against `origin/main` and to quote
   the AGENTS.md line when it says something is already covered, and demand a
   fixed output shape: `<file> (mtime) — FULL|PARTIAL — fact — section — why not
   covered` for A, `<file> (mtime) — what is stale — evidence — delete|correct`
   for D. Spot-check its deletions yourself before proposing them (a PR state,
   a grep) — deletion is the one irreversible step in this skill. Real case
   (2026-09-03, 119 files / 328 KB): reading inline would have cost ~90k
   tokens of context; the subagent returned 4 + 35 candidates in one page.

   **Dispatch area C only after step 0's fast-forward has landed.** A docs
   audit started against a checkout that is behind reports what upstream
   already fixed: on 2026-11-05 the audit went out in the same message as
   `git fetch`, the checkout turned out to be three commits behind, and the
   first finding was a README state line another session had updated
   minutes earlier. When the memory subagent is ready first, hold it until
   the fast-forward is done and start both then.

   **Keep that dump somewhere that outlives the day — it is the only record of
   what the memory directory held.** Memory is not versioned, so once a file is
   deleted its content exists nowhere else; the dump is the sole artefact that
   can answer "what did that deletion take with it?" later. A scratchpad path
   cannot do that job: scratchpads are wiped between days, and on 2026-10-02 a
   retro went looking for its own 2026-09-28 dump to audit fourteen deletions
   made by concurrent sessions and found the directory empty — the content of
   all fourteen was simply gone, unauditable. So write the dump outside the
   scratchpad (`~/.claude/memory-snapshots/<project-slug>-<date>.txt` or
   similar), state its path in the Phase 3 summary so a later session can find
   it, and when several sessions run at once treat your dump as the shared
   before-picture rather than private working state. Take it even when the set
   is small enough to read inline and no subagent is dispatched: the reason to
   keep it has nothing to do with context size.

3. **Fetch and pick the write target.** Run `git fetch` first and audit
   against `origin/main`, not the working tree — a stale checkout produces
   findings that upstream already fixed (2026-09-03: the checkout was 10
   commits behind and 11 docs were older than upstream). If the local default
   branch is dirty or behind, apply every repo write in a fresh worktree
   created from `origin/main` (`git worktree add -b docs/retro-<date>
   .claude/worktrees/retro-<date> origin/main`), stage there by path — whether
   the commit is then made follows the hard rules and Phase 3 — and leave the
   user's in-progress files untouched.

   **Under worktree isolation a fresh worktree is a dead end.** The guard lets
   `git worktree add` through, but then refuses every git command aimed at the
   new worktree, `-C` included, because it is not the session's own (seen
   2026-10-13). What worked there: make the session's own worktree the write
   target. That is safe only when its branch is a throwaway and everything
   dirty in it is the work you are about to land. Commit that by path, keep
   the pre-rebase commit on a `backup/<name>` branch, and rebase onto
   `origin/main`. Then push to a new branch with
   `git push origin HEAD:refs/heads/<name>`. When the worktree holds anyone
   else's work, leave it alone and hand the write to the user instead.

4. **Map the existing agent environment** (used to avoid duplicate proposals):
   - project skills: list `.claude/skills/*/SKILL.md`
   - hooks: the `hooks` key in `.claude/settings.json` and
     `.claude/settings.local.json`, plus any hookify rule files
     (search for `.claude/hookify*` and `.claude/**/hookify*`)
   - permissions: `permissions.allow` in both settings files

   Under worktree isolation read these with separate plain commands — `ls`
   for the skills, one `cat` per settings file: a `for` loop over the two
   settings files with `cat … || echo '(missing)'` was refused as a command
   the guard cannot verify (2026-11-05), the same way step 2 describes.

## Phase 1 — Analysis (read-only)

Work through areas A–H. Collect candidate items into one numbered list; each
item records: area, one-line title, the exact proposed change (target file +
content), and a one-line rationale. Skip empty areas silently.

### A. Memory → AGENTS.md

For each memory file (excluding `MEMORY.md`): propose migration when **all**
of these hold:

- `metadata.type` is `project` or `feedback` (never `user`); if the field is
  missing, judge from content and ask when unsure whether it is personal,
- the fact is about this project and useful to anyone (human or agent)
  working in the repo — not just to you in this session,
- equivalent content is not already in the target file (search it to confirm).

The proposed change is: add the fact to its **most specific home**, then
delete the memory file and its `MEMORY.md` index line.

**Choosing the home.** If the target file has a section that routes content —
a "where knowledge goes" table, a size budget, a CI size check — follow it.
Otherwise the target file gets only rules that apply to nearly every task in
the repo. A procedure for one kind of task goes to the doc for that task (a
runbook, a `docs/agents/<topic>.md`), how one area of the code works goes into
that area's architecture doc or next to the code, and the story of how a rule
came about goes into the commit message, never into a doc. Leave at most a
one-line pointer in the target file. Real case: a project `AGENTS.md` that
every retro appended to grew from 43 KB to 207 KB in two months, past the point
where any tool read it whole, so the rules it held stopped reaching the agents
they were written for.

**Re-verify "not already covered" against `origin/main` immediately before the
write lands, not only during analysis.** With parallel sessions the target file
moves underneath a retro: the gap between deciding a fact is missing and
committing it is long enough for another agent to add the same fact. Real case
(2026-09-04): area A proposed migrating two setup steps into `app/README.md`
after confirming `AGENTS.md` did not have them; by merge time another session
had put exactly those steps into `AGENTS.md`, together with a sentence claiming
`app/README.md` does *not* document them — so the merge would have shipped a
file contradicting itself. It surfaced only because a rebase forced a re-read.
So before committing, re-read the section you are writing into and re-run the
"is this already here?" search; when it now is, the fix is usually to keep the
prose in one place and leave a pointer in the other, not to ship both.

**The check before the write is not enough — repeat it at rebase time, and
read what you are rebasing over.** Checking drift, finding none, writing and
committing does not make you safe: the window that matters runs from your
commit to your merge, and on a busy day it is minutes. Worktrees also share one
`.git`, so *another* session's `git fetch` moves your `origin/main` ref while
you do nothing — a clean "no drift" reading can be stale seconds later without
any action of yours. Observed 2026-09-06: three retros landed against the same
`AGENTS.md` within twenty minutes, and two of them independently wrote the same
paragraph about the same finding.

So when the rebase conflicts, do not go straight to the conflict markers.
Diff the incoming commits against your own work first —
`git diff <your base>..origin/main -- <target file>` — and ask of each of your
items **"did they already say this?"**, not "how do I fit both in?". Where they
did, drop yours; where theirs is better written, drop yours even if you got
there first. Keep the branch you dropped from (`git branch backup/<name>`)
so the decision stays reviewable, and say in the commit message what you
dropped and why, or the next reader will re-derive it.

**A retro that shrinks at this step has succeeded, not failed.** The output is
the repo being right, not your diff being large — and a duplicated paragraph is
worse than a missing one, because it is two things to keep in step.

**Partial migration when a memory mixes shareable and machine-local content.**
A memory does not have to be all-or-nothing. When a memory's *core fact* is a
durable, shareable project truth (e.g. "integration tests need the staging
VPN") but the same file also carries personal or machine-local detail
(kubeconfig paths, tunnels, IPs, tokens, private hostnames), migrate **only
the shareable core** into the target file and **keep the memory** for the
local detail — do not delete it. Only delete the memory when everything in it
moved to the target file. Never copy the machine-local parts into the repo.

### B. Session → AGENTS.md

Review the current conversation for non-obvious, durable, project-relevant
learnings: commands that proved correct, conventions clarified by the user,
gotchas discovered while working. Exclude anything one-off, obvious from the
code, or already recorded (in the target file or in a memory proposed in A).
Route each learning to its most specific home exactly as in A — the target
file only for rules that apply to nearly every task.

### C. Project docs audit (subagent)

Dispatch ONE read-only exploration subagent so doc contents do not fill this
context window — on the mid model tier (e.g. Claude Sonnet, OpenAI Terra), or
the cheap tier (e.g. Claude Haiku, OpenAI Luna) when the docs make only path
and command claims to check — and start it together with Phase 0 step 2's
memory subagent when that one runs. Instruct it to:

- list the project's `*.md` files (exclude `node_modules`, `vendor`, build
  output, and other third-party directories — **and every nested git worktree**:
  run `git worktree list` and exclude their paths, e.g. `.claude/worktrees/`,
  plus engine/tool caches such as `.godot/` or `.venv/`; a multi-session
  project can hold ten worktrees, each with a full copy of every doc),
- check claims in them against the actual repo state (structure, commands,
  file paths, names),
- write nothing outside the scratch directory the brief names for it:
  "read-only" does not stop a shell redirect, and an audit on 2026-12-11 left
  five URL lists in `/tmp` and in the home directory (so name that directory
  in the brief),
- return ONLY a compact list of findings — `file:line — claim — why it is
  outdated — suggested fix` — plus a one-line "checked N files" summary,
- return nothing else (no file contents).

In large projects it should prioritize `README.md`, the target knowledge
file, and `docs/`.

When presenting area-C findings in Phase 2, **separate those caused by this
session's work from incidental staleness the audit happened to surface**. The
session-related fixes are the retro's actual output; the incidental ones are
general housekeeping the user may want to defer or skip. Group them under
distinct headings (or distinct approval questions) and label the
incidental set as "unrelated to this session" so the user can tell learning
from cleanup.

### D. Stale memory cleanup

Memories contradicted by the current repo state or by what happened this
session → propose deletion or correction. A memory that merely duplicates the
target knowledge file is also stale → propose deletion.

**Check the age before calling something stale.** With parallel sessions, an
entry you do not recognise may be minutes old rather than obsolete — written by
another agent that is still working and will look for it. Read the file's
modification time and its own wording (a note dated today, naming today's
commits, is not filler), and when a fact looks worth keeping but the entry
looks redundant, migrate it into the repo instead of deleting it. Deleting is
the only irreversible operation in this skill: memory has no history to
recover from.

**Before marking a recorded finding "unverified", look for its evidence where
the session that recorded it kept its artefacts.** A memory saying a defect was
reproduced is a claim about work you did not see; the code it names can look
fine on a read and still fail at runtime, which is exactly what a reproduction
is for. So before downgrading it, search that session's working files — the
review kit, the findings file, probe logs under the project's local docs
directory — and only call it unverified when nothing there backs it. Real case
(2026-10-23): a retro marked a login-lockout finding unverified because the
settings it read looked correct. The recording session had run a probe that
failed 3 tests on the main branch and passed all 40 with the fix, and the logs
sat in its review kit. The wrong label reached the user, who was told the
already-filed ticket might be baseless.

### E. Skills — new and improved

**On apply, delegate to skillify when installed.** If the `skillify` skill is
available (its skill appears in your available-skills list), hand each approved
skill candidate to it — invoke the `skillify` skill with a one-line description
of the candidate (its targeted mode); skillify then handles placement,
scaffolding, and the source-repo rules below. If skillify is not installed,
follow the guidance below yourself. Detection during this phase is unchanged
either way.

- **New skill:** the session contains a repeated or clearly repeatable
  multi-prompt workflow (the user drove you through the same shape of work
  more than once, or said they do this often) → propose a skill that does it
  in one invocation. Placement rule: project-specific workflow →
  `.claude/skills/<name>/SKILL.md` in this project; generally useful
  workflow → suggest adding it to the user's portable skills collection
  (e.g. `kratocz/skills`) instead.
  State your recommendation, let the user choose.
- **Improved skill:** a skill invoked this session misfired or needed manual
  correction → propose a concrete edit to its `SKILL.md` (quote the current
  text and the replacement). Skills are usually installed as symlinks or
  copies of a source clone — always edit the **source**, never an installed
  copy. Symlinked installs pick the edit up immediately; copy-installs via the
  skills CLI refresh by re-running `npx skills add <source> -g` after the
  edit. For skills from a Claude plugin marketplace cache
  (`~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/...`), edit the
  plugin's source repo — the change reaches the cache only on reinstall /
  version bump — mention that.

### F. Hooks

The user had to correct or block the same unwanted action more than once this
session → propose a hook that prevents it. On apply: if the hookify plugin is
installed (its skills appear in your available-skills list), invoke
`hookify:hookify` with a description of the rule; otherwise propose the
`hooks` entry for `.claude/settings.json` yourself and write it there,
creating the file if it does not exist.

### G. Permission allowlist

Commands or tools the user approved repeatedly this session → propose
`permissions.allow` entries for the project's `.claude/settings.json` (or
`.claude/settings.local.json` if the user prefers not to commit them — ask
when applying). Mention that `/fewer-permission-prompts` (if available) does a
transcript-wide scan if the user wants more than this session's view.

When applying, **add each entry on its own, without re-touching existing
allow-list lines** (append after the last entry). Editing the whole
`permissions.allow` block — even to only add lines — trips the auto-mode
self-modification classifier, which reads the existing lines in the edit as
newly-widened permissions and blocks it.

**Do NOT propose allowlist entries for actions where the approval friction is
the safety mechanism, even if the user approved them repeatedly.** Exclude:
writes or deletes against production or shared infrastructure (e.g. `kubectl`
against a prod cluster, `exec` into running pods), anything that handles
secrets or tokens, and destructive or hard-to-reverse commands. For these,
repeated prompting is working as intended — allowlisting them silently removes
a guardrail the user, or the harness classifier, was relying on. When unsure
whether an action qualifies, leave it out and say why. Allowlist freely only
for genuinely read-only, idempotent, low-blast-radius calls (status reads,
searches, lookups).

### H. Guardrail hits — learning from blocked actions

Review the session for actions that were **blocked or required explicit user
authorization**: permission-classifier denials, hook blocks, or points where
you stopped to ask before a sensitive operation. These boundaries are often
the session's most valuable learning — they encode where the safe edge of the
work actually is.

For each recurring or notable guardrail hit, consider proposing ONE of:

- a **memory** (type `feedback` or `project`) recording the boundary and how
  to work within it next time (e.g. "secrets go via stdin, not argv, or the
  classifier blocks" — a pattern worth not re-discovering),
- a refinement to the target knowledge file when the boundary is a durable,
  shareable project fact (e.g. "deploys go through a gated pipeline — expect
  approval prompts"),
- nothing, when it was a genuine one-off.

Do not propose weakening the guardrail itself — that is Area G's exclusion,
not a goal here. The aim is to *remember* the boundary, not remove it.

## Phase 2 — Interactive apply

Present candidate items grouped by area, then approve and apply:

1. Show the full numbered list (titles + one-line rationale each).
2. Per area with items, let the user approve any number of them (offer at
   most four options per question — batch into several questions if an area
   has more).
   Each option label is the item title; the description states exactly what
   will change.
3. Apply each approved item immediately, in list order:
   - Writes to the target knowledge file go first; a memory file is deleted
     **only after** the corresponding write succeeded, and its index line is
     removed from `MEMORY.md` in the same step. Delete memory files with
     `rm` on the exact path read in Phase 0 — never glob-delete.
   - **Before deleting a memory, grep `origin/main` for each sentence you are
     not migrating — not for the paragraph around them.** "The repo already
     covers this file" is the claim that gets a fact killed, and it is usually
     true of the bulk and false of one line. Walk the file's own sentences:
     for each, run `git grep -F "<a distinctive fragment>" origin/main` and
     keep the file when any fragment has no hit. Verified failure
     (2026-10-02): a memory had been trimmed hours earlier to exactly the one
     fact missing from `AGENTS.md` — that `git grep <pat> origin/main` prefixes
     hits with `origin/main:<path>`, so the printed line refs are not
     clickable. A concurrent session confirmed the surrounding paragraph was in
     `AGENTS.md`, deleted the whole file, and that sentence then existed
     nowhere; it had to be reconstructed from a live session's context, which
     only worked because one happened to still hold it. The corollary already
     stated in this skill's hard rules is the fix: when a sentence is worth
     keeping, **move it into the repo and then delete** — do not delete on the
     strength of a neighbourhood match.
   - Doc fixes (area C) are applied one finding at a time.
   - Skill items (area E) follow area E's apply path: when the `skillify`
     skill is installed, area E delegates creation to it; otherwise scaffold
     the new project skill as `.claude/skills/<name>/SKILL.md` with proper
     frontmatter (`name`, `description` with trigger phrases) and a
     step-by-step body distilled from what the session actually did.
4. If an apply step fails, report it, leave the item unapplied, and continue
   with the rest.

## Phase 3 — Summary

Report per area: applied / skipped / failed (one line each). Then:

- **Is this session's work saved?** Check the checkout confirmed in Phase 0 step 0 — not a retro worktree — and report what would be lost if the machine died now. Run all three; none of them covers the others, and none depends on another, so issue them together in one message:
  ```bash
  git status --porcelain --branch                                 # uncommitted and untracked files
  git log --oneline --decorate HEAD --branches --not --remotes    # commits that exist on no remote
  git stash list                                                  # stashed work, which status does not show
  ```
  Do not read unpushed work off the status header. Its `[ahead N]` marker covers only the checked-out branch and appears only when that branch has an upstream, so a never-pushed branch shows a bare `## feat` header and looks clean while its commits live only on this disk; `git log @{upstream}..` fails on the same branch with `no upstream configured`. The `--branches` query covers every local branch and a detached HEAD, with or without an upstream, and `--decorate` names the branch each commit sits on. The unpushed-commit query is only as current as the remote refs from Phase 0 step 0's `git fetch` — if that fetch did not run or failed, say the remote side may be stale.

  **Report, never fix.** In a clone shared by parallel sessions a dirty file, a branch or a stash may belong to another session, so split the findings in two. What this session demonstrably produced gets an offer of a commit by path and a push — and "demonstrably" means reading the diff hunks, not the file list, because shared files such as a changelog or a README table routinely hold another session's uncommitted hunks; when one file mixes both, offer to stage by hunk. Everything else is listed as present but not from this session, and left alone — with whose it is, where you can find out: search the session transcripts for the file's path (`rg -uu -l -F --glob '*.jsonl' '<path>' <harness-home>/projects/`, `<harness-home>` being `~/.claude` in Claude Code; without `rg`, `grep -rl --include='*.jsonl'` does the same about 40× slower, 100 s against 2.3 s over 9.5 GB of transcripts on 2026-12-19, and `-uu` stops `rg` skipping transcripts an ignore file covers), keep the sessions where it is the `file_path` of a write or edit — search every path that leads to the file, too, since a session that edited it through a symlink (an installed skill pointing into its source clone, for one) recorded only that path (2026-10-10: the clone path found nothing for a hunk written through `~/.agents/skills/<name>/SKILL.md`) — and, because a path search misses edits made through a patch script, a heredoc or a copy edited outside the clone, also search the write, edit and shell tool inputs for a distinctive phrase from the hunk itself (2026-10-02: only that found the authors of four of eleven hunks) — read the closing message of each for what it meant to do with the change, and say whether that session is still running. Work whose session has moved on gets committed by nobody unless the user decides now: on 2026-09-27 four files edited by three other sessions had sat uncommitted for two days, each session having handed the commit to the user. The retro's own edits are not reported here; the commit offer below covers them, and a file holding both the retro's edits and earlier session work is offered once, there. A `backup/<name>` branch created by Phase 0 step 0's squash-merge reset or by area A's rebase drop is on no remote by design — name it as such rather than as lost work. Repeat the check in any other repository this session wrote to. Group a dirty result per repository; a clean one is a single line, not a section.
- If repo files changed (target knowledge file, docs, project skills,
  settings): list them and offer — do not run — a commit, suggesting a
  message like `docs: apply retro session learnings`. Under the hard-rule
  exception (the project instructs committing and pushing every change), make
  that commit by path yourself, push it, and report the SHA instead. **If the working tree
  also holds unrelated in-progress work, commit only the retro-touched files
  by path (`git commit -- <paths>`), never `git add -A` / `git add .`** —
  the retro's changes must not sweep up the user's other work. Mention when
  you do this so the user knows their other changes were left untouched.
- Memory directory changes (deleted/updated memories) are outside the repo;
  list them separately so the user knows what moved.

## Edge cases

- **No target knowledge file and user declined creating one** → areas A and B
  report findings but apply nothing; say where the findings would have gone.
- **Memory directory missing or empty** → skip areas A and D without comment.
- **Trivial session** → an honest "nothing worth persisting from this
  session" is a valid result; do not pad.
- **Re-run in the same session** → before proposing, re-check the target file
  and settings: items applied earlier must not be proposed again.
