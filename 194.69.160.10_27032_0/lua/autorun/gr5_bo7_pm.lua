-- oink.industries
-- lua source: lua/autorun/gr5_bo7_pm.lua
local MODELE = "models/player/gr5_bo7_pm.mdl"

player_manager.AddValidModel("G-R5", MODELE)
player_manager.AddValidHands("G-R5", "models/weapons/c_arms_combine.mdl", 0, "00000000")
list.Set("PlayerOptionsModel", "G-R5", MODELE)

-- camera a hauteur de l'oeil du robot (un peu plus haut qu'un joueur normal)
if SERVER then
	local function ajuster(ply)
		timer.Simple(0, function()
			if not IsValid(ply) then return end
			if string.lower(ply:GetModel() or "") == MODELE then
				ply:SetViewOffset(Vector(0, 0, 67))
				ply:SetViewOffsetDucked(Vector(0, 0, 31))
				ply.GR5Vue = true
			elseif ply.GR5Vue then
				ply:SetViewOffset(Vector(0, 0, 64))
				ply:SetViewOffsetDucked(Vector(0, 0, 28))
				ply.GR5Vue = nil
			end
		end)
	end
	hook.Add("PlayerSpawn", "GR5_Vue", ajuster)
	hook.Add("PlayerSetModel", "GR5_Vue", ajuster)
end

