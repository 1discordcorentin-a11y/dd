-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/att/ins2_pm_honorary.lua
if not ATTACHMENT then
	ATTACHMENT = {}
end

ATTACHMENT.Name = "Honorary"
ATTACHMENT.Description = {
	"«For succesful execution of highly dangerous state orders,",
	"as well as valor and courage shown in the line of duty.»"
}
ATTACHMENT.Icon = "entities/tfa_ins2_pm_honorary.png"
ATTACHMENT.ShortName = "HONOR"

ATTACHMENT.WeaponTable = {
	["MaterialTable_V"] = {
		[1] = "marnal/armes/honorary/a55529ad/pm",
	},
	["VElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/honorary/a55529ad/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/honorary/a55529ad/pm",
			}
		}
	},
	["MaterialTable_W"] = {
		[1] = "marnal/armes/honorary/a55529ad/pm",
	},
	["WElements"] = {
		["mag"] = {
			["materials"] = {
				[1] = "marnal/armes/honorary/a55529ad/pm",
			}
		},
		["mag_ext"] = {
			["materials"] = {
				[1] = "marnal/armes/honorary/a55529ad/pm",
			}
		}
	},
	["WepSelectIcon_Override"] = "marnal/armes/vgui/hud/tfa_ins2_pm_honorary"
}

local function resetMatCache(att, wep)
	wep:ClearMaterialCache()
end

ATTACHMENT.Attach = resetMatCache
ATTACHMENT.Detach = resetMatCache

if not TFA_ATTACHMENT_ISUPDATING then
	TFAUpdateAttachments()
end

