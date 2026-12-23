-- oink.industries
-- lua source: addons/sam_scp_permissions/lua/autorun/sh_ld_sam_permaprops.lua
if SERVER then
    AddCSLuaFile()
end

--- Enregistre le droit du tool meme si SAM a charge ses restrictions avant lui.
-- @return boolean Enregistrement disponible dans ce realm.
local function RegisterPermission()
    if not sam or not sam.permissions or not sam.permissions.add then return false end

    if not sam.permissions.exists("permaprops") then
        sam.permissions.add("permaprops", "Tools - Props Tool", "admin")
    end

    return true
end

hook.Add("SAM.LoadedRestrictions", "LD.SAM.PermaPropsPermission", function()
    RegisterPermission()
end)
hook.Add("InitPostEntity", "LD.SAM.PermaPropsPermission", function()
    RegisterPermission()
end)

if not RegisterPermission() then
    timer.Create("LD.SAM.PermaPropsPermission", 0.5, 40, function()
        if RegisterPermission() then
            timer.Remove("LD.SAM.PermaPropsPermission")
        end
    end)
end

