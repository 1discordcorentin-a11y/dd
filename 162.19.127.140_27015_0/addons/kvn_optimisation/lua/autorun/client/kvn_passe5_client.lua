-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_passe5_client.lua















if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end






local glideVehicules, nGlide = {}, 0

local function compterGlide(ent)
	if IsValid(ent) and ent.IsGlideVehicle and not glideVehicules[ent] then
		glideVehicules[ent] = true
		nGlide = nGlide + 1
	end
end




hook.Add("OnEntityCreated", "kvn_passe5_glide", function(ent)
	if not IsValid(ent) then return end
	if ent.IsGlideVehicle then return compterGlide(ent) end
	local classe = ent:GetClass()
	if string.find(classe, "glide", 1, true) or string.sub(classe, 1, 4) == "kvn_" then
		timer.Simple(0, function() compterGlide(ent) end)
	end
end)
hook.Add("EntityRemoved", "kvn_passe5_glide", function(ent)
	if glideVehicules[ent] then
		glideVehicules[ent] = nil
		nGlide = nGlide - 1
	end
end)

local function glideCrochets()
	local t = hook.GetTable()
	local cibles = {
		{ "UpdateAnimation", "Glide.OverridePlayerAnim", 5, 41 },
		{ "CalcMainActivity", "Glide.OverridePlayerActivity", 61, 106 },
	}
	local poses, sautes = 0, {}
	for _, c in ipairs(cibles) do
		local f = t[c[1]] and t[c[1]][c[2]]
		local deja = K.glideOrig and K.glideOrig[c[2]]
		if deja then f = deja end
		if f == nil then
			sautes[#sautes + 1] = c[2] .. " absent"
		elseif empreinte(f, "glide/sh_anims.lua", c[3], c[4]) then
			K.glideOrig = K.glideOrig or {}
			K.glideOrig[c[2]] = f
			local orig = f
			hook.Add(c[1], c[2], function(ply, ...)
				if nGlide == 0 then return end
				return orig(ply, ...)
			end)
			poses = poses + 1
		else
			sautes[#sautes + 1] = c[2] .. " different de la version lue"
		end
	end
	for _, e in ipairs(ents.GetAll()) do compterGlide(e) end
	note("glide_animations", poses > 0, string.format("%d crochet(s) endormis sans vehicule Glide (%d present(s))%s",
		poses, nGlide, #sautes > 0 and (" ; " .. table.concat(sautes, ", ")) or ""))
end



local ORDRE = {
	{ "glide_animations", glideCrochets },
}

local function appliquer()
	for _, c in ipairs(ORDRE) do
		local ok, err = pcall(c[2])
		if not ok then note(c[1], false, "erreur : " .. tostring(err)) end
	end
end
K.Passe5 = appliquer

hook.Add("InitPostEntity", "kvn_passe5_client", function()

	timer.Simple(0.1, appliquer)
end)
if IsValid(LocalPlayer()) then appliquer() end

