---
name: checkpoint
description: Use when the user wants to save current session state to disk for resuming in a later session.
---

1. Ask user for optional slug (short kebab-case name for this checkpoint). Default: `session`.

2. Resolve project root: `git rev-parse --show-toplevel` (fallback: cwd).

3. Use `<project-root>/.agents/checkpoints/`, or keep using `<project-root>/.claude/checkpoints/` if the shared directory is absent and the legacy directory exists. In a Git repository, verify the candidate file is untracked and ignored before writing. If needed, use the repository's local `info/exclude` file in the directory reported by `git rev-parse --git-common-dir`. If the checkpoint cannot be kept out of version control, use a private directory outside the repository.

4. Write `<YYYYMMDD-HHMM>-<slug>.md` in that directory with only the sections that have real content. Omit empty ones:

   - **Goal** — what this session is working toward
   - **Progress** — what got done/decided/discovered
   - **In-flight** — what's incomplete
   - **Next steps** — ordered, concrete
   - **Relevant paths** — files/refs needed to resume
   - **Decisions** — choices made and why (only if not obvious from a diff/commit)

   Use short bullets for context that cannot be recovered from code, Git history, or diffs. Aim for one screen. Omit credentials, personal details, and raw session transcripts.

5. Output the file path and a 1-line TL;DR. Resuming later is manual: user pastes the path into the next session.
