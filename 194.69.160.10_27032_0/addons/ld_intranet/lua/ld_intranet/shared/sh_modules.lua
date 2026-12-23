-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_modules.lua
-- LD Intranet · kill-switch modules + helpers communs
LD_Intranet = LD_Intranet or {}

--[[
True si le module est active (Config.Modules[id] ~= false).
@param id string
@return boolean
]]
function LD_Intranet.IsModuleEnabled(id)
	id = tostring(id or "")
	if id == "" then return false end
	local mods = LD_Intranet.Config and LD_Intranet.Config.Modules
	if not istable(mods) then return true end
	return mods[id] ~= false
end

--[[
Autorise si SA, admin (si flag), ou JobMatches stems.
@param ply Player
@param stems table|nil
@param adminsFlag boolean|nil
@return boolean
]]
function LD_Intranet.AllowStems(ply, stems, adminsFlag)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	if adminsFlag and ply:IsAdmin() then return true end
	if LD_Intranet.JobMatches then
		return LD_Intranet.JobMatches(ply, stems)
	end
	return false
end

--[[
Encode table -> compressed payload for net.
@param tbl table
@return string|nil data, number|nil len
]]
function LD_Intranet.NetPack(tbl)
	local json = util.TableToJSON(tbl or {}) or "{}"
	local data = util.Compress(json)
	if not data then return nil, nil end
	return data, #data
end

--[[
Decode compressed net payload.
@param data string
@param len number
@return table
]]
function LD_Intranet.NetUnpack(data, len)
	len = tonumber(len) or 0
	if not data or len <= 0 then return {} end
	local raw = util.Decompress(data)
	if not raw or raw == "" then return {} end
	local ok, tbl = pcall(util.JSONToTable, raw)
	if ok and istable(tbl) then return tbl end
	return {}
end

