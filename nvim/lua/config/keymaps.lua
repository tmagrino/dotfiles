-- Keymaps (preserving muscle memory from legacy vimrc + modern additions)
local map = vim.keymap.set

-- Use Q for formatting instead of Ex mode
map("n", "Q", "gq", { desc = "Format" })

-- Break undo sequence before CTRL-U in insert mode
map("i", "<C-U>", "<C-G>u<C-U>")

-- Edit and reload config
map("n", "<leader>ev", "<cmd>split $MYVIMRC<cr>", { desc = "Edit init.lua" })
map("n", "<leader>sv", "<cmd>source $MYVIMRC<cr>", { desc = "Reload init.lua" })

-- Clear search highlighting
map("n", "<leader>cl", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Resync syntax highlighting
map("n", "<leader>l", "<cmd>syntax sync fromstart<cr>", { desc = "Resync syntax" })

-- Open a terminal split; Esc exits terminal mode
map("n", "<leader>t", function()
  vim.cmd("split term://" .. (vim.env.SHELL or "/bin/bash"))
  vim.cmd("startinsert")
end, { desc = "Open terminal split" })
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Disable arrow keys in normal/visual mode (muscle memory guard)
for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
  map({ "n", "v" }, key, "<nop>")
end

-- Diagnostic navigation
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
