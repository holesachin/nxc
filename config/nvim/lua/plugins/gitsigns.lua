return { -- Adds git related signs to the gutter, as well as utilities for managing changes
	'lewis6991/gitsigns.nvim',
	enabled = true,
	config = function()
		require('gitsigns').setup({
			signs = {
				add          = { text = '+' },
				change       = { text = '~' },
				delete       = { text = '-' },
				topdelete    = { text = '' },
				changedelete = { text = '▎' },
				untracked    = { text = '▎' },
			},
			numhl           = true,
			word_diff       = true,
			current_line_blame = true,
			current_line_blame_opts = {
				delay = 300,
				virt_text_pos = 'eol',
			},
			on_attach = function(bufnr)
				local gs = require('gitsigns')
				local map = function(key, fn, desc)
					vim.keymap.set('n', key, fn, { buffer = bufnr, desc = desc })
				end
				map(']h', function() gs.nav_hunk('next') end, 'Next hunk')
				map('[h', function() gs.nav_hunk('prev') end, 'Prev hunk')
				map('<leader>hp', gs.preview_hunk,             'Preview hunk')
				map('<leader>hs', gs.stage_hunk,               'Stage hunk')
				map('<leader>hu', gs.undo_stage_hunk,          'Unstage hunk')
				map('<leader>hS', gs.stage_buffer,             'Stage buffer')
				map('<leader>hR', gs.reset_buffer,             'Reset buffer')
				map('<leader>hb', function() gs.blame_line({ full = true }) end, 'Blame line (full)')
				vim.keymap.set({ 'o', 'x' }, 'ih', gs.select_hunk, { buffer = bufnr, desc = 'Select hunk' })
			end,
		})
	end
}
