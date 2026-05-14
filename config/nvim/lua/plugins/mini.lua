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

	-- mini.bracketed
	{
		'nvim-mini/mini.bracketed',
		event = 'VeryLazy',
		config = function()
			require('mini.bracketed').setup({
				buffer     = { suffix = 'b' },
				comment    = { suffix = 'c' },
				conflict   = { suffix = 'x' },
				diagnostic = { suffix = 'd' },
				file       = { suffix = 'f' },
				indent     = { suffix = 'i' },
				jump       = { suffix = 'j' },
				location   = { suffix = 'l' },
				oldfile    = { suffix = 'o' },
				quickfix   = { suffix = 'q' },
				treesitter = { suffix = 't' },
				undo       = { suffix = 'u' },
				window     = { suffix = 'w' },
				yank       = { suffix = 'y' },
			})
		end,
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
			local hi = require('mini.hipatterns')

			local function kw(icon, pattern, group)
				local extmark = vim.g.have_nerd_font and {
					virt_text = { { icon, group } },
					virt_text_pos = 'inline',
				} or nil
				return { pattern = pattern, group = group, extmark_opts = extmark }
			end

			hi.setup({
				highlighters = {
					fixme     = kw(' ', '%f[%w]()FIXME()%f[%W]', 'MiniHipatternsFixme'),
					hack      = kw(' ', '%f[%w]()HACK()%f[%W]',  'MiniHipatternsHack'),
					todo      = kw(' ', '%f[%w]()TODO()%f[%W]',  'MiniHipatternsTodo'),
					note      = kw(' ', '%f[%w]()NOTE()%f[%W]',  'MiniHipatternsNote'),
					warn      = kw(' ', '%f[%w]()WARN()%f[%W]',  'MiniHipatternsHack'),
					perf      = kw(' ', '%f[%w]()PERF()%f[%W]',  'MiniHipatternsNote'),
					hex_color = hi.gen_highlighter.hex_color({ style = 'inline' }),
					url = {
						pattern = 'https?://[%w%.%+%-%%/_:#@!%?&=]+[%w/]',
						group = function() return 'Underlined' end,
					},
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
