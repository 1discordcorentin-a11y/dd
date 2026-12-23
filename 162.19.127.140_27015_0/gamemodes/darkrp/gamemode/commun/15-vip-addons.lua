-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/15-vip-addons.lua





















local V = KAVEN.VIP
V.RANG = "kvn_vip"

local meta = FindMetaTable("Player")

V.GetUserGroupOriginal = V.GetUserGroupOriginal or meta.GetUserGroup
V.GroupeReel = function(ply) return V.GetUserGroupOriginal(ply) end



local APPELANTS = {
	{ "zmlab2/util/player/sh_player", "farm" },
	{ "ztrashman/sh/ztm_utility", "farm" },
	{ "zrms/sh/zrmine_utility", "farm" },
	{ "zerosyeastbeast/sv/zyb_condenser_sv", "farm" },
	{ "zerosyeastbeast/cl/zyb_condenser_cl", "farm" },
	{ "zrush/sv/zrush_machinepanel", "farm" },
	{ "zrush/cl/zrush_machine_vgui", "farm" },
	{ "oneprint/shared", "farm" },



	{ "zclib/util/player/sh_player", "farm" },
	{ "scb/sh_chatbox", "socle" },
}

local function moduleDe(source)
	for _, a in ipairs(APPELANTS) do
		if string.find(source, a[1], 1, true) then return a[2] end
	end
end

local function aLeModule(ply, id)
	if id == "socle" then return V.Socle(ply) end
	return V.A(ply, id)
end



local sansRien = setmetatable({}, { __mode = "k" })

local function enveloppe(ply)
	local reel = V.GetUserGroupOriginal(ply)


	local maintenant = RealTime()
	if (sansRien[ply] or 0) > maintenant then return reel end
	if ply:GetNWString(V.NW, "") == "" and ply:GetNWString(V.NW_SIMULE, "") == ""
		and ply:GetNWString(V.NW_CADEAUX, "") == "" then
		sansRien[ply] = maintenant + 1
		return reel
	end
	sansRien[ply] = nil

	local info = debug.getinfo(2, "S")
	local id = info and moduleDe(info.short_src or "")
	if not id then return reel end

	if V.Simule(ply) then return aLeModule(ply, id) and V.RANG or "user" end
	if V.Tout(ply) then return reel end

	if id == "socle" and reel ~= "user" then return reel end
	return aLeModule(ply, id) and V.RANG or reel
end








V.Enveloppes = V.Enveloppes or setmetatable({}, { __mode = "k" })
V.Enveloppes[enveloppe] = true

function V.EnvelopperGroupe()
	local actuelle = meta.GetUserGroup
	if actuelle == enveloppe then return end
	if not V.Enveloppes[actuelle] then V.GetUserGroupOriginal = actuelle end
	meta.GetUserGroup = enveloppe
end

V.EnvelopperGroupe()
timer.Simple(0, function() V.EnvelopperGroupe() end)
timer.Create("kaven_vip_groupe", 10, 0, function() V.EnvelopperGroupe() end)







V.ModuleVoiture = {}
for id, m in pairs(V.Modules) do
	if m.voiture then V.ModuleVoiture[m.voiture] = id end
end

local function voitureRefusee(ply, vehicule)


	if SERVER and IsValid(ply) and ply.KavenEssaiEnCours then return false end


	local VC = KAVEN.Statue and KAVEN.Statue.VoitureOr and KAVEN.Statue.VoitureOr.Concession
	if istable(vehicule) and VC and VC.Id and VC.Id() ~= 0 and tonumber(vehicule.id) == VC.Id() then return false end
	local id = istable(vehicule) and V.ModuleVoiture[vehicule.class or ""]
	if not id or V.A(ply, id) then return false end
	if SERVER then
		if KAVEN.Boutique and KAVEN.Boutique.Proposer then
			local nom = istable(vehicule) and isstring(vehicule.name) and vehicule.name ~= "" and ("« " .. vehicule.name .. " »") or "cette voiture"

			KAVEN.Boutique.Proposer(ply, { id }, "Débloque " .. nom .. " " .. (V.OuLePrendre(id) or "sur kavenrp.fr/boutique") .. ".", "prop:voiture")
			if not (ply.KvnOuvreVoiture and CurTime() - ply.KvnOuvreVoiture < 2) then ply.KvnOuvreVoiture = CurTime() KAVEN.Net.Envoyer("kvn.boutique.ouvrir", ply, { source = "prop:voiture" }) end
		else
			DarkRP.notify(ply, 1, 8, "Débloque cette voiture " .. (V.OuLePrendre(id) or "sur kavenrp.fr/boutique") .. ".")
		end
	end
	return true
end

hook.Add("RCD:CanBuyVehicle", "kaven_vip", function(ply, vehicule)
	if voitureRefusee(ply, vehicule) then return false end
end)
hook.Add("RCD:CanSpawnVehicle", "kaven_vip", function(ply, vehicule)
	if voitureRefusee(ply, vehicule) then return false end
end)

