-- lua/java.lua
-- Simple helpers to compile and run the current Java file from Neovim.
-- Behavior:
--  - If a `package` declaration is present, the script will attempt to
--    infer the package-root directory and run `javac -d <root> <file>`
--    followed by `java -cp <root> <package>.<ClassName>`.
--  - If no package declaration is present, classes are compiled to and run
--    from the file's directory.
-- Notes: this is a lightweight helper for quick compile/run workflows.
-- Complex multi-module Java projects will still require build tools
-- (Maven/Gradle) or a full `jdtls` setup.

local M = {}

local function normalize(p)
  return (p:gsub("\\\\", "/"))
end

local function get_class_info()
  -- Save buffer to make sure file on disk is current
  vim.cmd('write')

  local fullpath = vim.fn.expand('%:p')
  local filename = vim.fn.expand('%:t')
  local classname = filename:gsub('%.java$', '')

  -- Read buffer lines to search for package declaration
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local pkg
  for _, line in ipairs(lines) do
    local p = line:match('^%s*package%s+([%w_%.]+)%s*;')
    if p then
      pkg = p
      break
    end
  end

  local norm = normalize(fullpath)
  local root
  if pkg then
    local pkg_path = pkg:gsub('%.', '/')
    -- attempt to find '/<pkg_path>/<Filename>' in normalized path
    local pattern = '/' .. pkg:gsub('%.', '/') .. '/' .. filename
    -- fallback approach: search for '/<pkg_path>/' occurrence
    local pkg_path_plain = pkg:gsub('%.', '/')
    local s = nil
    local ok, res = pcall(function()
      s = string.find(norm, '/' .. pkg_path_plain .. '/' .. filename, 1, true)
    end)
    if s then
      root = norm:sub(1, s - 1)
    else
      -- If unable to infer, use file directory
      root = vim.fn.fnamemodify(fullpath, ':h')
    end
  else
    root = vim.fn.fnamemodify(fullpath, ':h')
  end

  return fullpath, classname, pkg, root
end

local function open_terminal_with(cmd)
  -- Open a horizontal split and run the provided command in a terminal.
  -- Use cmd.exe on Windows, bash -lc elsewhere for portability.
  local is_win = vim.fn.has('win32') == 1 or vim.fn.has('win64') == 1
  if is_win then
    vim.cmd('belowright split')
    vim.cmd('terminal cmd.exe /C ' .. vim.fn.shellescape(cmd))
  else
    vim.cmd('belowright split')
    vim.cmd('terminal bash -lc ' .. vim.fn.shellescape(cmd))
  end
  -- Move focus to the terminal (optional)
  vim.cmd('wincmd j')
end

function M.compile()
  local fullpath, _classname, _pkg, root = get_class_info()
  local cmd = string.format('javac -d "%s" "%s"', root, fullpath)
  open_terminal_with(cmd)
end

function M.run()
  local fullpath, classname, pkg, root = get_class_info()
  local cmd
  if pkg then
    cmd = string.format('java -cp "%s" %s.%s', root, pkg, classname)
  else
    cmd = string.format('java -cp "%s" %s', root, classname)
  end
  open_terminal_with(cmd)
end

function M.compile_and_run()
  local fullpath, classname, pkg, root = get_class_info()
  local compile_cmd = string.format('javac -d "%s" "%s"', root, fullpath)
  local run_cmd
  if pkg then
    run_cmd = string.format('java -cp "%s" %s.%s', root, pkg, classname)
  else
    run_cmd = string.format('java -cp "%s" %s', root, classname)
  end
  local cmd = compile_cmd .. ' && ' .. run_cmd
  open_terminal_with(cmd)
end

return M
