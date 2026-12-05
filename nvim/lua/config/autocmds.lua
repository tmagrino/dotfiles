-- Autocommands & user commands
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Restore last cursor position when reopening a file
local restore_group = augroup("RestoreCursor", { clear = true })
autocmd("BufReadPost", {
  group = restore_group,
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 1 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Highlight on yank
local yank_group = augroup("HighlightYank", { clear = true })
autocmd("TextYankPost", {
  group = yank_group,
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Quickfix ergonomics: press q to close, auto-close if quickfix is the last window
local qf_group = augroup("QuickfixErgonomics", { clear = true })
autocmd("FileType", {
  group = qf_group,
  pattern = "qf",
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd>cclose | lclose<cr>", { buffer = args.buf, silent = true })
  end,
})
autocmd("BufEnter", {
  group = qf_group,
  callback = function()
    if vim.fn.winnr("$") == 1 and vim.bo.buftype == "quickfix" then
      vim.cmd("quit")
    end
  end,
})

-- Undercurl misspelled words (applied after colorscheme changes too)
local hl_group = augroup("CustomHighlights", { clear = true })
autocmd("ColorScheme", {
  group = hl_group,
  callback = function()
    vim.api.nvim_set_hl(0, "SpellBad", { undercurl = true, underline = true })
  end,
})

-- :DiffOrig command to diff current buffer against the file on disk
vim.api.nvim_create_user_command("DiffOrig", function()
  vim.cmd("vert new | setlocal buftype=nofile | read # | 0delete_ | diffthis | wincmd p | diffthis")
end, { desc = "Diff current buffer against saved file" })
