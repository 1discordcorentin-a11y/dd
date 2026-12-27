-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_caracal_liveries.lua
if SERVER then AddCSLuaFile() end

local classes = {
	marnal_mrp_lvs_helicopter_caracal_armed = true,
	marnal_mrp_lvs_helicopter_caracal_unarmed = true,
}

local names = {
	"Gris mat - Armée de terre",
	"Forêt - Centre-Europe",
	"Désert - sable",
	"Neige - alpin",
	"Gris ardoise - Armée de l’air",
}

properties.Add("marnal_caracal_livery", {
	MenuLabel = "Livrées du Caracal",
	MenuIcon = "icon16/paintcan.png",
	Order = 600,

	Filter = function(_, vehicle, player)
		return IsValid(vehicle) and classes[vehicle:GetClass()] == true
			and vehicle:SkinCount() == #names
			and gamemode.Call("CanProperty", player, "skin", vehicle) == true
	end,

	Action = function() end,

	MenuOpen = function(self, option, vehicle)
		local submenu = option:AddSubMenu()
		for index, name in ipairs(names) do
			local skin = index - 1
			local item = submenu:AddOption(name)
			item:SetIsCheckable(true)
			item:SetRadio(true)
			item:SetChecked(vehicle:GetSkin() == skin)
			item.OnChecked = function(_, checked)
				if not checked then return end
				self:MsgStart()
				net.WriteEntity(vehicle)
				net.WriteUInt(skin, 3)
				self:MsgEnd()
			end
		end
	end,

	Receive = function(self, _, player)
		local vehicle, skin = net.ReadEntity(), net.ReadUInt(3)
		if not names[skin + 1] then return end
		if not properties.CanBeTargeted(vehicle, player) then return end
		if not self:Filter(vehicle, player) then return end
		vehicle:SetSkin(skin)
	end,
})

