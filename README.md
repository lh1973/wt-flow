# wt-flow

Worktree helpers for experiment branches. `wt-new` creates a sibling worktree on an `eval/<slug>` branch; `wt-rm` removes it and can delete the branch.

```sh
bin/wt-new run-42
bin/wt-list
bin/wt-rm run-42 --delete-branch
```

`config/wt-flow.json` records the intended root and branch policy. Set `WT_ROOT` to override the worktree parent directory.
