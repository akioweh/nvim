---@type LazySpec
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavor = "mocha",
      -- transparent_background = true,
      auto_integrations = true,
      custom_highlights = function(colors)
        local blend = require("catppuccin.utils.colors").blend
        local read = blend(colors.green, colors.surface1, 0.10)
        local write = blend(colors.red, colors.surface1, 0.10)
        local removed = blend(colors.red, colors.base, 0.18)
        local removed_line_no = { fg = colors.text, bg = blend(colors.text, removed, 0.10) }
        return {
          -- default fold style is too distracting; make it more subtle
          Folded = { bg = blend(colors.surface1, colors.base, 0.25), style = { "dim", "italic" } },

          -- diff colors (GitSigns, Snacks, Codediff)
          DiffDelete = { bg = colors.mantle }, -- reassign builtin color ("void" line)
          DiffRemovedLine = { bg = removed }, -- new custom color for non-void deleted lines
          DiffRemovedLineNr = removed_line_no, -- new custom color for deleted line numbers
          GitSignsDeletePreview = { link = "DiffRemovedLine" },
          GitSignsDeleteVirtLn = { link = "DiffRemovedLine" },
          GitSignsVirtLnum = { link = "LineNr" }, -- this is for Deleted lines; set to normal since there isn't one for Added lines
          SnacksDiffDelete = { link = "DiffRemovedLine" },
          SnacksDiffDeleteLineNr = { link = "DiffRemovedLineNr" },
          SnacksGhDiffDelete = { link = "DiffRemovedLine" },
          SnacksGhDiffDeleteLineNr = { link = "DiffRemovedLineNr" },
          SidekickDiffDelete = { link = "DiffRemovedLine" },
          RenderMarkdownH4Bg = { link = "DiffRemovedLine" },

          -- lsp document highlight
          -- (groups are builtin, but catppuccin doesn't differentiate between read/write/text)
          LspReferenceRead = { bg = read },
          LspReferenceWrite = { bg = write },

          -- scrollbar.nvim
          LspReferenceTextMark = { fg = colors.surface1 },
          LspReferenceReadMark = { fg = read },
          LspReferenceWriteMark = { fg = write },
        }
      end,
    },
  },
  {
    "akioweh/LazyVim",
    opts = {
      colorscheme = "catppuccin-nvim",
    },
  },
}
