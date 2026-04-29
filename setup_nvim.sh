#!/usr/bin/env bash
set -euo pipefail
trap 'echo "Error on line $LINENO" >&2; exit 1' ERR

# Interactive bootstrap for Ubuntu
# Usage:
#   ./setup_nvim.sh                 # prompts for repo and options
#   ./setup_nvim.sh <repo-url>      # uses repo url argument
#   REPO=<repo-url> ./setup_nvim.sh # uses REPO env var
# Add -y or --yes to auto-accept package installs and overwrite prompts.

YES=0
ARGS=()
for ARG in "$@"; do
	case "$ARG" in
		-y|--yes) YES=1 ;;
		-h|--help)
			sed -n '1,120p' "$0"
			exit 0
			;;
		*) ARGS+=("$ARG") ;;
	esac
done

REPO="${ARGS[0]:-${REPO:-}}"

if [ -z "$REPO" ] && [ "$YES" -eq 0 ]; then
	read -rp "Enter GitHub repo URL to clone (e.g. https://github.com/user/repo.git): " REPO
fi

if [ -z "$REPO" ]; then
	echo "Repository URL not provided; aborting." >&2
	exit 1
fi

echo "Using repository: $REPO"

if [ "$YES" -eq 0 ]; then
	read -rp "Install system packages via apt (requires sudo)? [Y/n]: " INSTALL_PKGS
	INSTALL_PKGS=${INSTALL_PKGS:-Y}
else
	INSTALL_PKGS=Y
fi

if [[ "$INSTALL_PKGS" =~ ^[Yy] ]]; then
	echo "Updating apt and installing packages..."
	sudo apt update
	sudo apt install -y neovim git curl wget unzip build-essential ca-certificates \
		python3-pip default-jdk nodejs npm ripgrep fd-find

	if command -v fdfind >/dev/null 2>&1; then
		sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd || true
	fi
fi

echo "Ensuring Python provider (pynvim)..."
pip3 install --user pynvim

PACKER_DIR="$HOME/.local/share/nvim/site/pack/packer/start/packer.nvim"
if [ ! -d "$PACKER_DIR" ]; then
	echo "Installing packer.nvim..."
	git clone --depth 1 https://github.com/wbthomason/packer.nvim "$PACKER_DIR"
else
	echo "packer.nvim already installed"
fi

CONFIG_DIR="$HOME/.config/nvim"
if [ -d "$CONFIG_DIR" ]; then
	if [ "$YES" -eq 0 ]; then
		read -rp "$CONFIG_DIR exists. (p)ull updates, (r)eplace, or (a)bort? [p/r/a]: " CHOICE
		CHOICE=${CHOICE:-p}
	else
		CHOICE=p
	fi

	if [ "$CHOICE" = "p" ]; then
		echo "Pulling updates in $CONFIG_DIR..."
		(cd "$CONFIG_DIR" && git pull) || echo "git pull failed; please inspect $CONFIG_DIR"
	elif [ "$CHOICE" = "r" ]; then
		echo "Replacing $CONFIG_DIR with fresh clone..."
		rm -rf "$CONFIG_DIR"
		git clone --depth 1 "$REPO" "$CONFIG_DIR"
	else
		echo "Aborted by user." && exit 0
	fi
else
	echo "Cloning repository into $CONFIG_DIR..."
	git clone --depth 1 "$REPO" "$CONFIG_DIR"
fi

echo "Running PackerSync (this installs plugins)..."
nvim --headless "+PackerSync" +qa

echo "Installing common LSP servers with Mason (if available)..."
nvim --headless -c "MasonInstall pyright clangd tsserver rust_analyzer gopls bashls html cssls jsonls lua_ls" -c qa || echo "MasonInstall may have failed; open Neovim and run :Mason manually"

echo "Updating Treesitter parsers..."
nvim --headless -c "TSUpdate" -c qa || true

echo "Bootstrap complete. Open Neovim and run :Mason to verify servers, or run :PackerSync and :TSUpdate interactively if needed."
