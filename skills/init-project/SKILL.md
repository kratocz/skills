---
name: init-project
description: Bootstrap a new project repository — creates .gitignore (with macOS junk + project-type-specific entries), AGENTS.md, CLAUDE.md, README.md, runs git init if needed, commits the baseline, and optionally creates a GitHub repo via gh CLI. Use when the user wants to initialize a new project, says "založ projekt", "inicializuj projekt", "bootstrap repo", "/init-project", or has just created/inherited a new directory and wants the standard baseline files in place. Also covers splitting part of an existing repository out into a new one with its history ("přesuň to do nového repa", "vyčleň to do vlastního projektu", "split this out into its own repo").
license: MIT
---

# init-project — procedure

Bootstrap a new project at the **target directory**. By default that is the user's current `pwd` — do not wander off to some other directory you picked yourself. Never overwrite existing user content; only **append** to existing `.gitignore`, and **skip** an existing `AGENTS.md` / `CLAUDE.md` / `README.md` (tell the user it already exists).

**When the user names a different target** — a path in the invocation, "založ projekt v `../foo`", a sibling of the current repo — that path is the target, and it may not exist yet. Create it (`mkdir -p`) and run every step below against it, using absolute paths or `git -C <target>` rather than relying on a persistent `cd`; in some harnesses the shell's working directory resets between calls. Confirm the resolved absolute path in your first message so a typo in a relative path surfaces before a repo gets created in the wrong place.

## 0. Only when the project is split out of an existing repository

Skip this section for an empty or ordinary directory. When the user wants part of a repository moved into a project of its own, bring its history along: it says why each thing is the way it is. Copying the files loses that.

1. **Survey first.** The source is clean and pushed. List the paths that move and grep the whole source for references to them (docs, configs, scripts, scheduled jobs, other repositories). Check whether anything running uses the old path, and tell the user if a script they start by hand is about to change its address.
2. **Clone and filter, never filter the source.** `git clone --no-local <source> <target>`, then in the target `git filter-repo --path <dir>/ --path <file> --path-rename <old>/:<new>/`. `filter-repo` removes the `origin` remote, so nothing can be pushed back by mistake.
3. **Read what came along.** `git ls-files` shows only the current files, but the history also holds every deleted version of those paths and the full commit messages, which may mention unrelated work from the source. For a public target read them all before the push, or start from a fresh history.
4. **Fix the moved files:** relative links, absolute paths, names of the old repository. Run or validate each script and config from its new location. For Docker Compose, `docker compose up -d --dry-run` shows whether running containers would be recreated; the project name must stay the same, or the data volumes seem to disappear.
5. **Do steps 1–9 below** for the baseline files, the commit and the remote.
6. **Delete from the source last,** after the push succeeded and `diff -r` shows that every file arrived. Leave a pointer to the new repository where the old docs were, and grep again for the old path.

Done this way on 2026-12-30: twelve commits of history moved, sixteen running containers kept running.

Follow these steps in order. Where a step calls for a decision the user should make, ask them — as an explicit set of options wherever the answer is a choice.

## 1. Survey the directory

- Capture the target directory as an absolute path (`pwd` when the target is the current directory).
- List the root with `ls -la` (or equivalent) so you can see what's already there.
- Check if it is a git repo: `git rev-parse --is-inside-work-tree 2>/dev/null`.
- Note which of these already exist: `.gitignore`, `AGENTS.md`, `CLAUDE.md`, `README.md`.

## 2. Detect the project type

Look for marker files in the root and classify. Multiple matches are fine — union the resulting `.gitignore` entries.

| Marker file(s) | Type |
|---|---|
| `package.json` | Node.js |
| `pyproject.toml`, `setup.py`, `requirements*.txt`, `Pipfile` | Python |
| `go.mod` | Go |
| `Cargo.toml` | Rust |
| `composer.json` | PHP |
| `pom.xml`, `build.gradle`, `build.gradle.kts`, `settings.gradle*` | Java/JVM (Maven/Gradle) |
| `Gemfile` | Ruby |
| `mix.exs` | Elixir |
| `pubspec.yaml` | Dart/Flutter |
| `*.csproj`, `*.sln` | .NET |

If none match, treat it as **generic** (only the baseline entries below).

## 3. Build the `.gitignore`

Always start from this baseline (macOS junk + JetBrains IDE + selective VS Code — ignore personal state but allow project-scope config to be shared with the team):

```
.DS_Store
._*
/.idea/
.vscode/*
!.vscode/settings.json
!.vscode/tasks.json
!.vscode/launch.json
!.vscode/extensions.json
!.vscode/*.code-snippets
```

Then add type-specific entries:

- **Node.js:** `node_modules/`, `dist/`, `build/`, `.env`, `.env.local`, `*.log`, `coverage/`, `.next/`, `.nuxt/`, `.cache/`
- **Python:** `__pycache__/`, `*.py[cod]`, `.venv/`, `venv/`, `env/`, `.env`, `dist/`, `build/`, `*.egg-info/`, `.pytest_cache/`, `.mypy_cache/`, `.ruff_cache/`, `.coverage`, `htmlcov/`
- **Go:** `/vendor/`, `*.exe`, `*.test`, `*.out`
- **Rust:** `/target/`
- **PHP:** `/vendor/`, `.env`
- **Java/JVM:** `/target/`, `/build/`, `*.class`, `.gradle/`, `*.iml`, `hs_err_pid*`, `out/`
- **Ruby:** `/vendor/bundle/`, `.bundle/`, `*.gem`, `.env`
- **Elixir:** `/_build/`, `/deps/`, `*.ez`, `erl_crash.dump`
- **Dart/Flutter:** `.dart_tool/`, `/build/`, `.packages`
- **.NET:** `bin/`, `obj/`, `*.user`, `.vs/`

**If `.gitignore` already exists**, read it and append only the entries that aren't already there (preserve the existing order and any user customizations). If nothing new to add, leave it alone and note that.

## 4. Create `AGENTS.md` (if it doesn't exist)

Use this minimal template — leave placeholders where you don't know the answer. Don't invent specifics; the user will fill them in.

```markdown
# AGENTS.md

Guidance for AI coding agents working in this repository (Claude Code, Codex, Antigravity, Cursor, Copilot, …).

## Project overview

<one or two sentences about what this project is — fill in based on what you can infer from the code, leave a TODO if unknown>

## Setup

<install/dependency commands, e.g. `npm install`, `pip install -e .`>

## Run / build / test

- **Run:** <e.g. `npm run dev`>
- **Build:** <e.g. `npm run build`>
- **Test:** <e.g. `npm test`>

## Conventions

- <coding style, formatter, linter — fill in or leave a TODO>
- <commit message style — fill in or leave a TODO>
```

If `AGENTS.md` already exists, skip and tell the user.

## 5. Create `CLAUDE.md` (if it doesn't exist)

Contents — a single import line, so AGENTS.md stays the single source of truth:

```markdown
@AGENTS.md
```

It has to be the `@` import, not a Markdown link. A link is plain text the agent may or may not act on; the import inlines the file. Claude Code reads `AGENTS.md` on its own from 2.1.277, but only when no `CLAUDE.md` exists in the directory or above it, so a link-only `CLAUDE.md` actively hides `AGENTS.md` there, while the import loads it exactly once on every version, including the stable channel and hosted variants that do not read `AGENTS.md` yet. Verified 2026-09-28 on 2.1.281 with a marker sentence in each file: link → marker absent from context, import → present.

If `CLAUDE.md` already exists, skip and tell the user — unless it consists of nothing but a link to `AGENTS.md`; then offer to replace it with the import line, for the reason above.

## 6. Create `README.md` (if it doesn't exist)

Best effort based on what you can see — **only fill in what you actually know** from the directory contents. Don't invent features or usage instructions.

Reasonable defaults for the name and description:
- Name: `package.json#name` / `pyproject.toml [project].name` / `go.mod` module last segment / basename of `pwd` (in that order of preference).
- Description: any existing one-liner in those files; otherwise leave a single placeholder line the user can edit.

Minimal template:

```markdown
# <name>

<one-line description or TODO placeholder>
```

If you can see clear setup or usage commands in the existing code (e.g. scripts in `package.json`), add them. Otherwise stop at the name + description — don't pad with empty sections.

If `README.md` already exists, skip and tell the user.

## 7. Initialize git if needed

If the directory is not a git repo, run `git init`. Use the user's default branch (don't force `main` if their git config sets something else).

## 8. Commit

- `git add` only the files this skill created or modified (do not blanket `git add .` — there may be other untracked files the user doesn't want committed yet).
- Single commit is the default. Suggested messages:
  - First commit in a fresh repo: `chore: initial project setup`
  - Adding baseline files to an existing repo: `chore: add project baseline (.gitignore, AGENTS.md, CLAUDE.md, README.md)`
  - .gitignore-only change to an existing repo: `chore: extend .gitignore with macOS + <type> entries`
- Multiple commits are fine if the changes naturally split (e.g. one commit per file kind) — but don't manufacture artificial splits.

Do not use `--no-verify` or skip hooks.

## 9. Handle the remote and pushing

Check the remote: `git remote -v`.

**If `origin` already exists:** confirm with the user whether to push (`git push -u origin <branch>`), then push.

**If no remote exists:** ask the user three questions in one go:

1. **Create a GitHub repo for this project?** — `Yes (recommended) / No, leave it local for now`.
2. **Repo name** — offer the basename of `pwd` as the default; let the user override.
3. **Visibility** — `Private (recommended) / Public`. Default to Private unless the user already indicated it's an open-source project.

If the user said "Yes":
- Run `gh auth status` first to make sure they're authenticated; if not, tell them to run `gh auth login` and pause.
- Create the repo and push in one step:
  ```
  gh repo create <name> --<private|public> --source=. --remote=origin --push
  ```
- Confirm the URL of the new repo from `gh repo view --json url --jq .url`.

If the user said "No", stop after the local commit — the baseline is ready, they can add a remote later.

## 10. Final summary

Tell the user:
- Which files were created vs. skipped (because they already existed).
- The commit SHA(s) and message(s).
- The GitHub repo URL (if pushed) or that the repo is local-only.
- Any obvious follow-ups (e.g. "your `AGENTS.md` has TODO placeholders — fill them in when you know the run/test commands").
