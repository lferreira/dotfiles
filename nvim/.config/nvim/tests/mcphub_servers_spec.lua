-- Unit tests for merging Cursor and Claude MCP server configs.

local spec_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local nvim_root = vim.fn.fnamemodify(spec_dir, ":h")
vim.opt.runtimepath:prepend(nvim_root)

local servers = require("luiz.mcphub.servers")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write("FAIL: " .. message .. "\n")
end

local function assert_eq(actual, expected, message)
	if actual ~= expected then
		fail(string.format("%s\n  expected: %s\n  actual:   %s", message, vim.inspect(expected), vim.inspect(actual)))
	end
end

local function assert_true(value, message)
	if not value then
		fail(message)
	end
end

local function write_json(path, data)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	local file = assert(io.open(path, "w"))
	file:write(vim.fn.json_encode(data))
	file:close()
end

local tmp = vim.fn.tempname()
vim.fn.mkdir(tmp, "p")

local cursor_config = tmp .. "/cursor-mcp.json"
local claude_json = tmp .. "/claude.json"
local claude_desktop = tmp .. "/claude-desktop.json"
local project_dir = tmp .. "/project"
local nested_dir = project_dir .. "/src"
vim.fn.mkdir(nested_dir, "p")

write_json(cursor_config, {
	mcpServers = {
		cursor_only = { command = "cursor-server" },
		shared = { command = "from-cursor" },
	},
})

local unresolved_project_dir = project_dir:gsub("^/private", "")
write_json(claude_json, {
	userID = "should-not-be-copied",
	mcpServers = {
		claude_user = { command = "claude-user-server" },
		shared = { command = "from-claude-user" },
	},
	projects = {
		[unresolved_project_dir] = {
			mcpServers = {
				claude_local = { command = "claude-local-server" },
			},
		},
	},
})

write_json(project_dir .. "/.mcp.json", {
	mcpServers = {
		claude_project = { command = "claude-project-server" },
	},
})

write_json(claude_desktop, {
	mcpServers = {
		claude_desktop = { command = "claude-desktop-server" },
	},
})

local merged = servers.collect({
	cursor_config = cursor_config,
	claude_json = claude_json,
	claude_desktop = claude_desktop,
	cwd = nested_dir,
})

assert_eq(merged.cursor_only.command, "cursor-server", "keeps Cursor servers")
assert_eq(merged.claude_user.command, "claude-user-server", "loads Claude user servers when configured")
assert_eq(merged.claude_local.command, "claude-local-server", "loads Claude local project servers for cwd")
assert_eq(merged.claude_project.command, "claude-project-server", "loads Claude project .mcp.json")
assert_eq(merged.claude_desktop.command, "claude-desktop-server", "loads Claude Desktop servers when configured")
assert_eq(merged.shared.command, "from-claude-user", "Claude user servers override Cursor on name clash")
assert_true(merged.userID == nil, "does not copy Claude account fields into the server map")

local cursor_only = servers.collect({
	cursor_config = cursor_config,
	claude_json = tmp .. "/missing-claude.json",
	claude_desktop = tmp .. "/missing-desktop.json",
	cwd = nested_dir,
})
assert_eq(cursor_only.cursor_only.command, "cursor-server", "still loads Cursor when Claude is not configured")
assert_true(cursor_only.claude_user == nil, "skips Claude servers when Claude config is missing")

local output = tmp .. "/merged.json"
servers.write(output, merged)
local written = vim.fn.json_decode(table.concat(vim.fn.readfile(output), "\n"))
assert_eq(written.mcpServers.claude_user.command, "claude-user-server", "writes merged mcpServers file")
local mode = vim.fn.getfperm(output)
assert_true(mode == "rw-------", "writes merged config as owner-only, got " .. tostring(mode))

vim.fn.delete(tmp, "rf")

if failures > 0 then
	io.stderr:write(failures .. " unit tests failed\n")
	os.exit(1)
end

print("mcphub servers unit tests passed")
