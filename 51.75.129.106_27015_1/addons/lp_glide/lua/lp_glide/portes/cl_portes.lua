-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/portes/cl_portes.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : portes animées — CLIENT
    Appelé pendant le calcul des os du modèle affiché (BuildBonePositions).
---------------------------------------------------------------------------]]
local P = LPPortes

function P.Os(ent, csm)
    local geo = P.Geo(ent)
    if not geo then return end

    -- interpolation de l'ouverture (une fois par image)
    local now = RealTime()
    local cible = ent:GetNW2Bool("lpp_ouv", false) and 1 or 0
    local f = ent.lppF or 0
    if f ~= cible then
        local pas = P.VITESSE * math.min(now - (ent.lppT or now), 0.1)
        f = cible > f and math.min(cible, f + pas) or math.max(cible, f - pas)
        ent.lppF = f
    end
    ent.lppT = now
    if f <= 0 then return end

    if not csm.lppIds then
        csm.lppIds = {}
        for i, v in ipairs(geo.vantaux) do csm.lppIds[i] = csm:LookupBone(v.os) or false end
    end
    local s = f * f * (3 - 2 * f) -- départ et arrivée en douceur
    local haut = csm:GetUp()
    -- portes coulissantes : d'abord sortir (0 → 30 %), puis glisser (30 → 100 %)
    local fs = math.min(s / 0.3, 1)
    local fg = math.Clamp((s - 0.3) / 0.7, 0, 1)
    local avant, lateral = ent:GetForward(), ent:GetRight() * -(geo.cote or -1) -- vers l'extérieur
    for i, v in ipairs(geo.vantaux) do
        local id = csm.lppIds[i]
        local m = id and csm:GetBoneMatrix(id)
        if m then
            if v.glisse then
                local d = lateral * ((v.sortie or 0) * fs) + avant * (v.glisse * fg)
                m:SetTranslation(m:GetTranslation() + d)
                csm:SetBoneMatrix(id, m)
            else
                local pivot = m:GetTranslation()
                local rot = Angle(0, 0, 0)
                rot:RotateAroundAxis(haut, v.angle * s)
                local t = Matrix()
                t:Translate(pivot)
                t:Rotate(rot)
                t:Translate(-pivot)
                csm:SetBoneMatrix(id, t * m)
            end
        end
    end
end

-- Aide discrète pour le conducteur
hook.Add("HUDPaint", "LP_Portes_Aide", function()
    local ply = LocalPlayer()
    local ent = ply.GlideGetVehicle and ply:GlideGetVehicle()
    if not IsValid(ent) or not P.Geo(ent) or (ply.GlideGetSeatIndex and ply:GlideGetSeatIndex() ~= 1) then return end
    local t = "J : " .. (ent:GetNW2Bool("lpp_ouv", false) and "fermer les portes" or "ouvrir les portes")
    surface.SetFont("DermaDefaultBold")
    local w = surface.GetTextSize(t)
    -- au-dessus de la capsule lp_hud (file commune du bas) ; sinon ancien emplacement
    local y = (LPHud and LPHud.BasY) and LPHud.BasY("glide_portes", 28, 20) or (math.floor(ScrH() * 0.86) - 28) -- v210 : repli au-dessus de la capsule
    local x = ScrW() * 0.5 - w * 0.5 - 12
    draw.RoundedBox(6, x, y, w + 24, 28, Color(15, 17, 22, 200))
    draw.SimpleText(t, "DermaDefaultBold", ScrW() * 0.5, y + 14, Color(235, 235, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

