-- Integration test: MCPHub loads the merged Cursor and Claude server list.

local spec_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local nvim_root = vim.fn.fnamemodify(spec_dir, ":h")
local pack_root = vim.fn.expand("~/.local/share/nvim/site/pack/packer/start")

vim.opt.runtimepath:prepend(nvim_root)
vim.opt.runtimepath:prepend(pack_root .. "/mcphub.nvim")
vim.opt.runtimepath:prepend(pack_root .. "/plenary.nvim")

local function write_json(path, data)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	vim.fn.writefile({ vim.fn.json_encode(data) }, path)
end

local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp, "p")
local cursor_config = tmp .. "/cursor-mcp.json"
local claude_json = tmp .. "/claude.json"
local output = tmp .. "/servers.json"
local fixture = spec_dir .. "/mcp_fixture_server.py"

write_json(cursor_config, {
	mcpServers = {
		cursor_fixture = { command = "python3", args = { fixture } },
	},
})
write_json(claude_json, {
	mcpServers = {
		claude_fixture = { command = "python3", args = { fixture } },
	},
})

vim.fn.setenv("MCPHUB_CURSOR_CONFIG", cursor_config)
vim.fn.setenv("MCPHUB_CLAUDE_JSON", claude_json)
vim.fn.setenv("MCPHUB_CLAUDE_DESKTOP", tmp .. "/missing-desktop.json")
vim.fn.setenv("MCPHUB_SERVERS_OUTPUT", output)
vim.fn.setenv("MCPHUB_PORT", "37374")
vim.fn.system({ "bash", "-lc", "lsof -tiTCP:37374 -sTCP:LISTEN | xargs kill" })

require("luiz.plugins.mcphub")

local hub = require("mcphub").get_hub_instance()
local ready = vim.wait(15000, function()
	hub = require("mcphub").get_hub_instance()
	return hub ~= nil and hub:is_ready()
end, 100)

if not ready then
	io.stderr:write("FAIL: MCPHub did not become ready\n")
	os.exit(1)
end

local names = {}
vim.wait(10000, function()
	names = {}
	for _, server in ipairs(hub:get_servers(true)) do
		names[server.name] = true
	end
	return names.cursor_fixture and names.claude_fixture
end, 100)

local failures = 0
if not names.cursor_fixture then
	io.stderr:write("FAIL: merged hub is missing Cursor fixture server\n")
	failures = failures + 1
end
if not names.claude_fixture then
	io.stderr:write("FAIL: merged hub is missing Claude fixture server\n")
	failures = failures + 1
end

vim.fn.system({ "bash", "-lc", "lsof -tiTCP:37374 -sTCP:LISTEN | xargs kill" })
vim.fn.delete(tmp, "rf")

if failures > 0 then
	os.exit(1)
end

print("mcphub servers integration tests passed")
vim.cmd("qa!")
