# Browser review

- Use [local-review](https://github.com/rosenbjerg/local-review). Run `local-review -root "$repo" -no-open` on the review host. For remote access, use the user’s preferred private connection or forward the loopback port with `ssh -N -L 7777:127.0.0.1:7777 <ssh-host>` and give the browser URL on its own unbroken line.
- In local-review, select branch and base for a merge-base diff. Set the base to HEAD, then choose Working tree for uncommitted changes or Staged for the index. The From filter includes the selected commit through the branch tip. For a single historical commit, verify the scope against `git show <sha>` and use the exact Git patch if the UI includes later commits.
- Export comments as Markdown.
