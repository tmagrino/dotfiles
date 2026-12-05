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
- `make install-hooks` — activates `.githooks/` (`pre-push` runs `make test`)
- `make test` — runs the full lint, format, and sandboxed smoke test suite
- `make check-fast` — runs fast static/lint/format checks only
- `make clean` — removes managed symlinks

## Validation & Hooks

- **Local validation:** Run `make test` (or `jj check`) for full lint + sandboxed smoke tests, or `make check-fast` for static checks only.
- **Auto-formatting:** Run `jj fix` to format Lua (`stylua`), Bash (`shfmt`), and TOML (`taplo`) across mutable commits.
- **Git hook:** `make install-hooks` enables `.githooks/pre-push` to run `make test` before `git push` (bypass with `SKIP_DOTFILES_HOOK=1`).
- **Antigravity hooks:** `.agents/hooks.json` auto-formats edited files on `PostToolUse` and gates `git push` / `jj git push` on `make test` via `PreToolUse`.
- **GitHub Actions CI:** `.github/workflows/ci.yml` runs `make test` in strict mode (including a cached headless Neovim plugin sync) on every PR and push to `master`.

## Recommended Tools

- **Neovim** >= 0.11 (with `git`, `gcc`/`cc`, `ripgrep`, `fd`, `fzf`)
- **Jujutsu (`jj`)** with `difft` (difftastic) and `jjui`
- **Tmux** >= 3.0
- **Zsh** (optional; `chsh -s $(which zsh)`)
- **Mosh** (for resilient remote sessions)
