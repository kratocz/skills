---
name: upstream-issue
description: Report a bug to a third-party open-source project so that a maintainer can act on it — search for duplicates, reproduce the bug apart from the user's live system and on the newest version, test the proposed fix, have a fresh reviewer try to refute the text, fill in the project's issue form, and post only after the user approves the exact title and body. Use when the user says "nahlas to autorům", "založ issue u nich", "nahlásit chybu upstreamu", "report this upstream", "file a bug with the maintainers", or when a defect found during other work turns out to be in someone else's code. Not a ticket in the user's own tracker — that is `epic-breakdown`; not a review of a finished document in general — that is `oponentura`; not a fix sent as a pull request.
license: MIT
---

# Reporting a bug upstream

An issue in a stranger's project spends their time and carries the user's name. It has to be true, reproducible and understandable before the user is asked to approve it, not after. Seeing the symptom once and reading a plausible cause in the code is a hypothesis: say so if asked, and do steps 2 and 3 before offering the text.

**Proportionality.** A typo in the docs needs steps 1, 5 and 6 only. A claim about the cause, or a proposed fix, needs all of them.

## 1. Is it known, and is it still there?

- Search issues **and** pull requests, open **and** closed, with at least three wordings: the symptom as a user would say it, the setting or function name, the error text. Run one search that must find something, so that an empty result means something.
- Read the affected code on the default branch and on the newest release or pre-release. A fix may be merged and not released yet; then there is nothing to report, only a version to wait for.
- A match that is open gets a comment with new evidence, if there is any, instead of a duplicate. The comment goes through steps 4 to 6 too.

## 2. Reproduce it apart from the live system

Never on the instance the user works with: a reproduction changes state, and somebody may be using it. Order of preference:

1. The project's own code, run in a temporary home folder with stubs only for what is expensive (a model, a remote service). Call the real entry point, not a copy of the suspicious lines.
2. A second instance on another port with its own data folder.

Confine it when the code or the data warrants it (no network, no read access to the user's configuration; `software-vet` has a macOS sandbox template). Then run:

- **the failing case and a control** that differs only in the suspected trigger and must pass; without the control the stubs could be producing the effect,
- **the reverse direction**, when the bug overwrites or flips something,
- **the newest version**, by loading the changed files over the installed release or by installing it aside. Record which of the two it was.

If it does not reproduce, stop and tell the user. A report of an unreproduced symptom is still possible, but it states only what was observed and names no cause.

## 3. Test the fix before proposing it

Apply the smallest change in the same reproduction. The failing case must pass, the control must still pass, and the feature must still do its job. Look for other callers that share the cause, and say where the better place for the fix may be. If the project's test suite was not run, write that.

## 4. Write it

- **Read the project's form first** (`.github/ISSUE_TEMPLATE/`, `CONTRIBUTING.md`). An issue created through `gh` or the API skips the form, so reproduce its fields as headings, required ones included. Answer a checkbox such as "I'm on the latest release" with what was really checked.
- **Title:** what the user of the program sees, in words a person with the same problem would type into the search, plus the one identifier that makes it findable. Not the mechanism. "Running an accuracy benchmark changes the model's saved thinking setting (`enable_thinking`)" replaced "Accuracy benchmark writes its thinking mode into the model's stored chat_template_kwargs", which only the author of the code would have understood.
- **Body order:** what happened and what was expected → steps from a clean state, with the labels the interface uses → cause → possible fix → what was not checked.
- Separate what was observed on the real system from what was shown in the reproduction.
- **Nothing private:** user name, home paths, host names, addresses, keys, names of private projects. Search the final file for them. Logs and settings go in as the few relevant lines only.

Keep the text in a file, so that the version the user approves is the version that gets posted.

## 5. Have it refuted

Give the draft, the source paths and the reproduction to one subagent in a fresh context, on a different model than the author when one is available, with the brief "refute this", not "check this", and without the reasoning behind it. Ask whether every sentence is true, whether the stubs create the effect, whether the fix is complete, whether the steps work through the interface as written, which form fields are missing, whether it is a duplicate. Allow it reading only: no posting, no contact with the live system.

Verify its main findings before applying them. In the first use of this workflow this pass found what the author had missed: the bug worked in both directions, took effect earlier than described, and step 1 could be read as a different switch that does not trigger it.

## 6. Post only what was approved

Show the user the complete title and body in the text of the message, name the repository and the account it goes out under, and ask. Approval of an earlier version does not cover a changed one. Then:

```bash
gh api user -q .login                       # the account it will be posted under
gh issue create -R <owner>/<repo> --title "<approved title>" --body-file <approved file>
gh issue view <number> -R <owner>/<repo>    # read it back
```

Attachments, follow-up comments and a pull request are separate actions, each with its own question.

## 7. Afterwards

Put the issue number next to the workaround in the project's notes, so that the workaround gets removed once the fix is released. Tell the user what to do until then.
