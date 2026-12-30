-- import avante plugin safely
local status, avante = pcall(require, "avante")
if not status then
	return
end

-- Cursor CLI uses the same company subscription as the Cursor app.
-- Sign in once with: agent login
local agent_cmd = vim.fn.exepath("agent")
if agent_cmd == "" and vim.fn.executable(vim.fn.expand("~/.local/bin/agent")) == 1 then
	agent_cmd = vim.fn.expand("~/.local/bin/agent")
end

local path = os.getenv("PATH") or ""
local local_bin = vim.fn.expand("~/.local/bin")
if not path:find(local_bin, 1, true) then
	path = local_bin .. ":" .. path
end

avante.setup({
	provider = "cursor",
	mode = "agentic",
	selector = {
		provider = "telescope",
	},
	acp_providers = {
		cursor = {
			command = agent_cmd ~= "" and agent_cmd or (local_bin .. "/agent"),
			args = { "acp" },
			auth_method = "cursor_login",
			env = {
				HOME = os.getenv("HOME"),
				PATH = path,
			},
		},
	},
	system_prompt = function()
		local hub = require("mcphub").get_hub_instance()
		return hub and hub:get_active_servers_prompt() or ""
	end,
	custom_tools = function()
		return {
			require("mcphub.extensions.avante").mcp_tool(),
		}
	end,
})

local render_ok, render_markdown = pcall(require, "render-markdown")
if render_ok then
	render_markdown.setup({
		file_types = { "markdown", "Avante" },
	})
end
