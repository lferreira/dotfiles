-- Download Avante native libraries for the pinned release.
vim.cmd("AvanteBuild --version v0.5.0")

local plugin_lua = vim.fn.stdpath("data") .. "/site/pack/packer/start/avante.nvim/lua"
local libraries = vim.fn.glob(plugin_lua .. "/*.so", false, true)
if #libraries == 0 then
	print("Avante native libraries were not downloaded.")
	vim.cmd("cq")
	return
end

-- v0.5.0 macOS release libraries reference a Nix libiconv path that is missing
-- on a normal Mac. Point them at the system library instead.
if vim.fn.has("mac") == 1 then
	local nix_iconv = "/nix/store/fgrxz4hr8f71hkhsddbvk8nxadpg67bv-libiconv-115.100.1/lib/libiconv.2.dylib"
	for _, library in ipairs(libraries) do
		local linked = vim.fn.system({ "otool", "-L", library })
		if linked:find(nix_iconv, 1, true) then
			vim.fn.system({ "install_name_tool", "-change", nix_iconv, "/usr/lib/libiconv.2.dylib", library })
			if vim.v.shell_error ~= 0 then
				print("Failed to rewrite libiconv path for " .. library)
				vim.cmd("cq")
				return
			end
			vim.fn.system({ "codesign", "--force", "--sign", "-", library })
			if vim.v.shell_error ~= 0 then
				print("Failed to sign " .. library)
				vim.cmd("cq")
				return
			end
		end
	end
end

print("Avante native libraries are ready.")
vim.cmd("qa")
