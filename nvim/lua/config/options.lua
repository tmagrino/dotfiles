-- Core editor options (preserving preferences from legacy vimrc)
local opt = vim.opt

opt.number = true
opt.termguicolors = true
opt.mouse = "a"
opt.showcmd = true
opt.ruler = true
opt.incsearch = true
opt.hlsearch = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.colorcolumn = "+1"
opt.updatetime = 250
opt.timeoutlen = 400
opt.scrolloff = 4
opt.splitright = true
opt.splitbelow = true
opt.history = 1000

-- Persistent undo + backup directory
opt.undofile = true
opt.backup = true
opt.backupdir = { "./.backup-vim//", vim.fn.expand("~/.backup-vim//"), ".//", "/tmp//" }

-- Tag search path
opt.tags = { "~/.tags", "./.tags", "./tags;/" }

-- TeX & Markdown defaults
vim.g.tex_flavor = "latex"
vim.g.markdown_fenced_languages = { "java", "sh", "bash", "python", "go", "rust", "lua", "typescript" }

-- Custom digraphs from legacy vimrc
vim.cmd([[
  digraph -t 8868
  digraph _U 8852
  digraph vc 8407
]])

-- Custom filetype mappings
vim.filetype.add({
  extension = {
    fab = "java",
    fil = "java",
    jif = "java",
    ppg = "ppg",
    plot = "gnuplot",
    gplot = "gnuplot",
    gnuplot = "gnuplot",
    gplt = "gnuplot",
  },
})
