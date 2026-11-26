# ~/.zshrc

# --- Environnement ------------------------------------------------------------
export EDITOR=nano
export LANG=fr_FR.UTF-8
export ZSH="$HOME/.oh-my-zsh"

# Homebrew 
export HOMEBREW_PREFIX=/home/linuxbrew/.linuxbrew
export HOMEBREW_CELLAR="$HOMEBREW_PREFIX/Cellar"
export HOMEBREW_REPOSITORY="$HOMEBREW_PREFIX/Homebrew"
export HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1 HOMEBREW_NO_AUTO_UPDATE=1
export INFOPATH="$HOMEBREW_PREFIX/share/info:${INFOPATH:-}"
[ -z "${MANPATH-}" ] || export MANPATH=":${MANPATH#:}"
[ -z "${XDG_DATA_DIRS-}" ] || export XDG_DATA_DIRS="$HOMEBREW_PREFIX/share:$XDG_DATA_DIRS"

# auto-notify, you-should-use
export AUTO_NOTIFY_TITLE="%command"
export AUTO_NOTIFY_BODY="\rTime : %elapsed seconds\rExit code : %exit_code"
export YSU_MESSAGE_FORMAT=$'\e[1m%alias_type found for \e[31m%command\e[0m\e[1m : \e[32m%alias\e[0m'

# --- PATH ---------------------------------------------------------------------
typeset -U path   # sans doublons ; ~/.cargo/bin vient de ~/.zshenv
path=("$HOME/.local/bin" "$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" $path)

# mise : Java (+ JAVA_HOME), Gradle, Maven, Node — avant OMZ pour que les plugins trouvent node
command -v mise >/dev/null && eval "$(mise activate zsh)"

# --- Oh-My-Zsh ----------------------------------------------------------------
COMPLETION_WAITING_DOTS=true
HYPHEN_INSENSITIVE=true
HIST_STAMPS=dd/mm/yyyy
ZSH_DISABLE_COMPFIX=true             # pas de compaudit
zstyle ':omz:update' mode disabled   # mises à jour via upd-extra

# Complétions en plus : à déclarer avant compinit, donc avant OMZ
fpath+=("$ZSH/custom/plugins/zsh-completions/src" "$HOMEBREW_PREFIX/share/zsh/site-functions")

# fzf-tab tôt ; syntax-highlighting puis history-substring-search en dernier
plugins=(
  git sudo fzf-tab command-not-found auto-notify npm pip you-should-use
  zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search
)
source "$ZSH/oh-my-zsh.sh"

# --- Options, complétion, raccourcis ------------------------------------------
setopt hist_ignore_all_dups          # le reste de l'historique est réglé par OMZ
SAVEHIST=50000
AUTO_NOTIFY_IGNORE+=("npm run")      # après OMZ, sinon la liste par défaut est perdue

zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':completion:*:*:docker:*' option-stacking yes
zstyle ':completion:*:*:docker-*:*' option-stacking yes
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

bindkey '^[[1;5A' history-substring-search-up     # Ctrl+↑
bindkey '^[[1;5B' history-substring-search-down   # Ctrl+↓
# fzf : Ctrl+R historique, Ctrl+T fichier, Alt+C dossier (seulement dans un vrai terminal)
[[ -t 0 && -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# --- Alias --------------------------------------------------------------------
alias cls=clear
alias reload='exec zsh'
alias zrc='$EDITOR ~/.zshrc && exec zsh'
alias get-path='print -l $path'
alias ls='ls -Ahosp --color=auto --group-directories-first'
alias dfh='df -hT -x tmpfs -x devtmpfs -x squashfs'
alias big='du -ah . 2>/dev/null | sort -rh | head -n 20'
alias ports='sudo ss -tulpn'
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'   # dépôt des dotfiles

# --- Fonctions (mkcd / take viennent d'OMZ) -----------------------------------
# `code` seul ouvre le dossier courant
code() { if (( $# )); then command code "$@"; else command code .; fi; }

# git pull dans chaque sous-dossier qui est un dépôt
git-pulls() { for d in ./*(N/); do [[ -d $d/.git ]] && git -C "$d" pull; done; }

# Affiche l'étape ; un échec n'arrête pas la suite
_upd_step() {
  print -P "%F{blue}==> $*%f"
  "$@" || print -P "%F{red}✗ échec (code $?) : $*%f"
}

upd() {
  _upd_step sudo apt-fast update
  _upd_step sudo apt-fast upgrade
  _upd_step brew update
  _upd_step brew upgrade
  _upd_step mise self-update --yes
  _upd_step mise upgrade
  _upd_step npm update -g
  _upd_step rustup update
  _upd_step cargo install-update -a
  _upd_step sudo snap refresh
  rm -rf ~/.cache/zsh-eval
}

upd-extra() {
  _upd_step sudo oh-my-posh upgrade
  ( cd "$ZSH/custom/plugins" && git-pulls )
  omz update
}

cln() {
  print "Avant :"; df -h / | tail -n 1
  _upd_step sudo apt-get autoremove --purge -y
  _upd_step sudo apt-get clean
  _upd_step sudo journalctl --vacuum-size=100M
  snap list --all 2>/dev/null | awk '/disabled/{print $1, $3}' | while read -r n r; do
    _upd_step sudo snap remove "$n" --revision="$r" </dev/null
  done
  _upd_step brew autoremove
  _upd_step brew cleanup --prune=all
  _upd_step mise prune
  _upd_step pip cache purge
  _upd_step npm cache clean --force
  _upd_step cargo cache -a
  print "Après :"; df -h / | tail -n 1
  print "Docker non touché : voir 'docker system df' puis 'docker system prune'."
}

# --- Outils -------------------------------------------------------------------
# Met en cache une sortie d'init statique ; régénérée si le binaire change (ou par `upd`)
_cached_eval() {
  local name=$1; shift
  command -v "$1" >/dev/null || return 0
  local f="$HOME/.cache/zsh-eval/$name.zsh"
  if [[ ! -s $f || $commands[$1] -nt $f ]]; then
    mkdir -p "${f:h}"
    "$@" > "$f" 2>/dev/null || print "# échec de : $*" > "$f"
  fi
  source "$f"
}

eval "$(oh-my-posh init zsh --config ~/omp/EDM115-newline.omp.json)"
_cached_eval zoxide zoxide init --cmd cd zsh
_cached_eval thefuck thefuck --alias
