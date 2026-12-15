---@type LazySpec
return {
  {
    "cshuaimin/ssr.nvim",
    lazy = false, -- self-lazy (config does not load)
    keys = {
      {
        "<leader>sf",
        function()
          require("ssr").open()
        end,
        mode = { "n", "x" },
        desc = "Structural Search and Replace",
      },
    },
    opts = {},
  },
}
