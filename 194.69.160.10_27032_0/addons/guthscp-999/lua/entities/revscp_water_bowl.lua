-- oink.industries
-- lua source: addons/guthscp-999/lua/entities/revscp_water_bowl.lua
local guthscp = _G.guthscp
if not guthscp then
    error("guthscp999 - fatal error! https://github.com/Guthen/guthscpbase must be installed on le serveur!")
    return
end

if not scp999 then scp999 = {} end
local revscp999 = guthscp.modules.revscp999
local config999 = guthscp.configs.revscp999

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Gamelle d’eau"
ENT.Author = "RevanAngel"
ENT.Category = "GuthSCP"
ENT.Spawnable = true

ENT.MinScale = 0.3

function ENT:Initialize()
    if SERVER then
        self:SetModel(config999.water_model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()
        if phys:IsValid() then phys:Wake() end

        self.ShrinkAmount = config999.growamount
        self.Cooldown = config999.water_cooldown
    end
end

function ENT:Use(activator, caller)
    if not SERVER or not IsValid(activator) or not activator:IsPlayer() or not activator:Alive() then return end
    if not revscp999.is_scp_999(activator) then return end

    if activator._revscp999_next_use and activator._revscp999_next_use > CurTime() then return end
    activator._revscp999_next_use = CurTime() + (self.Cooldown or 5)

    local currentScale = activator:GetModelScale()
    local newScale = currentScale - (self.ShrinkAmount or 0.1)
    if newScale < self.MinScale then return end

    revscp999.save_player_state(activator)
    local state = activator.LD999State
    local ratio = newScale / math.max(0.01, state.scale)
    local mins, maxs = state.mins * ratio, state.maxs * ratio
    if config999.enable_hull_view_update then
        local tr = util.TraceHull({start = activator:GetPos(), endpos = activator:GetPos(), mins = mins, maxs = maxs, filter = activator, mask = MASK_PLAYERSOLID})
        if tr.Hit then guthscp.player_message(activator, "Pas assez d'espace pour changer de taille.") return end
        activator:SetHull(mins, maxs)
        activator:SetHullDuck(state.duckMins * ratio, state.duckMaxs * ratio)
        activator:SetViewOffset(state.view * ratio)
        activator:SetViewOffsetDucked(state.duckView * ratio)
    end
    activator:SetModelScale(newScale, 0)

    guthscp.player_message(activator, config999.translation_3)
    activator:EmitSound("items/battery_pickup.wav", 75, 100)
end

if CLIENT then
    list.Set("SpawnableEntities", "revscp_water_bowl", {
        PrintName = "Water Bowl",
        ClassName = "revscp_water_bowl",
        Category = "GuthSCP"
    })
end
