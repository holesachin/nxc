return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },

	keys = {
		-- Buffers/Files
		{ "<leader><leader>", function() require('fzf-lua').buffers() end, desc = "Buffers" },
		{ "<leader>ff", function() require('fzf-lua').files() end, desc = "[F]ind [F]iles" },
		{ "<leader>f.", function() require('fzf-lua').oldfiles() end, desc = "Old Files" },
		{ "<leader>fp", function() require('fzf-lua').resume() end, desc = "[F]ind [P]resume" },

		-- Grep/Search
		{ "<leader>fg", function() require('fzf-lua').live_grep() end, desc = "Live [G]rep" },
		{ "<leader>gp", function() require('fzf-lua').grep_project() end, desc = "[G]rep [P]roject" },
		{ "<leader>gl", function() require('fzf-lua').blines() end, desc = "[G]rep Buffer [L]ines" },
		{ "<leader>fs", function() require('fzf-lua').treesitter() end, desc = "[T]ree[S]itter" },
		{ "<leader>fl", function() require('fzf-lua').lines() end, desc = "[F]ind [L]ines" },
		{ "<leader>fc", function() require('fzf-lua').commands() end, desc = "[F]ind [C]ommands" },
		{ "<leader>fh", function() require('fzf-lua').help() end, desc = "[F]ind [H]elp" },
		{ "<leader>fk", function() require('fzf-lua').keymaps() end, desc = "[F]ind [K]eymaps" },
		{ "<leader>ft", function() require('fzf-lua').tags() end, desc = "[F]ind [T]ags" },
		{ "<leader>fa", function() require('fzf-lua').args() end, desc = "[F]ind [A]rgs" },
		{ "<leader>fe", function() require('fzf-lua').diagnostics() end, desc = "[F]ind Diagnostics" },

		-- Quickfix
		{ "<leader>fq", function() require('fzf-lua').quickfix() end, desc = "[F]ind [Q]uickfix" },

		-- Git
		{ "<leader>gc", function() require('fzf-lua').git_commits() end, desc = "[G]it [C]ommits" },
		{ "<leader>gh", function() require('fzf-lua').git_hunks() end, desc = "[G]it [H]unks" },
		{ "<leader>gb", function() require('fzf-lua').git_branches() end, desc = "[G]it [B]ranches" },
		{ "<leader>gs", function() require('fzf-lua').git_status() end, desc = "[G]it [S]tatus" },

		-- LSP
		{ "<leader>fr", function() require('fzf-lua').lsp_references() end, desc = "LSP [R]eferences", mode = { "n", "v" } },
		{ "<leader>fd", function() require('fzf-lua').lsp_definitions() end, desc = "LSP [D]efinitions" },
		{ "<leader>fi", function() require('fzf-lua').lsp_implementations() end, desc = "LSP [I]mplementations" },
		{ "<leader>fa", function() require('fzf-lua').lsp_code_actions() end, desc = "LSP Code [A]ctions", mode = { "n", "v" } },
		{ "<leader>fs", function() require('fzf-lua').lsp_workspace_symbols() end, desc = "LSP Workspace [S]ymbols" },
		{ "<leader>fo", function() require('fzf-lua').lsp_document_symbols() end, desc = "LSP Document [O]bjects" },
		{ "<leader>fx", function() require('fzf-lua').lsp_declarations() end, desc = "LSP De[X]larations" },
		{ "<leader>fy", function() require('fzf-lua').lsp_typedefs() end, desc = "LSP Type [Y]definitions" },
		{ "<leader>fF", function() require('fzf-lua').lsp_finder() end, desc = "LSP [F]inder (all)" },

		-- Neovim internals
		{ "<leader>ma", function() require('fzf-lua').marks() end, desc = "[M]arks" },
		{ "<leader>j", function() require('fzf-lua').jumps() end, desc = "[J]umps" },
		{ "<leader>ra", function() require('fzf-lua').registers() end, desc = "[R]egisters" },
		{ "<leader>ch", function() require('fzf-lua').command_history() end, desc = "Command [H]istory" },
		{ "<leader>sh", function() require('fzf-lua').search_history() end, desc = "[S]earch [H]istory" },
		{ "<leader>ss", function() require('fzf-lua').spell_suggest() end, desc = "[S]pelling [S]uggestions" },
		{ "<leader>t", function() require('fzf-lua').tabs() end, desc = "[T]abs" },

		-- Neovim misc
		{ "<leader>oc", function() require('fzf-lua').colorschemes() end, desc = "[C]olorschemes" },
		{ "<leader>oh", function() require('fzf-lua').highlights() end, desc = "[H]ighlights" },
		{ "<leader>nc", function() require('fzf-lua').changes() end, desc = "[N]vim [C]hanges" },
		{ "<leader>lq", function() require('fzf-lua').loclist() end, desc = "[L]ocation [Q]list" },
		{ "<leader>au", function() require('fzf-lua').autocmds() end, desc = "[AU]tocmds" },
		{ "<leader>tf", function() require('fzf-lua').filetypes() end, desc = "[F]ile[T]ypes" },
		{ "<leader>u", function() require('fzf-lua').undotree() end, desc = "[U]ndotree" },

		-- Tmux
		{ "<leader>tb", function() require('fzf-lua').tmux_buffers() end, desc = "Tmux [B]uffers" },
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
