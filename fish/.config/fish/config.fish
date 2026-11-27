set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx EDITOR 'code --wait'
set -gx PONYTAIL_DEFAULT_MODE lite
set -gx SSH_AUTH_SOCK $HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh
set -gx LOKI_ADDR http://ser8:3100
set -gx GCX_TELEMETRY disabled
set -gx ZSTACK_XRAY 1
set -gx T3CODE_TELEMETRY_ENABLED false
set -gx AWS_DEFAULT_REGION us-west-1
set -gx COMPOSE_BAKE true
set -gx ZELLIJ_CONFIG_DIR $XDG_CONFIG_HOME/zellij
set -gx FNOX_AGE_KEY_FILE $HOME/.ssh/id_ed25519
set -gx PNPM_HOME $HOME/Library/pnpm
set -gx PYENV_ROOT $HOME/.pyenv

fish_add_path --path --move /opt/homebrew/opt/openjdk@21/bin $HOME/Code/OSS/everything.fzf \
    $HOME/.amp/bin $HOME/bin $HOME/Go/bin $PNPM_HOME/bin $PYENV_ROOT/bin \
    "$HOME/Library/Application Support/mbx/bin" $HOME/.bun/bin $HOME/.bin \
    /usr/local/bin $HOME/.local/bin /opt/homebrew/opt/openssh/bin \
    $HOME/.local/share/mise/shims $HOME/.cargo/bin
fish_add_path --path --append /Applications/Obsidian.app/Contents/MacOS $HOME/.lmstudio/bin

if test -r ~/.orbstack/shell/init2.fish
    source ~/.orbstack/shell/init2.fish
end

# Preserve inherited credentials when the corresponding Keychain entry is unavailable.
if command -q security
    for name in GITHUB_MCP_TOKEN GITHUB_TOKEN FORGEJO_TOKEN KOMODO_CLI_KEY KOMODO_CLI_SECRET
        set -l service $name
        switch $name
            case GITHUB_MCP_TOKEN
                set service Github-PAC-OpenCode
            case GITHUB_TOKEN
                set service GITHUB_TOKEN_CLASSIC
        end
        set -l value (security find-generic-password -s $service -w 2>/dev/null)
        and test -n "$value"
        and set -gx $name "$value"
    end
end
if set -q GITHUB_MCP_TOKEN
    set -gx GITHUB_PERSONAL_ACCESS_TOKEN "$GITHUB_MCP_TOKEN"
end

status is-interactive; or return 0

if command -q pyenv
    if command -q gtimeout
        set -l init (gtimeout 5s pyenv init - fish | string collect)
        switch $pipestatus[1]
            case 0
                printf '%s\n' "$init" | source
            case 124
                echo 'pyenv init timed out after 5 seconds; skipping shell integration' >&2
        end
    else
        pyenv init - fish | source
    end
end

command -q mise; and mise activate fish | source
command -q fnox; and fnox activate fish | source
command -q starship; and starship init fish | source
if command -q zoxide
    zoxide init --cmd cd fish | source
    alias z cd
    alias zi cdi
end

set -gx FZF_DEFAULT_COMMAND 'fd --type f --strip-cwd-prefix --hidden --follow --exclude .git --exclude node_modules'
set -gx FZF_DEFAULT_OPTS '--height ~90% --layout=reverse --inline-info --border'
set -gx FZF_CTRL_T_OPTS "--height ~90% --style full --walker-skip .git,node_modules,target,.venv
    --preview 'bat -n --color=always {}' --border --padding 1,1
    --border-label ' fzf ' --input-label ' Input ' --header-label ' File Type '
    --bind 'ctrl-/:change-preview-window(down|hidden|)'
    --bind 'focus:transform-preview-label:printf \" Previewing [%s] \" {}'
    --bind 'focus:+transform-header:file --brief {}'"
set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always --group-directories-first --icons {} | head -200'"
command -q fzf; and fzf --fish | source
command -q direnv; and direnv hook fish | source
command -q atuin; and atuin init fish | source
bind ctrl-space accept-autosuggestion

set -gx CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense'
command -q vivid; and set -gx LS_COLORS (vivid generate catppuccin-mocha)
command -q carapace; and carapace _carapace fish | source
command -q uv; and uv generate-shell-completion fish | source
command -q herdr; and herdr completion fish | source
command -q rex; and rex completion fish | source
command -q thefuck; and TF_SHELL=fish thefuck --alias | source

alias python python3
alias clear 'command clear -x'
alias cat 'bat -pp'
function claude-cm --wraps claude
    env -u SP CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=1 claude --settings '{"enabledPlugins":{"plannotator@plannotator":false}}' $argv
end
alias claude-adv 'env DO_NOT_TRACK=0 claude'
alias agentvm 'limactl shell agent-dev'
alias agentvm-stop 'limactl stop agent-dev'
alias agentvm-restart 'limactl restart agent-dev'

# eza aliases (parity with zsh)
function ls
    eza --color=always --group-directories-first --icons=always $argv
end

function ll
    eza -la --icons=always --octal-permissions --group-directories-first $argv
end

function l
    eza -bGF --header --git --color=always --group-directories-first --icons=always $argv
end

function llm
    eza -lbGd --header --git --sort=modified --color=always --group-directories-first --icons=always $argv
end

function la
    eza --long --all --group --group-directories-first $argv
end

function lx
    eza -lbhHigUmuSa@ --time-style=long-iso --git --color-scale --color=always --group-directories-first --icons=always $argv
end

function lS
    eza -1 --color=always --group-directories-first --icons=always $argv
end

function lt
    eza --tree --level=2 --color=always --group-directories-first --icons=always $argv
end

function l.
    eza -a | grep -E '^\.'
end

function fish_greeting
    fastfetch -c examples/10.jsonc
end
