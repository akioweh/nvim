-- default ftplugin maps j->gj and k->gk and conflicts with our custom mappings
vim.keymap.del("n", "j", { buffer = true })
vim.keymap.del("n", "k", { buffer = true })

-- pre-formatted man pages don't have consistent indent levels (although usually 5 or 7)...
-- but this works well enough
vim.bo.shiftwidth = 1
vim.wo.foldnestmax = 1
