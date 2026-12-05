-- :lang latex +latexmk, org, markdown, sh  /  :tools pdf
-- PDF viewer per OS: Skim on macOS, SumatraPDF on Windows, zathura elsewhere.
local is_mac = vim.fn.has("mac") == 1
local is_win = vim.fn.has("win32") == 1

-- Lines that name the documents currently open in the viewer (empty if it
-- isn't running). Never launches the viewer itself.
local function viewer_open_docs()
  if is_mac then
    if vim.fn.systemlist({ "pgrep", "-x", "Skim" })[1] == nil then return {} end
    return vim.fn.systemlist({ "osascript", "-e", 'tell application "Skim" to get name of documents' })
  elseif is_win then
    -- The SumatraPDF window title contains the file name.
    return vim.fn.systemlist({ "tasklist", "/V", "/NH", "/FO", "CSV", "/FI", "IMAGENAME eq SumatraPDF.exe" })
  else
    return vim.fn.systemlist({ "pgrep", "-a", "zathura" })
  end
end

local function vimtex_pdf_visible()
  -- Is the viewer already showing this document's PDF? (+latex-pdf-follow-edit-h
  -- only scrolls an *open* viewer and never pops a new one.)
  local ok, pdf = pcall(vim.api.nvim_eval, "b:vimtex.compiler.get_file('pdf')")
  if not ok or pdf == "" then return false end
  local name = vim.fn.fnamemodify(pdf, ":t")
  for _, line in ipairs(viewer_open_docs()) do
    if line:find(name, 1, true) then return true end
  end
  return false
end

return {
  {
    "lervag/vimtex",
    lazy = false, -- vimtex must not be lazy-loaded
    init = function()
      -- :tools pdf (all three auto-reload the PDF on change)
      if is_mac then
        vim.g.vimtex_view_method = "skim"
      elseif is_win then
        vim.g.vimtex_view_general_viewer = "SumatraPDF"
        vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"
      else
        vim.g.vimtex_view_method = "zathura"
      end
      vim.g.vimtex_view_automatic = 0 -- compiling never opens a viewer by itself
      vim.g.vimtex_indent_enabled = 0 -- (setq yas-indent-line 'nothing) / no electric indent
      vim.g.vimtex_imaps_enabled = 0
      vim.g.vimtex_quickfix_open_on_warning = 0
      vim.g.vimtex_compiler_method = "latexmk" -- latexmk -pvc -synctex=1 (continuous)
      vim.g.vimtex_mappings_prefix = "<localleader>l"
    end,
    config = function()
      local grp = vim.api.nvim_create_augroup("doom_port_vimtex", { clear = true })

      -- auctex-cont-latexmk-mode: start continuous latexmk for every LaTeX buffer.
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "VimtexEventInitPost",
        callback = function()
          vim.cmd("if !b:vimtex.compiler.is_running() | call b:vimtex.compiler.start() | endif")
        end,
      })

      -- Follow the last edit in the PDF after each recompile (SyncTeX forward
      -- search), but only if the viewer is already open.
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "VimtexEventCompileSuccess",
        callback = function()
          if vim.b.vimtex and vimtex_pdf_visible() then vim.cmd("silent VimtexView") end
        end,
      })

      -- Doom's LaTeX localleader keys
      vim.api.nvim_create_autocmd("FileType", {
        group = grp,
        pattern = "tex",
        callback = function(ev)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", "<localleader>" .. lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("v", "<Cmd>VimtexView<CR>", "View PDF")
          map("c", "<Cmd>VimtexCompile<CR>", "Toggle continuous compile")
          map("e", "<Cmd>VimtexErrors<CR>", "Show errors")
          map("t", "<Cmd>VimtexTocToggle<CR>", "Table of contents")
          map("k", "<Cmd>VimtexClean<CR>", "Clean aux files")
        end,
      })
    end,
  },

  -- :lang org  (org-directory "~/org/")
  {
    "nvim-orgmode/orgmode",
    event = "VeryLazy",
    ft = { "org" },
    opts = {
      org_agenda_files = "~/org/**/*",
      org_default_notes_file = "~/org/notes.org",
      mappings = {
        prefix = "<localleader>",
        global = { org_agenda = "<leader>oa", org_capture = "<leader>X" },
      },
    },
  },

  -- tree-sitter highlighting/folding where a parser exists. LaTeX keeps
  -- vimtex's syntax (its math-zone detection drives the $...$ snippets).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      if vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install({ "bash", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "bibtex" })
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("doom_port_ts", { clear = true }),
        callback = function(ev)
          if ev.match == "tex" or ev.match == "org" then return end
          if pcall(vim.treesitter.start, ev.buf) then
            vim.wo.foldmethod = "expr"
            vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
      })
    end,
  },
}
