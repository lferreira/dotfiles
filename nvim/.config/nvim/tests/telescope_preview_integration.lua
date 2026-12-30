-- Telescope preview highlighting must work with nvim-treesitter main.
local buf = vim.api.nvim_create_buf(false, true)
vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "local answer = 42" })
vim.bo[buf].filetype = "lua"

local ok, err = pcall(function()
	require("telescope.previewers.utils").highlighter(buf, "lua")
end)

if not ok then
	io.stderr:write("FAIL: Telescope preview highlighter failed: " .. tostring(err) .. "\n")
	vim.cmd("cquit 1")
	return
end

print("telescope preview highlighter passed")
vim.cmd("qa!")
