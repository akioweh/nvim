local M = {}
local temp_map ---@type { buf: integer, lhs: string }?

-- Intended for one-to-one Normal-mode operator remaps, such as `c` to `>`.
function M.setup()
  vim.api.nvim_create_autocmd("ModeChanged", {
    group = vim.api.nvim_create_augroup("operator_aliases", { clear = true }),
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

return M
