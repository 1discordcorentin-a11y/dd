-- oink.industries
-- lua source: addons/marnal_lanceurs_fr/lua/autorun/marnal_z_lanceurs_fr.lua
if SERVER then AddCSLuaFile() end
local disposable = {marnal_at4=true, marnal_at4_2=true, marnal_rpg26=true}
local function register()
    local m = MARNAL_WEAPONS
    if not (m and m.Registry and m.GetProfile) then return end
    for class in pairs(disposable) do
        m.Registry[class] = {kind="launcher", nation=class=="marnal_rpg26" and "ru" or "fr"}
    end
    -- Keep the live launcher balance, including after profile sync.
    if m.GetProfile == m.MarnalSingleUseProfile then return end
    local get = m.GetProfile
    local source, single, at4
    function m.MarnalSingleUseProfile(w)
        local p = get(w)
        if not p or p ~= m.Config.Profiles.launcher then return p end
        local class = isstring(w) and w or w:GetClass()
        if not disposable[class] then return p end
        if source ~= p then
            source = p
            at4=setmetatable({ClipSize=1, ReserveMags=0, NumShots=1, Automatic=false, FirstDeployTime=3.5}, {__index=p})
            single = setmetatable({ClipSize=1, ReserveMags=0, NumShots=1, Automatic=false}, {__index=p})
        end
        return class=="marnal_rpg26" and single or at4
    end
    m.GetProfile = m.MarnalSingleUseProfile
end
register()
hook.Add("OnReloaded", "MarnalLaunchersFR", register)

