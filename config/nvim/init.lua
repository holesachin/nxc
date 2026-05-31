
-- Nvim 0.12 ui2 redesigns cmdline/messages to avoid bottom-line flash.
require('vim._core.ui2').enable()

require('config.options')
require('config.keymaps')
require('config.autocmds')

require('core.lazy')
require('core.lsp')

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
