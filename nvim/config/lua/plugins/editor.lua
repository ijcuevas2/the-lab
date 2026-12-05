-- :editor evil, fold, whitespace, snippets(see completion.lua) / :emacs dired, undo / :config smartparens
return {
  -- evil-surround (ys/cs/ds, S in visual)
  { "kylechui/nvim-surround", event = "VeryLazy", opts = {} },

  -- evil-escape: "jk" leaves insert mode, like Doom's default
  {
    "max397574/better-escape.nvim",
    event = "InsertEnter",
    opts = {
      default_mappings = false,
      mappings = { i = { j = { k = "<Esc>" } } },
    },
  },

  -- smartparens. "$" is not auto-paired (matches the smartparens-latex override).
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      local npairs = require("nvim-autopairs")
      npairs.setup({ check_ts = false })
      -- LaTeX inline math: "\(" -> "\(|\)" (cursor after the opening "\(").
      -- Longer start pairs win over the plain "(" rule.
      npairs.add_rule(require("nvim-autopairs.rule")("\\(", "\\)", { "tex", "plaintex", "latex" }))
    end,
  },

  -- whitespace +guess
  { "tpope/vim-sleuth", lazy = false },

  -- :emacs undo -- undo-tree visualiser (SPC s u)
  { "mbbill/undotree", cmd = "UndotreeToggle" },

  -- :ui workspaces -- session persistence (SPC q l / SPC q s)
  { "folke/persistence.nvim", event = "BufReadPre", opts = {} },

  -- :emacs dired (+ tramp: open oil-ssh://host/path)
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      default_file_explorer = true,
      columns = { "permissions", "size", "mtime", "icon" },
      view_options = { show_hidden = true },
      keymaps = { ["-"] = "actions.parent", ["q"] = "actions.close" },
    },
  },
}
