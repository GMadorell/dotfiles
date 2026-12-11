#!/bin/zsh
# Final setup: SDKs, prompt, plugins, and keybindings

# Disable login message
touch ~/.hushlogin

# sdkman - Software Development Kit Manager
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# bun - JavaScript runtime
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# starship prompt - must init after oh-my-zsh so nothing clobbers PROMPT
command -v starship &>/dev/null && eval "$(starship init zsh)"

# Highlighting must wrap the widgets registered by earlier modules.
_zsh_plugin_loader="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins.zsh"
[[ -r $_zsh_plugin_loader ]] && source "$_zsh_plugin_loader"
unset _zsh_plugin_loader

# Override the history binding after the vi plugin initializes its keymaps.
bindkey -M viins '^R' hstr_no_tiocsti
