---
name: manual-code-review
description: Open a manual Git review from a description, commit, range, or diff scope and receive the reviewer’s feedback.
---

- Resolve the repository, worktree, and exact Git changes from the request.
  Ask only if plausible candidates would show different code.
  Without an explicit narrower scope, review the net change from the intended base’s merge base with `HEAD` through the working tree. Include branch commits, staged and unstaged edits, and non-ignored untracked files.
  Honor explicit commits, ranges, and diff scopes. Use the requested base or the branch’s intended merge target when the scope needs a base.
- Read [GitHuman browser review](references/browser.md) by default.
  Read [terminal review](references/terminal.md) when the user requests a terminal or browser access is unavailable.
- Pass review feedback to the agent responsible for the reviewed changes when the request calls for a handoff.
  Applying changes and publishing remain separate actions.
