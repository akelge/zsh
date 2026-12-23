#######################################################################################
# Completion setup
#
# Cache compinit output in ${ZDOTDIR:-$HOME}/.zcompdump. If the dump is missing
# or older than 24 hours, run a full audit and refresh its mtime; otherwise skip
# the audit with -C for faster startup.
#######################################################################################

zmodload zsh/stat zsh/datetime

typeset -g ZCOMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"

autoload -Uz compinit bashcompinit

if [[ ! -f $ZCOMPDUMP ]] || (( $(zstat +mtime "$ZCOMPDUMP") < EPOCHSECONDS - 86400 )); then
    # Full security audit; rewrites the dump only if completions changed.
    compinit -d "$ZCOMPDUMP"

    # Ensure compinit does not rerun the audit on every shell for the next 24h.
    command touch -c -- "$ZCOMPDUMP"

    # Compile the dump in the background without blocking startup.
    zcompile "$ZCOMPDUMP" &!
else
    # Trust the recent dump and skip the security audit.
    compinit -C -d "$ZCOMPDUMP"
fi

# Bash-style completion support (used by terragrunt's `complete` registration).
bashcompinit

#######################################################################################
# Completion styles
#######################################################################################

# Allow approximate matching (typo correction)
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric

# Menu selection for kill command (PID completion)
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:kill:*' force-list always

# Prevent 'cd' from selecting parent or current directory
zstyle ':completion:*:cd:*' ignore-parents parent pwd
