# Makefile for setting up dot/config files

default: install

mkfile_dir := $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST))))

# Bash
BASH_COMMENT := \# Host Independent Settings
BASH_SOURCE  := source $(mkfile_dir)/bash_settings.sh

install-bash: $(mkfile_dir)/bash_settings.sh
	@grep -Fq "$(BASH_SOURCE)" ~/.bashrc 2>/dev/null || { \
		printf '\n%s\n%s\n' "$(BASH_COMMENT)" "$(BASH_SOURCE)" >> ~/.bashrc; \
	}

# Zsh (Oh My Zsh + custom theme + ~/.zshrc)
install-zsh: install-bash ~/.oh-my-zsh ~/.zshrc ~/.oh-my-zsh/custom/themes/agnoster-bluewres.zsh-theme

~/.oh-my-zsh:
	git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh

~/.zshrc: ~/.oh-my-zsh $(mkfile_dir)/zshrc
	ln -sfn $(mkfile_dir)/zshrc ~/.zshrc

~/.oh-my-zsh/custom/themes/agnoster-bluewres.zsh-theme: ~/.oh-my-zsh $(mkfile_dir)/agnoster-bluewres.zsh-theme
	mkdir -p ~/.oh-my-zsh/custom/themes
	ln -sfn $(mkfile_dir)/agnoster-bluewres.zsh-theme ~/.oh-my-zsh/custom/themes/agnoster-bluewres.zsh-theme

# Vim (lightweight fallback config)
install-vim: ~/.vimrc ~/.vim ~/.backup-vim

~/.vimrc: $(mkfile_dir)/vimrc
	ln -sfn $(mkfile_dir)/vimrc ~/.vimrc

~/.vim: $(mkfile_dir)/vim
	ln -sfnT $(mkfile_dir)/vim ~/.vim

~/.backup-vim:
	mkdir -p ~/.backup-vim

# Neovim (modern Lua config in ./nvim)
install-nvim: ~/.config/nvim ~/.backup-vim

~/.config/nvim: $(mkfile_dir)/nvim
	mkdir -p ~/.config
	ln -sfnT $(mkfile_dir)/nvim ~/.config/nvim

# Screen
install-screen: ~/.screenrc

~/.screenrc: $(mkfile_dir)/screenrc
	ln -sfn $(mkfile_dir)/screenrc ~/.screenrc

# Tmux (Oh my tmux!)
install-tmux: ~/.tmux ~/.tmux.conf ~/.tmux.conf.local

~/.tmux:
	git clone --single-branch https://github.com/gpakosz/.tmux.git ~/.tmux

~/.tmux.conf: ~/.tmux
	ln -sfn ~/.tmux/.tmux.conf ~/.tmux.conf

~/.tmux.conf.local: $(mkfile_dir)/tmux.conf.local
	ln -sfn $(mkfile_dir)/tmux.conf.local ~/.tmux.conf.local

# Jujutsu (jj)
install-jj: ~/.config/jj/config.toml

~/.config/jj/config.toml: $(mkfile_dir)/jj/config.toml
	mkdir -p ~/.config/jj
	ln -sfn $(mkfile_dir)/jj/config.toml ~/.config/jj/config.toml

# Git hooks (runs make test before `git push`)
install-hooks:
	@if [ -d "$(mkfile_dir)/.git" ]; then \
		git -C "$(mkfile_dir)" config core.hooksPath .githooks; \
	fi

# All
install: install-bash install-zsh install-vim install-nvim install-screen install-tmux install-jj install-hooks

# Validation
test:
	@./scripts/check.sh

check-fast:
	@./scripts/check.sh --fast

clean:
	@for f in ~/.zshrc ~/.oh-my-zsh/custom/themes/agnoster-bluewres.zsh-theme ~/.vimrc ~/.vim ~/.config/nvim ~/.config/jj/config.toml ~/.screenrc ~/.tmux.conf ~/.tmux.conf.local; do \
		if [ -L "$$f" ]; then rm -v "$$f"; fi; \
	done

.PHONY: default install clean test check-fast install-hooks install-bash install-zsh install-vim install-nvim install-screen install-tmux install-jj
