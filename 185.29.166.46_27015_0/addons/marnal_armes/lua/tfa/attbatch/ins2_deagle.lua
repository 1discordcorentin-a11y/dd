-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/attbatch/ins2_deagle.lua
if not TFA_ATTACHMENT_ISUPDATING then TFAUpdateAttachments(false) return end

TFA.Attachments.RegisterFromTable("ins2_br_deagle_comp", {
	Name = "Muzzle Brake",
	Description = {
		TFA.AttachmentColors["+"], "10% less overall recoil", "5% less spread"
	},
	Icon = "entities/tfa_ins2_deagle_br_comp.png",
	ShortName = "COMP",

	WeaponTable = {
		Bodygroups_V = {
			Barrel_Ext = 1
		},
		Bodygroups_W = {
			Barrel_Ext = 1
		},
		Primary = {
			KickUp = function(wep, stat) return stat * 0.9 end,
			KickDown = function(wep, stat) return stat * 0.9 end,
			KickHorizontal = function(wep, stat) return stat * 0.95 end,

			Spread = function(wep, stat) return stat * 0.95 end,
			IronAccuracy = function(wep, stat) return stat * 0.95 end,
		},
		MuzzleFlashEffect = "tfa_muzzleflash_revolver",
		MuzzleAttachmentMod = function(wep, stat) return wep.MuzzleAttachmentComp or stat end,
	}
})
TFA.Attachments.RegisterFromTable("ins2_br_deagle_ext", {
	Name = "Long Barrel",
	Description = {
		TFA.AttachmentColors["+"], "5% less vertical recoil", "20% less horizontal recoil", "25% less spread", "25% longer effective firing range"
	},
	Icon = "entities/tfa_ins2_deagle_br_ext.png",
	ShortName = "LONG",

	WeaponTable = {
		Bodygroups_V = {
			Barrel = 1
		},
		Bodygroups_W = {
			Barrel = 1
		},
		Primary = {
			KickUp = function(wep, stat) return stat * 0.95 end,
			KickDown = function(wep, stat) return stat * 0.95 end,
			KickHorizontal = function(wep, stat) return stat * 0.8 end,

			Spread = function(wep, stat) return stat * 0.75 end,
			IronAccuracy = function(wep, stat) return stat * 0.75 end,

			RangeFalloff = function(wep, stat) return stat * 1.25 end,
		},
		MuzzleAttachmentMod = function(wep, stat) return wep.MuzzleAttachmentExt or stat end,
	}
})

local function resetMatCache(att, wep)
	wep.MaterialCached = false
end

TFA.Attachments.RegisterFromTable("ins2_deagle_black", {
	Name = "Black Finish",
	Description = {
		Color(80, 160, 153), "- We're 100% BLACK.",
		Color(255, 255, 255), "- Me too."
	},
	Icon = "entities/tfa_ins2_deagle_black.png",
	ShortName = "BLACK",

	WeaponTable = {
		MaterialTable_V = {
			[1] = "marnal/armes/black/cfbba48b/deagle",
			[2] = "marnal/armes/black/cfbba48b/grip",
		},
		MaterialTable_W = {
			[1] = "marnal/armes/black/cfbba48b/deagle",
			[2] = "marnal/armes/black/cfbba48b/grip",
		},
		WepSelectIcon_Override = "marnal/armes/vgui/hud/tfa_ins2_deagle_black"
	},
	Attach = resetMatCache,
	Detach = resetMatCache
})
TFA.Attachments.RegisterFromTable("ins2_deagle_gold", {
	Name = "Gold Finish",
	Description = {
		TFA.AttachmentColors["+"], "Reflective golden metallic finish", "Engravings (with no tactical advantages whatsoever)",
		TFA.AttachmentColors["="], "Better than silver"
	},
	Icon = "entities/tfa_ins2_deagle_gold.png",
	ShortName = "GOLD",

	WeaponTable = {
		MaterialTable_V = {
			[1] = "marnal/armes/gold/c86f4eb9/deagle",
			[2] = "marnal/armes/gold/c86f4eb9/grip",
		},
		MaterialTable_W = {
			[1] = "marnal/armes/gold/c86f4eb9/deagle",
			[2] = "marnal/armes/gold/c86f4eb9/grip",
		},
		WepSelectIcon_Override = "marnal/armes/vgui/hud/tfa_ins2_deagle_gold"
	},
	Attach = resetMatCache,
	Detach = resetMatCache
})
TFA.Attachments.RegisterFromTable("ins2_deagle_olive", {
	Name = "OD Green Finish",
	Description = {
		TFA.AttachmentColors["+"], "- We're 100% GREEN.",
		Color(255, 255, 255), "- Me too.",
		TFA.AttachmentColors["-"], "Does not affect the camo index",
	},
	Icon = "entities/tfa_ins2_deagle_od.png",
	ShortName = "GREEN",

	WeaponTable = {
		MaterialTable_V = {
			[1] = "marnal/armes/od/5474e846/deagle",
			[2] = "marnal/armes/od/5474e846/grip",
		},
		MaterialTable_W = {
			[1] = "marnal/armes/od/5474e846/deagle",
			[2] = "marnal/armes/od/5474e846/grip",
		},
		WepSelectIcon_Override = "marnal/armes/vgui/hud/tfa_ins2_deagle_od"
	},
	Attach = resetMatCache,
	Detach = resetMatCache
})
