-- oink.industries
-- lua source: addons/ark_camera/lua/weapons/gmod_tool/stools/catmullrom_camera_hitchcock.lua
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

TOOL.Category   = "Behavior Modifiers"
TOOL.Name       = "Hitchcock Effect"
TOOL.Command    = nil
TOOL.ConfigName	= nil
TOOL.Tab        = "CRCCams"

TOOL.ClientConVar["width"]  = "4"
TOOL.ClientConVar["endfov"] = "25"

function TOOL:LeftClick(trace)
	return CatmullRomCams.SToolMethods.HitchcockEffect.LeftClick(self, trace)
end

function TOOL:RightClick(trace)
	return CatmullRomCams.SToolMethods.HitchcockEffect.RightClick(self, trace)
end

function TOOL:Reload(trace)
	return CatmullRomCams.SToolMethods.HitchcockEffect.Reload(self, trace)
end

function TOOL:Think()
	return CatmullRomCams.SToolMethods.HitchcockEffect.Think(self)
end

function TOOL:ValidTrace(trace)
	return CatmullRomCams.SToolMethods.ValidTrace(trace)
end

function TOOL.BuildCPanel(panel)
	return CatmullRomCams.SToolMethods.HitchcockEffect.BuildCPanel(panel)
end

