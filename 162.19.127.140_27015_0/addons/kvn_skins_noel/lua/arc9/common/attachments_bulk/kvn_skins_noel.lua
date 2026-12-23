-- oink.industries
-- lua source: addons/kvn_skins_noel/lua/arc9/common/attachments_bulk/kvn_skins_noel.lua


local ATT

ATT = {}
ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Nuit de Noël"
ATT.Description = ""
ATT.Icon = Material("kaven/skins/noel/icones/awp.png", "mips smooth")
ATT.SortOrder = 0
ATT.Folder = "KAVEN/Noël"
ATT.Category = {"go_skins_awp"}
ATT.SubMaterial0 = "kaven/skins/noel/awp"
ATT.SubMaterial2 = "kaven/skins/noel/awp"
ATT.KavenAccessoires = {csgo_optic_scope_awp = {[0] = "kaven/skins/noel/awp"}}
ARC9.LoadAttachment(ATT, "kvn_skin_noel_awp")

ATT = {}
ATT.MenuCategory = "ARC9 - CSGO Attachments"
ATT.PrintName = "Pain d'épices"
ATT.Description = ""
ATT.Icon = Material("kaven/skins/noel/icones/ak.png", "mips smooth")
ATT.SortOrder = 0
ATT.Folder = "KAVEN/Noël"
ATT.Category = {"go_skins_ak47"}
ATT.SubMaterial0 = "kaven/skins/noel/ak"
ATT.SubMaterial1 = "kaven/skins/noel/ak"
ARC9.LoadAttachment(ATT, "kvn_skin_noel_ak")



if CLIENT then
	local LUNETTE, SKIN = "csgo_optic_scope_awp", "kvn_skin_noel_awp"
	local function porte(arme)
		for _, s in pairs(istable(arme.Attachments) and arme.Attachments or {}) do
			if istable(s) and s.Installed == SKIN then return true end
		end
		return false
	end
	local function envelopper(t)
		if not istable(t) or t.KavenNoel then return end
		t.KavenNoel = true
		local originale = t.DrawFunc
		t.DrawFunc = function(arme, modele, wm)
			if originale then originale(arme, modele, wm) end

			if modele.KavenNoelFait then return end
			modele.KavenNoelFait = true
			if IsValid(arme) and porte(arme) then modele:SetSubMaterial(0, "kaven/skins/noel/awp") end
		end
	end
	hook.Add("ARC9_LoadAttachment", "kvn_skins_noel", function(t, nom) if nom == LUNETTE then envelopper(t) end end)
	envelopper(ARC9.Attachments and ARC9.Attachments[LUNETTE])
end

