-- oink.industries
-- lua source: addons/scp_keycards/lua/guthscp/modules/guthscpkeycard/main.lua
-- Passerelle LockDown pour l'API publique Guthen/guthscpkeycard.
-- Ne charge aucun second PlayerUse ni aucune sauvegarde Guth.
local guthscp = rawget(_G, "guthscp")
local MODULE = {
	name = "Keycards LockDown",
	author = "LockDown",
	version = "2.1.7",
	description = "Compatibilité GuthSCP des cartes LockDown. Configuration et sauvegardes : SCPKC.",
	icon = "icon16/vcard.png",
	dependencies = { base = "2.2.0" },
	keycard_sweps = {},
	max_keycard_level = 0,
	NET_KEYCARD_LEVEL_UBITS = 1,
	SCPKCBridge = true,
}

-- Enregistre une définition SWEP (table, niveau number optionnel), sans recréer les armes.
function MODULE.register_keycard_swep(swep, level)
	level = level or swep.GuthSCPLVL
	if not isnumber(level) or level < 0 then return false end
	swep.GuthSCPLVL = level
	if not table.HasValue(MODULE.keycard_sweps, swep) then
		MODULE.keycard_sweps[#MODULE.keycard_sweps + 1] = swep
	end
	MODULE.max_keycard_level = math.max(MODULE.max_keycard_level, level)
	MODULE.NET_KEYCARD_LEVEL_UBITS = math.max(1, guthscp.helpers.number_of_ubits(MODULE.max_keycard_level))
	if CLIENT then guthscp.spawnmenu.add_weapon(swep, "Keycards") end
	return true
end

-- Lit le niveau d'une Entity ; -1 signifie non configurée (number).
function MODULE.get_entity_level(ent)
	return SCPKC and SCPKC.GetLevel(ent) or -1
end

-- Lit le titre d'une Entity (string).
function MODULE.get_entity_title(ent)
	return SCPKC and SCPKC.GetTitle(ent) or ""
end

-- Recherche une Entity visée par Player ; ignore_distance est un booléen optionnel.
function MODULE.find_configurable_entity_at_eye(ply, ignore_distance)
	if SCPKC then return SCPKC.FindTarget(ply, nil, ignore_distance) end
end

if SERVER then
	-- Modifie un niveau (Entity, number), en conservant les métadonnées LockDown.
	function MODULE.set_entity_level(ent, level)
		if not SCPKC or not IsValid(ent) or not isnumber(level) then return false end
		if level < 0 then
			SCPKC.ClearEntity(ent)
		else
			SCPKC.ApplyEntity(ent, level, SCPKC.GetTitle(ent), SCPKC.GetAccredsList(ent), SCPKC.IsHackBlocked(ent))
		end
		return true
	end

	-- Modifie le titre (Entity, string) ; ne change pas les droits d'accès.
	function MODULE.set_entity_title(ent, title)
		if not SCPKC or not IsValid(ent) or not isstring(title) then return false end
		SCPKC.SetTitle(ent, title)
		return true
	end
end

-- Enregistre les SWEPs après les autoruns ; aucun accès aux fichiers de sauvegarde.
function MODULE:init()
	timer.Simple(0, function()
		if guthscp.modules.guthscpkeycard ~= self or not SCPKC then return end
		for _, entry in ipairs(weapons.GetList()) do
			local swep = weapons.GetStored(entry.ClassName)
			local meta = swep and swep.SCPKC
			if not meta or meta.Cosmetic or meta.Hacker then continue end
			local level = meta.Omni and SCPKC.Config.MaxLevel or meta.Level
			if isnumber(level) then self.register_keycard_swep(swep, level) end
		end
	end)
end

guthscp.module.hot_reload("guthscpkeycard")
return MODULE

