# GitHuman browser review

Use [GitHuman](https://github.com/mcollina/githuman) on the host that holds the review copy.
Read [review scope](githuman-scope.md) to prepare the diff and [feedback handoff](githuman-feedback.md) to collect comments.
Load [installation and upstream guides](githuman-upstream.md) when the CLI is missing or more detail is needed.

1. Prepare an isolated snapshot containing the exact diff, leaving the source worktree and index alone.
2. Set `review_db` to an absolute database path in the snapshot’s private parent directory.
   From the snapshot root, start a tracked terminal process with `GITHUMAN_DB_PATH="$review_db" githuman serve --host 127.0.0.1 --port "$review_port" --no-open --no-https`.
   Use `3847` if free or pick an unused port.
   Check that the `path` from `GET /api/git/info` matches the snapshot root. Use another port if it belongs to a different copy.
3. For a staged snapshot, choose **New Review → Staged Changes**, or run `curl -fsS -H 'Content-Type: application/json' --data '{"sourceType":"staged"}' "http://127.0.0.1:$review_port/api/reviews"`.
   To show an individual commit directly, use **Commits** with that SHA and verify its patch. Use a staged snapshot for a comparison against a specific merge parent.
   Capture the returned review `id` or copy it from `/reviews/<id>` in the browser. Confirm the saved review’s files and hunks match the snapshot before sharing it. GitHuman can omit quoted paths or lines its diff parser misreads. If any content is missing, report the mismatch and offer the exact patch for that scope.
   When auth is configured, include its bearer token with local API calls.
4. From the same snapshot root and port, start the scoped `githuman ask` command in the feedback guide before inviting comments.
   Give the reviewer the `/ask/<id>` URL.
5. Keep the listener and snapshot available while the reviewer works.
   Stop the owned listener when the review is complete and there is no further round planned.

Use the printed URL when the reviewer can reach it.
If the reviewer needs remote access, use the private access method supplied for the session and preserve the `/ask/<id>` path and query string.
If the reviewer has SSH access to the review host, local port forwarding is another option.
Give the reachable browser URL on its own line.
