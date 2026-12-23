-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_identity_scanner/cl_init.lua
include("shared.lua")

-- Affiche la disponibilité du scanner et le temps restant sans exposer l'identité analysée.
function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    local ui = rawget(_G, "LDUI")
    if not IsValid(ply) or not ui or not ui.C then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > 256 ^ 2 then return end

    local C = ui.C
    local status = "[E] Analyser mon identité"
    local accent = C.dept.recherche
    local remaining = math.ceil(self:GetScanEnd() - CurTime())
    if remaining > 0 then
        status = "Analyse en cours — " .. remaining .. " s"
        accent = C.warn
    elseif not self:HasResearchBudget() then
        status = "Budget insuffisant (" .. LD_Intranet.ScannerBudgetThreshold .. " % requis)"
        accent = C.err
    end

    local pos = self:WorldSpaceCenter() + Vector(0, 0, self:BoundingRadius() + 8)
    local ang = Angle(0, ply:EyeAngles().y - 90, 90)
    local S = ui.S
    local w, h = S(320), S(72)
    local x = -w / 2

    cam.Start3D2D(pos, ang, 0.075 * 1080 / ScrH())
        ui.PaintBevel(x, 0, w, h, S(10), C.surface, C.borderHover)
        surface.SetDrawColor(accent)
        surface.DrawRect(x + S(12), S(14), S(3), h - S(28))
        draw.SimpleText("Scanner biométrique", "LD.Headline", x + S(26), S(10), C.text)
        draw.SimpleText(status, "LD.Body", x + S(26), S(40), C.muted)
    cam.End3D2D()
end

