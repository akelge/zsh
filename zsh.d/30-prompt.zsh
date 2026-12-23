fpath+=("${0:A:h}/prompts" "${0:A:h}/prompts/mypure")

autoload -Uz promptinit
promptinit

zstyle ':prompt:pure:user' color white
zstyle ':prompt:pure:host' color white
zstyle ':prompt:pure:prompt:success' color yellow

PURE_CMD_MAX_EXEC_TIME=30

# Prompt selection is intentionally left to local configuration:
# - servers: `prompt mypure` in 99-local.zsh (managed by Ansible)
# - macOS:   Starship initialized in ~/.zshrc

#  vim: set ts=4 sw=4 tw=0 ft=zsh :
