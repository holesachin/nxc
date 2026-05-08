return {
	-- mini.extra
	{
		'nvim-mini/mini.extra',
		event = 'VeryLazy',
		config = function() require('mini.extra').setup() end,
	},

	-- mini.ai
	{
		'nvim-mini/mini.ai',
		event = 'VeryLazy',
		config = function() require('mini.ai').setup({ n_lines = 500 }) end,
	},

	-- mini.surround
	{
		'nvim-mini/mini.surround',
		event = 'VeryLazy',
		config = function() require('mini.surround').setup() end,
	},

	-- mini.diff
	{
		'nvim-mini/mini.diff',
		event = 'VeryLazy',
		config = function() require('mini.diff').setup() end,
	},

	-- mini.statusline
	{
		'nvim-mini/mini.statusline',
		event = 'VeryLazy',
		config = function()
			local MiniStatusline = require('mini.statusline')

			MiniStatusline.setup({
				use_icons = vim.g.have_nerd_font,
				set_vim_settings = false,
				content = {
					active = function()
						local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
						local git = MiniStatusline.section_git({ trunc_width = 40 })
						local diff = MiniStatusline.section_diff({ trunc_width = 75 })
						local diagnostics = vim.diagnostic.status(0)
						local lsp = MiniStatusline.section_lsp({ trunc_width = 75 })
						local filename = MiniStatusline.section_filename({ trunc_width = 140 })
						local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
						local location = MiniStatusline.section_location({ trunc_width = 75 })
						local search = MiniStatusline.section_searchcount({ trunc_width = 75 })

						return MiniStatusline.combine_groups({
							{ hl = mode_hl, strings = { mode } },
							{ hl = 'MiniStatuslineDevinfo', strings = { git, diff, diagnostics, lsp } },
							'%<',
							{ hl = 'MiniStatuslineFilename', strings = { filename } },
							'%=',
							{ hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
							{ hl = 'MiniStatuslineFilename', strings = { search, location } },
						})
					end,
					inactive = function()
						local filename = MiniStatusline.section_filename({ trunc_width = 140 })
						local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })
						local location = MiniStatusline.section_location({ trunc_width = 75 })

						return MiniStatusline.combine_groups({
							{ hl = 'MiniStatuslineFilename', strings = { filename } },
							'%=',
							{ hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
							{ hl = 'MiniStatuslineFilename', strings = { location } },
						})
					end,
				},
			})
			vim.api.nvim_set_hl(0, 'StatusLine', { bg = 'NONE' })
			vim.api.nvim_set_hl(0, 'StatusLineNC', { bg = 'NONE' })
			vim.api.nvim_set_hl(0, 'MiniStatuslineFilename', { bg = 'NONE' })
		end,
	},

	-- mini.animate
	{
		'nvim-mini/mini.animate',
		event = 'VeryLazy',
		config = function() require('mini.animate').setup() end,
	},

	-- mini.pairs
	{
		'nvim-mini/mini.pairs',
		event = 'VeryLazy',
		config = function() require('mini.pairs').setup() end,
	},

	-- mini.indentscope
	{
		'nvim-mini/mini.indentscope',
		event = 'VeryLazy',
		config = function()
			require('mini.indentscope').setup({
				symbol = '| ',
				options = { try_as_border = true },
			})
		end,
	},

	-- mini.comment
	{
		'nvim-mini/mini.comment',
		event = 'VeryLazy',
		config = function() require('mini.comment').setup() end,
	},

	-- mini.session
	{
		"nvim-mini/mini.sessions",
		version = false,
		config = function()
			local msession = require("mini.sessions")

			msession.setup({
				autoread = false,
				autowrite = true, 
			})

			-- Write a new global session (you will be prompted for a name)
			vim.keymap.set("n", "<leader>qw", function()
				local name = vim.fn.input("Session Name: ")
				if name ~= "" then
					msession.write(name)
				end
			end, { desc = "Write new session" })

			-- Pop up a menu inside Neovim to select and load a session
			vim.keymap.set("n", "<leader>qs", function()
				msession.select("read")
			end, { desc = "Select session to read" })

			-- Pop up a menu to delete a session
			vim.keymap.set("n", "<leader>qd", function()
				msession.select("delete")
			end, { desc = "Select session to delete" })
		end,
	},

	-- mini.notify
	-- {
	-- 	'nvim-mini/mini.notify',
	-- 	event = 'VeryLazy',
	-- 	config = function()
	-- 		require('mini.notify').setup({
	-- 			lsp_progress = { enable = true, level = 'INFO', duration_last = 3000 },
	-- 		})
	-- 	end,
	-- },

	-- mini.hipatterns
	{
		'nvim-mini/mini.hipatterns',
		event = 'VeryLazy',
		config = function()
			require('mini.hipatterns').setup({
				highlighters = {
					fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
					hack = { pattern = '%f[%w]()HACK()%f[%W]', group = 'MiniHipatternsHack' },
					todo = { pattern = '%f[%w]()TODO()%f[%W]', group = 'MiniHipatternsTodo' },
					note = { pattern = '%f[%w]()NOTE()%f[%W]', group = 'MiniHipatternsNote' },
				},
			})
		end,
	},

	-- mini.starter
	{
		"nvim-mini/mini.starter",
		config = function()
			require("mini.starter").setup({
				header = [[
				                                        
				 ████ ██████           █████      ██
				███████████             █████ 
				█████████ ███████████████████ ███  ███████████
			 █████████  ███    █████████████ █████ ██████████████
			█████████ ██████████ █████████ █████ █████ ████ █████
		███████████ ███    ███ █████████ █████ █████ ████ █████
	 ██████  █████████████████████ ████ █████ █████ ████ ██████

																!! 󰥳  !!
				]],
			})
		end,
	},
}
