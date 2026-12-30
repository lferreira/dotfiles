-- Collect MCP servers from Cursor and Claude config files.

local M = {}

local function decode_file(path)
	if type(path) ~= "string" or path == "" or vim.fn.filereadable(path) == 0 then
		return nil
	end

	local ok, data = pcall(vim.fn.json_decode, table.concat(vim.fn.readfile(path), "\n"))
	if not ok or type(data) ~= "table" then
		return nil
	end

	return data
end

local function server_map(data)
	if type(data) ~= "table" then
		return nil
	end
	if type(data.mcpServers) == "table" then
		return data.mcpServers
	end
	if type(data.servers) == "table" then
		return data.servers
	end
	return nil
end

local function merge_servers(target, source)
	if type(source) ~= "table" then
		return
	end
	for name, config in pairs(source) do
		target[name] = config
	end
end

local function walk_dirs(start_dir)
	local dirs = {}
	local current = vim.fs.normalize(start_dir or vim.fn.getcwd())
	while current and current ~= "" do
		table.insert(dirs, current)
		local parent = vim.fs.dirname(current)
		if not parent or parent == current then
			break
		end
		current = parent
	end
	return dirs
end

local function resolved_path(path)
	return vim.fs.normalize(vim.fn.resolve(path))
end

local function project_entry(projects, dir)
	if type(projects) ~= "table" then
		return nil
	end
	if type(projects[dir]) == "table" then
		return projects[dir]
	end

	local wanted = resolved_path(dir)
	for project_path, entry in pairs(projects) do
		if type(entry) == "table" and resolved_path(project_path) == wanted then
			return entry
		end
	end
	return nil
end

function M.default_paths()
	local claude_config_dir = os.getenv("CLAUDE_CONFIG_DIR")
	local claude_json = vim.fn.expand("~/.claude.json")
	if claude_config_dir and claude_config_dir ~= "" then
		claude_json = vim.fs.joinpath(claude_config_dir, ".claude.json")
	end

	return {
		cursor_config = os.getenv("MCPHUB_CURSOR_CONFIG") or vim.fn.expand("~/.cursor/mcp.json"),
		claude_json = os.getenv("MCPHUB_CLAUDE_JSON") or claude_json,
		claude_desktop = os.getenv("MCPHUB_CLAUDE_DESKTOP")
			or vim.fn.expand("~/Library/Application Support/Claude/claude_desktop_config.json"),
		cwd = vim.fn.getcwd(),
		output = os.getenv("MCPHUB_SERVERS_OUTPUT")
			or vim.fs.joinpath(vim.fn.stdpath("state"), "mcphub", "servers.json"),
	}
end

-- Merge Cursor servers with Claude servers when those files exist.
function M.collect(opts)
	opts = opts or M.default_paths()
	local merged = {}

	merge_servers(merged, server_map(decode_file(opts.cursor_config)))
	merge_servers(merged, server_map(decode_file(opts.claude_desktop)))

	local claude = decode_file(opts.claude_json)
	if claude then
		merge_servers(merged, server_map(claude))
	end

	local dirs = walk_dirs(opts.cwd)
	for i = #dirs, 1, -1 do
		local dir = dirs[i]
		merge_servers(merged, server_map(decode_file(vim.fs.joinpath(dir, ".mcp.json"))))
		if claude then
			merge_servers(merged, server_map(project_entry(claude.projects, dir)))
		end
	end

	return merged
end

function M.write(path, merged)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	local encoded = vim.fn.json_encode({ mcpServers = merged or {} })
	if vim.fn.filereadable(path) == 1 then
		local current = table.concat(vim.fn.readfile(path), "\n")
		if current == encoded then
			pcall(vim.uv.fs_chmod, path, 384)
			return path
		end
	end
	vim.fn.writefile({ encoded }, path)
	pcall(vim.uv.fs_chmod, path, 384)
	return path
end

function M.sync(opts)
	opts = opts or M.default_paths()
	return M.write(opts.output, M.collect(opts))
end

return M
