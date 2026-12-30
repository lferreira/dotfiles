-- End-to-end assertions after Neovim starts with fixture MCP configs.

local hub
local ready = vim.wait(20000, function()
	local ok, mcphub = pcall(require, "mcphub")
	if not ok then
		return false
	end
	hub = mcphub.get_hub_instance()
	return hub ~= nil and hub:is_ready()
end, 100)

if not ready then
	io.stderr:write("FAIL: Neovim startup did not start MCPHub\n")
	vim.cmd("cquit 1")
	return
end

local expected = { "cursor_e2e", "claude_user_e2e", "claude_local_e2e", "claude_project_e2e" }
local names = {}
vim.wait(10000, function()
	names = {}
	for _, server in ipairs(hub:get_servers(true)) do
		names[server.name] = true
	end
	for _, name in ipairs(expected) do
		if not names[name] then
			return false
		end
	end
	return true
end, 100)
local failures = 0
for _, name in ipairs(expected) do
	if not names[name] then
		io.stderr:write("FAIL: MCPHub is missing " .. name .. "\n")
		failures = failures + 1
	end
end

if failures > 0 then
	vim.cmd("cquit 1")
	return
end

print("mcphub servers e2e tests passed")
vim.cmd("qa!")
