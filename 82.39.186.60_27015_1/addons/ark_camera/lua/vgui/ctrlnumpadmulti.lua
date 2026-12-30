-- oink.industries
-- lua source: addons/ark_camera/lua/vgui/ctrlnumpadmulti.lua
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

local PANEL = {}

function PANEL:Init()
	self.Label  = vgui.Create("DLabel",       self)
	self.NumPad = vgui.Create("DNumPadMulti", self)

	self.Label:SetTextColor(color_white)

	self:SetPaintBackground(false)
end

function PANEL:SetLabel(txt)
	self.Label:SetText(txt or "Unnamed CtrlNumPadMulti: ")
end

function PANEL:SetConVar(varname)
	self.ConVar = varname

	self.NumPad:SetConVar(varname)
end

function PANEL:GetConVar()
	return self.ConVar
end

function PANEL:PerformLayout()
	self.NumPad:InvalidateLayout(true)
	self.NumPad:Center()
	self.NumPad:AlignBottom(5)

	self.Label:CenterHorizontal()
	self.Label:AlignTop(5)
	self.Label:SizeToContents()

	self:SetTall(self.Label:GetTall() + self.NumPad:GetTall() + 15)
end

vgui.Register("CtrlNumPadMulti", PANEL, "DPanel")

