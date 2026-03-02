```
██████╗ ██╗   ██╗██████╗ ██╗   ██╗███╗   ██╗███████╗ ██████╗
██╔══██╗██║   ██║██╔══██╗╚██╗ ██╔╝████╗  ██║██╔════╝██╔═══██╗
██████╔╝██║   ██║██████╔╝ ╚████╔╝ ██╔██╗ ██║█████╗  ██║   ██║
██╔══██╗██║   ██║██╔══██╗  ╚██╔╝  ██║╚██╗██║██╔══╝  ██║   ██║
██║  ██║╚██████╔╝██████╔╝   ██║   ██║ ╚████║███████╗╚██████╔╝
╚═╝  ╚═╝ ╚═════╝ ╚═════╝    ╚═╝   ╚═╝  ╚═══╝╚══════╝ ╚═════╝
```

> A modular, IDE-like Neovim configuration — by [rubyaj24](https://github.com/rubyaj24)

---

## Features

- **Animated startup dashboard** — typewriter ASCII logo with recent files
- **File explorer** — nvim-tree with git status indicators
- **Fuzzy finding** — Telescope for files, grep, keymaps, folders
- **LSP / IntelliSense** — Mason auto-installs language servers
- **Autocomplete** — nvim-cmp with snippets (LuaSnip)
- **Git integration** — lazygit TUI, gitsigns, vim-fugitive
- **Modern UI** — noice, which-key, nvim-notify, dressing
- **Bufferline + statusline** — bufferline with LSP diagnostics, lualine
- **Keymaps overlay** — searchable Telescope picker via `<leader>hk`
- **Credits popup** — lazygit-style window via `<leader>hc`
- **Open folder** — fuzzy home-directory folder search via `<leader>of`

---

## Requirements

| Tool | Purpose |
|---|---|
| Neovim >= 0.11 | Core |
| Git | Plugin manager + git features |
| Node.js | LSP servers (ts_ls, html, css) |
| Python 3 | pyright LSP |
| lazygit | Git TUI (`<leader>gg`) |
| fd (optional) | Faster folder search |
| JetBrainsMono Nerd Font | Icons and glyphs |

**Install font:**

<details>
<summary>Windows</summary>

```powershell
winget install DEVCOM.JetBrainsMonoNerdFont
```

</details>

<details>
<summary>macOS</summary>

```bash
brew tap homebrew/cask-fonts
brew install --cask font-jetbrains-mono-nerd-font
```

</details>

<details>
<summary>Linux</summary>

```bash
# Download from nerdfonts.com and place in ~/.local/share/fonts/
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip JetBrainsMono.zip
fc-cache -fv
```

</details>

**Install lazygit:**

<details>
<summary>Windows</summary>

```powershell
winget install JesseDuffield.lazygit
```

</details>

<details>
<summary>macOS</summary>

```bash
brew install lazygit
```

</details>

<details>
<summary>Linux</summary>

```bash
# Debian/Ubuntu
sudo apt install lazygit

# Arch
sudo pacman -S lazygit

# Or via Go
go install github.com/jesseduffield/lazygit@latest
```

</details>

---

## Installation

<details>
<summary>Windows</summary>

```powershell
# Backup existing config if any
Move-Item $env:LOCALAPPDATA\nvim $env:LOCALAPPDATA\nvim.bak

# Clone this repo
git clone https://github.com/rubyaj24/nvim-setup $env:LOCALAPPDATA\nvim
```

</details>

<details>
<summary>macOS / Linux</summary>

```bash
# Backup existing config if any
mv ~/.config/nvim ~/.config/nvim.bak

# Clone this repo
git clone https://github.com/rubyaj24/nvim-setup ~/.config/nvim
```

</details>

Open Neovim — lazy.nvim will auto-install all plugins on first launch.

---

## Structure

```
nvim/
├── init.lua                  # Entry point
├── lua/
│   ├── config/
│   │   ├── init.lua          # Loads all config modules
│   │   ├── options.lua       # Vim options + min size warning
│   │   ├── keymaps.lua       # Global keymaps
│   │   ├── commands.lua      # Custom commands (Keymaps, Credits, OpenFolder)
│   │   └── lazy.lua          # Plugin manager bootstrap
│   └── plugins/
│       ├── colorscheme.lua   # tokyonight theme
│       ├── lualine.lua       # Statusline
│       ├── bufferline.lua    # Tab/buffer bar
│       ├── nvim-tree.lua     # File explorer
│       ├── telescope.lua     # Fuzzy finder
│       ├── treesitter.lua    # Syntax highlighting
│       ├── lsp.lua           # Mason + LSP servers
│       ├── completion.lua    # nvim-cmp + LuaSnip
│       ├── git.lua           # gitsigns + fugitive + lazygit
│       ├── ui.lua            # noice, which-key, notify, dressing
│       ├── devicons.lua      # File type icons
│       └── startup.lua       # Alpha dashboard
├── KEYMAPS.md                # Full keymap reference
└── CREDITS.md                # Plugin credits
```

---

## Key Bindings (Quick Reference)

Leader key = `Space`

| Key | Action |
|---|---|
| `<leader>e` | Toggle file explorer |
| `<leader>ff` | Find file |
| `<leader>fg` | Live grep |
| `<leader>of` | Open folder (fuzzy search) |
| `<leader>gg` | Open lazygit |
| `<leader>hk` | Keymaps picker |
| `<leader>hc` | Credits popup |
| `gd` | Go to definition |
| `K` | Hover docs |
| `<leader>ca` | Code actions |

Run `:Keymaps` or press `<leader>hk` for the full searchable list.

---

## LSP Servers (auto-installed via Mason)

`lua_ls` · `ts_ls` · `jsonls` · `html` · `cssls` · `bashls` · `pyright`

---

## Theme

[tokyonight](https://github.com/folke/tokyonight.nvim) — night variant

---

## Troubleshooting

### Icons showing as boxes or question marks (□ / ?)

**Issue:** Dev icons in NvimTree, bufferline, lualine, and the startup dashboard render as empty boxes or `?` characters.

**Cause:** The Nerd Font is installed on the system but the terminal emulator is not configured to use it. Without a Nerd Font active in the terminal, icon codepoints outside the standard ASCII range cannot be rendered.

**Resolution (Windows Terminal):**

Open Windows Terminal settings (`Ctrl+,`) → go to **Profiles → Defaults → Appearance** → set **Font face** to `JetBrainsMono Nerd Font`, then restart the terminal.

Or apply it directly via the settings file:

```powershell
$path = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$json = Get-Content $path -Raw | ConvertFrom-Json
$json.profiles.defaults | Add-Member -NotePropertyName 'font' -NotePropertyValue ([PSCustomObject]@{ face = "JetBrainsMono Nerd Font"; size = 12 }) -Force
$json | ConvertTo-Json -Depth 20 | Set-Content $path -Encoding UTF8
```

Restart Windows Terminal after running the command.

**Resolution (macOS — iTerm2):**

Preferences → Profiles → Text → Font → select `JetBrainsMono Nerd Font`.

**Resolution (Linux — any terminal):**

Set the terminal font to `JetBrainsMono Nerd Font` in its preferences, or if using a config file (e.g. Alacritty):

```yaml
font:
  normal:
    family: "JetBrainsMono Nerd Font"
```

---

## Credits

See `:Credits` or [CREDITS.md](CREDITS.md)
