---@type LazySpec
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      window = {
        width = 28,
        mappings = {
          ["j"] = function(state)
            local node = state.tree:get_node()
            require("neo-tree.ui.renderer").focus_node(state, node:get_parent_id())
          end,
          ["d"] = "trash",
          ["gx"] = {
            function(state)
              require("lazy.util").open(state.tree:get_node().path, { system = true })
            end,
            desc = "Open with System Application",
          },
        },
      },
      source_selector = {
        winbar = true,
        statusline = true,
      },
      default_component_configs = {
        indent = { with_expanders = true },
      },
      filesystem = {
        hijack_netrw_behavior = "open_current",
      },
    },
  },
  {
    "antosha417/nvim-lsp-file-operations",
    main = "lsp-file-operations",
    dependencies = {
      {
        "nvim-neo-tree/neo-tree.nvim",
        opts = {
          -- HACK: Lazyvim-temp;
          -- remove LazyVim's Snacks.rename handlers in favor of nvim-lsp-file-operations
          event_handlers = {},
        },
      },
    },
    opts = {},
    -- NOTE: we also need to advertise client capabilities, but LazyVim does this currently
  },
}
