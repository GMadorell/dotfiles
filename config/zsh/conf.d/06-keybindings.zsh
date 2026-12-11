#!/bin/zsh
# Keybindings and options for ZLE plugins

bindkey -v

# zsh-vi-mode (https://github.com/jeffreytse/zsh-vi-mode)
# Esc -> normal mode, motions/text objects/surround inline, `vv` -> edit line in $EDITOR.
# Initialize on source so custom bindings can target the final keymaps.
# Manages KEYTIMEOUT itself (ZVM_KEYTIMEOUT / ZVM_ESCAPE_KEYTIMEOUT).
ZVM_INIT_MODE=sourcing
ZVM_CURSOR_STYLE_ENABLED=false               # same cursor in every mode; starship prompt symbol shows the mode
ZVM_VI_HIGHLIGHT_BACKGROUND='#44475a'        # dracula selection
ZVM_VI_HIGHLIGHT_FOREGROUND='#f8f8f2'        # dracula foreground
if [[ $OSTYPE == darwin* ]]; then
  ZVM_SYSTEM_CLIPBOARD_ENABLED=true          # y/d/p go through the macOS clipboard
  ZVM_CLIPBOARD_COPY_CMD=pbcopy
  ZVM_CLIPBOARD_PASTE_CMD=pbpaste
  ZVM_OPEN_CMD=open
fi
# ZVM_MODE_* constants only exist once the plugin is sourced, so set them from its config hook
zvm_config() {
  ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT        # every new prompt starts in insert mode
}
# Autosuggest styling
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=240'
