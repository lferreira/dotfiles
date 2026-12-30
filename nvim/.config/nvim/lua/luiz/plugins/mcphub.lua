-- import mcphub plugin safely
local status, mcphub = pcall(require, "mcphub")
if not status then
	return
end

local servers = require("luiz.mcphub.servers")
local config_path = servers.sync()

-- Cursor and Claude keep MCP servers in different files. Merge them into one
-- hub config so Neovim can use whichever of those apps is configured.
local port = tonumber(os.getenv("MCPHUB_PORT") or "") or 37373

mcphub.setup({
	config = config_path,
	port = port,
	use_bundled_binary = true,
	workspace = {
		enabled = false,
	},
	extensions = {
		avante = {
			make_slash_commands = true,
		},
	},
})

vim.api.nvim_create_autocmd("DirChanged", {
	group = vim.api.nvim_create_augroup("LuizMcpHubServers", { clear = true }),
	callback = function()
		servers.sync()
	end,
})
