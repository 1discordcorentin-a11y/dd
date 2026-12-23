-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/kvn_passe10_partage.lua











AddCSLuaFile()

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.partage = K.partage or {}
K.p10Origine = K.p10Origine or {}
local ORIGINE = K.p10Origine

local EMOTES = { "surrender", "dab", "facepunch", "flip", "frontflip", "middlefinger", "salute" }

local function emotes()
	local base = weapons.GetStored("leafy_base")
	local vrai = base and (ORIGINE[base.NearWall] or base.NearWall)
	local i = isfunction(vrai) and debug.getinfo(vrai, "S")
	if not (i and string.EndsWith(i.short_src or "", "weapons/leafy_base/shared.lua") and i.linedefined == 995
		and i.lastlinedefined == 998) then
		K.partage.p10_emotes = { ok = false, detail = "leafy_base absente ou changee : laissee telle quelle" }
		return
	end
	local env = function(self, ...)
		if self.NearWallType == 0 and self.IronSights ~= true then return false end
		return vrai(self, ...)
	end
	ORIGINE[env] = vrai
	base.NearWall = env
	local faites = {}
	for _, classe in ipairs(EMOTES) do
		local w = weapons.GetStored(classe)

		if w and w.Base == "leafy_base" and (rawget(w, "NearWall") == nil or ORIGINE[rawget(w, "NearWall")]) then
			if rawget(w, "NearWall") ~= nil then w.NearWall = env end

			for _, e in ipairs(ents.FindByClass(classe)) do e.NearWall = env end
			faites[#faites + 1] = classe
		end
	end
	K.partage.p10_emotes = { ok = true, detail = "emotes sans trace de visee a chaque tick : " .. table.concat(faites, ", ") }
end

hook.Add("InitPostEntity", "kvn_passe10_partage", function()
	timer.Simple(1, function() pcall(emotes) end)
end)
if GAMEMODE then pcall(emotes) end

