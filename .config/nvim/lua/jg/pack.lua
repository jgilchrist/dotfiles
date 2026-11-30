local M = {}

local util = require'jg.util'
local augroup = util.augroup

local function plugin_name(plugin)
  if plugin.name then return plugin.name end

  local parts = vim.split(plugin.src, '/')
  return parts[#parts]
end

function M.setup(plugins)
  local pack_defs = {}

  for _, plugin in ipairs(plugins) do
    if not plugin.disable then
      local pack_def = { src = plugin.src, name = plugin_name(plugin) }

      if plugin.version then
        pack_def.version = plugin.version
      end

      table.insert(pack_defs, pack_def)
    end
  end

  vim.pack.add(pack_defs)

  for _, plugin in ipairs(plugins) do
    if not plugin.disable and plugin.config then
      plugin.config()
    end
  end

  augroup('pack_changed', function(autocmd)
    autocmd('PackChanged', { callback = function(args)
      local spec = args.data.spec
      if not spec then return end

      local kind = args.data.kind
      if kind ~= 'update' then return end

      local plugin_name = spec.name

      for _, plugin in ipairs(pack_defs) do
        if plugin.name == plugin_name then
          if plugin.disable then return end

          if plugin.install then
            vim.schedule(plugin.install)
          end

          return
        end
      end

      vim.notify('Plugin ' .. plugin_name .. ' was updated but not found in plugin list', vim.log.levels.ERROR)
    end })
  end)

end

return M
