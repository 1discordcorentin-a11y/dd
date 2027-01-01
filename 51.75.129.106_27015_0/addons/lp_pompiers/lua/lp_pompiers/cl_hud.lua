-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/cl_hud.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : pastille de grade (haut gauche), menu C, commandes (client)
    Même emplacement que la pastille police (on n'a jamais les deux) : médaillon avec le galon,
    nom du grade ; sous les compteurs du staff quand ils sont affichés.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPompiers.UI
local C, S = U.C, U.S

local fondu = 0
hook.Add("HUDPaint", "LPPompiers.HUD", function()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local actif = LPPompiers.EnService(moi) and moi:GetNW2Int("LPPom_GradeNum", 0) > 0
    fondu = U.Approche(fondu, actif and 1 or 0, 6)
    if fondu < 0.01 then return end
    local g = U.InfosGrade(moi)
    if not g then return end
    local P, LH = U.P, U.LH
    local a = 255 * fondu
    local y = S(18)
    local hg = H.HautGaucheBas
    if hg and hg.t and RealTime() - hg.t < 0.5 then y = hg.bas + S(10) end
    local x = S(24) - (1 - U.Sortie(fondu)) * S(20)
    local h = S(36)
    local w = h + S(6) + H.Largeur(g.nom, P.Gras) + S(14)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("gradePompiers", x, y, w, h, 0, 0) end
    -- éclat après une annonce de carrière
    local t0 = U.EclatGrade
    if t0 and RealTime() >= t0 then
        local e = math.max(0, 1 - (RealTime() - t0) / 2.5)
        if e > 0 then H.Boite(x - S(3), y - S(3), w + S(6), h + S(6), h / 2 + S(3), g.couleur, 120 * e * (0.55 + 0.45 * math.sin((RealTime() - t0) * 9)) * fondu) end
    end
    H.BoiteBord(x, y, w, h, h / 2, C.Fond, C.Bord, 230 * fondu)
    local cx, cy = x + h / 2, y + h / 2
    local c = g.couleur
    H.Rond(cx, cy, S(13), { c[1] * 0.22, c[2] * 0.2, c[3] * 0.2 }, a)
    U.Anneau(cx, cy, S(16), S(2), 1, c, 170 * fondu)
    local gl = U.Glyphe(g.branche, g.n)
    if gl then
        local t = S(20)
        U.Image(gl, cx - t / 2, cy - t / 2, t, t, a)
    else
        H.Texte(g.code, P.Label, cx, cy - LH.Label / 2, c, a, 1)
    end
    H.Texte(g.nom, P.Gras, x + h + S(6), y + (h - LH.Gras) / 2 - S(1), C.Texte, a)
    if disposition then disposition.Fin() end
end)

hook.Add("LPHud_MenuC", "LPPompiers", function(items)
    if LPPompiers.EnService(LocalPlayer()) then
        table.insert(items, 1, { label = "Tablette pompiers", icone = "siren", fn = function()
            if H.MenuC and H.MenuC.Fermer then H.MenuC.Fermer() end
            LPPompiers.OuvrirTablette()
        end })
    end
end)

