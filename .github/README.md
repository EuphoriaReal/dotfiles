# dotfiles

Ma configuration de terminal sous Linux (Ubuntu) : zsh + Oh-My-Zsh, prompt oh-my-posh, git, nano et mise.

| Fichier | Rôle |
| --- | --- |
| `.zshrc` | Oh-My-Zsh, plugins, alias, fonctions `upd` / `upd-extra` / `cln` |
| `.zshenv` | charge l'environnement de cargo |
| `.nanorc` | options de nano (aussi utilisées par git, crontab…) |
| `.gitconfig` | git : delta, difftastic, rerere, zdiff3… |
| `.config/mise/config.toml` | versions par défaut de Java, Gradle, Maven et Node |
| `omp/EDM115-newline.omp.json` | thème du prompt oh-my-posh |

L'identité git (nom, e-mail) n'est pas dans ce dépôt : `.gitconfig` inclut un fichier local
non versionné, `~/.gitconfig.local`.

## Comment c'est géré

Les fichiers restent à leur place dans `~`, suivis par un dépôt git « nu » (`~/.dotfiles`)
qu'on utilise avec l'alias `dot`, comme `git` :

```sh
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot status
dot commit -am "…" && dot push
```

## Installer sur une autre machine

```sh
git clone --bare <adresse-de-ce-dépôt> ~/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot config status.showUntrackedFiles no
dot checkout    # si des fichiers existent déjà, les déplacer puis relancer
```

Puis :

1. Oh-My-Zsh (en gardant ce `.zshrc`) et les plugins externes :

   ```sh
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
   cd ~/.oh-my-zsh/custom/plugins
   git clone https://github.com/Aloxaf/fzf-tab
   git clone https://github.com/MichaelAquilina/zsh-auto-notify auto-notify
   git clone https://github.com/MichaelAquilina/zsh-you-should-use you-should-use
   git clone https://github.com/zsh-users/zsh-autosuggestions
   git clone https://github.com/zsh-users/zsh-completions
   git clone https://github.com/zsh-users/zsh-history-substring-search
   git clone https://github.com/zsh-users/zsh-syntax-highlighting
   ```

2. Les outils : mise (`curl https://mise.run | sh`, puis `mise install`), Homebrew, oh-my-posh,
   zoxide, fzf, thefuck, apt-fast, delta, difftastic, git-credential-manager.

3. Son identité git dans `~/.gitconfig.local` :

   ```ini
   [user]
       name = …
       email = …
   ```
