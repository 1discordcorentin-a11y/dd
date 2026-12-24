-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/client/cl_ld_scp096_bag.lua
local hookName = "ctx_096_drawhud"
local installName = "LD.SCP096.BagHUD"

-- Protège le HUD GuthSCP lorsque des entités client ne sont plus valides (aucun retour).
local function install()
    local callbacks = hook.GetTable().PostPlayerDraw
    local original = callbacks and callbacks[hookName]
    if not original then return end

    -- Évite d'empiler les protections lors d'un rechargement Lua.
    if debug.getinfo(original, "S").source == debug.getinfo(install, "S").source then return end

    hook.Add("PostPlayerDraw", hookName, function(...)
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local target = ply:GetEyeTrace().Entity
        if not IsValid(target) or not target:IsPlayer() then return end

        -- Le retrait du sac reste possible sans arme active.
        if not IsValid(ply:GetActiveWeapon()) and not IsValid(target:GetWeapon("ctx_096_bag")) then return end

        return original(...)
    end)
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", installName, install)
hook.Add("OnReloaded", installName, install)

