---
name: conventional-commit
description: Generate a Conventional Commits message (type, optional scope, subject, body for non-trivial diffs) from the currently staged diff and create the commit. Use when the user says "/conventional-commit", "commit staged changes", "udělej commit", "commitni to", "make a conventional commit", or asks for a Conventional Commits–style message for the current diff.
license: MIT
---

# conventional-commit — procedure

Generate a [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) message from the staged diff and create the commit. All commit messages in **English** (consistent with code and PR titles).

Follow these steps in order.

**When the user has already told you to commit without stopping** — "just commit it",
"rovnou to commitni", "commit and push", or any instruction that plainly authorises the
commit up front — skip the confirmation prompts in steps 4 and 6: pick the scope yourself
by the path rule, and commit the drafted message without showing it for approval. Say in
your reply which scope you chose and quote the subject line, so the decision stays visible.
Everything else in this skill still applies — the type table, the body threshold, and the
hard rules about `git add` and `--no-verify` are not confirmations and are never skipped.
Step 1 also still applies: if nothing is staged, ask, because "commit it" does not say what
"it" is.

## 1. Check staged state

Run `git status --short` and `git diff --cached --stat`.

- If **something is staged** → continue with step 2.
- If **nothing is staged** → ask the user to choose:
  - `Stage all changes (git add -A) and continue` (note: will include untracked files — call it out if there are any)
  - `Stage by patch (git add -p)` — drop out of the skill and tell the user to run it interactively
  - `Cancel` — stop here

Never run `git add` blindly without asking. Never use `--no-verify` anywhere in this skill.

### Staging only your own lines in a shared file

When a file you are about to commit also holds someone else's uncommitted edits — another agent session working in the same checkout, or the user's own work in progress — staging "your hunks" is not enough: their fix can sit on the very line you changed, and `git add -p` cannot split a line. Seen 2026-10-22: one line of a course document was staged whole because it carried this session's sentence, and with it went three number corrections from a parallel session; that session's message caught it, the check did not.

1. Compare every line you changed against HEAD word by word:
   ```bash
   git diff --word-diff=plain --word-diff-regex='[^[:space:]]+' -- <file>
   ```
   A changed chunk can hold both edits at once (`[-beta 10-]{+BETA 12+}`) — read each one for words you did not write.
2. Build the index version from HEAD plus only your own replacements, and stage that blob without touching the working tree:
   ```bash
   MODE=$(git ls-files -s -- <file> | cut -d' ' -f1)   # keep the file's mode
   git show HEAD:<file> > /path/to/scratch/base         # a scratch path outside the repo
   # apply each of your replacements to that copy, asserting each anchor occurs exactly once
   BLOB=$(git hash-object -w /path/to/scratch/base)
   git update-index --cacheinfo "$MODE,$BLOB,<file>"
   ```
3. Verify both halves: `git diff --cached --word-diff` shows only your changes, and `git diff` still shows the other edits, unstaged.

Verified 2026-12-19 on a throwaway repo: a line holding both an own and a foreign edit came out with only the own one staged, the foreign one left in the working tree, and the file's `100755` mode kept.

## 2. Read the staged diff

- `git diff --cached` for content (cap output mentally if it's huge — focus on file headers and key hunks).
- `git diff --cached --name-only` for the file list.
- `git diff --cached --shortstat` for the size signal (used in step 5 to decide whether to add a body).

## 3. Pick the Conventional Commits type

Decide based on the files and the changes inside them. Use the official set:

| Type | When to pick it |
|---|---|
| `feat` | A new exported function, endpoint, component, CLI flag, or user-facing capability. |
| `fix` | A change that corrects incorrect behavior (often paired with a test that would fail without the fix). |
| `docs` | Only `*.md`, doc comments, or inline docs changed. |
| `style` | Whitespace, formatting, semicolons — no code logic change. Rare; usually a formatter caught it. |
| `refactor` | Restructuring without changing observable behavior or external API. |
| `perf` | A change motivated by performance. |
| `test` | Only test files changed (added/updated tests, no production code change). |
| `build` | Build system, package dependencies, lockfiles (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Dockerfile`, `Makefile`). |
| `ci` | CI config (`.github/workflows/`, `.gitlab-ci.yml`, `.circleci/`, etc.). |
| `chore` | Repo housekeeping that doesn't fit elsewhere: `.gitignore`, `.editorconfig`, license, repo metadata. |
| `revert` | Pure revert of a previous commit (matches `git revert` style). |

**Mixed diffs** — if the diff spans multiple types (e.g. `feat` + `test` for the new feature), pick the **dominant** one. A new feature with its tests is `feat`, not split. If you can't honestly pick a dominant type, ask the user whether to split the commit (see step 8).

**Breaking changes:** if the diff removes or changes the signature of an exported API, plan to add `BREAKING CHANGE: <description>` to the footer in step 5, and append `!` to the type/scope in step 4 (e.g. `feat(api)!: change auth header`). Don't guess — if it looks borderline, ask the user.

## 4. Draft the subject line

Format: `<type>(<scope>)?: <subject>`

- **Subject:** imperative mood (`add` not `added`/`adds`), lowercase first letter, no period at end.
- **Length:** the whole subject line ≤ 72 characters. If it gets too long, prefer trimming the subject before dropping the scope.
- **Scope** — propose a sensible default by looking at the changed paths:
  - All changes under a single top-level module/dir (e.g. `src/auth/…`) → propose that name (`auth`).
  - All changes under one package in a monorepo (e.g. `packages/foo/…`) → propose the package name.
  - Cross-cutting changes → propose `none`.

Then ask the user to confirm the scope:
- Option 1: Use the proposed scope (e.g. `auth`)
- Option 2: No scope
- Option 3: Other (user types their own)

Once the scope is settled, you have the final subject line.

## 5. Decide whether to add a body

A body is **required** if either:
- More than 1 file changed (`git diff --cached --name-only | wc -l > 1`), **or**
- More than 30 lines changed (sum of insertions + deletions from `--shortstat`).

If neither holds, **skip the body** — just the subject. Two exceptions, where a body
belongs even under the threshold; say out loud that you are deviating from the size rule:
- the *why* is non-obvious and the diff alone would read as unmotivated or wrong-headed
  (a deliberate deviation from upstream, a workaround for an external constraint, a
  change whose reason lives outside the repo),
- a future reader rebasing or reverting the commit would need the rationale to decide
  whether it still applies.

If a body is required:
- Format: a blank line after the subject, then 1–3 short sentences.
- Focus on **why**, not what. The diff already shows what. Body explains motivation, the constraint that drove the choice, or a non-obvious consequence.
- Wrap at ~72 chars per line.
- Skip platitudes ("This commit adds …", "Refactored for clarity"). If you have nothing meaningful to say about *why*, write one specific sentence about *the user-visible effect* instead.

If you flagged a breaking change in step 3, add a `BREAKING CHANGE:` footer after a blank line below the body. Pattern:

```
<type>(<scope>)!: <subject>

<body>

BREAKING CHANGE: <description of what breaks and how to migrate>
```

## 6. Show the final message and confirm

Show the user the full proposed message in a fenced code block. Then ask the user to choose:

- `Commit as proposed` (recommended)
- `Edit message` — drop out and let the user run `git commit` themselves with their own message
- `Split commit` — see step 8
- `Cancel` — stop, leave everything staged

## 7. Create the commit

Run:

```
git commit -m "$(cat <<'EOF'
<message>
EOF
)"
```

(HEREDOC keeps multi-line bodies intact.)

If a **pre-commit hook fails**, do **not** retry with `--no-verify`. Show the user the hook output, suggest a fix, and stop. Never bypass hooks.

After the commit succeeds, show the new commit SHA and the subject line back to the user.

## 8. Optional: split commit

If the user picked "Split commit" in step 6 (or you detected truly unrelated changes in step 3), drop out of the skill and tell the user:

> The staged diff mixes unrelated changes. Run `git reset` to unstage everything, then `git add -p` to stage one logical group at a time and re-run this skill for each.

Don't try to split commits automatically — `git add -p` is interactive and belongs to the user.
