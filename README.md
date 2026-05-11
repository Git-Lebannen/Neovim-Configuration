# Neovim Configuration — Overview

This repository contains a compact Neovim configuration that focuses on
LSP-powered editing, fast fuzzy finding, Treesitter-based syntax/highlighting,
and convenient file/navigation utilities. The config is organized into:

- `init.lua` — entrypoint (options, basic plugin setups, UI)
- `lua/plugins.lua` — plugin list (managed by `packer.nvim`)
- `lua/keymaps.lua` — all user key mappings
- `lua/lsp.lua` — LSP and format-on-save configuration


## Functionality

- Plugin-managed setup using `packer.nvim`.
- Completion via `nvim-cmp` with `luasnip` snippets and `nvim-autopairs`.
- LSP support via `mason.nvim` / `mason-lspconfig` and `nvim-lspconfig` with format-on-save.
  Common servers included in the configuration: Python (`pyright`), C/C++ (`clangd`),
  TypeScript/JavaScript (`tsserver`), Rust (`rust_analyzer`), Go (`gopls`),
  Bash (`bashls`), HTML/CSS (`html`, `cssls`), JSON (`jsonls`), and Lua (`lua_ls`).
- Fuzzy finding and searching via `telescope.nvim`.
- File explorer with `nvim-tree.lua` (git icons, custom `on_attach` including
  a helper to open PDFs externally).
- Git integration: `gitsigns.nvim` and `vim-fugitive`.
- Syntax highlighting and folding via `nvim-treesitter`.
- Easy commenting with `Comment.nvim` and small text moving with `mini.move`.
- Statusline includes file position and a live word count.
- View persistence: folds/cursor position saved and restored for real files.


## Keybindings (leader = `Space`)

- `Space ff`  — Telescope: Find files (`:Telescope find_files`)
- `Space fg`  — Telescope: Live grep (`:Telescope live_grep`)
- `Space fb`  — Telescope: Buffers (`:Telescope buffers`)
- `Space fh`  — Telescope: Help tags (`:Telescope help_tags`)
- `Space fw`  — Telescope: Grep string (`:Telescope grep_string`)
- `Space e`   — Toggle file explorer (`NvimTreeToggle`)
- `Space ea`  — Send diagnostics to quickfix and open it (`:copen`)
- `Space /`   — Toggle comment (normal = current line, visual = selection)
- `Space rn`  — LSP: rename symbol under cursor
- `Space tt`  — Open a new tab and start a terminal
- `Space tc`  — Close current tab

Other mappings:

- Type `oj` in `i`, `v`, or `n` modes to act as `<Esc>` (personal escape mapping).
- `Space oj` in terminal mode sends `<C-\\><C-n>` to return to normal mode.
- Completion:
  - `Ctrl-Space` — trigger completion
  - `Enter` — confirm selection
  - `Tab` / `Shift-Tab` — navigate completion items / expand snippets
- `mini.move` movers:
  - `Ctrl-h` / `Ctrl-l` / `Ctrl-j` / `Ctrl-k` — move selection left/right/down/up
- `nvim-tree` buffer mappings (when the tree buffer is focused):
  - `v`  — open in vertical split
  - `x`  — open in horizontal split
  - `t`  — open in new tab
  - `<CR>` — open file (PDFs may be launched by an external script configured in `init.lua`)


## Notes & Actions

- To install or update plugins after changes, run:

```vim
:PackerSync
```

- The color scheme is set to `gruvbox8` in `init.lua`. Change it there to try
  other installed themes.

- If you rely on the PDF-opening behavior, update the path to your PDF opener in
  the `nvim-tree` `on_attach` function inside `init.lua`.
  If you rely on the PDF-opening behavior, update the path to your PDF opener in
  the `nvim-tree` `on_attach` function inside `init.lua`.

## Fresh Ubuntu setup

These steps show how to set up a fresh Ubuntu machine to use this Neovim
configuration. The repo should be hosted on GitHub; replace `REPO` below with
your repository URL (e.g. `https://github.com/<user>/<repo>.git`) or set the
`REPO` environment variable when running the provided script.

1) Install system dependencies (Ubuntu):

```bash
sudo apt update
sudo apt install -y neovim git curl wget unzip build-essential ca-certificates \
  python3-pip default-jdk nodejs npm ripgrep fd-find
```

Create a convenience symlink for `fd` if needed:

```bash
sudo ln -sf $(which fdfind) /usr/local/bin/fd || true
```

2) Ensure Neovim Python provider is available:

```bash
pip3 install --user pynvim
```

3) Install `packer.nvim` (plugin manager):

```bash
git clone --depth 1 https://github.com/wbthomason/packer.nvim \
  ~/.local/share/nvim/site/pack/packer/start/packer.nvim
```

4) Clone your config from GitHub into `~/.config/nvim` (replace `REPO`):

```bash
git clone <REPO> ~/.config/nvim
```

5) Install plugins and language servers (interactive):

Start Neovim and run:

```vim
:PackerSync
:Mason
:TSUpdate
```

Or run non-interactively (headless):

```bash
nvim --headless "+PackerSync" +qa
nvim --headless -c "MasonInstall pyright clangd tsserver rust_analyzer gopls bashls html cssls jsonls lua_ls" -c qa
nvim --headless -c "TSUpdate" -c qa
```

6) Verify basic tooling:

```bash
nvim --version
java -version
```

7) Bootstrap script (removed)

This repository previously included a convenience bootstrap script named
`setup_nvim.sh`. The script has been removed to avoid automated system-level
changes. Use the manual steps above (system package installation, installing
`packer.nvim`, cloning the repo, then running `:PackerSync` and `:Mason`) to
set up a fresh machine. If you prefer a scripted approach, inspect the
instructions in this README and adapt them to your environment before running
any automated script.

Notes / troubleshooting
- If `:PackerSync` or `:Mason` fail, open Neovim and run them interactively to
  view messages. Some servers require `node` (already included above) or other
  external tools.

If you want, you can pipe the hosted script directly (replace `REPO` and
path as needed):

```bash
curl -sSL https://raw.githubusercontent.com/<user>/<repo>/main/setup_nvim.sh | bash -s -- https://github.com/<user>/<repo>.git
```


## LSP servers (Mason)

This configuration includes `mason.nvim` and `mason-lspconfig.nvim` to make
installing language servers easy. After running `:PackerSync` to install plugins,
open `:Mason` and install the servers you need, or install specific servers, e.g.:

```vim
:MasonInstall pyright clangd tsserver rust_analyzer gopls bashls html cssls jsonls lua_ls
```

If you prefer automatic installs, `mason-lspconfig` is configured to ensure a
set of commonly used servers (see `lua/lsp.lua`).

## Java: compile & run helper

Simple keybindings are provided to quickly compile and run the current Java file
without configuring a full Java LSP. These are lightweight helpers suited for
single-file and small projects (for larger Maven/Gradle projects use `jdtls` or
your build tool):

- `Space jc`  — compile the current Java file (`javac -d <root> <file>`) in a terminal split
- `Space jr`  — run the current Java class (`java -cp <root> <[package.]ClassName>`) in a terminal split
- `Space jcr` — compile and then run (`javac ... && java ...`)

Notes:
- The helper attempts to infer the package root based on the `package` declaration.
- For complex multi-module projects prefer `Maven`/`Gradle` or a full `jdtls` setup.

