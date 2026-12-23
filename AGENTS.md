# AGENTS.md

Instructions for AI coding agents working in this repository.

## Overview

This is the user's long-lived personal zsh configuration for macOS and Linux.

- `zshrc` is the interactive entry point and loader.
- `zsh.d/` contains shared numbered modules, platform directories (`Darwin/`, `Linux/`), completions, prompt definitions, functions, and plugin integration.
- `zsh.d/zshfunctions/` contains autoloaded custom functions and the vendored `async` library.
- `starship/` and `oh-my-posh/` contain ready-to-use reference prompt configs.

## Working style

- Work incrementally: propose changes clearly and wait for approval before applying each item.
- Keep changes minimal and consistent with the existing zsh style.
- Preserve existing aliases, functions, flags, and environment defaults; the user relies on them.
- Do not remove files just because they are not referenced by the default startup path. The `starship/`, `oh-my-posh/`, and `zsh.d/prompts/` configs are intentional examples/ready-to-use setups.
- Keep `zsh-z` as the fallback when `zoxide` is not installed unless the user explicitly decides otherwise.

## Shell code conventions

- Use proper zsh idioms: `emulate -L zsh` in functions, `local` variables inside functions, quoted paths/expansions, zsh parameter expansions, arrays, and glob qualifiers instead of unnecessary external commands.
- Quote command substitutions and paths passed to external commands.
- Guard optional tools with `command -v` or `$commands[...]`.
- Use `${VAR:-default}` for overridable environment variables.
- Keep `HISTSIZE` and other user-selected shell settings untouched unless explicitly requested.
- Do not rewrite `zsh.d/zshfunctions/async`; it is the vendored `zsh-async` worker library.
- Keep prompt selection out of `30-prompt.zsh`; platform/local config chooses the prompt (`mypure` via Ansible-managed `99-local.zsh` on servers, Starship in `~/.zshrc` on macOS).
- Completion rule: system-provided completions take priority; repo `zsh.d/completions/` is fallback only. Preserve `fpath` ordering and deduplication.
- Loading order matters: platform files load before shared files so macOS Homebrew `fpath`/PATH setup is active before `20-complete.zsh` runs `compinit`.
- Keep optional plugin setup conditional on availability and avoid startup noise when tools are missing.

## Testing

- Run `zsh -n` on every modified shell file before finishing.
- Test standalone functions with `zsh -f` and mocked commands where practical.
- Avoid running the full interactive config in tests if it may alter the user's live shell; use isolated `HOME`/`ZDOTDIR`/`PATH` where needed.
- Check `git diff` and `git status` before committing.

## Git and deployment

- Keep history linear: rebase/replay local work onto `origin/master`; avoid creating merge commits.
- Never rewrite commits that are already pushed to `origin`.
- When asked to commit, create a clear commit and push it to `origin`.
- On this machine, the deployed copy lives in `/etc/zsh` (with its own `origin`) and `zshrc` is copied to `/etc/zshrc`. To apply changes, update `/etc/zsh` from its configured remote using fast-forward only, keep its submodule checkout matching, and copy `zshrc` to `/etc/zshrc`.
- Do not bypass remote-tracking refs when deploying; keep `/etc/zsh` clean and in sync with `origin/master`.
