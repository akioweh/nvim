--- Automagically remap keys in operator-pending modes
--- if you map them in normal mode (and they're an operator).
---
--- E.g., `nnoremap d X` means `XX` will behave like `dd`,
--- even though the second `X is pressed in operator-pending mode,
--- and you didn't do `onoremap X d` yourself.
local M = {}

local temp_map ---@type { buf: integer, lhs: string }?
local augroup = vim.api.nvim_create_augroup("asdfasdf", { clear = true })

function M.enable()
  vim.api.nvim_clear_autocmds({ group = augroup })
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = augroup,
    callback = function()
      local was_pending = vim.v.event.old_mode:sub(1, 2) == "no"
      local is_pending = vim.v.event.new_mode:sub(1, 2) == "no"
      if was_pending and is_pending then
        return
      end
      if temp_map and vim.api.nvim_buf_is_valid(temp_map.buf) then
        vim.keymap.del("o", temp_map.lhs, { buffer = temp_map.buf })
      end
      temp_map = nil
      if not is_pending then
        return
      end

      local buf = vim.api.nvim_get_current_buf()
      local op = vim.v.operator
      local seen = {} -- allow buf-local maps to "hide" global maps
      for _, scope in ipairs({ vim.api.nvim_buf_get_keymap(buf, "n"), vim.api.nvim_get_keymap("n") }) do
        for _, map in ipairs(scope) do
          local lhs = map.lhs ---@type string
          if
            not seen[lhs]
            and map.noremap == 1
            and map.expr == 0
            and map.rhs
            and vim.keycode(map.rhs) == op
            and vim.keycode(lhs) ~= op
            and vim.fn.maparg(lhs, "o", false, true).buffer ~= 1
          then
            vim.keymap.set("o", lhs, op, { buffer = buf, nowait = true })
            temp_map = { buf = buf, lhs = lhs }
            return
          end
          seen[lhs] = true
        end
      end
    end,
  })
end

function M.disable()
  vim.api.nvim_clear_autocmds({ group = augroup })
  if temp_map and vim.api.nvim_buf_is_valid(temp_map.buf) then
    vim.keymap.del("o", temp_map.lhs, { buffer = temp_map.buf })
  end
  temp_map = nil
end

return M
