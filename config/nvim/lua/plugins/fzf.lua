return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },

	keys = {
		-- Core — project (git root) scope
		{ "<leader><leader>", function() require('fzf-lua').buffers() end, desc = "Buffers" },
		{ "<leader>ff", function()
			local fzf = require('fzf-lua')
			local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
			fzf.files({ cwd = vim.v.shell_error == 0 and root or vim.fn.getcwd() })
		end, desc = "Find Files (project)" },
		{ "<leader>fg", function()
			local fzf = require('fzf-lua')
			local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
			fzf.live_grep({ cwd = vim.v.shell_error == 0 and root or vim.fn.getcwd() })
		end, desc = "Live Grep (project)" },

		-- Local scope — cwd or current file's directory
		{ "<leader>fF", function() require('fzf-lua').files({ cwd = vim.fn.getcwd() }) end, desc = "Find Files (cwd)" },
		{ "<leader>fG", function() require('fzf-lua').live_grep({ cwd = vim.fn.getcwd() }) end, desc = "Live Grep (cwd)" },
		{ "<leader>f.", function()
			local fzf = require('fzf-lua')
			local bufname = vim.api.nvim_buf_get_name(0)
			local dir = bufname ~= '' and vim.fs.dirname(bufname) or vim.fn.getcwd()
			fzf.files({ cwd = dir })
		end, desc = "Find Files (this dir)" },
		{ "<leader>f,", function()
			local fzf = require('fzf-lua')
			local bufname = vim.api.nvim_buf_get_name(0)
			local dir = bufname ~= '' and vim.fs.dirname(bufname) or vim.fn.getcwd()
			fzf.live_grep({ cwd = dir })
		end, desc = "Live Grep (this dir)" },

		{ "<leader>fo", function() require('fzf-lua').oldfiles() end, desc = "Old Files" },
		{ "<leader>fr", function() require('fzf-lua').resume() end, desc = "Resume" },
		{ "<leader>fh", function() require('fzf-lua').helptags() end, desc = "Help Tags" },
		{ "<leader>f;", function() require('fzf-lua').blines({ winopts = { preview = { layout = "vertical" } } }) end, desc = "Buffer Lines" },

		-- Git
		{ "<leader>gc", function() require('fzf-lua').git_commits() end, desc = "Git Commits" },
		{ "<leader>gs", function() require('fzf-lua').git_status() end, desc = "Git Status" },
		{ "<leader>gb", function() require('fzf-lua').git_branches() end, desc = "Git Branches" },
		{ "<leader>gh", function() require('fzf-lua').git_hunks() end, desc = "Git Hunks" },
		{ "<leader>gS", function() require('fzf-lua').git_stash() end, desc = "Git Stash" },

		-- LSP
		{ "<leader>fl", function() require('fzf-lua').lsp_finder() end, desc = "LSP Finder" },
		{ "<leader>fd", function() require('fzf-lua').lsp_document_symbols() end, desc = "Document Symbols" },
		{ "<leader>fw", function() require('fzf-lua').lsp_workspace_symbols() end, desc = "Workspace Symbols" },
		{ "<leader>fi", function() require('fzf-lua').lsp_implementations() end, desc = "Implementations" },

		-- Quickfix
		{ "<leader>fe", function() require('fzf-lua').diagnostics_workspace({ qflist = { open = true } }) end, desc = "Diagnostics" },
		{ "<leader>fq", function() require('fzf-lua').quickfix() end, desc = "Quickfix" },

		-- Grep word/selection
		{ "<leader>*", function() require('fzf-lua').grep_cword() end, desc = "Grep Word Under Cursor" },
		{ "<leader>*", function() require('fzf-lua').grep_visual() end, desc = "Grep Visual Selection", mode = "v" },

		-- Neovim internals
		{ "<leader>ma", function() require('fzf-lua').marks() end, desc = "Marks" },
		{ "<leader>fk", function() require('fzf-lua').keymaps() end, desc = "Keymaps" },
		{ "<leader>ss", function() require('fzf-lua').spell_suggest() end, desc = "Spell Suggestions" },
		{ "<leader>oH", function() require('fzf-lua').highlights() end, desc = "Highlights" },
	},

	config = function()
		local fzf_lua = require('fzf-lua')
		local actions = require('fzf-lua.actions')

		local function git_root()
			local root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
			return vim.v.shell_error == 0 and root or vim.fn.getcwd()
		end

		local function buf_dir()
			local bufname = vim.api.nvim_buf_get_name(0)
			return bufname ~= '' and vim.fs.dirname(bufname) or vim.fn.getcwd()
		end

		local function reveal_minifiles(selected, opts)
			if not selected or #selected == 0 then return end
			local file = require('fzf-lua').path.entry_to_file(selected[1], opts)
			if file and file.path then
				require('mini.files').open(file.path)
			end
		end

		fzf_lua.setup({
			fzf_opts = {
				["--layout"] = "reverse",
				["--tmux"] = '60%',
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
					border = 'bold',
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
					["ctrl-m"] = reveal_minifiles,
				},
			},
			files = {
				file_icons = true,
				actions = {
					["ctrl-m"] = reveal_minifiles,
				},
			},
			buffers = {
				winopts = {
					preview = {
						layout = "vertical",
					}
				},
				actions = {
					["ctrl-m"] = reveal_minifiles,
				},
			},
			lsp = {
				finder = {
					providers = {
						{ "definitions",     prefix = "def " },
						{ "implementations", prefix = "impl" },
						{ "references",    prefix = "ref " },
						{ "typedefs",      prefix = "tdef" },
					},
				},
			},
			git = {
				file_icons = true,
				git_icons = true,
			},
			colors = function() return {
				['fg'] = { 'fg', 'Normal' },
				['fg+'] = { 'fg', 'Normal' },
				['bg+'] = { 'bg', 'IncSearch' },
				['bg'] = { 'bg', 'Normal' },
				['hl'] = { 'fg', 'Comment' },
				['hl+'] = { 'fg', 'Statement' },
				['info'] = { 'fg', 'PreProc' },
				['prompt'] = { 'fg', 'Keyword' },
				['pointer'] = { 'fg', 'Exception' },
				['marker'] = { 'fg', 'Number' },
				['spinner'] = { 'fg', 'Label' },
				['header'] = { 'fg', 'Comment' },
			}
			end,
		})

		fzf_lua.register_ui_select()
	end
}
