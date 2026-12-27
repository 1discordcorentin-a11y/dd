-- oink.industries
-- lua source: @militaryrp/gamemode/modules/vehicles/sh_resale_entity.lua

local V = ParadoxMRP.Vehicles
V.ResaleClasses = {
mrp_vehicle_receiver = "",
mrp_vehicle_receiver_france = "france",
mrp_vehicle_receiver_russie = "russie",
}

local npc = {
Type = "anim", Base = "base_anim", PrintName = "Receleur",
Spawnable = false, AdminOnly = true, DoNotDuplicate = true, AutomaticFrameAdvance = true,
}

if SERVER then
function npc:Initialize()
local model = self:GetModel()
if not model or model == "" then model = "models/Eli.mdl" end
if not util.IsValidModel(model) then
self.mrpResaleUnavailable = true
ErrorNoHalt("[Receleur] Modèle de PNJ indisponible.\n")

timer.Simple(0, function() if IsValid(self) then self:Remove() end end)
return
end
self:SetModel(model)
self:SetMoveType(MOVETYPE_NONE)
self:SetSolid(SOLID_BBOX)
self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 72))
self:SetUseType(SIMPLE_USE)
local idle = self:SelectWeightedSequence(ACT_IDLE)
if idle < 0 then idle = self:LookupSequence("idle_all_01") end
if idle >= 0 then self:ResetSequence(idle) end
end

function npc:Use(ply)
if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or V.ResaleFaction(self) == nil then return end
if Paradox.Cooldown("ParadoxMRP:ReceiverUse", ply, 1, true) then V.OpenResale(ply, self) end
end
else
function npc:Draw() self:DrawModel() end
end

for class in pairs(V.ResaleClasses) do
scripted_ents.Register(table.Copy(npc), class)
end

