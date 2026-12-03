---
name: handoff
description: Prepare a short continuation brief when the user asks to hand the current conversation off to a fresh agent.
license: MIT
---

Write a concise Markdown brief so a fresh agent can pick up the work. If the user describes the next session's focus, tailor the brief to it and put the first action near the top.

- Summarize relevant progress, decisions, open questions, and remaining work. Call out any job or dependency that still needs the current session.
- Link to existing specs, plans, decisions, issues, commits, or diffs instead of restating them. Use project-relative paths when the fresh session will start in the same workspace.
- Include a **Suggested skills** section naming the skills the next agent should use.
- Redact credentials, sensitive data, and personally identifying details.

Pipe the Markdown to [`scripts/save-handoff.sh`](scripts/save-handoff.sh) from this skill directory. The script writes the brief to a private directory under the OS temporary directory and copies the file path to the macOS clipboard. Use a quoted delimiter for shell here-documents so the Markdown is passed literally.

Report the saved path, whether it was copied, and any dependency that affects whether the current session can close. If clipboard access is unavailable, the printed path is ready to copy manually.

Adapted from [Matt Pocock's handoff skill](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff).
