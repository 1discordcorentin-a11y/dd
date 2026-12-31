-- oink.industries
-- lua source: addons/gprotect/lua/g_protect/sh_gprotect_config.lua
gProtect = gProtect or {}
gProtect.config = gProtect.config or {}

gProtect.config.Prefix = "[Protection] "   -- Liberty Paris

gProtect.config.FrameSize = {x = 720, y = 530}

gProtect.config.SelectedLanguage = "fr"   -- Liberty Paris : traduction française fournie

gProtect.config.StorageType = "sql_local" -- (sql_local, mysql)

gProtect.config.EnableOwnershipHUD = true

gProtect.config.IgnoreEntitiesHUD = { -- Entities in this list will be ignored by the ray used for the ownership HUD.
	["mg_viewmodel"] = true,
    ["viewmodel"] = true
}

gProtect.config.DisableOwnershipRayDetection = false -- Enable this if you dont have fading doors and such to slightly improve performance.

gProtect.config.DisableBuddySystem = false

gProtect.config.HideToolsInSpawnMenu = true -- Enable this to hide tools and categories if you dont have permission to use them

gProtect.config.Permissions = {
	["gProtect_Settings"] = { -- This is for modifying the values in gProtect
		-- Liberty Paris : direction (Superadmin = groupe supermodo, Responsable Staff, Fondateur) — 07/11
		["supermodo"] = true, ["resp_staff"] = true,
		["superadmin"] = true
	},
	["gProtect_StaffNotifications"] = { -- These groups will receive notifications from detections
		-- Liberty Paris : tout le staff confirmé (pas modo_test)
		["moderateur"] = true, ["resp_modo"] = true, ["admin"] = true, ["supermodo"] = true, ["resp_staff"] = true,
		["superadmin"] = true
	},
	["gProtect_DashboardAccess"] = { -- These groups will be able to open the gProtect menu
		-- Liberty Paris : admin et plus (le tableau de bord peut geler / supprimer les props de n'importe qui)
		["admin"] = true, ["supermodo"] = true, ["resp_staff"] = true,
		["superadmin"] = true
	}
}
