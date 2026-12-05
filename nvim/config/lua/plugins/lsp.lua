-- :checkers syntax, :tools lookup -- via the built-in LSP client
local servers = { "texlab", "lua_ls" }
if vim.fn.executable("npm") == 1 then table.insert(servers, "bashls") end

vim.diagnostic.config({
  underline = true,
  severity_sort = true,
  virtual_text = { current_line = true, spacing = 2 },
  float = { border = "rounded" },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local function map(lhs, rhs, desc, mode)
      vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    -- Doom: gd definition, gD references, K docs (built in)
    map("gd", function() Snacks.picker.lsp_definitions() end, "Jump to definition")
    map("gD", function() Snacks.picker.lsp_references() end, "Jump to references")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
    map("<leader>cr", vim.lsp.buf.rename, "LSP rename")
    map("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
    map("<leader>cd", function() Snacks.picker.lsp_definitions() end, "Jump to definition")
    map("<leader>cD", function() Snacks.picker.lsp_references() end, "Jump to references")
    map("<leader>ci", function() Snacks.picker.lsp_implementations() end, "Find implementations")
    map("<leader>ck", vim.lsp.buf.hover, "Jump to documentation")
  end,
})

-- Doom: ]e / [e next/previous error
vim.keymap.set("n", "]e", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next error" })
vim.keymap.set("n", "[e", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous error" })

return {
  { "mason-org/mason.nvim", cmd = "Mason", opts = {} },
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "hrsh7th/cmp-nvim-lsp" },
    config = function()
      vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
      require("mason").setup()
      require("mason-lspconfig").setup({ ensure_installed = servers }) -- auto-enables them
    end,
  },
  -- Lua LSP knows about the Neovim API when editing this config
  { "folke/lazydev.nvim", ft = "lua", opts = {} },
}
