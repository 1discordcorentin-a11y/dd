-- oink.industries
-- lua source: addons/zeros_methlab02_v1.4.8/lua/entities/zmlab2_storage/shared.lua
/*
    Addon id: a36a6eee-6041-4541-9849-360baff995a2
    Version: v1.4.8 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Model = "models/zerochain/props_methlab/zmlab2_storage.mdl"
ENT.AutomaticFrameAdvance = true
ENT.Spawnable = true
ENT.AdminSpawnable = false
ENT.PrintName = "Storage"
ENT.Category = "Zeros Methlab 2"
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()

    self:NetworkVar("Int", 1, "NextPurchase")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 33f56521df377004301dcf7ac8ae3e37aa9274160667e64d185445c32a432b7e

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

    if (SERVER) then
        self:SetNextPurchase(0)
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:CanProperty(ply)
    return zclib.Player.IsAdmin(ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 964f482cbb8fc64ecdc3b0a6315542d2c853b272ef7871b29b57ac0d581f9cbf

function ENT:CanTool(ply, tab, str)
    return zclib.Player.IsAdmin(ply)
end

function ENT:CanDrive(ply)
    return zclib.Player.IsAdmin(ply)
end

