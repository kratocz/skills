---
name: repo-clone
description: Clone someone else's GitHub repository into the projects tree under its original author's directory (`<root>/github.com/<author>/<repo>`), fork it to the user's account, and wire the remotes as `upstream` (the original) and `origin` (the fork, over SSH), with the default branch tracking upstream. Use when the user says "naklonuj …", "stáhni si ten repozitář", "forkni to", "clone <owner>/<repo>", "fork this repo", "get the source of X locally", or when the work needs a local copy of a third-party repository to read or patch. Not a throwaway shallow clone to evaluate a skill collection — that is `skillset-adopt`; vetting and installing an MCP server end to end is `mcp-server-adopt`, which clones by this convention.
license: MIT
---

# Repo clone

One place for every repository, named after where it comes from, and a fork beside it from day one.

- **The path mirrors host, author and repository.** Someone else's project lives under its author (`github.com/<author>/<repo>`), not under the user, even though the user's fork exists: the path then says whose code it is, and the same repository never ends up checked out twice under two names.
- **Fork even when there is nothing to contribute yet.** For a small project whose code the user runs on their machine, the fork guards against the upstream disappearing or rewriting its history, and it gives the fixes found while reading the code somewhere to land.
- **`upstream` is the original, `origin` is the fork.** `git pull` on the default branch then brings the original project's work, and feature branches are pushed to the fork with a plain `git push -u origin <branch>`.

If the user's instructions file describes a different convention (another root, another remote naming), it wins; follow it and say which parts of this one you skipped.

## Steps

### 1. Resolve the names

- `<owner>/<repo>` from the URL or the name the user gave.
- The user's GitHub login: `gh api user -q .login`. If `gh` is not authenticated, stop and ask the user to run `gh auth login` themselves; it is interactive.
- The projects root: the directory that holds the `github.com/` directory. Take it from the user's instructions file, or from where their existing clones live (a repository at `~/code/github.com/someone/thing` means the root is `~/code`). If neither says, ask. Do not invent one. A root that is known but does not exist yet is fine; step 3 creates it.
- The target: `<root>/github.com/<owner>/<repo>`.

### 2. Check for an existing clone

If the target exists, read its remotes (`git -C <target> remote -v`) and report them instead of cloning again. If they follow another naming, propose the renames and make them only on the user's go-ahead.

If `<owner>` is the user's own login, there is nothing to fork: clone `git@github.com:<login>/<repo>.git` to the target, leave it as `origin`, and stop here.

### 3. Clone the original and rename its remote

```bash
mkdir -p <root>/github.com/<owner>
git clone git@github.com:<owner>/<repo>.git <target>
git -C <target> remote rename origin upstream
```

The rename also moves the default branch's tracking to `upstream/<branch>`. The default branch is not always `main` (some projects still use `master`), so never write its name from memory; `git -C <target> branch --show-current` gives it now, and step 6 confirms the tracking. Without an SSH key on GitHub, clone over `https://github.com/<owner>/<repo>.git` instead; that is fine for a public upstream that is only ever fetched from.

### 4. Fork

Creating a fork makes a new repository on the user's account. The user asked for the clone, and this convention includes the fork, but if nothing in the user's instructions establishes the convention, ask once before the first fork.

```bash
gh repo fork <owner>/<repo> --clone=false
```

- Do not add `--remote` or `--remote=false`. With a repository argument `gh` rejects both with `the --remote flag is unsupported when a repository argument is provided`, exits 1 and creates no fork; inside a compound command the failure scrolls past unnoticed (seen 2026-10-07, confirmed on gh 2.108).
- A fork that already exists is not an error: `gh` prints `<login>/<repo> already exists` and exits 0.
- Confirm that the fork is what you think it is: `gh repo view <login>/<repo> --json parent -q '.parent.owner.login + "/" + .parent.name'` has to print `<owner>/<repo>`. A same-named repository of the user's that is not a fork prints a bare `/`, and a fork of something else prints that other parent; in either case stop and ask before going further.

Do not use `gh repo fork <owner>/<repo> --clone` as a shortcut. It wires the same remote names, but it clones the fork, so the default branch tracks `origin`, the fork's copy, which falls behind the original as soon as the upstream moves.

### 5. Add the fork as `origin`, over SSH

```bash
git -C <target> remote add origin git@github.com:<login>/<repo>.git
git -C <target> fetch origin
```

Use SSH for the fork even when the upstream was cloned over HTTPS. A push over HTTPS uses the `gh` token, and a token without the `workflow` scope refuses any push that touches `.github/workflows/`.

### 6. Verify and report

```bash
git -C <target> remote -v      # origin = <login>/<repo>, upstream = <owner>/<repo>
git -C <target> branch -vv     # the default branch shows [upstream/<branch>]
```

Report the path, both remotes and the tracking branch.

## Working in the clone afterwards

- `git pull` on the default branch pulls from the original project.
- `gh` treats `upstream` as the default repository when no default has been set, so `gh pr create`, `gh issue list` and `gh repo view` address the original project. Verified on gh 2.108: in such a clone `gh repo view` names the upstream.
- Feature branches go to the fork: `git push -u origin <branch>`, then `gh pr create` opens the pull request against the upstream.

Verified 2026-12-19 against an already-forked public repository, cloned into a scratch root instead of the projects root: once by its author running steps 1 and 3–6 literally, and once by a fresh-context agent following this text. Both times the remotes, the tracking (`[upstream/master]`) and the `gh` default came out as described. The branch where the agent asks before the first fork was not exercised.
