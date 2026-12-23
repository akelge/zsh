#######################################################################################
# Optimized Functions & Modules
#######################################################################################

zmodload -F zsh/stat b:zstat
zmodload zsh/datetime

# 1. Prepare modules and autoload custom functions
autoload -Uz add-zsh-hook
autoload -U $LIBRARY/zshfunctions/*(.:t)

# 2. Callback: refresh prompt when a background fetch finishes
git_callback() {
    zle reset-prompt
}

# 3. Initialize the async worker on first use
init_vcs_worker() {
    if ! (( $+functions[async_start_worker] )); then
        async
    fi

    async_init 2>/dev/null
    async_start_worker vcs_info -u -n
    async_register_callback vcs_info git_callback
}

# 4. Check whether the current repo has not been fetched recently
should_fetch() {
    local fetch_head
    fetch_head=$(command git rev-parse --git-path FETCH_HEAD 2>/dev/null) || return 0
    [[ -f $fetch_head ]] || return 0

    local -a last_mod
    zstat -A last_mod +mtime "$fetch_head" 2>/dev/null || return 0

    local diff=$(( EPOCHSECONDS - last_mod[1] ))
    local threshold=$(( ${FETCH_INTERVAL_MIN:-5} * 60 ))
    (( diff > threshold ))
}

# 5. Run a throttled background fetch for the current repository
check_git_status_async() {
    command git rev-parse --is-inside-work-tree > /dev/null 2>&1 || return 0
    should_fetch || return 0

    local -a job=(git -C "$PWD" fetch --quiet)
    if ! async_job vcs_info "${job[@]}" 2>/dev/null; then
        init_vcs_worker
        async_job vcs_info "${job[@]}"
    fi
}

# 6. Hook
add-zsh-hook chpwd check_git_status_async
