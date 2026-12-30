-- import nvim-treesitter plugin safely
local status, treesitter = pcall(require, "nvim-treesitter")
if not status then
	return
end

treesitter.setup()

local parsers = {
	"json",
	"javascript",
	"typescript",
	"tsx",
	"yaml",
	"html",
	"css",
	"markdown",
	"markdown_inline",
	"svelte",
	"graphql",
	"bash",
	"go",
	"lua",
	"rust",
	"vim",
	"dockerfile",
	"gitignore",
}

treesitter.install(parsers)

-- enable syntax highlighting
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local filetype = vim.bo[args.buf].filetype
		local lang = vim.treesitter.language.get_lang(filetype)
		if not lang then
			return
		end

		local has_parser = #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", true) > 0
		if not has_parser then
			return
		end

		vim.treesitter.start(args.buf, lang)
		-- enable indentation
		vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end,
})

-- enable autotagging (w/ nvim-ts-autotag plugin)
local autotag_status, autotag = pcall(require, "nvim-ts-autotag")
if autotag_status then
	autotag.setup()
end
