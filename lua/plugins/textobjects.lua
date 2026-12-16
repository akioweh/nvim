-- key -> textobject mappings
-- this applies to textobjects but also applicable motions
--
-- | separates lowercase and uppercase semantics
-- inner/outer semantics are not documented here.
--
-- a -> parameter
-- b -> ([{ brackets (mini.ai) | {} block (builtin)
-- c -> class
-- d -> number / other: any diagnostic
-- e -> sub-word / other: error diagnostic
-- f -> function
-- g -> buffer (mini.ai) / scope
-- h -> hunk
-- i -> conditional | indent (Snacks)
-- j ->
-- k -> statement
-- l -> line (builtin)
-- m ->
-- n ->
-- o -> block/conditional/loop (mini.ai) / loop motion
-- p -> paragraph (builtin)
-- q -> quote/string (mini.ai)
-- r -> return statement
-- s -> sentence (builtin) | lexical scope
-- t -> tag (builtin + mini.ai)
-- u -> use/call (name) | use/call (arguments)
-- v ->
-- w -> word (builtin) / other: warning diagnostic | WORD (builtin)
-- x ->
-- y ->   / other: Yanky binds
-- z -> current fold (builtin) | fold
-- ; -> comment
-- ? -> prompted delimiters (mini.ai)
-- = -> assignment rhs | + -> assignment lhs
--
-- ( ) [ ] { } < > -> delimiter pair (builtin + mini.ai)
-- ' " ` -> quote (builtin + mini.ai)

local map_modes_objects = { "x", "o" } -- text objects
local map_modes_move = { "n", "x", "o" } -- motions
local map_modes_swap = { "n", "i" } -- edit actions

--- private helper to check that some TS capture exists for some given query & language
---@param lang string TS language
---@param capture_names string|string[] TS capture name(s) (without '@' prefix)
---@param query_name string query that defines the capture
---@return string[] capture_names good captures that can be used, prefixed with '@'
local function filter_captures(lang, capture_names, query_name)
  local ok, group = pcall(vim.treesitter.query.get, lang, query_name)
  if not (ok and group) then
    return {}
  end
  ---@type string[]
  capture_names = type(capture_names) == "string" and { capture_names } or capture_names
  ---@type string[]
  local good_capture_names = vim
    .iter(capture_names)
    :map(function(name) -- filters and transforms
      if vim.list_contains(group.captures, name) then
        return "@" .. name
      end
    end)
    :totable()
  return good_capture_names
end

---installs buffer local maps for treesitter textobjects, motions, and swap actions,
---based on whatever queries are available.
---@param buf integer
---@return {mode: string, lhs: string}[] mapped lhs's of added buflocal maps, if any
local function try_map(buf)
  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  if not lang then
    return {}
  end

  ---@type {mode: string, lhs: string}[] mapped lhs's
  local mapped = {}

  local function _try_map(lhs, mode, submodule, method, capture_names, query_name)
    local _capture_names = filter_captures(lang, capture_names, query_name)
    if not next(_capture_names) then
      return
    end
    -- preserve list-ness from original arguments (some methods don't accept lists)
    local captures = type(capture_names) == "string" and _capture_names[1] or _capture_names
    local ok, _ = pcall(vim.keymap.set, mode, lhs, function()
      require("nvim-treesitter-textobjects." .. submodule)[method](captures, query_name)
    end, { buffer = buf, desc = _capture_names[1] })
    if ok then
      mapped[#mapped + 1] = { mode = mode, lhs = lhs }
    end
  end

  -- textobjects
  local function textobject_pair(key, inner, outer, query)
    query = query or "textobjects"
    _try_map("i" .. key, map_modes_objects, "select", "select_textobject", inner, query)
    _try_map("o" .. key, map_modes_objects, "select", "select_textobject", outer, query)
  end

  textobject_pair("a", "parameter.inner", "parameter.outer")
  textobject_pair("f", "function.inner", "function.outer")
  textobject_pair("c", "class.inner", "class.outer")
  textobject_pair("i", "conditional.condition", "conditional.outer")
  textobject_pair("k", "statement.outer", "statement.outer") -- has no .inner capture
  textobject_pair("r", "return.inner", "return.outer")
  textobject_pair("u", "call.name", "call.outer")
  textobject_pair("U", "call.inner", "call.outer")
  textobject_pair("=", "assignment.rhs", "assignment.outer")
  textobject_pair("+", "assignment.lhs", "assignment.outer")
  textobject_pair("S", "local.scope", "local.scope", "locals")
  textobject_pair("Z", "fold", "fold", "folds")
  textobject_pair(";", "comment.inner", "comment.outer")

  -- motions
  local function motion_pair(key, captures, query, edge)
    query = query or "textobjects"
    edge = edge or "_start"
    _try_map("]" .. key, map_modes_move, "move", "goto_next" .. edge, captures, query)
    _try_map("[" .. key, map_modes_move, "move", "goto_previous" .. edge, captures, query)
  end

  motion_pair("f", "function.outer")
  motion_pair("F", "function.outer", nil, "_end")
  motion_pair("c", "class.outer")
  motion_pair("C", "class.outer", nil, "_end")
  motion_pair("a", "parameter.inner")
  motion_pair("A", "parameter.inner", nil, "_end")
  motion_pair("o", { "loop.inner", "loop.outer" })
  motion_pair("g", "local.scope", "locals")
  motion_pair("i", "conditional.outer", nil, "")
  motion_pair("k", "statement.outer")
  motion_pair("Z", "fold", "folds")
  motion_pair("u", "call.outer")
  motion_pair("U", "call.inner")
  motion_pair("r", "return.inner")
  motion_pair("=", "assignment.outer")
  motion_pair("+", "assignment.lhs")
  motion_pair(";", "comment.outer")

  -- swap
  -- _try_map("<M-f>", map_modes_swap, "swap", "swap_next", "parameter.inner", "textobjects")
  -- _try_map("<M-s>", map_modes_swap, "swap", "swap_previous", "parameter.inner", "textobjects")
  if next(filter_captures(lang, "parameter.inner", "textobjects")) then
    vim.keymap.set("n", "<M-f>", function()
      require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner", "textobjects")
    end, { buffer = buf, desc = "Swap parameter with next" })
    mapped[#mapped + 1] = { mode = "n", lhs = "<M-f>" }
    vim.keymap.set("i", "<M-f>", function()
      vim.api.nvim_feedkeys(vim.keycode("<C-o>"), "n", false)
      require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner", "textobjects")
    end, { buffer = buf, desc = "Swap parameter with next" })
    mapped[#mapped + 1] = { mode = "i", lhs = "<M-f>" }
    vim.keymap.set("n", "<M-s>", function()
      require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner", "textobjects")
    end, { buffer = buf, desc = "Swap parameter with previous" })
    mapped[#mapped + 1] = { mode = "n", lhs = "<M-s>" }
    vim.keymap.set("i", "<M-s>", function()
      vim.api.nvim_feedkeys(vim.keycode("<C-o>"), "n", false)
      require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner", "textobjects")
    end, { buffer = buf, desc = "Swap parameter with previous" })
    mapped[#mapped + 1] = { mode = "i", lhs = "<M-s>" }
  end

  return mapped
end

---@type table<integer, fun()> b:undo_ftplugin-like functions per-buffer
local buf_uninstall = {}

-- calls try_map() but also remembers to uninstall mappings on ft change
local function on_ft(buf)
  if buf_uninstall[buf] then
    buf_uninstall[buf]()
    buf_uninstall[buf] = nil
  end
  local _mapped = try_map(buf)
  if not next(_mapped) then
    return
  end
  buf_uninstall[buf] = function()
    for _, map in ipairs(_mapped) do
      pcall(vim.keymap.del, map.mode, map.lhs, { buffer = buf })
    end
  end
end

---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    event = function() -- override LazyVim's VeryLazy event
      return { "LazyFile" }
    end,
    opts = {
      select = {
        lookahead = true,
        selection_modes = {
          ["@parameter.outer"] = "v",
          ["@function.outer"] = "V",
        },
      },
    },
    config = function(_, opts)
      local augroup = vim.api.nvim_create_augroup("treesitter_textobjects_mappings", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = augroup,
        callback = function(event)
          on_ft(event.buf)
        end,
      })

      require("nvim-treesitter-textobjects").setup(opts)
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          on_ft(buf)
        end
      end
    end,
  },
  {
    "nvim-mini/mini.ai",
    opts = {
      mappings = {
        around = "o",
        around_next = "",
        inside_next = "",
        around_last = "",
        inside_last = "",
      },
    },
  },
  {
    "folke/snacks.nvim",
    ---@type snacks.Config
    opts = {
      scope = {
        -- stylua: ignore
        keys = {
          textobject = {
            ii = false,
            ai = false,
            iI = { cursor = false, edge = false, linewise = true, treesitter = { enabled = false }, desc = "Inner indent" },
            oI = { cursor = false, edge = true, linewise = true, treesitter = { enabled = false }, desc = "Around indent" },
          },
          jump = {
            ["[i"] = false,
            ["]i"] = false,
            ["[I"] = { min_size = 1, bottom = false, cursor = false, treesitter = { enabled = false }, desc = "Indent start" },
            ["]I"] = { min_size = 1, bottom = true, cursor = false, treesitter = { enabled = false }, desc = "Indent end" },
          },
        },
      },
    },
  },
}
