# pyenv
if command -v pyenv > /dev/null 2>&1; then
    export PYENV_ROOT="$HOME/.pyenv"
    # eval "$(pyenv init --path)"
    eval "$(pyenv init -)"
    if pyenv commands 2>/dev/null | grep -q '^virtualenv-init$'; then
        eval "$(pyenv virtualenv-init -)"
    fi
fi

# thefuck
if command -v thefuck > /dev/null 2>&1; then
    eval "$(thefuck --alias)"
fi

# z
# [ -f "$LIBRARY/plugins/zsh-z/zsh-z.plugin.zsh" ] && source "$LIBRARY/plugins/zsh-z/zsh-z.plugin.zsh"
if command -v zoxide > /dev/null 2>&1; then  ## zoxide is installed
    eval "$(zoxide init zsh)"
elif [[ -f $LIBRARY/plugins/zsh-z/zsh-z.plugin.zsh ]]; then  ## zsh-z is installed
    source "$LIBRARY/plugins/zsh-z/zsh-z.plugin.zsh"
else
    print -u2 -- "No zoxide or zsh-z found, z command disabled"
fi

# kubectl/krew
local krew_bin="${KREW_ROOT:-$HOME/.krew}/bin"
if [[ -d $krew_bin ]]; then
    path=("$krew_bin" $path)
fi
typeset -U path

# Setup iTerm shell integration
if [[ -r $HOME/.iterm2_shell_integration.zsh ]]; then
    source "$HOME/.iterm2_shell_integration.zsh"
    export ITERM_ENABLE_SHELL_INTEGRATION_WITH_TMUX=YES
fi

# terraform / terragrunt
if command -v terraform > /dev/null 2>&1; then
    alias tf=terraform
    export TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"
    [[ -d $TF_PLUGIN_CACHE_DIR ]] || mkdir -p -- "$TF_PLUGIN_CACHE_DIR"
fi

if command -v terragrunt > /dev/null 2>&1; then
    alias tg=terragrunt
    if [[ $OSTYPE == darwin* ]]; then
        local cache_base="$HOME/Library/Caches"
    else
        local cache_base="${XDG_CACHE_HOME:-$HOME/.cache}"
    fi
    export TG_PROVIDER_CACHE="${TG_PROVIDER_CACHE:-1}"
    export TG_PROVIDER_CACHE_DIR="${TG_PROVIDER_CACHE_DIR:-$cache_base/terragrunt/providers}"
    export TG_DOWNLOAD_DIR="${TG_DOWNLOAD_DIR:-$cache_base/terragrunt/downloads}"
    export TG_TF_FORWARD_STDOUT="${TG_TF_FORWARD_STDOUT:-true}"
    export TG_LOG_LEVEL="${TG_LOG_LEVEL:-warn}"
    export TG_NO_TIPS="${TG_NO_TIPS:-true}"
    [[ -d $TG_PROVIDER_CACHE_DIR ]] || mkdir -p -- "$TG_PROVIDER_CACHE_DIR"
    [[ -d $TG_DOWNLOAD_DIR ]] || mkdir -p -- "$TG_DOWNLOAD_DIR"

    tg-clean() {
        emulate -L zsh
        local root="${1:-$HOME/Src/liquid}"
        if [[ ! -d $root ]]; then
            print -u2 -- "tg-clean: $root is not a directory"
            return 1
        fi
        find "$root" -type d -name .terragrunt-cache -prune -exec rm -rf -- {} +
    }

    if (( $+functions[complete] )); then
        complete -o nospace -C "$(command -v terragrunt)" terragrunt
    fi
fi
