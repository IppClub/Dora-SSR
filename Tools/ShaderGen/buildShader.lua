-- The same source, define and output name must be used for every backend.
local variants = {
	["fs_model3d.sc"] = {
		{"fs_model3d_sheen", "DORA_SHEEN_ROUGHNESS_TEXTURE=1"},
		{"fs_model3d_thickness_sheen", "DORA_THICKNESS_SHEEN_TEXTURE=1"},
	},
	["fs_model3d_simple.sc"] = {
		{"fs_model3d_base_color", "DORA_BASE_COLOR_TEXTURE=1"},
		{"fs_model3d_base_color_normal", "DORA_PBR_NORMAL=1"},
		{"fs_model3d_base_color_mr", "DORA_PBR_MR=1"},
		{"fs_model3d_base_color_normal_mr", "DORA_PBR_NORMAL_MR=1"},
		{"fs_model3d_single_mask", "DORA_SINGLE_MASK=1"},
		{"fs_model3d_single_nmr", "DORA_SINGLE_NMR=1"},
		{"fs_model3d_single_standard", "DORA_SINGLE_STANDARD=1"},
		{"fs_model3d_mask_base", "DORA_MASK_BASE=1"},
		{"fs_model3d_opaque_nmr", "DORA_OPAQUE_NORMAL_MR=1"},
		{"fs_model3d_standard", "DORA_PBR_STANDARD=1"},
	},
	["fs_shadow_model3d.sc"] = {
		{"fs_model3d_mask_shadow", "DORA_MASK_SHADOW=1"},
		{"fs_model3d_opaque_shadow", "DORA_OPAQUE_SHADOW=1"},
	},
}

local function read(path)
	local file = assert(io.open(path, "rb"))
	local data = file:read("*a")
	file:close()
	return data
end

return function(tool, bgfx, dir, file, targets)
	local function build(name, define)
		local header = dir .. "/" .. name .. ".bin.h"
		local tmp = header .. ".tmp"
		local parts = {}
		for _, target in ipairs(targets) do
			local platform, profile, suffix = table.unpack(target)
			local cmd = string.format(
				'"%s" -i "%s/src" --type %s --platform %s -f "%s/%s" -o "%s" -p %s -O 3 --bin2c %s_%s --varyingdef "%s/varying.def.sc"',
				tool, bgfx, file:sub(1, 1), platform, dir, file, tmp, profile, name, suffix, dir)
			if define then cmd = cmd .. " --define " .. define end
			-- cmd.exe strips the outer quotes when the executable is quoted.
			if platform == "windows" then cmd = '"' .. cmd .. '"' end
			print(name, suffix)
			assert(os.execute(cmd), "shaderc failed for " .. name .. " (" .. suffix .. ")")
			parts[#parts + 1] = read(tmp):gsub("[ \t\r]*\n", "\n")
			os.remove(tmp)
		end

		-- Mac produces the first four formats, Windows produces the DXBC tail.
		-- Keep the other host's output intact on partial or repeated builds.
		local existing = io.open(header, "rb")
		local old = existing and existing:read("*a") or ""
		if existing then existing:close() end
		local dx = old:find("static const uint8_t " .. name .. "_dx11[", 1, true) or #old + 1
		local data = table.concat(parts)
		if targets[1][3] == "dx11" then
			data = old:sub(1, dx - 1) .. data
		else
			data = data .. old:sub(dx)
		end
		if data ~= old then
			local out = assert(io.open(header, "wb"))
			assert(out:write(data))
			assert(out:close())
		end
	end

	build(assert(file:match("^(.*)%.sc$")))
	for _, variant in ipairs(variants[file] or {}) do
		build(table.unpack(variant))
	end
end
