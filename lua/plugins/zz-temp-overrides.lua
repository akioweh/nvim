---@type LazySpec
return {
  { "dial.nvim", url = "https://github.com/akioweh/dial.nvim", optional = true, dev = false },
  { "sidekick.nvim", url = "https://github.com/akioweh/sidekick.nvim", optional = true, dev = false },
  { "snacks.nvim", url = "https://github.com/akioweh/snacks.nvim", optional = true, dev = false },
  { "codediff.nvim", url = "https://github.com/akioweh/codediff.nvim", optional = true, dev = false },
  { "catppuccin", url = "https://github.com/akioweh/catppuccin-nvim", optional = true, dev = false },

  -- We're moving off of Mason due to lack of updates/fixes.
  -- For jdtls, the LazyVim extra hardcodes a path to lombok.jar in a Mason path (integration with Lombok)...
  -- but we no longer have that, so we need un-set it.
  -- TODO: revert change OR find our own integration with Lombok
  {
    "nvim-jdtls",
    optional = true,
    opts = function(_, opts)
      opts.cmd = { "jdtls" }
    end,
  },
}
