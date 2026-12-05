-- Doom uses SPC as leader and SPC m as localleader.
vim.g.mapleader = " "
vim.g.maplocalleader = " m"

-- .tex is always LaTeX (AUCTeX's LaTeX-mode), never plain TeX.
vim.g.tex_flavor = "latex"

local o = vim.opt

-- (setq display-line-numbers-type t): absolute line numbers.
o.number = true
o.relativenumber = false

o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.ignorecase = true
o.smartcase = true
o.signcolumn = "yes"
o.splitright = true
o.splitbelow = true
o.confirm = true
o.showmode = false -- the modeline shows it
o.updatetime = 250
o.timeoutlen = 400
o.scrolloff = 0 -- Emacs' scroll-margin is 0
o.cursorline = true
o.colorcolumn = "130" -- visual line-length marker
o.showtabline = 1 -- tabs are "workspaces"; show the bar only when there are several

-- :emacs undo -- persistent undo history.
o.undofile = true

-- :editor whitespace +guess -- vim-sleuth guesses these per file.
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2

-- (electric-indent-mode -1) + (setq evil-auto-indent nil): no automatic
-- indentation anywhere -- not on <CR>, not on o/O. See also the FileType
-- autocmd in autocmds.lua, which stops ftplugins re-enabling it.
o.autoindent = false
o.smartindent = false
o.cindent = false
o.indentexpr = ""

-- :editor fold -- everything starts unfolded.
o.foldmethod = "indent"
o.foldlevelstart = 99

-- vi-tilde-fringe is Vim's native "~" past end of buffer.
o.fillchars = { eob = "~" }
