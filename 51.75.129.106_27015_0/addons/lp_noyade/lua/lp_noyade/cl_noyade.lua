-- oink.industries
-- lua source: addons/lp_noyade/lua/lp_noyade/cl_noyade.lua
--[[-------------------------------------------------------------------------
    lp_noyade : jauge d'air et assombrissement (client). Calcul local avec les mêmes règles que le serveur :
    aucun message réseau ; seul le serveur inflige les dégâts.
---------------------------------------------------------------------------]]
local N = LPNoyade
local cfg = N.Config
local air = cfg.Air
local alphaJauge = 0

hook.Add("Think", "LPNoyade.Air", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local dt = FrameTime()
    if not ply:Alive() then air = cfg.Air return end
    if N.Concerne(ply) then
        air = math.max(0, air - dt)
    else
        air = math.min(cfg.Air, air + dt * cfg.Air / cfg.Recuperer)
    end
end)

local function S(n) return LPHud and LPHud.S and LPHud.S(n) or n end
local police
local function policeLabel()
    if not police then
        police = (LPHud and LPHud.Police) and LPHud.Police("LPNoyadeLabel", 800, 11) or "DermaDefaultBold"
    end
    return police
end
hook.Add("LPHud_Echelle", "LPNoyade.Police", function() police = nil end)

hook.Add("HUDPaint", "LPNoyade.Jauge", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local part = air / cfg.Air
    local voulu = (part < 0.999 and ply:Alive()) and 255 or 0
    alphaJauge = Lerp(math.min(1, FrameTime() * 8), alphaJauge, voulu)
    if alphaJauge < 2 then return end

    -- écran qui s'assombrit quand l'air est vide (sous l'eau)
    if air <= 0 and N.Concerne(ply) then
        local pulse = 0.5 + 0.5 * math.sin(RealTime() * 4)
        surface.SetDrawColor(0, 10, 25, 110 + 60 * pulse)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end

    -- 10 bulles au-dessus du HUD
    local n = 10
    local r = S(7)
    local ecart = S(6)
    local largeur = n * 2 * r + (n - 1) * ecart
    local x0 = (ScrW() - largeur) / 2 + r
    local y = ScrH() - S(118)
    local pleines = part * n
    local danger = air <= 0
    local fondX, fondY = x0 - r - S(12), y - r - S(22)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("air", fondX, fondY, largeur+S(24), 2*r+S(32), 0.5, 1) end
    draw.RoundedBox(S(10), fondX, fondY, largeur + S(24), 2 * r + S(32), Color(11, 20, 40, 0.85 * alphaJauge))
    draw.SimpleText(danger and "PLUS D'AIR" or "AIR", policeLabel(), ScrW() / 2, fondY + S(5),
        danger and Color(229, 72, 77, alphaJauge) or Color(155, 164, 185, alphaJauge), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    for i = 1, n do
        local cx = x0 + (i - 1) * (2 * r + ecart)
        local remplissage = math.Clamp(pleines - (i - 1), 0, 1)
        draw.RoundedBox(r, cx - r, y - r + S(4), 2 * r, 2 * r, Color(40, 60, 90, alphaJauge))
        if remplissage > 0 then
            local rr = math.max(1, r * remplissage)
            draw.RoundedBox(rr, cx - rr, y - rr + S(4), 2 * rr, 2 * rr, Color(120, 200, 255, alphaJauge))
            draw.RoundedBox(math.max(1, rr * 0.35), cx - rr * 0.5, y - rr * 0.6 + S(4), rr * 0.7, rr * 0.7, Color(230, 245, 255, alphaJauge))
        end
    end
    if disposition then disposition.Fin() end
end)

