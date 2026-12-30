-- oink.industries
-- lua source: addons/ark_camera/lua/weapons/gmod_tool/stools/catmullrom_camera.lua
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

TOOL.Category   = "Main"
TOOL.Name       = "Camera Layout"
TOOL.Command    = nil
TOOL.ConfigName	= nil
TOOL.Tab        = "CRCCams"

TOOL.ClientConVar["key"] = "-1"

TOOL.ClientConVar["facetraveldir"] = "0"

TOOL.ClientConVar["bankonturn"]    = "1"
TOOL.ClientConVar["bankdelta_max"] = "1"
TOOL.ClientConVar["bank_multi"]    = "1"

TOOL.ClientConVar["zoom"] = "75"

TOOL.ClientConVar["enable_roll"] = "0"
TOOL.ClientConVar["roll"]        = "0"

function TOOL:LeftClick(trace)
	return CatmullRomCams.SToolMethods.Layout.LeftClick(self, trace)
end

function TOOL:RightClick(trace)
	return CatmullRomCams.SToolMethods.Layout.RightClick(self, trace)
end

function TOOL:Reload(trace)
	return CatmullRomCams.SToolMethods.Layout.Reload(self, trace)
end

function TOOL:Think()
	return CatmullRomCams.SToolMethods.Layout.Think(self)
end

function TOOL:ValidTrace(trace)
	return CatmullRomCams.SToolMethods.ValidTrace(trace)
end

function TOOL.BuildCPanel(panel)
	return CatmullRomCams.SToolMethods.Layout.BuildCPanel(panel)
end

