return {
	-- {
	-- 	"wnkz/monoglow.nvim",
	-- 	lazy = false,
	-- 	priority = 1000,
	-- 	enabled = true,
	-- 	config = function() 
	-- 		require('monoglow').setup({
	-- 			transparent = not vim.g.neovide,
	-- 			on_colors = function(colors)
	-- 				colors.glow = "#BD93F9"
	-- 			end,
	-- 			on_highlights = function(highlights, colors)
	-- 				-- Global UI
	-- 				highlights.NormalFloat = { bg = 'NONE' }
	-- 				highlights.FloatBorder = { fg = colors.glow, bg = 'NONE' }
	--
	-- 				-- blink.cmp
	-- 				highlights.BlinkCmpSignatureHelpBorder = { link = 'FloatBorder' }
	-- 				highlights.BlinkCmpDocBorder           = { link = 'FloatBorder' }
	-- 				highlights.BlinkCmpMenuBorder          = { link = 'FloatBorder' }
	--
	-- 				-- MiniFiles
	-- 				highlights.MiniFilesNormal    = { bg = 'NONE' }
	-- 				highlights.MiniFilesBorder    = { link = 'FloatBorder' }
	-- 				highlights.MiniFilesDirectory = { link = 'Directory' }
	-- 				highlights.MiniFilesTitle     = { bg = 'NONE', link = 'Title' }
	-- 				highlights.MiniFilesStatus    = { bg = 'NONE', link = 'StatusLine' }
	-- 				highlights.MiniFilesTitleFocused = { fg = colors.glow, bold = true }
	-- 				highlights.MiniFilesCursorLine = { bg = colors.glow, fg = colors.bg, bold = true }
	--
	-- 				-- MiniPick
	-- 				highlights.MiniPickPrompt       = { link = 'Keyword' }
	-- 				highlights.MiniPickPromptCursor = { link = 'Cursor' }
	-- 				highlights.MiniPickNormal       = { bg = 'NONE' }
	-- 				highlights.MiniPickBorder       = { link = 'FloatBorder' }
	--
	-- 				-- MiniStatusline
	-- 				highlights.StatusLine           = { bg = 'NONE' }
	-- 				highlights.StatusLineNC         = { bg = 'NONE' }
	-- 				highlights.MiniStatuslineFilename = { bg = 'NONE' }
	--
	-- 				-- LSP rename highlight (Nvim 0.12)
	-- 				highlights.LspReferenceTarget = { fg = colors.glow, bold = true }
	-- 			end
	-- 		})
	-- 		vim.cmd[[colorscheme monoglow]]
	-- 	end
	-- },

	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("tokyonight").setup({
				style = "night",
				transparent = true,
				terminal_colors = true,
				styles = {
					comments = { italic = true },
					keywords = { italic = true },
					functions = {},
					variables = {},
					sidebars = "dark",
					floats = "dark",
				},
			})

			on_highlights = function(highlights, colors)
				-- Global UI
				highlights.NormalFloat = { bg = 'NONE' }
				highlights.FloatBorder = { fg = colors.glow, bg = 'NONE' }

				-- blink.cmp
				highlights.BlinkCmpSignatureHelpBorder = { link = 'FloatBorder' }
				highlights.BlinkCmpDocBorder           = { link = 'FloatBorder' }
				highlights.BlinkCmpMenuBorder          = { link = 'FloatBorder' }

				-- MiniFiles
				highlights.MiniFilesNormal    = { bg = 'NONE' }
				highlights.MiniFilesBorder    = { link = 'FloatBorder' }
				highlights.MiniFilesDirectory = { link = 'Directory' }
				highlights.MiniFilesTitle     = { bg = 'NONE', link = 'Title' }
				highlights.MiniFilesStatus    = { bg = 'NONE', link = 'StatusLine' }
				highlights.MiniFilesTitleFocused = { fg = colors.glow, bold = true }
				highlights.MiniFilesCursorLine = { bg = colors.glow, fg = colors.bg, bold = true }

				-- MiniPick
				highlights.MiniPickPrompt       = { link = 'Keyword' }
				highlights.MiniPickPromptCursor = { link = 'Cursor' }
				highlights.MiniPickNormal       = { bg = 'NONE' }
				highlights.MiniPickBorder       = { link = 'FloatBorder' }

				-- MiniStatusline
				highlights.StatusLine           = { bg = 'NONE' }
				highlights.StatusLineNC         = { bg = 'NONE' }
				highlights.MiniStatuslineFilename = { bg = 'NONE' }

				-- LSP rename highlight (Nvim 0.12)
				highlights.LspReferenceTarget = { fg = colors.glow, bold = true }
			end


			vim.cmd.colorscheme("tokyonight")
		end,
	}
}
