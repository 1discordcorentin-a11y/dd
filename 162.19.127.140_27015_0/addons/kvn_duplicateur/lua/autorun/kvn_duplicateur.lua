-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/autorun/kvn_duplicateur.lua
























local PARTAGE = {
	"kvn_duplicateur/sh_config.lua",
	"kvn_duplicateur/sh_format.lua",
	"kvn_duplicateur/sh_pose.lua",
}
local JOUEUR = {
	"kvn_duplicateur/cl_style.lua",
	"kvn_duplicateur/cl_etat.lua",
	"kvn_duplicateur/cl_touches.lua",
	"kvn_duplicateur/cl_rendu.lua",
	"kvn_duplicateur/cl_aide.lua",
	"kvn_duplicateur/cl_controles.lua",
	"kvn_duplicateur/cl_panneau.lua",
}
local SERVEUR = {
	"kvn_duplicateur/sv_classes.lua",
	"kvn_duplicateur/sv_copie.lua",
	"kvn_duplicateur/sv_collage.lua",
	"kvn_duplicateur/sv_reseau.lua",
}

if SERVER then
	for _, f in ipairs(PARTAGE) do AddCSLuaFile(f) include(f) end
	for _, f in ipairs(JOUEUR) do AddCSLuaFile(f) end
	for _, f in ipairs(SERVEUR) do include(f) end
else
	for _, f in ipairs(PARTAGE) do include(f) end
	for _, f in ipairs(JOUEUR) do include(f) end
end

