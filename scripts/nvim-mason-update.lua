local registry = require("mason-registry")
registry.refresh()

local outdated = {}
for _, pkg in ipairs(registry.get_installed_packages()) do
	local installed = pkg:get_installed_version()
	local latest = pkg:get_latest_version()
	print(("%s: %s -> %s"):format(pkg.name, tostring(installed), tostring(latest)))
	if installed ~= latest then
		table.insert(outdated, pkg)
	end
end

if #outdated == 0 then
	print("Mason packages are up to date.")
	return
end

for _, pkg in ipairs(outdated) do
	local done = false
	local success = false
	local err_msg = nil

	pkg:install({}, function(ok, result)
		success = ok
		err_msg = result
		done = true
	end)

	local finished = vim.wait(300000, function()
		return done
	end, 100)

	if not finished then
		error("Timed out installing " .. pkg.name)
	end
	if not success then
		error(("Failed to install %s: %s"):format(pkg.name, vim.inspect(err_msg)))
	end
	print("Updated " .. pkg.name)
end
