-- oink.industries
-- lua source: addons/g_protect/lua/g_protect/sh_gprotect_config.lua
gProtect = gProtect or {}
gProtect.config = gProtect.config or {}

gProtect.config.Prefix = "[gProtect] "

gProtect.config.FrameSize = {x = 720, y = 530}

gProtect.config.SelectedLanguage = "fr"

gProtect.config.StorageType = "sql_local" -- (sql_local, mysql)

gProtect.config.EnableOwnershipHUD = true

gProtect.config.IgnoreEntitiesHUD = { -- Entities in this list will be ignored by the ray used for the ownership HUD.
	["mg_viewmodel"] = true,
}

gProtect.config.DisableOwnershipRayDetection = false -- Enable this if you dont have fading doors and such to slightly improve performance.

gProtect.config.DisableBuddySystem = false

gProtect.config.HideToolsInSpawnMenu = true -- Enable this to hide tools and categories if you dont have permission to use them

-- Droits pilotes exclusivement par Paragon CAMI (gProtect_Settings, gProtect_StaffNotifications, gProtect_DashboardAccess).
gProtect.config.Permissions = {
	["gProtect_Settings"] = {},
	["gProtect_StaffNotifications"] = {},
	["gProtect_DashboardAccess"] = {}
}
