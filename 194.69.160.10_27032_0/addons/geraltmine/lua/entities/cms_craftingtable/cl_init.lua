-- oink.industries
-- lua source: addons/geraltmine/lua/entities/cms_craftingtable/cl_init.lua
include("shared.lua")



--- Dessine le modele et son titre au-dessus des limites du modele ; retourne nil.
function ENT:Draw()
    self:DrawModel()
    if not LDUI or LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 250 * 250 then return end
    local mins, maxs = self:WorldSpaceAABB()
    local pos = Vector((mins.x + maxs.x) * 0.5, (mins.y + maxs.y) * 0.5, maxs.z + 10)
    local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.1)
        local title = MINING_Language[MININGSYSTEM.CurrentLanguage].WorkbenchTitle
        surface.SetFont("LD.Display")
        local width = surface.GetTextSize(title) + 40
        LDUI.PaintBevel(-width * 0.5, -28, width, 56, 8, LDUI.C.inset, LDUI.C.borderHover)
        draw.SimpleText(title, "LD.Display", 0, 0, LDUI.C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

