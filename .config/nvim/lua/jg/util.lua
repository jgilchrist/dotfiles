local M = {}

M.is_nightly = vim.fn.has("nvim-0.13") == 1

function M.reload_config()
  vim.g.jg_config_reloading = true

  for name,_ in pairs(package.loaded) do
    -- Work round the fact that these modules would otherwise be loaded from the cache
    if name:match('^jg') then
      package.loaded[name] = nil
    end
  end

  local ok, err = pcall(dofile, vim.env.MYVIMRC)

  vim.g.jg_config_reloading = nil

  if not ok then
    vim.notify('Reload failed: ' .. tostring(err), vim.log.levels.ERROR)
    return
  end

  vim.notify('Reloaded!', vim.log.levels.INFO)
end

function M.is_first_load()
  return not vim.g.jg_config_reloading
end

function M.augroup(name_suffix, autocmd_def_fn)
  local name = 'jg_'..name_suffix
  vim.api.nvim_create_augroup(name, { clear = true })

  local function define_autocmd_fn(event, opts)
    vim.api.nvim_create_autocmd(event, vim.tbl_extend('keep', opts, { group = name }))
  end

  autocmd_def_fn(define_autocmd_fn)
end

function M.disable_cursorline_follows_focus()
  M.augroup('cursorline_follows_focus', function() end)
end

function M.replace_termcodes(s)
  return vim.api.nvim_replace_termcodes(s, true, true, true)
end

return M
