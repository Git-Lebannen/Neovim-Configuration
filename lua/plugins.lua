-- lua/plugins.lua
-- Plugin list managed by packer.nvim. Keep plugin declarations here and
-- run `:PackerSync` after changes to install/update plugins.

vim.cmd([[packadd packer.nvim]])

return require("packer").startup(function(use)
  -- Packer can manage itself
  use "wbthomason/packer.nvim"

  -- Syntax highlighting and incremental parsing via treesitter
  use {
    "nvim-treesitter/nvim-treesitter",
    run = ":TSUpdate"
  }

  -- File explorer with icons
  use {
    "nvim-tree/nvim-tree.lua",
    requires = "nvim-tree/nvim-web-devicons"
  }

  -- Git integration: repository operations and gutter signs
  use "tpope/vim-fugitive"
  use {
    "lewis6991/gitsigns.nvim",
    requires = { "nvim-lua/plenary.nvim" }
  }

  -- Fuzzy finder / picker
  use {
    "nvim-telescope/telescope.nvim",
    tag = "0.1.5",
    requires = { "nvim-lua/plenary.nvim" }
  }

  -- Small utilities: moving text blocks
  use "echasnovski/mini.move"

  -- Easy commenting of lines/visual selections
  use "numToStr/Comment.nvim"

  -- LSP configuration helper
  use "neovim/nvim-lspconfig"
  -- Mason: automatic installer/manager for LSP servers, linters, formatters
  use {
    "williamboman/mason.nvim",
    run = ":MasonUpdate",
  }
  use "williamboman/mason-lspconfig.nvim"
  -- Neovim Lua development helpers (improves lua language server experience)
  use "folke/neodev.nvim"

  -- Completion framework and sources
  use "hrsh7th/nvim-cmp"
  use "hrsh7th/cmp-nvim-lsp"
  use "L3MON4D3/LuaSnip"
  use "windwp/nvim-autopairs"

  -- File type and UI icons
  use "kyazdani42/nvim-web-devicons"

  -- A collection of color schemes to try out. Set your preferred theme
  -- in `init.lua` with `vim.cmd("colorscheme <name>")`.
  use "NLKNguyen/papercolor-theme"
  use "sainnhe/everforest"
  use "shaunsingh/nord.nvim"
  use "EdenEast/nightfox.nvim"
  use "ayu-theme/ayu-vim"
  use "projekt0n/github-nvim-theme"
  use "folke/tokyonight.nvim"
  use "mhartington/oceanic-next"
  use "sainnhe/sonokai"
  use "lifepillar/vim-gruvbox8"
  use "dracula/vim"
end)

