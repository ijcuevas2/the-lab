# Neovim config: backup & restore

A Neovim port of my Doom Emacs setup (SPC leader, snacks pickers, Neogit,
vimtex + continuous latexmk, LuaSnip LaTeX snippets, orgmode).

```
nvim/
├── config/          the config itself; it becomes ~/.config/nvim or %LOCALAPPDATA%\nvim
│   ├── init.lua
│   ├── lazy-lock.json   pinned plugin versions
│   ├── lua/config/      options, keymaps, autocmds, lazy bootstrap
│   ├── lua/plugins/     plugin specs
│   └── snippets/        LuaSnip snippets (tex.lua)
├── install.sh       restore on macOS / Linux
└── install.ps1      restore on Windows
```

The same files run on all three systems. The only OS-specific part is the
PDF viewer, which `lua/plugins/lang.lua` picks automatically: **Skim** on
macOS, **SumatraPDF** on Windows, **zathura** on Linux.

**Neovim 0.11 or newer is required** (the config uses `vim.lsp.config`,
`vim.hl`, `vim.diagnostic.jump`). It was backed up from 0.12.4.

- [macOS](#macos) · [Linux](#linux) · [Windows](#windows-powershell) · [After installing](#after-installing) · [Updating the backup](#updating-the-backup)

---

## macOS

```bash
brew install neovim git ripgrep fd node tree-sitter
brew install --cask mactex-no-gui skim font-jetbrains-mono-nerd-font
```

- In Skim → Settings → Sync, tick **Check for file changes** / **Reload automatically**.
- Set *JetBrainsMono Nerd Font* as your terminal font.
- The Xcode command-line tools (`xcode-select --install`) supply the C compiler
  that tree-sitter parsers need.

```bash
cd the-lab/nvim
./install.sh          # or ./install.sh --link
```

## Linux

Debian/Ubuntu (other distros have the same packages, sometimes under other names):

```bash
sudo apt install git ripgrep fd-find build-essential unzip curl nodejs npm \
                 latexmk texlive-latex-extra zathura zathura-pdf-poppler
```

- Distro `neovim` packages are often older than 0.11. Use the release tarball or
  AppImage from <https://github.com/neovim/neovim/releases>, or `brew install neovim`.
- On Debian/Ubuntu `fd` is installed as `fdfind`. Link it: `ln -s $(which fdfind) ~/.local/bin/fd`.
- Optional, for tree-sitter parsers: `npm install -g tree-sitter-cli`.
- Install a Nerd Font from <https://www.nerdfonts.com/> and set it in your terminal.

```bash
cd the-lab/nvim
./install.sh          # or ./install.sh --link
```

## Windows (PowerShell)

```powershell
winget install Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC sharkdp.fd OpenJS.NodeJS.LTS
winget install MiKTeX.MiKTeX StrawberryPerl.StrawberryPerl SumatraPDF.SumatraPDF
winget install DEVCOM.JetBrainsMonoNerdFont
```

- `latexmk` is a Perl script, which is why Strawberry Perl is installed. In MiKTeX
  Console, install the `latexmk` package and turn on installing missing packages automatically.
- Make sure `SumatraPDF.exe` is on your `PATH` (`where.exe SumatraPDF` should find it).
  If it isn't, add its install folder, usually `%LOCALAPPDATA%\SumatraPDF`.
- Optional, for tree-sitter parsers: `winget install zig.zig` (or another C compiler)
  and `npm install -g tree-sitter-cli`.
- Set *JetBrainsMono Nerd Font* in Windows Terminal → Settings → Profile → Appearance.

```powershell
cd the-lab\nvim
.\install.ps1         # or .\install.ps1 -Link
```

Config lives in `%LOCALAPPDATA%\nvim`, plugins in `%LOCALAPPDATA%\nvim-data`.

---

## After installing

1. Run `nvim`. lazy.nvim clones itself and installs every plugin. Wait for it
   to finish, then restart.
2. Run `:Lazy restore` to pin plugins to the exact commits in `lazy-lock.json`.
3. Mason installs the language servers (`texlab`, `lua_ls`, plus `bashls` when
   `npm` is available) the first time you open a file.
4. Run `:checkhealth` and fix anything it flags in red.
5. Notes/agenda keys (`SPC n f`, `SPC o a`) expect a `~/org` folder.

## Updating the backup

After changing the config on a machine, copy it back into the repo and commit.
(With `--link` / `-Link` installs there's nothing to copy: edits already land in the repo.)

```bash
# macOS / Linux
rsync -a --delete ~/.config/nvim/ the-lab/nvim/config/
```

```powershell
# Windows
robocopy "$env:LOCALAPPDATA\nvim" the-lab\nvim\config /MIR
```
