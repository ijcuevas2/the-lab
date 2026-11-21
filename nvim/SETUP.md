# Neovim Setup

`init.lua` detects the OS and picks the PDF viewer automatically (Skim on macOS,
SumatraPDF on Windows, Zathura on Linux), so the same files work everywhere —
no manual edits needed. Follow the section for your platform.

- [macOS](#macos)
- [Windows (PowerShell)](#windows-powershell)
- [Key mappings](#key-mappings-quick-reference)

---

## macOS

### 1. Install Neovim and dependencies

```bash
brew install neovim
brew install ripgrep fd          # required by Telescope
brew install latexmk             # or install MacTeX which includes it
pip3 install pynvim              # required by UltiSnips
```

### 2. Install a Nerd Font

nvim-tree uses icons that require a Nerd Font. Download one from [nerdfonts.com](https://www.nerdfonts.com/), install it, and set it as your terminal font.

Example via Homebrew:
```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Then set `JetBrainsMono Nerd Font` (or whichever you chose) as your terminal's font.

### 3. Install a PDF viewer

This config uses **Skim** on macOS.

```bash
brew install --cask skim
```

Enable "Reload automatically" in Skim → Preferences → Sync so the PDF updates live while compiling.

### 4. Copy config files

```bash
mkdir -p ~/.config/nvim/UltiSnips
cp init.lua ~/.config/nvim/
cp lazy-lock.json ~/.config/nvim/
cp UltiSnips/tex.snippets ~/.config/nvim/UltiSnips/
```

### 5. Launch Neovim

```bash
nvim
```

lazy.nvim will bootstrap itself and install all plugins automatically on the first launch. Wait for it to finish, then restart Neovim.

### 6. Verify everything works

Run `:checkhealth` inside Neovim. It will flag any missing dependencies. Common ones to fix:

| Warning | Fix |
|---|---|
| `pynvim` not found | `pip3 install pynvim` |
| `ripgrep` not found | `brew install ripgrep` |
| `fd` not found | `brew install fd` |
| `latexmk` not found | `brew install latexmk` or install MacTeX |
| Nerd Font icons broken | Set a Nerd Font in your terminal preferences |

---

## Windows (PowerShell)

### 1. Install Neovim and dependencies

```powershell
winget install Neovim.Neovim               # needs 0.11+ for nvim-treesitter (main branch)
winget install Git.Git                     # lazy.nvim clones plugins with git
winget install BurntSushi.ripgrep.MSVC     # Telescope live grep
winget install sharkdp.fd                  # Telescope find files
winget install Python.Python.3.12          # UltiSnips needs Python 3
winget install MiKTeX.MiKTeX               # LaTeX distribution (includes latexmk)
winget install StrawberryPerl.StrawberryPerl  # latexmk is a Perl script; MiKTeX doesn't ship Perl
winget install zig.zig                     # C compiler for building treesitter parsers
```

If a package ID doesn't resolve, look it up with `winget search <name>`.
TeX Live is an alternative to MiKTeX + Strawberry Perl (it bundles Perl).

Then, in a **new** PowerShell window (so PATH updates apply):

```powershell
py -m pip install pynvim                   # required by UltiSnips
npm install -g tree-sitter-cli             # required by nvim-treesitter main (or: scoop install tree-sitter)
```

### 2. Install a Nerd Font

Download one from [nerdfonts.com](https://www.nerdfonts.com/) (e.g. JetBrainsMono), extract it,
select all `.ttf` files → right-click → **Install**. Then in Windows Terminal open
Settings → your PowerShell profile → Appearance → Font face, and pick `JetBrainsMono Nerd Font`.

### 3. Install a PDF viewer

This config uses **SumatraPDF** on Windows. It reloads the PDF automatically when it changes.

```powershell
winget install SumatraPDF.SumatraPDF
```

`init.lua` calls it as `SumatraPDF`, so make sure its install folder is on your PATH.
Check with `Get-Command SumatraPDF`; if that fails, add the folder (usually
`$env:LOCALAPPDATA\SumatraPDF`) to your user PATH.

### 4. Copy config files

On Windows, Neovim reads its config from `%LOCALAPPDATA%\nvim` (not `~/.config/nvim`).
Run this from the `nvim` directory of this repo:

```powershell
$cfg = "$env:LOCALAPPDATA\nvim"
New-Item -ItemType Directory -Force "$cfg\UltiSnips" | Out-Null
Copy-Item init.lua, lazy-lock.json $cfg
Copy-Item UltiSnips\tex.snippets "$cfg\UltiSnips\"
```

### 5. Launch Neovim

```powershell
nvim
```

lazy.nvim will bootstrap itself and install all plugins on the first launch. Wait for it to
finish (treesitter parsers compile in the background), then restart Neovim.

### 6. Verify everything works

Run `:checkhealth` inside Neovim. Common fixes on Windows:

| Warning | Fix |
|---|---|
| `pynvim` not found / no Python provider | `py -m pip install pynvim`; if still missing, add `vim.g.python3_host_prog = "C:/path/to/python.exe"` near the top of `init.lua` |
| `ripgrep` / `fd` not found | `winget install BurntSushi.ripgrep.MSVC sharkdp.fd`, then reopen the terminal |
| `latexmk` fails with a Perl error | Install Strawberry Perl (or switch to TeX Live) |
| Treesitter parser install fails | Make sure `zig` (or gcc/clang) and `tree-sitter` are on PATH |
| `,lv` doesn't open the PDF | `Get-Command SumatraPDF` must succeed — add its folder to PATH |
| Nerd Font icons broken | Set the Nerd Font in your Windows Terminal profile |

---

## Key mappings (quick reference)

| Key | Action |
|---|---|
| `<Space>e` | Toggle file explorer |
| `<Space>ff` | Find files (Telescope) |
| `<Space>fg` | Live grep (Telescope) |
| `,ll` | Compile LaTeX |
| `,lv` | View PDF (Skim / SumatraPDF / Zathura) |
| `,lk` | Stop compiler |
| `,lc` | Clean aux files |
| `,lt` | Open table of contents |
| `<Space>us` | Edit UltiSnips snippets |
| `<Tab>` | Expand / jump forward in snippet |
| `<Shift-Tab>` | Jump backward in snippet |
