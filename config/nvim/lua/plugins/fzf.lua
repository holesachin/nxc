return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },

	keys = {
		-- Core
		{ "<leader><leader>", function() require('fzf-lua').buffers() end, desc = "Buffers" },
		{ "<leader>ff", function() require('fzf-lua').files() end, desc = "Find Files" },
		{ "<leader>fg", function() require('fzf-lua').live_grep() end, desc = "Live Grep" },
		{ "<leader>fr", function() require('fzf-lua').resume() end, desc = "Resume" },

		-- Git
		{ "<leader>gc", function() require('fzf-lua').git_commits() end, desc = "Git Commits" },
		{ "<leader>gs", function() require('fzf-lua').git_status() end, desc = "Git Status" },
		{ "<leader>gb", function() require('fzf-lua').git_branches() end, desc = "Git Branches" },
		{ "<leader>gh", function() require('fzf-lua').git_hunks() end, desc = "Git Hunks" },

		-- LSP
		{ "gd", function() require('fzf-lua').lsp_definitions() end, desc = "Goto Definition" },
		{ "gr", function() require('fzf-lua').lsp_references() end, desc = "Find References" },
		{ "K", function() require('fzf-lua').lsp_hover() end, desc = "Hover Docs" },
		{ "<leader>ca", function() require('fzf-lua').lsp_code_actions() end, desc = "Code Actions", mode = { "n", "v" } },
		{ "<leader>fl", function() require('fzf-lua').lsp_finder() end, desc = "LSP Finder" },

		-- Quickfix
		{ "<leader>fe", function() require('fzf-lua').diagnostics() end, desc = "Diagnostics" },
		{ "<leader>fq", function() require('fzf-lua').quickfix() end, desc = "Quickfix" },

		-- Neovim internals
		{ "<leader>ma", function() require('fzf-lua').marks() end, desc = "Marks" },
		{ "<leader>fk", function() require('fzf-lua').keymaps() end, desc = "Keymaps" },
		{ "<leader>ss", function() require('fzf-lua').spell_suggest() end, desc = "Spell Suggestions" },
		{ "<leader>oH", function() require('fzf-lua').highlights() end, desc = "Highlights" },
	},

	config = function()
		local fzf_lua = require('fzf-lua')
		local actions = require('fzf-lua.actions')

		fzf_lua.setup({
			fzf_opts = {
				["--layout"] = "reverse",
				["--no-unicode"] = "",
				["--tmux"] = '70%',
				["--no-scrollbar"] = true,
			},
			winopts = {
				height = 0.5,
				width = 0.8,
				row = 0.3,
				border = 'none',
				backdrop = 0,
				title_flags = false,

				preview = {
					default = 'bat',
					width = 0.7,
					border = 'sharp',
					title = false,
					scrollbar = false,
					syntax_limit_b = 1024 * 100,
				},
			},
			keymap = {
				builtin = {
					["<Space>"] = "hide",
				},
				fzf = {
					["ctrl-q"] = "select-all+accept",
				},
			},
			oldfiles = {
				include_current_session = true,
			},
			grep = {
				multiprocess = true,
				actions = {
					["ctrl-g"] = { actions.toggle_ignore },
				},
			},
			files = {
				file_icons = true,
			},
			git = {
				file_icons = true,
				git_icons = true,
			},
		})

		fzf_lua.register_ui_select()
	end
}
