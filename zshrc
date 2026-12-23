# /etc/zshrc: system-wide .zshrc file for zsh(1).
#
# This file is sourced only for interactive shells. It
# should contain commands to set up aliases, functions,
# options, key bindings, etc.
#
# Global Order: zshenv, zprofile, zshrc, zlogin
#
#

# Load zprof if we need to profile startup time
# at the bottom of ~/.zshrc add `zprof >! zsh_profile` to save
# profiling data at startup
# zmodload zsh/zprof

# Default PATH: keep standard locations first, then preserve inherited/extra paths.
path=(
    /usr/local/bin /usr/bin /bin
    /usr/local/sbin /usr/sbin /sbin
    "$HOME/bin"
    $path
)
typeset -U path

# Determine zsh conf file position.
local BASE="/etc"

# On Debian/Ubuntu is /etc/zsh, on other should be /etc
[ -d /etc/zsh ] && BASE="/etc/zsh"

# If there is a .zsh directory into user's home, use that one instead (local install)
[ -d ~/.zsh ] && BASE=~/.zsh


local LIBRARY=${BASE}/zsh.d
local KERNLIB=${LIBRARY}/$(uname -s)

# Remove duplicate entries (e.g. inherited FPATH / repeated brew shellenv)
typeset -U fpath

# Platform directory is sourced before generic files so its early bootstrap
# (e.g. brew shellenv/FPATH on macOS) is active before 20-complete runs compinit.
for lib in "$KERNLIB" "$LIBRARY"; do
  # Repo functions take priority; repo completions are fallback only,
  # so system/Homebrew completions earlier in fpath win when available.
  [ -d "$lib/zshfunctions" ] && fpath=("$lib/zshfunctions" $fpath)
  [ -d "$lib/completions" ] && fpath+=("$lib/completions")

  for zshFile in "$lib"/[0-9]*.zsh(N); do
    # echo "$zshFile"
    source "$zshFile"
  done
done

