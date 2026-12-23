-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/pc/sh_pc.lua








KvnHacker = KvnHacker or {}
KvnHacker.PC = KvnHacker.PC or {}
local PC = KvnHacker.PC

PC.ARME = "kvn_hacker_pc"
PC.VITESSE_ZOOM = 0.8

function PC.ArmeZoomee(ply)
    local w = ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == PC.ARME and w.GetZoom ~= nil and w:GetZoom()
end

local SANS = bit.bnot(bit.bor(IN_JUMP, IN_SPEED))
hook.Add("SetupMove", "KvnHackerPC_Zoom", function(ply, mv)
    if not PC.ArmeZoomee(ply) then return end
    mv:SetButtons(bit.band(mv:GetButtons(), SANS))
    local v = ply:GetWalkSpeed() * PC.VITESSE_ZOOM
    if mv:GetMaxClientSpeed() > v then mv:SetMaxClientSpeed(v) end
    if mv:GetMaxSpeed() > v then mv:SetMaxSpeed(v) end
end)

