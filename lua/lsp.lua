-- lua/lsp.lua
-- Language Server Protocol (LSP) setup for supported languages.
-- This file configures capabilities (used by completion) and a small
-- `on_attach` helper that wires format-on-save when the server supports it.

-- Prefer the builtin `vim.lsp.config` API (Neovim 0.11+). Avoid using
-- the `require('lspconfig')` module as a framework because it triggers
-- deprecation warnings in newer nvim-lspconfig releases.
local has_builtin_lspconfig = vim.lsp and vim.lsp.config and type(vim.lsp.config) == "table"
if not has_builtin_lspconfig then
  vim.notify("vim.lsp.config not available; please upgrade Neovim to 0.11+", vim.log.levels.WARN)
end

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
  "ts_ls",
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

local function configure_server(server_name, config)
  if not (vim.lsp and vim.lsp.config) then
    vim.notify("vim.lsp.config not available; cannot configure LSPs", vim.log.levels.WARN)
    return
  end

  local ok, err = pcall(function()
    vim.lsp.config(server_name, config or {})
    if vim.lsp and type(vim.lsp.enable) == "function" then
      vim.lsp.enable(server_name)
    end
  end)

  if not ok then
    vim.notify("Failed to configure LSP '" .. server_name .. "': " .. tostring(err), vim.log.levels.WARN)
  end
end

if has_mason and has_mason_lspconfig then
  mason.setup()
  mason_lspconfig.setup({
    ensure_installed = preferred_servers,
  })

  if type(mason_lspconfig.setup_handlers) == "function" then
    mason_lspconfig.setup_handlers({
      function(server_name)
        configure_server(server_name, {
          on_attach = on_attach,
          capabilities = capabilities,
        })
      end,

      ["lua_ls"] = function()
        configure_server("lua_ls", {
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
    for _, server in ipairs(preferred_servers) do
      configure_server(server, {
        on_attach = on_attach,
        capabilities = capabilities,
      })
    end

    configure_server("lua_ls", {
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
  end
else
  for _, server in ipairs(preferred_servers) do
    configure_server(server, {
      on_attach = on_attach,
      capabilities = capabilities,
    })
  end
end

