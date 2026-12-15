---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    keys = {
      {
        "<M-f>",
        function()
          require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
        end,
        desc = "Swap parameter with next",
      },
      {
        "<M-s>",
        function()
          require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
        end,
        desc = "Swap parameter with previous",
      },
      {
        "<M-f>",
        function()
          vim.api.nvim_feedkeys(vim.keycode("<C-o>"), "n", false)
          require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
        end,
        mode = { "i" },
        desc = "Swap parameter with next",
      },
      {
        "<M-s>",
        function()
          vim.api.nvim_feedkeys(vim.keycode("<C-o>"), "n", false)
          require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
        end,
        mode = { "i" },
        desc = "Swap parameter with previous",
      },
    },
    opts = {},
  },
}
