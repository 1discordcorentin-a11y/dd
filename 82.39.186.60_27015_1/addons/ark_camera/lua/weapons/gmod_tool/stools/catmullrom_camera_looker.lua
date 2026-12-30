-- oink.industries
-- lua source: addons/ark_camera/lua/weapons/gmod_tool/stools/catmullrom_camera_looker.lua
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
TOOL.Name       = "Smart Look"
TOOL.Command    = nil
TOOL.ConfigName	= nil
TOOL.Tab        = "CRCCams"

TOOL.ClientConVar["block"]   = tostring(MASK_OPAQUE)
TOOL.ClientConVar["target"]  = "1"
TOOL.ClientConVar["range"]   = "512"
TOOL.ClientConVar["percent"] = "1"
TOOL.ClientConVar["closest"] = "0"

function TOOL:LeftClick(trace)
	return CatmullRomCams.SToolMethods.SmartLook.LeftClick(self, trace)
end

function TOOL:RightClick(trace)
	return CatmullRomCams.SToolMethods.SmartLook.RightClick(self, trace)
end

function TOOL:Reload(trace)
	return CatmullRomCams.SToolMethods.SmartLook.Reload(self, trace)
end

function TOOL:Think()
	return CatmullRomCams.SToolMethods.SmartLook.Think(self)
end

function TOOL:ValidTrace(trace)
	return CatmullRomCams.SToolMethods.ValidTrace(trace)
end

function TOOL.BuildCPanel(panel)
	return CatmullRomCams.SToolMethods.SmartLook.BuildCPanel(panel)
end

