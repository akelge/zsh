# 1. Setup paths and load required native speed modules
local ZCOMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"
zmodload zsh/stat
zmodload zsh/datetime # Required for EPOCHSECONDS to work in the math check below

# 2. Load completion systems
autoload -Uz compinit bashcompinit

# 3. Cache invalidation logic (runs once every 24 hours)
if [[ ! -f "$ZCOMPDUMP" ]] || (( $(zstat +mtime "$ZCOMPDUMP") < EPOCHSECONDS - 86400 )); then
  # Secure initialization (Full audit)
  compinit -d "$ZCOMPDUMP"
  
  # Fast, native 'touch' equivalent without spawning an external process
  # This uses Zsh's built-in multios/redirection to update the mtime
  (: >> "$ZCOMPDUMP") 2>/dev/null

  # Truly compile in the background (&!) so it doesn't block startup
  zcompile "$ZCOMPDUMP" &!
else
  # Fast Path: Skip security audit (-C) 
  compinit -C -d "$ZCOMPDUMP"
fi

# Load bash completion compatibility
bashcompinit

# ---------------------------------------------------------------------
# 4. Completion Styles (Zstyle)
# ---------------------------------------------------------------------

# Allow approximate matching (typo correction)
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric

# Menu selection for kill command (PID completion)
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:kill:*' force-list always

# Prevent 'cd' from selecting parent or current directory
zstyle ':completion:*:cd:*' ignore-parents parent pwd
