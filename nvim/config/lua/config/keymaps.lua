local map = vim.keymap.set

---------------------------------------------------------------------------
-- Ports of the custom bindings in config.el
---------------------------------------------------------------------------

-- "zt" keeps up to 6 lines of context above the cursor line
-- (+evil-scroll-line-to-top-with-context). A count still works: 12zt.
map({ "n", "x" }, "zt", "zt6<C-y>", { desc = "Scroll line to top (6 lines context)" })

-- Insert-mode C-e / C-y scroll the window one line, like in normal mode
-- (instead of Vim's copy-char-from-line-below/above).
map("i", "<C-e>", function() vim.cmd([[exe "normal! \<C-e>"]]) end, { desc = "Scroll line down" })
map("i", "<C-y>", function() vim.cmd([[exe "normal! \<C-y>"]]) end, { desc = "Scroll line up" })

-- s/S/f/F/t/T are already vanilla Vim (evil-snipe removed) -- nothing to do.
-- TAB and C-n/C-p in insert mode live in plugins/completion.lua.

---------------------------------------------------------------------------
-- Doom-style SPC leader bindings (:config default +bindings)
---------------------------------------------------------------------------
local function pick(name, opts)
  return function() Snacks.picker[name](opts) end
end

-- Top level
map("n", "<leader><leader>", pick("files"), { desc = "Find file in project" })
map("n", "<leader>.", function() Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") }) end, { desc = "Find file" })
map("n", "<leader>,", pick("buffers"), { desc = "Switch buffer" })
map("n", "<leader>/", pick("grep"), { desc = "Search project" })
map("n", "<leader>:", pick("commands"), { desc = "M-x" })
map("n", "<leader>'", pick("resume"), { desc = "Resume last search" })
map("n", "<leader>x", function() Snacks.scratch() end, { desc = "Pop up scratch buffer" })
map("n", "<leader>`", "<C-^>", { desc = "Switch to last buffer" })
map("n", "<leader>w", "<C-w>", { desc = "+window", remap = true })

-- f: file
map("n", "<leader>ff", function() Snacks.picker.files({ cwd = vim.fn.expand("%:p:h") }) end, { desc = "Find file" })
map("n", "<leader>fF", pick("files", { hidden = true, ignored = true }), { desc = "Find file (incl. hidden)" })
map("n", "<leader>fr", pick("recent"), { desc = "Recent files" })
map("n", "<leader>fs", "<Cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>fS", ":saveas ", { desc = "Save file as..." })
map("n", "<leader>fp", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, { desc = "Browse private config" })
map("n", "<leader>fy", function()
  local p = vim.fn.expand("%:p"); vim.fn.setreg("+", p); vim.notify("Copied " .. p)
end, { desc = "Yank file path" })
map("n", "<leader>fR", function() Snacks.rename.rename_file() end, { desc = "Rename/move file" })

-- b: buffer
map("n", "<leader>bb", pick("buffers"), { desc = "Switch buffer" })
map("n", "<leader>bk", function() Snacks.bufdelete() end, { desc = "Kill buffer" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Kill buffer" })
map("n", "<leader>bK", function() Snacks.bufdelete.all() end, { desc = "Kill all buffers" })
map("n", "<leader>bO", function() Snacks.bufdelete.other() end, { desc = "Kill other buffers" })
map("n", "<leader>bn", "<Cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bp", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>bN", "<Cmd>enew<CR>", { desc = "New empty buffer" })
map("n", "<leader>bs", "<Cmd>write<CR>", { desc = "Save buffer" })
map("n", "<leader>br", "<Cmd>edit!<CR>", { desc = "Revert buffer" })
map("n", "<leader>bx", function() Snacks.scratch() end, { desc = "Scratch buffer" })

-- s: search
map("n", "<leader>ss", pick("lines"), { desc = "Search buffer" })
map("n", "<leader>sb", pick("lines"), { desc = "Search buffer" })
map("n", "<leader>sp", pick("grep"), { desc = "Search project" })
map("n", "<leader>sd", function() Snacks.picker.grep({ cwd = vim.fn.expand("%:p:h") }) end, { desc = "Search current directory" })
map({ "n", "x" }, "<leader>s*", pick("grep_word"), { desc = "Search symbol at point in project" })
map("n", "<leader>si", pick("lsp_symbols"), { desc = "Jump to symbol" })
map("n", "<leader>sm", pick("marks"), { desc = "Jump to mark" })
map("n", "<leader>sj", pick("jumps"), { desc = "Jump list" })
map("n", "<leader>sr", pick("registers"), { desc = "Registers" })
map("n", "<leader>su", "<Cmd>UndotreeToggle<CR>", { desc = "Undo history" })

-- h: help
map("n", "<leader>hh", pick("help"), { desc = "Help" })
map("n", "<leader>hk", pick("keymaps"), { desc = "Describe key" })
map("n", "<leader>hm", pick("man"), { desc = "Man page" })
map("n", "<leader>ht", pick("colorschemes"), { desc = "Load theme" })
map("n", "<leader>hn", function() Snacks.notifier.show_history() end, { desc = "Messages" })

-- p: project
map("n", "<leader>pp", pick("projects"), { desc = "Switch project" })
map("n", "<leader>pf", pick("files"), { desc = "Find file in project" })
map("n", "<leader>pr", function() Snacks.picker.recent({ filter = { cwd = true } }) end, { desc = "Recent project files" })

-- o: open
map("n", "<leader>ot", function() Snacks.terminal.toggle() end, { desc = "Toggle terminal popup" })
map("n", "<leader>oT", function() Snacks.terminal.open(nil, { win = { position = "current" } }) end, { desc = "Open terminal here" })
map("n", "<leader>o-", "<Cmd>Oil<CR>", { desc = "Dired" })
map("n", "<leader>op", function() Snacks.explorer() end, { desc = "Project sidebar" })
-- <leader>oa (org agenda) and <leader>X (org capture) are set in plugins/lang.lua

-- g: git
map("n", "<leader>gg", "<Cmd>Neogit<CR>", { desc = "Magit status" })
map("n", "<leader>gl", pick("git_log"), { desc = "Git log" })
map("n", "<leader>gL", pick("git_log_file"), { desc = "Git log (file)" })
map("n", "<leader>gB", function() Snacks.git.blame_line() end, { desc = "Blame line" })
map("n", "<leader>go", function() Snacks.gitbrowse() end, { desc = "Browse at remote" })
-- hunk bindings (]d, SPC g s/r ...) are in plugins/git.lua

-- c: code (buffer-local LSP bits are in plugins/lsp.lua)
map("n", "<leader>cx", pick("diagnostics_buffer"), { desc = "List errors (buffer)" })
map("n", "<leader>cX", pick("diagnostics"), { desc = "List errors (project)" })

-- t: toggle
map("n", "<leader>tl", function() vim.o.number = not vim.o.number end, { desc = "Line numbers" })
map("n", "<leader>tw", function() vim.wo.wrap = not vim.wo.wrap end, { desc = "Soft line wrapping" })
map("n", "<leader>ts", function() vim.wo.spell = not vim.wo.spell end, { desc = "Spell checker" })
map("n", "<leader>tf", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "Syntax checker" })

-- q: quit/session
map("n", "<leader>qq", "<Cmd>confirm qall<CR>", { desc = "Quit" })
map("n", "<leader>qQ", "<Cmd>qall!<CR>", { desc = "Quit without saving" })
map("n", "<leader>qs", function() require("persistence").save() end, { desc = "Save session" })
map("n", "<leader>ql", function() require("persistence").load({ last = true }) end, { desc = "Restore last session" })
map("n", "<leader>qL", function() require("persistence").select() end, { desc = "Restore session..." })

-- TAB: workspaces (tab pages)
map("n", "<leader><Tab><Tab>", function()
  local names = {}
  for n = 1, vim.fn.tabpagenr("$") do
    local win = vim.fn.tabpagewinnr(n)
    local buf = vim.fn.tabpagebuflist(n)[win]
    names[#names + 1] = string.format("[%d] %s", n, vim.fn.fnamemodify(vim.fn.bufname(buf), ":t"))
  end
  vim.notify(table.concat(names, "   "), vim.log.levels.INFO, { title = "Workspaces" })
end, { desc = "Display workspaces" })
map("n", "<leader><Tab>n", "<Cmd>tabnew<CR>", { desc = "New workspace" })
map("n", "<leader><Tab>d", "<Cmd>tabclose<CR>", { desc = "Delete workspace" })
map("n", "<leader><Tab>]", "<Cmd>tabnext<CR>", { desc = "Next workspace" })
map("n", "<leader><Tab>[", "<Cmd>tabprevious<CR>", { desc = "Previous workspace" })
map("n", "<leader><Tab>`", "<Cmd>tabnext #<CR>", { desc = "Last workspace" })
for n = 1, 9 do
  map("n", "<leader><Tab>" .. n, "<Cmd>tabnext " .. n .. "<CR>", { desc = "Workspace " .. n })
end

-- n: notes
map("n", "<leader>nf", function() Snacks.picker.files({ cwd = vim.fn.expand("~/org") }) end, { desc = "Find file in notes" })
map("n", "<leader>ns", function() Snacks.picker.grep({ cwd = vim.fn.expand("~/org") }) end, { desc = "Search notes" })

-- Terminal: Esc Esc leaves terminal mode (vterm's C-c C-z equivalent)
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
