#!/bin/zsh
# Verify that init stops executing after the final startup module.

config_dir=${0:A:h:h}
fixture=$(mktemp -d) || exit 1
trap 'rm -rf -- "$fixture"' EXIT

export HOME="$fixture/home"
export ZSH="$fixture/oh-my-zsh"
export ZSH_CONFIG="$fixture/config"
mkdir -p "$HOME" "$ZSH" "$ZSH_CONFIG/modules" || exit 1
ln -s "$config_dir/init.zsh" "$ZSH_CONFIG/init.zsh" || exit 1
: > "$ZSH/oh-my-zsh.sh"
print -r -- 'startup_finalized=1' > "$ZSH_CONFIG/modules/shell-final.zsh"

startup_finalized=0
late_startup_command=''
setopt DEBUG_BEFORE_CMD
TRAPDEBUG() {
  if (( startup_finalized )) && [[ ${funcfiletrace[1]} == "$ZSH_CONFIG/init.zsh":* ]]; then
    late_startup_command=${funcfiletrace[1]##*:}
  fi
  return 0
}

source "$ZSH_CONFIG/init.zsh" || exit 1
if (( ! startup_finalized )); then
  print -ru2 -- 'Zsh startup did not reach shell-final.zsh.'
  exit 1
fi
if [[ -n $late_startup_command ]]; then
  print -ru2 -- "init.zsh:$late_startup_command ran after shell-final.zsh."
  exit 1
fi
