-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_pm_alt.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Alternative Look"
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/tfa_ins2_pm_alt.png"
ATTACHMENT.ShortName = "ALT"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/alt/fd2d7856/pm",
	},
	["VElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/alt/fd2d7856/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/alt/fd2d7856/pm",
			}
		}
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/alt/fd2d7856/pm",
	},
	["WElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/alt/fd2d7856/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/alt/fd2d7856/pm",
			}
		}
	},
	["WepSelectIcon_Override"] = "marnal/armes/vgui/hud/tfa_ins2_pm_alt"
}

local function resetMatCache(att, wep)
	wep:ClearMaterialCache()
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

