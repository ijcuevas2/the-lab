-- :tools magit, :ui (vc-gutter +pretty), :emacs vc
return {
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    dependencies = { "nvim-lua/plenary.nvim", "sindrets/diffview.nvim" },
    opts = {
      kind = "replace",
      integrations = { diffview = true, snacks = true },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(lhs, rhs, desc, mode)
          vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf, desc = desc })
        end
        map("]d", function() gs.nav_hunk("next") end, "Next hunk")
        map("[d", function() gs.nav_hunk("prev") end, "Previous hunk")
        map("<leader>g]", function() gs.nav_hunk("next") end, "Next hunk")
        map("<leader>g[", function() gs.nav_hunk("prev") end, "Previous hunk")
        map("<leader>gs", gs.stage_hunk, "Stage hunk")
        map("<leader>gr", gs.reset_hunk, "Revert hunk")
        map("<leader>gR", gs.reset_buffer, "Revert file")
        map("<leader>gp", gs.preview_hunk, "Preview hunk")
        map("<leader>gb", gs.blame, "Blame")
        map("<leader>gS", gs.stage_buffer, "Stage file")
      end,
    },
  },
}
