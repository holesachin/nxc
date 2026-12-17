-- lazy.nvim
return {
	'folke/noice.nvim',
	enabled = false,
	dependencies = { 'MunifTanjim/nui.nvim' },

	opts = {
		-- LSP overrides for better markdown rendering
		lsp = {
			override = {
				['vim.lsp.util.convert_input_to_markdown_lines'] = true,
				['cmp.entry.get_documentation'] = true,
			},
		},

		-- Let Nvim 0.12 ui2 handle cmdline; Noice handles messages/routing
		cmdline = { enabled = false },

		-- Presets for cmdline behavior
		presets = {
			bottom_search = false,        -- use popup for search too
			command_palette = true,       -- position cmdline and popupmenu together
			long_message_to_split = true, -- long messages → split
			inc_rename = false,           -- disable input dialog for inc-rename
			lsp_doc_border = false,       -- no border for hover/signature docs
		},

		-- Popup view configuration
		views = {
			cmdline_popup = {
				position = { row = 5, col = '50%' },
				size = { width = 60, height = 'auto' },
				border = { style = 'single' },
			},
			popupmenu = {
				relative = 'editor',
				position = { row = 8, col = '50%' },
				size = { width = 60, height = 10 },
				border = { style = 'single', padding = { 0, 1 } },
			},
		},

		-- Filter routes to reduce noise
		routes = {
			{
				filter = { event = 'msg_show', kind = '', find = 'written' },
				opts = { skip = true },
			},
		},
	},

	config = function(_, opts)
		require('noice').setup(opts)
		-- Force cmdheight after Noice sets up to suppress native cmdline flash
		vim.opt.cmdheight = 0
	end,
}
