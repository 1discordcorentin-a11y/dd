-- oink.industries
-- lua source: addons/[admin]_fspectate/lua/fspectate/sh_init.lua
if not CAMI then return end

CAMI.RegisterPrivilege{
    Name = "FSpectate",
    MinAccess = "admin"
}

CAMI.RegisterPrivilege{
    Name = "FSpectateTeleport",
    MinAccess = "admin"
}

