-- oink.industries
-- lua source: addons/ld_misc/lua/ld_recuperation/cl_recuperation.lua
local R = LD_Misc.Recuperation

-- Affiche l'action uniquement devant une ressource recuperable a portee.
hook.Add("HUDPaint", "LD_Recuperation_Hint", function()
    local ply = LocalPlayer()
    if not LDUI or not R.IsClassD(ply) or not ply:Alive() then return end
    if not MININGSYSTEM or not MININGSYSTEM.Ores then return end
    local ent = ply:GetEyeTrace().Entity
    local key = R.GetMaterial(ent)
    if not key or not MININGSYSTEM.Ores[key] then return end
    if ply:EyePos():DistToSqr(ent:NearestPoint(ply:EyePos())) > R.Range * R.Range then return end

    local S, C = LDUI.S, LDUI.C
    local use = string.upper(input.LookupBinding("+use") or "E")
    local sprint = string.upper(input.LookupBinding("+speed") or "MAJ")
    local title = sprint .. " + " .. use .. " · Récupération clandestine"
    local material = R.Materials[key].DisplayName .. " · +1 matériau de craft"
    surface.SetFont("LD.Body")
    local titleW = surface.GetTextSize(title)
    local materialW = surface.GetTextSize(material)
    local w, h = math.max(titleW, materialW) + S(32), S(64)
    local x, y = math.floor((ScrW() - w) / 2), math.floor(ScrH() * 0.65)
    LDUI.PaintBevel(x, y, w, h, S(6), C.card, C.border)
    draw.SimpleText(title, "LD.Body", ScrW() / 2, y + S(12), C.text, TEXT_ALIGN_CENTER)
    draw.SimpleText(material, "LD.Body", ScrW() / 2, y + S(36), C.muted, TEXT_ALIGN_CENTER)
end)

