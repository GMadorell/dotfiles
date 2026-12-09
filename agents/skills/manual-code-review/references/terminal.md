# Terminal review

- Use [herdr-reviewr](https://github.com/persiyanov/herdr-reviewr) when available. Open it in the review worktree or run the standalone `herdr-reviewr "$repo"`. Keys are `u` for uncommitted, `g` then `G` for a commit or range, and `b` then `B` for the branch and base.
- Verify the selected scope against the requested diff. For scopes the tool cannot express or if the tool is unavailable, show the exact Git patch in a terminal pager. Use the [scope guide](githuman-scope.md) for a filtered snapshot when needed.
- In herdr-reviewr, use `c` to comment and `y` to copy comments for handoff. For patch-only review, collect comments with the file, line, and diff side.
