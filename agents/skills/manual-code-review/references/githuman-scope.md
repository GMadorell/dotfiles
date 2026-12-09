# GitHuman review scope

Use a staged snapshot for the net diff of the requested scope. This keeps the web UI’s stage and unstage controls away from the original index.

1. Resolve the Git diff before copying anything.
   For the default whole-branch review, confirm the intended base ref and set `merge_base=$(git merge-base "$base_ref" HEAD)` in the source checkout. Capture `git diff --binary --full-index "$merge_base" --` and list non-ignored untracked paths with `git ls-files --others --exclude-standard -z`. Use the merge base as the snapshot base.
   For staged changes use `git diff --cached --binary --full-index HEAD`.
   For uncommitted changes use `git diff --binary --full-index HEAD` for the tracked paths and `git ls-files --others --exclude-standard -z` for non-ignored untracked paths.
   For unstaged changes only, capture the staged patch separately and use `git diff --binary --full-index` as the review patch. Include untracked paths when the request covers them.
   For a single commit use its parent as the base and the commit tree as the tip. Use the specified comparison parent for a merge commit and an empty tree for a root commit.
   For an explicitly committed-only branch review use the merge base and branch tip.
   For an exact endpoint-to-endpoint comparison use the named trees directly.
   Apply any requested pathspec to the review diff and untracked path list. Keep the staged baseline complete for unstaged-only reviews.
2. In a private temporary directory, clone the source with `git clone --shared --no-checkout -- "$repo" "$snapshot"` and check out the base in that clone.
   For a staged-only or uncommitted review the base is the source `HEAD` when it exists.
   For an empty-tree base, create an empty initial commit on an orphan branch in the snapshot. If the source has no commits, capture staged changes with `git diff --cached --binary --full-index` without `HEAD`. For an all-uncommitted review there, apply the selected staged and unstaged patches in order.
   For an unstaged-only review with staged edits, apply the complete staged patch to the snapshot base and create a local fixture commit before applying the unstaged review patch.
   Apply a nonempty review patch with `git -C "$snapshot" apply --index "$patch"`.
   Copy only the selected untracked paths to the same relative locations, preserving symlinks and modes, then stage those paths in the snapshot. Use the source’s ignore rules to select paths, as the snapshot may have different local excludes.
3. Compare `git diff --cached` in the snapshot with the requested Git scope before opening the review.
   If Git cannot reproduce the scope, identify the specific mismatch before asking the user to review it.
   When the request is to inspect individual commits, create a review per commit on the isolated copy. GitHuman 0.9.0 combines commit patches in a multi-commit review and stores only one entry per file path, so edits to the same file need separate reviews to keep comments tied to their commit.

[Upstream staging guide](https://github.com/mcollina/githuman-skills/blob/a209f4fe2ae8f6e7270af03dd90bc057033c6420/skills/githuman/rules/staging.md)
