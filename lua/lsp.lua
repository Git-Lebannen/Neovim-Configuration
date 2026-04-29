-- lua/lsp.lua
-- Language Server Protocol (LSP) setup for supported languages.
-- This file configures capabilities (used by completion) and a small
-- `on_attach` helper that wires format-on-save when the server supports it.

local lspconfig = require("lspconfig")
local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Optional: improve Lua development experience when `neodev.nvim` is available
local has_neodev, neodev = pcall(require, "neodev")
if has_neodev then
  neodev.setup()
end

-- on_attach: run when an LSP server attaches to a buffer. Here we enable
-- format-on-save only if the server advertises formatting support.
-- Note: we use a BufWritePre autocommand scoped to the buffer.
local on_attach = function(client, bufnr)
  if client.server_capabilities.documentFormattingProvider then
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      callback = function()
        -- `async = false` performs synchronous formatting before write.
        vim.lsp.buf.format({ async = false })
      end,
    })
  end
end

-- Preferred LSP servers to ensure are available. Mason (if installed)
-- will install these; otherwise we still attempt to configure them if
-- they are already present in the system.
local preferred_servers = {
  "pyright",
  "clangd",
  "tsserver",
  "rust_analyzer",
  "gopls",
  "bashls",
  "html",
  "cssls",
  "jsonls",
  "lua_ls",
}

-- Try to use mason + mason-lspconfig when available so servers can be
-- automatically installed and managed. Fall back to manual setup if not.
local has_mason, mason = pcall(require, "mason")
local has_mason_lspconfig, mason_lspconfig = pcall(require, "mason-lspconfig")

if has_mason and has_mason_lspconfig then
  mason.setup()
  mason_lspconfig.setup({
    ensure_installed = preferred_servers,
  })

  mason_lspconfig.setup_handlers({
    -- default handler for all servers
    function(server_name)
      lspconfig[server_name].setup({
        on_attach = on_attach,
        capabilities = capabilities,
      })
    end,

    -- Lua language server: provide Neovim runtime library and globals
    ["lua_ls"] = function()
      lspconfig.lua_ls.setup({
        on_attach = on_attach,
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { library = vim.api.nvim_get_runtime_file("", true) },
            telemetry = { enable = false },
          },
        },
      })
    end,
  })
else
  -- Mason not available: attempt to configure preferred servers if present
  for _, server in ipairs(preferred_servers) do
    -- protect calls in case a server isn't installed
    local ok, _ = pcall(function()
      lspconfig[server].setup({
        on_attach = on_attach,
        capabilities = capabilities,
      })
    end)
    if not ok then
      vim.notify("LSP '" .. server .. "' not available; install it or add mason.nvim", vim.log.levels.INFO)
    end
  end
end

