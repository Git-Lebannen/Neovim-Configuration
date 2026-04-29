-- lua/keymaps.lua
-- Central place for user mappings. This file sets mappings across modes
-- and documents the leader-key shortcuts as a quick reference.

-- Quick reference (Leader mappings):
-- <leader>ff : Find files (Telescope)
-- <leader>fg : Live grep (Telescope)
-- <leader>fb : Open buffers (Telescope)
-- <leader>fh : Help tags (Telescope)
-- <leader>fw : Grep string under cursor (Telescope)
-- <leader>e  : Toggle file explorer (NvimTree)
-- <leader>ea : Dump diagnostics to quickfix and open it
-- <leader>/  : Toggle comment for line or selection (Comment.nvim)
-- <leader>rn : LSP rename symbol
-- <leader>tt : Open a new tab and start a terminal
-- <leader>tc : Close current tab

-- Portable escape mapping: type `oj` in insert/visual/normal to send <Esc>.
-- This is a personal habit mapping; change if it clashes with other plugins.
vim.keymap.set({ "i", "v", "n" }, "oj", "<Esc>", { noremap = true, silent = true })

-- Terminal: quickly get back to normal mode from a terminal buffer.
vim.keymap.set("t", "<leader>oj", "<C-\\><C-n>", { noremap = true, silent = true })

-- Telescope shortcuts (fuzzy finding, grep, buffers, help)
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>")
vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>")
vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>")
vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>")
vim.keymap.set("n", "<leader>fw", "<cmd>Telescope grep_string<cr>")

-- File explorer toggle
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>")

-- Diagnostics: put diagnostics into the quickfix list and open it.
vim.keymap.set('n', '<leader>ea', function()
  vim.diagnostic.setqflist()
  vim.cmd('copen')
end, { noremap = true, silent = true })

-- Commenting: toggle linewise for current line or visual selection.
vim.keymap.set("n", "<leader>/", function()
  require("Comment.api").toggle.linewise.current()
end)
vim.keymap.set("v", "<leader>/", function()
  require("Comment.api").toggle.linewise(vim.fn.visualmode())
end)

-- LSP: rename symbol under cursor
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { noremap = true, silent = true })

-- Tabs and terminal: open a new tab and immediately create a terminal
vim.keymap.set('n', '<leader>tt', function()
  vim.cmd('tabnew')
  vim.cmd('terminal')
end, { noremap = true, silent = true })

-- Close the current tab
vim.keymap.set('n', '<leader>tc', ':tabclose<CR>', { noremap = true, silent = true })

-- Java compile / run helpers (lightweight)
-- <leader>jc : compile current Java file
-- <leader>jr : run current Java class
-- <leader>jcr: compile and run
vim.keymap.set('n', '<leader>jc', function() require('java').compile() end, { noremap = true, silent = true })
vim.keymap.set('n', '<leader>jr', function() require('java').run() end, { noremap = true, silent = true })
vim.keymap.set('n', '<leader>jcr', function() require('java').compile_and_run() end, { noremap = true, silent = true })
