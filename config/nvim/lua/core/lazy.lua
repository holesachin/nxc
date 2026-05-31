local fn = vim.fn
local uv = vim.uv

local lazypath = fn.stdpath('data') .. '/lazy/lazy.nvim'
if not uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath })
end

vim.opt.rtp:prepend(lazypath)

-- Enable built-in Neovim 0.12 plugins
vim.cmd('packadd nvim.undotree')

local default_icons = {
  cmd = '',
  config = '',
  event = '',
  ft = '',
  init = '',
  keys = '',
  plugin = '',
  runtime = '',
  require = '',
  source = '',
  start = '',
  task = '',
  lazy = '💤 ',
}

require('lazy').setup({
  { import = 'plugins' },
}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or default_icons,
  },
})
