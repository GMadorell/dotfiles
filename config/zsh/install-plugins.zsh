#!/bin/zsh
# Install pinned Antidote plugins and generate the local startup script.

plugin_config=${0:A:h}/plugins.txt
plugin_dir=${XDG_DATA_HOME:-$HOME/.local/share}/zsh
antidote_version=v2.4.0
antidote_dir=$plugin_dir/antidote-$antidote_version
export ANTIDOTE_HOME=$plugin_dir/antidote-plugins

mkdir -p -- "$plugin_dir" || exit 1
if [[ ! -r $antidote_dir/antidote.zsh ]]; then
  git clone --depth=1 --branch "$antidote_version" \
    https://github.com/mattmc3/antidote.git "$antidote_dir" || exit 1
fi
source "$antidote_dir/antidote.zsh" || exit 1

loader_tmp=$(mktemp "$plugin_dir/plugins.zsh.XXXXXXXX") || exit 1
trap 'rm -f -- "$loader_tmp"' EXIT

# Publish only a complete loader so startup can keep using the previous one.
antidote bundle < "$plugin_config" > "$loader_tmp" || exit 1
zsh -n "$loader_tmp" || exit 1
mv -f -- "$loader_tmp" "$plugin_dir/plugins.zsh"
