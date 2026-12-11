# Zsh Configuration

```text
config/zsh/
├── init.zsh                # Startup entry point
├── conf.d/                 # Numbered shell settings
├── modules/                # Shell features
│   ├── languages/           # Language setup
│   ├── services/            # Service commands
│   ├── utils/               # Utility functions
│   └── shell-final.zsh      # Final startup phase
├── plugins.txt             # Antidote pins
├── install-plugins.zsh     # Generate the local plugin loader
└── tests/                  # Startup checks
```

- [`init.zsh`](init.zsh) defines load order. Add modules above the final handoff to [`shell-final.zsh`](modules/shell-final.zsh).
- Keep Git aliases and functions in [`modules/git.zsh`](modules/git.zsh).

## Plugins

- Keep Oh My Zsh for shared shell initialization. Pin external plugins by commit in [`plugins.txt`](plugins.txt).
- Follow [README setup](../../README.md#zsh) to regenerate the loader. Keep plugin downloads out of startup.
- Register widgets in their owning modules. In `shell-final.zsh`, initialize the prompt, load the plugins, then bind keys that plugins reset. Syntax highlighting loads last among plugins.
- Keep shared keybindings usable without plugins or Homebrew. Guard platform-specific commands.

After editing startup order, run `zsh config/zsh/tests/startup-order.zsh` from the repo root.
