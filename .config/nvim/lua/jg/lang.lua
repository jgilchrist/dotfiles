local M = {}

local util = require'jg.util'
local augroup = util.augroup

local treesitter = {
  { parser = 'bash', filetype = false },
  { parser = 'c', filetype = false },
  { parser = 'c_sharp', filetype = 'cs' },
  { parser = 'cmake', filetype = false },
  { parser = 'comment', filetype = false },
  { parser = 'cpp', filetype = false },
  { parser = 'css', filetype = false },
  { parser = 'dockerfile', filetype = false },
  { parser = 'html', filetype = false },
  { parser = 'http', filetype = false },
  { parser = 'java', filetype = false },
  { parser = 'javascript', filetype = false },
  { parser = 'jjdescription' },
  { parser = 'jsdoc', filetype = false },
  { parser = 'json', filetype = false },
  { parser = 'json5', filetype = false },
  { parser = 'lua' },
  { parser = 'make', filetype = false },
  { parser = 'markdown' },
  { parser = 'markdown_inline', filetype = false },
  { parser = 'python' },
  { parser = 'query', filetype = false },
  { parser = 'regex', filetype = false },
  { parser = 'rst', filetype = false },
  { parser = 'rust' },
  { parser = 'scss', filetype = false },
  { parser = 'toml', filetype = false },
  { parser = 'tsx', filetype = false },
  { parser = 'typescript' },
  { parser = 'vim', filetype = false },
  { parser = 'vue' },
  { parser = 'yaml', filetype = false },
}

function M.treesitter_parsers()
  local parsers = {}

  for _, entry in ipairs(treesitter) do
    table.insert(parsers, entry.parser)
  end

  return parsers
end

function M.treesitter_filetypes()
  local filetypes = {}

  for _, entry in ipairs(treesitter) do
    local filetype = entry.filetype
    if filetype == nil then
      filetype = entry.parser
    end

    if filetype and not vim.list_contains(filetypes, filetype) then
      table.insert(filetypes, filetype)
    end
  end

  return filetypes
end

M.two_space_filetypes = {
  'javascript',
  'json',
  'lua',
  'typescript',
  'vue',
  'xml',
  'yaml',
}

M.text_mode_filetypes = {
  'markdown',
}

function M.setup()
  M.setup_default_indents()
  M.setup_text_mode()
end

-- Set up two-space indentation for some files
function M.setup_default_indents()
  augroup('ft_default_indent', function(autocmd)
    autocmd('FileType', {
      pattern = M.two_space_filetypes,
      callback = function ()
        vim.bo.tabstop = 2
      end
    })
  end)
end

function M.setup_text_mode()
  augroup('ft_text_mode', function(autocmd)
    autocmd('FileType', {
      pattern = M.text_mode_filetypes,
      callback = function ()
        M.use_text_mode()
      end
    })
  end)
end

function M.use_text_mode()
  vim.wo.wrap = true
  vim.wo.linebreak = true
end

return M
