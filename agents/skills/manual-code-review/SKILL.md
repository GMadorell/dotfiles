---
name: manual-code-review
description: Open a manual Git review from a description, commit, or diff scope.
---

- Accept a plain-language description of the code to review or a Git ref, range, or diff scope. Resolve it to the relevant repository, worktree, and changes. Ask only if plausible candidates would show different code. Use the requested base, or the branch’s intended merge target if no base is given.
- Load one workflow. Read [browser review](references/browser.md) by default. Read [terminal review](references/terminal.md) when the user says browser access is unavailable.
- Return feedback through the current review channel. Treat edits and publishing as separate actions.
