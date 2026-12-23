-- oink.industries
-- lua source: lua/entities/scp_2521_entity/shared.lua
-- SCP-2521 : définition partagée de l'entité. Elle ne porte que l'état réseau et la présentation ;
-- la séquence d'enlèvement est pilotée par SCP_2521.Capture (sv_capture.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "#scp_2521.entity.scp_2521_entity.name"
ENT.Author = "SCP-2521"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true -- joue la séquence du modèle sans appel manuel à FrameAdvance

--- Déclare les variables réseau de l'entité.
-- @return nil
function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "StartTime") -- CurTime() du début de l'enlèvement
    self:NetworkVar("Entity", 0, "Target")   -- cible de l'enlèvement
end

