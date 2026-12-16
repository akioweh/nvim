---@type LazySpec
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    init = function()
      vim.g.loaded_nvim_dir_plugin = 1
    end,
    opts = {
      window = {
        width = 28,
        mappings = {
          ["j"] = function(state)
            local node = state.tree:get_node()
            require("neo-tree.ui.renderer").focus_node(state, node:get_parent_id())
          end,
          ["L"] = {
            -- recursive expand/collapse
            -- when on leaf, jump to parent and collapse
            function(state)
              local tree = state.tree
              local node = tree:get_node()
              if not node then
                return
              end
              -- expand
              local is_branch = require("neo-tree.utils").is_expandable(node)
              if is_branch and not node:is_expanded() then
                require("neo-tree.ui.renderer").position.set(state, node:get_id()) -- prevent cursor jumps
                state.commands.expand_all_subnodes(state, node)
                return
              end
              -- collapse
              local id = is_branch and node:get_id() or node:get_parent_id()
              if id then
                local renderer = require("neo-tree.ui.renderer")
                renderer.collapse_all_nodes(tree, id)
                if state.explicitly_opened_nodes then
                  state.explicitly_opened_nodes[id] = nil
                end
                renderer.redraw(state)
                renderer.focus_node(state, id)
              end
            end,
            desc = "Toggle Subtree Recursively",
          },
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
