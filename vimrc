" Tom Magrino's lightweight Vim fallback configuration
" (Primary editor configuration now lives in ./nvim for Neovim)

if v:progname =~? "evim"
  finish
endif

set nocompatible
set backspace=indent,eol,start
set backup
set backupdir=./.backup-vim//,~/.backup-vim//,.//,/tmp//
set history=1000
set ruler
set showcmd
set incsearch
set hlsearch
set ignorecase
set smartcase
set number
set tags=~/.tags,./.tags,./tags;/
set colorcolumn=+1
set autoindent

if has('mouse')
  set mouse=a
endif

if has('termguicolors')
  set termguicolors
endif

syntax on
filetype plugin indent on

" Leaders
let mapleader="-"
let maplocalleader="_"

" Formatting & editing helpers
map Q gq
inoremap <C-U> <C-G>u<C-U>
nnoremap <leader>ev :sp $MYVIMRC<cr>
nnoremap <leader>sv :source $MYVIMRC<cr>
nnoremap <leader>cl :nohl<cr>
nnoremap <leader>l :syntax sync fromstart<cr>

" Muscle memory guard: no arrow keys
noremap <Up> <nop>
noremap <Down> <nop>
noremap <Left> <nop>
noremap <Right> <nop>

" Custom digraphs
digraph -t 8868
digraph _U 8852
digraph vc 8407

" Autocommands
augroup vimrcEx
  autocmd!
  autocmd FileType text setlocal textwidth=72
  autocmd BufNewFile,BufRead *.{fab,fil,jif} setfiletype java
  autocmd BufNewFile,BufRead *.ppg setfiletype ppg
  autocmd BufNewFile,BufRead *.{plot,gplot,gnuplot,gplt} setfiletype gnuplot
  autocmd BufReadPost *
    \ if line("'\"") > 1 && line("'\"") <= line("$") |
    \   exe "normal! g`\"" |
    \ endif
  autocmd BufWinEnter quickfix nnoremap <silent> <buffer> q :cclose<cr>:lclose<cr>
  autocmd BufEnter * if (winnr('$') == 1 && &buftype ==# 'quickfix') | q | endif
augroup END

if !exists(":DiffOrig")
  command DiffOrig vert new | set bt=nofile | r # | 0d_ | diffthis
    \ | wincmd p | diffthis
endif

let g:tex_flavor = "latex"
hi SpellBad cterm=underline gui=undercurl
