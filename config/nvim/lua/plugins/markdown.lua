return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		enabled = true,
		opts = {
			bullet = {
				enabled = true,
			},
			checkbox = {
				enabled = true,
				position = "inline",
				unchecked = {
					icon = "   󰄱 ",
					highlight = "RenderMarkdownUnchecked",
					scope_highlight = nil,
				},
				checked = {
					icon = "   󰱒 ",
					highlight = "RenderMarkdownChecked",
					scope_highlight = nil,
				},
			},
			html = {
				enabled = true,
				comment = {
					conceal = false,
				},
			},
			-- Add custom icons lamw26wmal
			link = {
				image = vim.g.neovim_mode == "skitty" and "" or "󰥶 ",
				custom = {
					youtu = { pattern = "youtu%.be", icon = "󰗃 " },
				},
			},
			heading = {
				sign = false,
				icons = { "󰎤 ", "󰎧 ", "󰎪 ", "󰎭 ", "󰎱 ", "󰎳 " },
			},
			code = {
				style = "none",
			},
		},
	}
}
