-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/002_pvp-changes/simple-weapon-base_patcher_sh.lua
---@param tbl table
---@param path string
---@return any
---@return string
local function pathTable(tbl, path)
	if not path:find(".", nil, true) then
		return tbl, path
	end

	local splittedPath = path:Split(".")

	local ret = tbl

	for i = 1, #splittedPath - 1 do
		ret = ret[splittedPath[i]]
	end

	return ret, splittedPath[#splittedPath]
end

---@param swep SWEP
---@param path string
---@param patcher (fun(v: any): any)
local function patchVar(swep, path, patcher)
	local bakField = "__Patcher__" .. path

	local tableToPatch, field = pathTable(swep, path)

	tableToPatch[bakField] = tableToPatch[bakField] or tableToPatch[field]

	local origVal = tableToPatch[bakField]

	if origVal == nil then
		origVal = pathTable(weapons.GetStored(swep.Base), path)[field]
	end

	if origVal == nil then
		return print("WARNING: failed to patch " .. swep.ClassName .. ": field " .. path .. " is invalid")
	end

	tableToPatch[field] = patcher(origVal)
end

local function patch()
	---@param x number
	---@return fun(v: any): any
	local function mul(x)
		return function(v)
			return v * x
		end
	end

	---@param x any
	---@return fun(v: any): any
	local function set(x)
		return function(_)
			return x
		end
	end

	---@type { [string]: { [string]: (fun(v: any): any) } }
	local toPatch = {
		--
		-- sniper rifles
		--
		["simple_css_g3sg1"] = { ["Primary.Damage"] = set(50) },
		["simple_css_sg550"] = { ["Primary.Damage"] = set(50) },
	}

	for class, patchList in pairs(toPatch) do
		local swep = weapons.GetStored(class) --[[@as SWEP]]

		for field, patcher in pairs(patchList) do
			patchVar(swep, field, patcher)
		end
	end
end

if GAMEMODE then
	patch()
else
	hook.Add("Initialize", "SimpleWeaponBasePatcher", patch)
end

