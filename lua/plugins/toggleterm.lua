---@type LazySpec
return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = {
      -- NOTE: lazy.nvim's command handlers always register as range-commands,
      -- but TermExec, TermSelect, and ToggleTerm are count-commands,
      -- so first invocation will error.
      -- Needs upstream fix.
      "TermExec",
      "TermSelect",
      "ToggleTerm",
      "ToggleTermSendCurrentLine",
      "ToggleTermSendVisualLines",
      "ToggleTermSendVisualSelection",
      "ToggleTermSetName",
      "ToggleTermToggleAll",
    },
    keys = {
      { "<M-t>", mode = { "n", "i" }, desc = "ToggleTerm" },
    },
    opts = {
      open_mapping = "<M-t>",
      winbar = {
        enabled = true,
      },
    },
  },
  {
    "folke/snacks.nvim",
    optional = true,
    opts = {
      terminal = { enabled = false },
    },
  },
}
