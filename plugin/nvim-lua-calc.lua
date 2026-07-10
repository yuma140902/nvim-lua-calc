if vim.g.loaded_nvim_lua_calc == 1 then
  return
end

vim.g.loaded_nvim_lua_calc = 1

---@type NvimLuaCalc
local nvim_lua_calc = require('nvim-lua-calc')

vim.api.nvim_create_user_command('LCalc', nvim_lua_calc.eval_range, {
  bang = true,
  desc = 'Evaluate selected Lua code and replace it with the result',
  range = true,
})
