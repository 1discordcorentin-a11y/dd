-- oink.industries
-- lua source: addons/weapon_holster/lua/sam/modules/sh_ld_holster.lua
LDHolster = LDHolster or {}
local H = LDHolster
H.SavePermission = "ld_holster_edit"

-- Enregistre le droit dans SAM sur le client et le serveur.
function H.RegisterSavePermission()
    local sam = _G.sam
    local permissions = sam and sam.permissions
    if not permissions or not permissions.add or permissions.exists(H.SavePermission) then return end
    permissions.add(H.SavePermission, "LockDown", "admin")
end

hook.Add("SAM.LoadedRanks", "LDHolster.SavePermission", H.RegisterSavePermission)
hook.Add("InitPostEntity", "LDHolster.SavePermission", H.RegisterSavePermission)
H.RegisterSavePermission()

