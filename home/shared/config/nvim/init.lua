
-- Nvim 0.12 ui2 redesigns cmdline/messages to avoid bottom-line flash.
require('vim._core.ui2').enable()

vim.filetype.add({ extension = { odin = 'odin' } })

require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.lsp')

-- install ZPack with vim.pack directly
vim.pack.add({ 'https://github.com/zuqini/zpack.nvim' })
require('zpack').setup({
  cmd_name = 'ZPack', -- name of the user command (default: 'ZPack'). Use as: :ZPack update, :ZPack clean, etc.
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
