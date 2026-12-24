-- oink.industries
-- lua source: lua/entities/scp_2521_entity/cl_init.lua
-- SCP-2521 : partie client (modèle en fondu selon la phase de l'enlèvement).
include("shared.lua")

--- Dessine SCP-2521 avec l'opacité de sa phase courante.
-- @param flags number : drapeaux de rendu STUDIO_*
-- @return nil
function ENT:Draw(flags)
    local alpha = SCP_2521.Capture.GetEntityAlpha(CurTime() - self:GetStartTime())
    if alpha <= 0 then return end

    render.SetBlend(alpha)
    self:DrawModel(flags)
    render.SetBlend(1)
end

--- Rendu translucide (RENDERGROUP_TRANSLUCENT) : même rendu que Draw.
-- @param flags number : drapeaux de rendu STUDIO_*
-- @return nil
function ENT:DrawTranslucent(flags)
    self:Draw(flags)
end

