-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_kurotsuki/cl_init.lua
include("shared.lua")
function ENT:DrawTranslucent()
    if ARK_KUROTSUKI and ARK_KUROTSUKI.Draw then ARK_KUROTSUKI.Draw(self) end
end
function ENT:Think()
    if ARK_KUROTSUKI and ARK_KUROTSUKI.Update then ARK_KUROTSUKI.Update(self) end
    self:SetNextClientThink(CurTime())
    return true
end
function ENT:OnRemove()
    if ARK_KUROTSUKI and ARK_KUROTSUKI.RemoveVisual then ARK_KUROTSUKI.RemoveVisual(self) end
end

