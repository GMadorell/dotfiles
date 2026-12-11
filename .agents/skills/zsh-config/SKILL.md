---
name: zsh-config
description: Edit, organize, and verify this repo's Zsh config, modules, and plugins.
---

Read [the Zsh configuration guide](../../../config/zsh/AGENTS.md) for plugin ownership and load order.

## Modules

- Start Zsh files with `#!/bin/zsh` and a short scope comment. Document dependencies that would break if reordered.
- Search for existing functions and aliases with `rg` before adding more. Split modules along independent responsibilities.
- Language modules define `setup_LANG` and `toggle_LANG`/`enable_LANG` aliases. Their mode flags in `language-modes.zsh` gate setup at startup.
- Service modules use abbreviated prefixes such as `ABBREVinit` and `ABBREVstop`. Disable a service module through its source line in `init.zsh`.

## Verify

- Run `zsh -n` on changed Zsh files and `zsh -ic exit` through the installed entry point.
- For plugin changes, run the [README setup and smoke check](../../../README.md#zsh). For keybinding changes, check the affected keys in an interactive shell with the plugin loader present and absent.
- For startup changes, compare repeated `time zsh -ic exit` runs with the baseline. Target less than 5% regression.
