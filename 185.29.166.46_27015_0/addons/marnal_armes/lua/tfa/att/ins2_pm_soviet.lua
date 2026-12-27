-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_pm_soviet.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Classic Soviet Vintage"
ATTACHMENT.Description = {}
ATTACHMENT.Icon = "entities/tfa_ins2_pm_soviet.png"
ATTACHMENT.ShortName = "OLD"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/soviet/94545443/pm",
	},
	["VElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/soviet/94545443/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/soviet/94545443/pm",
			}
		}
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/soviet/94545443/pm",
	},
	["WElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/soviet/94545443/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/soviet/94545443/pm",
			}
		}
	},
	["WepSelectIcon_Override"] = "marnal/armes/vgui/hud/tfa_ins2_pm_soviet"
}

local function resetMatCache(att, wep)
	wep:ClearMaterialCache()
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

