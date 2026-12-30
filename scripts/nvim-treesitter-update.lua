-- Update installed Treesitter parsers and wait for completion.
local treesitter = require("nvim-treesitter")
treesitter.setup()

local ok, err = pcall(function()
	treesitter.update():wait(300000)
end)
if not ok then
	print("Treesitter parser update failed: " .. tostring(err))
	vim.cmd("cq")
	return
end

print("Treesitter parsers are up to date.")
vim.cmd("qa")
