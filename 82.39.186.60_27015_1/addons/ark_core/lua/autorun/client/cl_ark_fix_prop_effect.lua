-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_fix_prop_effect.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local function ApplyFix()
	local ENT = scripted_ents.Get("prop_effect")
	if not ENT or ENT.ArkFixed then return end

	local oldDraw = ENT.Draw
	function ENT:Draw(flags)
		flags = flags or 0
		if not IsValid(self.AttachedEntity) then return end
		return oldDraw(self, flags)
	end
	ENT.ArkFixed = true
	scripted_ents.Register(ENT, "prop_effect")
	print("[ARK] prop_effect Draw flags fix applied.")
end

hook.Add("InitPostEntity", "FixPropEffectCrash", ApplyFix)
ApplyFix()

