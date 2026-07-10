---@class NvimLuaCalc
local M = {}

---@param text string
---@return string[]
local function normalize_lines(text)
  return vim.split(text, '\n', { plain = true })
end

local eval_env = setmetatable({}, {
  __index = function(_, key)
    local math_value = math[key]

    if math_value ~= nil then
      return math_value
    end

    return _G[key]
  end,
  __newindex = _G,
})

---@param source string
---@return function
local function compile(source)
  local chunk, load_error = load('return ' .. source, '=LCalc', 't', eval_env)

  if chunk == nil then
    chunk, load_error = load(source, '=LCalc', 't', eval_env)
  end

  if chunk == nil then
    ---@cast load_error string
    error(load_error, 0)
  end

  return chunk
end

---@param ctx vim.api.keyset.create_user_command.command_args
---@return integer bufnr
---@return integer start_row
---@return integer start_col
---@return integer end_row
---@return integer end_col
local function get_range(ctx)
  local bufnr = 0
  local start_row = ctx.line1 - 1
  local start_col = 0
  local end_row = ctx.line2 - 1
  local end_line = vim.api.nvim_buf_get_lines(bufnr, end_row, end_row + 1, false)[1] or ''
  local end_col = #end_line

  local visual_start = vim.fn.getpos("'<")
  local visual_end = vim.fn.getpos("'>")
  local visual_mode = vim.fn.visualmode()
  local is_visual_range = ctx.range == 2
      and visual_start[2] == ctx.line1
      and visual_end[2] == ctx.line2

  if is_visual_range and visual_mode ~= 'V' then
    start_col = visual_start[3] - 1
    end_col = math.min(visual_end[3], #end_line)
  end

  return bufnr, start_row, start_col, end_row, end_col
end

---@param ctx vim.api.keyset.create_user_command.command_args
function M.eval_range(ctx)
  local bufnr, start_row, start_col, end_row, end_col = get_range(ctx)
  local lines = vim.api.nvim_buf_get_text(bufnr, start_row, start_col, end_row, end_col, {})
  local source = table.concat(lines, '\n')
  local chunk = compile(source)
  local ok, result = pcall(chunk)

  if not ok then
    error(result, 0)
  end

  local replacement = tostring(result)

  if not ctx.bang then
    replacement = source .. ' = ' .. replacement
  end

  vim.api.nvim_buf_set_text(bufnr, start_row, start_col, end_row, end_col, normalize_lines(replacement))
end

return M
