# Tom's dotfiles

Personal configuration files for Bash, Zsh (Oh My Zsh), Neovim, Vim, Jujutsu (`jj`), Tmux (Oh my tmux!), and Screen.

## Install

```bash
git clone https://github.com/tmagrino/dotfiles.git ~/dotfiles
cd ~/dotfiles
make install
```

Individual targets:
- `make install-bash` — appends `bash_settings.sh` source line to `~/.bashrc`
- `make install-zsh` — clones Oh My Zsh, links `~/.zshrc` and `agnoster-bluewres` theme
- `make install-nvim` — links `./nvim` (modern Lua + `lazy.nvim` config) to `~/.config/nvim`
- `make install-vim` — links `./vimrc` and `./vim` (lightweight fallback)
- `make install-jj` — links `./jj/config.toml` to `~/.config/jj/config.toml`
- `make install-tmux` — clones `gpakosz/.tmux` and links `~/.tmux.conf` / `~/.tmux.conf.local`
- `make install-screen` — links `~/.screenrc`
- `make clean` — removes managed symlinks

## Recommended Tools

- **Neovim** >= 0.11 (with `git`, `gcc`/`cc`, `ripgrep`, `fd`, `fzf`)
- **Jujutsu (`jj`)** with `difft` (difftastic) and `jjui`
- **Tmux** >= 3.0
- **Zsh** (optional; `chsh -s $(which zsh)`)
- **Mosh** (for resilient remote sessions)
