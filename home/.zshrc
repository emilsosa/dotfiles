# Keybindings
bindkey "^O" autosuggest-accept

export ZVM_VI_ESCAPE_BINDKEY=jk
export ZSH_CURSOR_STYLE_ENABLED=false
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8,bold,underline"
export POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_last
export LANG=en_US.UTF-8
export EDITOR=nvim

# Load Antigen
source ~/.antigen/antigen.zsh
# Load Antigen configurations
antigen init ~/.antigenrc

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source ~/.zshrc_hooks
if [ -f ~/.environment ]; then
	source ~/.environment
fi

# Alises
alias cls='printf "\033c"'
unalias ff fcd 2>/dev/null
# pick a file, open its folder in Finder
ff() { local f; f=$(fzf) && open "${f:h}" }
# pick a dir, cd into it (Esc = stay put)
fcd() { local d; d=$(fd --type d --hidden --exclude .git | fzf) && cd "$d" }
alias n='nvim'
alias ne='NVIM_APPNAME=nvim.emilsosa nvim'

# Setup plugins
eval "$(zoxide init zsh)"

# fzf: fd for listing (respects .gitignore), bat for preview, popup when inside tmux
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 60% --tmux 80%,70% --layout reverse --border --info inline-right --bind ctrl-/:toggle-preview'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --decorations=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'tree -C -L 2 {} | head -100'"

# zsh-vi-mode rebinds keys at first prompt; load fzf after it so Ctrl-R / Tab stick
if (( $+functions[zvm_init] )); then
  zvm_after_init_commands+=('eval "$(fzf --zsh)"')
else
  eval "$(fzf --zsh)"
fi

# fd-backed sources for **<Tab> completion
_fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1" }
_fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1" }

gcof() {
  local branch
  branch=$(git branch -a --format='%(refname:short)' \
    | fzf --preview 'git log --oneline --graph --decorate {}') || return
  git checkout "${branch#origin/}"
}

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
export PATH="$HOME/.local/bin:$PATH"

# AsyncAPI CLI Autocomplete

ASYNCAPI_AC_ZSH_SETUP_PATH=$HOME/Library/Caches/@asyncapi/cli/autocomplete/zsh_setup && test -f $ASYNCAPI_AC_ZSH_SETUP_PATH && source $ASYNCAPI_AC_ZSH_SETUP_PATH; # asyncapi autocomplete setup



# Show IP addresses for all active interfaces as a table
myips() {
  printf "%-12s %-6s %s\n" "INTERFACE" "PROTO" "ADDRESS"
  printf "%-12s %-6s %s\n" "------------" "------" "-------------------------"
  for iface in $(ifconfig -l); do
    ifconfig "$iface" 2>/dev/null | awk -v i="$iface" '
      /status: active/ { active=1 }
      /^[ \t]*inet / { v4[++n4]=$2 }
      /^[ \t]*inet6 / {
        split($2, a, "%"); addr=a[1]
        if (addr !~ /^fe80/) v6[++n6]=addr
      }
      END {
        if (active || n4 || n6) {
          for (k=1; k<=n4; k++) printf "%-12s %-6s %s\n", i, "IPv4", v4[k]
          for (k=1; k<=n6; k++) printf "%-12s %-6s %s\n", i, "IPv6", v6[k]
        }
      }'
  done
}

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# aws-vault
export AWS_VAULT_BACKEND=keychain
export AWS_VAULT_KEYCHAIN_NAME=login
eval "$(direnv hook zsh)"
eval "$(mise activate zsh)"
