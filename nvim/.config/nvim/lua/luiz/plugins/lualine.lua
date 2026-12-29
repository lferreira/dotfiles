-- import lualine plugin safely
local status, lualine = pcall(require, "lualine")
if not status then
	return
end

-- get lualine theme theme
local lualine_theme = require("lualine.themes.nord")
--
-- new colors for theme
local new_colors = {
	blue = "#65D1FF",
	green = "#3EFFDC",
	violet = "#FF61EF",
	yellow = "#FFDA7B",
	black = "#000000",
}

-- change lualine theme colors
lualine_theme.normal.a.bg = new_colors.blue
lualine_theme.insert.a.bg = new_colors.green
lualine_theme.visual.a.bg = new_colors.violet
lualine_theme.command = {
	a = {
		gui = "bold",
		bg = new_colors.yellow,
		fg = new_colors.black, -- black
	},
}

-- Show the file path from the repository root, so Chart.yaml is not ambiguous.
local function repo_filepath()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		return "[No Name]"
	end

	file = vim.fn.fnamemodify(file, ":p")
	local root = vim.fs.root(file, ".git")
	if root ~= nil and file:sub(1, #root) == root then
		return file:sub(#root + 2)
	end

	return vim.fn.fnamemodify(file, ":~:.")
end

-- configure lualine with modified theme
lualine.setup({
	sections = {
		lualine_c = { repo_filepath, require("pomodoro").statusline },
	},
	options = {
		theme = lualine_theme,
	},
})
