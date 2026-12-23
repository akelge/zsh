# zsh

Personal cross-platform zsh configuration for macOS and Linux.

## Layout

- `zshrc` — main loader. Detects the config base (`/etc/zsh`, `/etc`, or `~/.zsh`), sets up `PATH`/`fpath`, and sources the numbered config files.
- `zsh.d/` — shared configuration, loaded in filename order.
- `zsh.d/Darwin/` and `zsh.d/Linux/` — platform-specific configuration, loaded before the shared files.
- `zsh.d/completions/` — fallback completion definitions.
- `zsh.d/zshfunctions/` — autoloaded shell functions (`awsprofile`, `bak`, `cdb`, `delkey`, `fu`, `kk`, `myip`, `status`, `x509`) plus the bundled `async` library.
- `zsh.d/prompts/` — prompt definitions, including `mypure`.
- `zsh.d/plugins/zsh-z/` — `zsh-z` git submodule, used as the `zoxide` fallback.
- `starship/` and `oh-my-posh/` — ready-to-use reference prompt configs.
- `zsh.d/README-local.txt` — notes about local overrides.

## Loading order

1. `zshrc` sets up the base paths and deduplicates `fpath`.
2. Platform files load first (`zsh.d/Darwin/` or `zsh.d/Linux/`) so early bootstrap such as Homebrew's shell environment is active before completion initialization.
3. Shared files load next in numeric order:
   - `00-options.zsh` — shell options
   - `10-environment.zsh` — history, editor, `LESS`, and colour environment
   - `20-bindkeys.zsh` — key bindings
   - `20-complete.zsh` — `compinit` cache, completions, and completion styles
   - `20-termcolors.zsh` — 256-colour prompt helpers (`FX`, `FG`, `BG`)
   - `30-aliases.zsh` — aliases and global aliases
   - `30-prompt.zsh` — prompt framework setup and styles only
   - `50-functions.zsh` — module loading, function autoloading, and async git fetch hook
   - `90-plugins.zsh` — optional tool/plugin integrations
4. Optional local files such as `zsh.d/99-local.zsh` or `zsh.d/<Kernel>/99-local.zsh` load last if present. They are not tracked and are not created automatically.

## Features

### Completions

- `fpath` keeps user functions first, prefers system/Homebrew completions, and appends the repo's `zsh.d/completions/` as a fallback.
- `compinit` caches its dump in `${ZDOTDIR:-$HOME}/.zcompdump` for 24 hours, uses `compinit -C` for the fast path, refreshes the dump's mtime, and compiles it in the background with `zcompile`.
- `bashcompinit` is enabled for bash-style completions such as Terragrunt's.

### Environment

- `EDITOR` and `VISUAL` default to `vim`; `PYTHONSTARTUP` points to `~/.pythonrc.py`.
- `LESS` uses coloured termcap definitions and `LESSCHARSET=utf-8`.
- `LESSOPEN` is enabled with `lesspipe` or `lesspipe.sh` when one is available.
- `PATH` keeps standard system locations first and preserves inherited extra paths without duplicates.

### Prompts

Prompt *selection* is deliberately left to local configuration; `30-prompt.zsh` only sets up the prompt framework and `mypure`.

- **Servers:** select `mypure` with `prompt mypure` in the Ansible-managed `99-local.zsh`.
- **macOS workstation:** Starship is initialized from `~/.zshrc`.
- **Ready-to-use configs:** copy or reference as needed:
  - `starship/mine.toml`
  - `starship/pureplus.toml`
  - `oh-my-posh/mypure.omp.yaml`
  - `oh-my-posh/realpure.omp.yaml`

### Functions

| Function | Purpose |
| --- | --- |
| `awsprofile [profile] [region]` | Switch or clear `AWS_PROFILE`/region using `~/.aws/config` (or `AWS_CONFIG_FILE`). Supports aliases `ire1`, `fra1`, `ohio1`. |
| `bak [-hnrpvma] [dir]` | Delete backup files (`*~`, optional `.pyc`/Vim swap files). `-n` dry run, `-r` recursive, `-v` list. |
| `cdb <path>` | `cd` to a directory, or to a file's parent directory. |
| `delkey [user@]host` | Remove a host from `known_hosts` via `ssh-keygen -R`. |
| `fu` | Re-run the previous command through `sudo`, preserving arguments and quoting. |
| `kk` | Merge `~/.kube/configs/*` into `~/.kube/config` atomically using `kubectl konfig merge`. |
| `myip [-4|-6]` | Print the public IPv4/IPv6 address using OpenDNS. |
| `status` | Show kernel, CPU, library path, Homebrew, iTerm2, tool, and prompt status. |
| `x509 <certfile>` / `x509 -r host:port` | Inspect a local certificate or a remote TLS endpoint. |

`zsh.d/zshfunctions/async` is the bundled `zsh-async` worker library used by the background git fetch hook in `50-functions.zsh`.

### Plugins and integrations

Configured in `zsh.d/90-plugins.zsh` and enabled only when the tool is available:

| Tool | Behaviour |
| --- | --- |
| Homebrew | `brew shellenv` on macOS before completion setup. |
| zoxide / zsh-z | `zoxide init zsh` when zoxide is installed; otherwise falls back to the vendored `zsh-z` submodule. |
| pyenv | Initializes pyenv and, when available, pyenv-virtualenv. |
| thefuck | Loads its alias if installed. |
| kubectl / krew | Adds `${KREW_ROOT:-~/.krew}/bin` to `PATH` when that directory exists. |
| Terraform | Defines `tf` alias and `TF_PLUGIN_CACHE_DIR` when `terraform` is installed. |
| Terragrunt | Defines `tg` alias, shared cache settings, `tg-clean`, and completion when `terragrunt` is installed. |
| iTerm2 | Sources `~/.iterm2_shell_integration.zsh` when present and enables tmux integration. |

#### Terraform / Terragrunt defaults

All values can be overridden by setting the environment variable before the config loads:

```sh
TF_PLUGIN_CACHE_DIR="${TF_PLUGIN_CACHE_DIR:-$HOME/.terraform.d/plugin-cache}"

TG_PROVIDER_CACHE="${TG_PROVIDER_CACHE:-1}"
TG_PROVIDER_CACHE_DIR="${TG_PROVIDER_CACHE_DIR:-$CACHE_BASE/terragrunt/providers}"
TG_DOWNLOAD_DIR="${TG_DOWNLOAD_DIR:-$CACHE_BASE/terragrunt/downloads}"
TG_TF_FORWARD_STDOUT="${TG_TF_FORWARD_STDOUT:-true}"
TG_LOG_LEVEL="${TG_LOG_LEVEL:-warn}"
TG_NO_TIPS="${TG_NO_TIPS:-true}"
```

`CACHE_BASE` is `~/Library/Caches` on macOS and `${XDG_CACHE_HOME:-~/.cache}` on Linux. Cache directories are created if missing.

`tg-clean [root]` removes `.terragrunt-cache` directories below `root` (default: `~/Src/liquid`).

## Installation

Clone with submodules so the `zsh-z` fallback is present.

System-wide:

```sh
sudo git clone --recurse-submodules <url> /etc/zsh
sudo cp /etc/zsh/zshrc /etc/zshrc
```

On macOS, OS updates may restore `/etc/zshrc`; copy it again after updates.

Per-user installation (without the system-wide copy):

```sh
git clone --recurse-submodules <url> ~/.zsh
cp ~/.zsh/zshrc ~/.zshrc
```

To update an existing checkout and its submodules:

```sh
git pull --ff-only
git submodule update --init --recursive
```

## Local customizations

Create `zsh.d/99-local.zsh` (or `zsh.d/$(uname -s)/99-local.zsh`) for machine-specific environment variables, aliases, or prompt selection. Also edit or override anything in a local `~/.zshrc` on macOS.
