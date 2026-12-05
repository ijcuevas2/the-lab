-- :completion (corfu +orderless) + :editor snippets
return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    lazy = true,
    config = function()
      local ls = require("luasnip")
      ls.config.setup({
        history = false,
        update_events = "TextChanged,TextChangedI",
        enable_autosnippets = true, -- e.g. "ii" -> "\item " in snippets/tex.lua
      })
      -- ~/.config/nvim/snippets/<filetype>.lua (ported from snippets/LaTeX-mode)
      require("luasnip.loaders.from_lua").lazy_load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
    end,
  },
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")
      local ls = require("luasnip")

      -- TAB while typing (+yas-expand-or-insert-spaces): expand a snippet key
      -- at point, else jump to the next snippet field, else insert two spaces
      -- (never a tab char or reindent; use <C-v><Tab> for a literal tab).
      local function smart_tab(fallback)
        if cmp.visible() then
          cmp.confirm({ select = true })
        elseif ls.expandable() then
          ls.expand()
        elseif ls.locally_jumpable(1) then
          ls.jump(1)
        elseif vim.api.nvim_get_mode().mode == "i" then
          local row, col = unpack(vim.api.nvim_win_get_cursor(0))
          vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { "  " })
          vim.api.nvim_win_set_cursor(0, { row, col + 2 })
        else
          fallback()
        end
      end

      -- (setq corfu-auto nil): no popup while typing; C-n/C-p open it
      -- (completion-at-point), then move through candidates once it's open.
      local function trigger_or(select)
        return function()
          if cmp.visible() then select({ behavior = cmp.SelectBehavior.Insert }) else cmp.complete() end
        end
      end

      cmp.setup({
        completion = { autocomplete = false },
        snippet = { expand = function(args) ls.lsp_expand(args.body) end },
        mapping = {
          ["<C-n>"] = cmp.mapping(trigger_or(cmp.select_next_item), { "i" }),
          ["<C-p>"] = cmp.mapping(trigger_or(cmp.select_prev_item), { "i" }),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<C-g>"] = cmp.mapping.abort(),
          ["<C-u>"] = cmp.mapping.scroll_docs(-4),
          ["<C-d>"] = cmp.mapping.scroll_docs(4),
          ["<Tab>"] = cmp.mapping(smart_tab, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then cmp.select_prev_item()
            elseif ls.locally_jumpable(-1) then ls.jump(-1)
            else fallback() end
          end, { "i", "s" }),
        },
        sources = cmp.config.sources({
          { name = "luasnip" },
          { name = "nvim_lsp" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },
}
