# GitHuman feedback handoff

Start the request from the same snapshot and with the same database as the server, before the reviewer starts commenting.
Attach the exact review ID to keep other reviews’ comments and todos out of this round.

```bash
GITHUMAN_DB_PATH="$review_db" githuman ask "$message" --review "$review_id" --host 127.0.0.1 --port "$review_port" --no-open --no-https
```

- Keep the command attached to the current session or use a tracked execution handle with readable output.
  Share the reachable `/ask/<id>` URL using the browser review guidance.
  Plain output prints this URL immediately.
  The tested release suppresses the initial URL in `--json` mode.
- Have the reviewer leave inline comments or todos and click **Continue assistant** on the ask page.
  Setting the review status alone does not release the command.
  After the click, the command returns the new comments and todos and any review status change.
- For structured recovery, check `GET /api/asks/<ask-id>` on the same local listener for `ready_for_agent`, then read `GET /api/asks/<ask-id>/feedback`.
  This also works if the CLI wait was interrupted while the separate server stayed up.
  To recover comments that predate the ask, use `GITHUMAN_DB_PATH="$review_db" githuman export "$review_id" --no-snippets` in the same snapshot.
- Give the responsible agent the review ID, reviewed scope, and actionable comments with file and line references.
  When the user requests delivery to another agent, use the session’s available delivery channel.
  Group the feedback by scope when different agents own different changes.
  A review status or handoff button by itself grants no permission to commit, push, or merge.

[GitHuman handoff](https://github.com/mcollina/githuman#human-in-the-loop-agent-handoff) · [Comments](https://github.com/mcollina/githuman-skills/blob/a209f4fe2ae8f6e7270af03dd90bc057033c6420/skills/githuman/rules/comments.md) · [Todos](https://github.com/mcollina/githuman-skills/blob/a209f4fe2ae8f6e7270af03dd90bc057033c6420/skills/githuman/rules/todos.md) · [Export](https://github.com/mcollina/githuman-skills/blob/a209f4fe2ae8f6e7270af03dd90bc057033c6420/skills/githuman/rules/export.md)
