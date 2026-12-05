local aug = vim.api.nvim_create_augroup("doom_port", { clear = true })
local au = function(ev, opts)
  opts.group = aug
  vim.api.nvim_create_autocmd(ev, opts)
end

-- :ui ophints -- flash the region an operator acted on (yanks).
au("TextYankPost", { callback = function() vim.hl.on_yank({ timeout = 200 }) end })

-- No auto-indentation, ever (electric-indent-mode -1, evil-auto-indent nil).
-- Some ftplugins turn these back on, so clear them after they've run.
au("FileType", {
  callback = function(ev)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      local bo = vim.bo[ev.buf]
      bo.autoindent, bo.smartindent, bo.cindent = false, false, false
      bo.indentexpr = ""
    end)
  end,
})

-- :ui popup -- help/man open as a bottom popup; q closes transient windows.
au("FileType", {
  pattern = { "help", "man" },
  callback = function()
    vim.cmd("wincmd J")
    vim.cmd("resize " .. math.floor(vim.o.lines * 0.35))
  end,
})
au("FileType", {
  pattern = { "help", "man", "qf", "checkhealth", "lspinfo", "notify", "startuptime", "git" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = ev.buf, silent = true })
  end,
})

-- Restore cursor position when reopening a file (Doom's saveplace).
au("BufReadPost", {
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- :editor whitespace +trim -- strip trailing whitespace on save. Like
-- ws-butler, never touch the whitespace right before the cursor, and skip
-- the .tex idle auto-saves below (they happen mid-typing).
au("BufWritePre", {
  callback = function(ev)
    if vim.b[ev.buf].autosaving or vim.bo[ev.buf].binary then return end
    if vim.bo[ev.buf].filetype == "diff" or vim.bo[ev.buf].filetype == "markdown" then return end
    local cur = vim.api.nvim_win_get_cursor(0)[1]
    local lines = vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false)
    for n, line in ipairs(lines) do
      if n ~= cur then
        local trimmed = line:gsub("%s+$", "")
        if trimmed ~= line then
          vim.api.nvim_buf_set_lines(ev.buf, n - 1, n, false, { trimmed })
        end
      end
    end
  end,
})

---------------------------------------------------------------------------
-- LaTeX (ports of the LaTeX-mode customisations in config.el)
---------------------------------------------------------------------------
au("FileType", {
  pattern = "tex",
  callback = function(ev)
    local buf = ev.buf
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true

    -- "ii" -> "\item " is a LuaSnip autosnippet now (snippets/tex.lua).

    -- auto-save-visited-mode, LaTeX buffers only: write the real file after
    -- 2s idle so latexmk -pvc (started by vimtex) recompiles.
    local timer = vim.uv.new_timer()
    local function save_later()
      timer:stop()
      timer:start(2000, 0, vim.schedule_wrap(function()
        if not vim.api.nvim_buf_is_valid(buf) or not vim.bo[buf].modified then return end
        if vim.bo[buf].buftype ~= "" or vim.api.nvim_buf_get_name(buf) == "" then return end
        vim.b[buf].autosaving = true
        pcall(vim.api.nvim_buf_call, buf, function() vim.cmd("silent update") end)
        vim.b[buf].autosaving = false
      end))
    end
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, { group = aug, buffer = buf, callback = save_later })
    vim.api.nvim_create_autocmd("BufWipeout", {
      group = aug, buffer = buf, once = true,
      callback = function() timer:stop(); timer:close() end,
    })
  end,
})
