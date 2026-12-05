-- :ui doom, dashboard, modeline, hl-todo, popup, workspaces + which-key
local header = table.concat({
  [[██████╗  ██████╗  ██████╗ ███╗   ███╗]],
  [[██╔══██╗██╔═══██╗██╔═══██╗████╗ ████║]],
  [[██║  ██║██║   ██║██║   ██║██╔████╔██║]],
  [[██║  ██║██║   ██║██║   ██║██║╚██╔╝██║]],
  [[██████╔╝╚██████╔╝╚██████╔╝██║ ╚═╝ ██║]],
  [[╚═════╝  ╚═════╝  ╚═════╝ ╚═╝     ╚═╝]],
  [[                                     ]],
  [[            N E O V I M              ]],
}, "\n")

return {
  -- (setq doom-theme 'doom-one)
  {
    "NTBBloodbath/doom-one.nvim",
    lazy = false,
    priority = 1000,
    init = function()
      vim.g.doom_one_cursor_coloring = false
      vim.g.doom_one_terminal_colors = true
      vim.g.doom_one_italic_comments = false
      vim.g.doom_one_enable_treesitter = true
      vim.g.doom_one_diagnostics_text_color = false
      vim.g.doom_one_transparent_background = false
      vim.g.doom_one_plugin_neogit = true
      vim.g.doom_one_plugin_gitsigns = true
      vim.g.doom_one_plugin_whichkey = true
      vim.g.doom_one_plugin_indent_blankline = false
    end,
    config = function()
      if not pcall(vim.cmd.colorscheme, "doom-one") then vim.cmd.colorscheme("habamax") end
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- dashboard, pickers (vertico), terminal (vterm), notifications, scratch...
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 900,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      notifier = { enabled = true },
      input = { enabled = true },
      picker = {
        enabled = true,
        layout = { preset = "ivy" }, -- vertico-style bottom minibuffer
        matcher = { fuzzy = true, smartcase = true }, -- ~ orderless
      },
      explorer = { enabled = true, replace_netrw = false },
      terminal = { win = { position = "bottom", height = 0.35 } },
      dashboard = {
        enabled = true,
        preset = {
          header = header,
          keys = {
            { icon = "\u{f0e2} ", key = "l", desc = "Reload last session", action = function() require("persistence").load({ last = true }) end },
            { icon = "\u{f073} ", key = "a", desc = "Open org-agenda", action = function() require("orgmode").action("agenda.prompt") end },
            { icon = "\u{f1da} ", key = "r", desc = "Recently opened files", action = ":lua Snacks.picker.recent()" },
            { icon = "\u{f07c} ", key = "p", desc = "Open project", action = ":lua Snacks.picker.projects()" },
            { icon = "\u{f013} ", key = "c", desc = "Open private configuration", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
            { icon = "\u{f1b2} ", key = "L", desc = "Plugins (Lazy)", action = ":Lazy" },
            { icon = "\u{f011} ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
    },
  },

  -- :ui modeline
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = { theme = "auto", globalstatus = true, component_separators = "", section_separators = "" },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff" },
        lualine_c = { { "filename", path = 1 }, "diagnostics" },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- :ui hl-todo
  { "folke/todo-comments.nvim", event = "VeryLazy", dependencies = { "nvim-lua/plenary.nvim" }, opts = {} },

  -- SPC key hints
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "classic",
      spec = {
        { "<leader><Tab>", group = "workspace" },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "file" },
        { "<leader>g", group = "git" },
        { "<leader>h", group = "help" },
        { "<leader>m", group = "<localleader>" },
        { "<leader>n", group = "notes" },
        { "<leader>o", group = "open" },
        { "<leader>p", group = "project" },
        { "<leader>q", group = "quit/session" },
        { "<leader>s", group = "search" },
        { "<leader>t", group = "toggle" },
        { "<leader>w", group = "window" },
      },
    },
  },
}
