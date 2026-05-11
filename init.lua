-- init.lua - Neovim configuration entrypoint
-- Purpose: set editor options, load plugins, keymaps, and LSP setups.
-- Keep this file minimal: delegate plugin lists, keymaps, and LSP
-- configuration to `lua/plugins.lua`, `lua/keymaps.lua`, and `lua/lsp.lua`.

-- Load packer (plugin manager) early so any `packadd` calls work.
vim.cmd([[packadd packer.nvim]])

-- Ensure Neovim's data/site directory is on `runtimepath` so treesitter
-- parser install locations are discoverable by runtime checks and
-- `:checkhealth`. This fixes the "is not in runtimepath" warning.
local data_site = vim.fn.stdpath('data') .. '/site'
if not string.find(vim.o.runtimepath, data_site, 1, true) then
  vim.opt.rtp:append(data_site)
end

-- Set leader key before any mappings are created. Using space as leader.
vim.g.mapleader = " "

-- Basic editor options: line numbers, clipboard integration, and UI niceties.
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus" -- use system clipboard
vim.opt.cursorline = true    -- highlight the current line
vim.opt.cursorcolumn = false -- don't highlight the column by default
vim.opt.showmatch = true     -- briefly jump to matching bracket
vim.opt.scrolloff = 8        -- keep context when scrolling

-- Statusline: include file name, current line/total lines and a word count.
-- The `word_count` function is exposed as `v:lua.word_count()` below.
local function word_count()
  local wc = vim.fn.wordcount()
  return tostring(wc["words"] or 0) .. " words"
end

-- Expose for use in `statusline` (global is simplest here).
_G.word_count = word_count
vim.opt.statusline = "%f %l/%L %{v:lua.word_count()}"

-- Folding via Treesitter expression-based folds. Folds start closed.
-- Ensure you have `nvim-treesitter` installed (configured in `lua/plugins.lua`).
vim.o.foldmethod = "expr"
vim.o.foldexpr = "nvim_treesitter#foldexpr()"
vim.o.foldenable = true
vim.o.foldlevel = 0 -- 0 = closed by default; adjust to your preference
vim.o.foldlevelstart = 0

-- Save/restore view (cursor, folds, etc.) only for "real" files (not terminals
-- or special buffers). This avoids errors for ephemeral buffers.
vim.api.nvim_create_autocmd("BufWinLeave", {
  callback = function(args)
    local buf = args.buf
    local name = vim.api.nvim_buf_get_name(buf)
    local buftype = vim.api.nvim_buf_get_option(buf, "buftype")

    if name ~= "" and buftype == "" then
      vim.cmd("mkview")
    end
  end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  callback = function(args)
    local buf = args.buf
    local name = vim.api.nvim_buf_get_name(buf)
    local buftype = vim.api.nvim_buf_get_option(buf, "buftype")

    if name ~= "" and buftype == "" then
      -- `silent!` avoids errors if no view exists.
      vim.cmd("silent! loadview")
    end
  end,
})

-- Delegate plugin, keymap and LSP lists and configuration to lua/ modules.
require("plugins") -- plugin list and installation (packer)
require("keymaps") -- user key mappings
require("lsp")     -- language server configuration and formatting

-- Configure a few plugins that don't require complex setup files here.
-- `nvim-tree` file explorer: customize `on_attach` to override default
-- mappings and add a small helper to open PDFs using a user script.
local function my_on_attach(bufnr)
  local api = require("nvim-tree.api")

  local opts = function(desc)
    return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
  end

  -- Keep nvim-tree's default mappings then add/override a few.
  api.config.mappings.default_on_attach(bufnr)

  -- Override <CR> so that PDFs are launched with a helper script instead of
  -- being opened inside Neovim. This path is user-specific; change it if
  -- you use a different PDF opener.
  vim.keymap.set("n", "<CR>", function()
    local node = api.tree.get_node_under_cursor()
    local path = node.absolute_path

    if path:match("%.pdf$") then
      -- Launch external script asynchronously. Adjust path to your machine.
      vim.fn.jobstart({ "/home/lebannen/.local/bin/open-pdf.sh", path }, { detach = true })
    else
      api.node.open.edit()
    end
  end, opts("Open or launch PDF"))

  -- Convenience mappings for common open actions inside nvim-tree.
  vim.keymap.set("n", "v", api.node.open.vertical, opts("Open Vertical Split"))
  vim.keymap.set("n", "x", api.node.open.horizontal, opts("Open Horizontal Split"))
  vim.keymap.set("n", "t", api.node.open.tab, opts("Open in New Tab"))
end

-- nvim-tree basic setup with git integration and icons.
require("nvim-tree").setup({
  on_attach = my_on_attach,
  git = {
    enable = true,
    ignore = false,
    timeout = 400,
  },
  renderer = {
    highlight_git = true,
    icons = {
      show = { git = true },
    },
  },
})

-- Simple setups for several small plugins used in other modules.
require("gitsigns").setup()
require("telescope").setup {}
require("nvim-autopairs").setup {}

-- nvim-cmp completion configuration and autopairs integration. This file
-- keeps the basic behavior: <C-Space> to trigger completion, <CR> to confirm,
-- and Tab/S-Tab context-aware navigation through items/snippets.
local cmp_autopairs = require('nvim-autopairs.completion.cmp')
local cmp = require('cmp')

cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
local luasnip = require("luasnip")

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
    { name = "luasnip" },
  }, {
    { name = "buffer" },
  }),
})

-- Treesitter languages and highlighting. Add languages you commonly edit.
do
  local ok, configs = pcall(require, "nvim-treesitter.configs")
  if not ok then
    ok, configs = pcall(require, "nvim-treesitter.config")
  end
  if ok and configs and type(configs.setup) == "function" then
    configs.setup {
      ensure_installed = { "python", "c", "cpp" },
      highlight = { enable = true },
    }
  else
    vim.notify("nvim-treesitter not available; skipping treesitter setup", vim.log.levels.WARN)
  end
end

-- mini.move: small mover mappings for visual/normal motions.
require("mini.move").setup({
  mappings = {
    left = "<C-h>",
    right = "<C-l>",
    down = "<C-j>",
    up = "<C-k>",
    line_left = "",
    line_right = "",
    line_down = "",
    line_up = "",
  }
})

-- Comment plugin and icons
require("Comment").setup()
require("nvim-web-devicons").setup()

-- Color scheme: change this string if you prefer a different theme.
vim.cmd("colorscheme gruvbox8")

