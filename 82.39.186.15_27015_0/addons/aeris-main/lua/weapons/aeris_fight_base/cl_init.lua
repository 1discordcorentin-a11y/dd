-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_fight_base/cl_init.lua
include("shared.lua")

SWEP.DrawCrosshair = true

function SWEP:PostDrawWorldModel() end

function SWEP:DrawWorldModel()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    if ply:GetNoDraw() then return end
    if ply.dontDrawWorldModel then return end

    self:DrawModel()

    self:PostDrawWorldModel()
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack()
    if IsFirstTimePredicted() then Aeris.Fight.RequestLock() end
end

function SWEP:DrawHUD() end

net.Receive("Kojin:Fight:DrawWorldModel", function()
    local pPlayer = net.ReadEntity()
    local bDraw = net.ReadBool()

    if not IsValid(pPlayer) then return end

    if bDraw then
        pPlayer.dontDrawWorldModel = nil
    else
        pPlayer.dontDrawWorldModel = true
    end
end)
