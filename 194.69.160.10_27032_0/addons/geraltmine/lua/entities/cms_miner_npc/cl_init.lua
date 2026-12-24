-- oink.industries
-- lua source: addons/geraltmine/lua/entities/cms_miner_npc/cl_init.lua
include("shared.lua")



--- Dessine le modele et son titre lisible sur une plaque biseautee, fixe au-dessus du point d'interaction.
function ENT:Draw()
    -- Fixe une cible a hauteur des yeux pour eviter le regard vers le ciel des PM.
    local eyesID = self:LookupAttachment("eyes")
    local eyes = eyesID > 0 and self:GetAttachment(eyesID)
    local eyePos = eyes and eyes.Pos or self:EyePos()
    local forward = Angle(0, self:GetAngles().y, 0):Forward()
    self:SetEyeTarget(eyePos + forward * 256)
    self:DrawModel()
    if not LDUI or LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 250 * 250 then return end
    local pos = self:GetPos() + Vector(0, 0, 84)
    local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        local title = MINING_Language[MININGSYSTEM.CurrentLanguage].MinerTitle
        surface.SetFont("LD.Display")
        local width = surface.GetTextSize(title) + 40
        LDUI.PaintBevel(-width * 0.5, -28, width, 56, 8, LDUI.C.inset, LDUI.C.borderHover)
        draw.SimpleText(title, "LD.Display", 0, 0, LDUI.C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

