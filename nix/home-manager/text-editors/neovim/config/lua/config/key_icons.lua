local M = {}

function M.apply(plugins)
  for _, plugin in ipairs(plugins) do
    if type(plugin.keys) == "table" then
      local hints = {}
      plugin.keys = vim.deepcopy(plugin.keys)
      for _, key in ipairs(plugin.keys) do
        if key.icon then
          table.insert(hints, { key[1], mode = key.mode, icon = key.icon, real = true })
          key.icon = nil
        end
      end

      if #hints > 0 then
        plugin.specs = vim.list_extend({}, plugin.specs or {})
        table.insert(plugin.specs, { "folke/which-key.nvim", opts = { spec = hints } })
      end
    end
  end
end

return M
