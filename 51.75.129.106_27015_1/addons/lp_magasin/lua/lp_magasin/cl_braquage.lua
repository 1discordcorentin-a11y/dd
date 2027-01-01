-- oink.industries
-- lua source: addons/lp_magasin/lua/lp_magasin/cl_braquage.lua
--[[-------------------------------------------------------------------------
    lp_magasin : affichages en jeu (client)
    - nom du vendeur au-dessus de lui (seulement de près) ; « Braquage en cours » pendant un braquage ;
    - montant au-dessus du sac d'argent (de près) ;
    - bandeau du braqueur : temps restant + consignes (arme en main, rester près du vendeur).
---------------------------------------------------------------------------]]
local H = LPHud
local M = LPMagasin
local cfg = M.Config

local fond, texte, rouge = Color(11, 20, 40, 220), Color(243, 239, 227), Color(229, 72, 77)
local function etiquette(pos, ep, lignes, a)
    local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
    cam.Start3D2D(pos, ang, 0.08)
        surface.SetFont("DermaLarge")
        local w = 0
        for _, l in ipairs(lignes) do w = math.max(w, (surface.GetTextSize(l[1]))) end
        local h = #lignes * 36 + 12
        draw.RoundedBox(12, -w / 2 - 18, -h + 6, w + 36, h, ColorAlpha(fond, 220 * a))
        for i, l in ipairs(lignes) do
            draw.SimpleText(l[1], "DermaLarge", 0, -h + 6 + 8 + (i - 1) * 36, ColorAlpha(l[2] or texte, 255 * a), TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()
end

function M.DessinerPNJ(ent)
    local ep = EyePos()
    local d2 = ep:DistToSqr(ent:GetPos())
    if d2 > 260 ^ 2 then return end
    local a = math.Clamp(1 - (math.sqrt(d2) - 190) / 70, 0, 1)
    local lignes = { { ent:GetNW2String("LPMag_Nom", cfg.Nom) } }
    if M.EnBraquage(ent) then
        lignes[2] = { "Braquage en cours · " .. math.ceil(ent:GetNW2Float("LPMag_Fin", 0) - CurTime()) .. " s", rouge }
    end
    etiquette(ent:GetPos() + Vector(0, 0, 84), ep, lignes, a)
end

function M.DessinerSac(ent)
    local ep = EyePos()
    local d2 = ep:DistToSqr(ent:GetPos())
    if d2 > 200 ^ 2 then return end
    local a = math.Clamp(1 - (math.sqrt(d2) - 140) / 60, 0, 1)
    local n = ent:GetNW2Int("LPMag_Montant", 0)
    etiquette(ent:GetPos() + Vector(0, 0, 26), ep, { { "Sac d'argent · " .. (H and H.Argent(n) or (n .. " €")) } }, a)
end

---------------------------------------------------------------- bandeau du braqueur
if not H then return end
local U = { P = {}, LH = {} }
local function polices()
    U.P.Gras = H.Police("LPMagBGras", 700, 15)
    U.P.Petit = H.Police("LPMagBPetit", 600, 12)
    for k, v in pairs(U.P) do U.LH[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMagasin.Bandeau", polices)

local vendeurs = {}
timer.Create("LPMagasin.Vendeurs", 1, 0, function() vendeurs = ents.FindByClass("lp_magasin_pnj") end)

local C = H.Config.Couleurs
local MARINE, BORD = C.Marine or { 11, 20, 40 }, C.MarineBord or { 34, 48, 77 }
local IVOIRE, GRIS, ROUGE = C.Ivoire or { 243, 239, 227 }, C.TexteMarine or { 155, 164, 185 }, C.Rouge or { 229, 72, 77 }
local S = H.S

hook.Add("HUDPaint", "LPMagasin.Bandeau", function()
    local moi = LocalPlayer()
    local pnj
    for _, v in ipairs(vendeurs) do
        if IsValid(v) and M.EnBraquage(v) and v:GetNW2Entity("LPMag_Braqueur") == moi then pnj = v break end
    end
    if not pnj then return end
    local reste = math.max(0, pnj:GetNW2Float("LPMag_Fin", 0) - CurTime())
    local P, LH = U.P, U.LH
    local w, h = S(360), S(62)
    local x, y = (ScrW() - w) / 2, S(120)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("braquage", x, y, w, h, 0.5, 0) end
    H.BoiteBord(x, y, w, h, S(14), MARINE, BORD, 235)
    H.Rond(x + S(20), y + S(20), S(4.5), ROUGE, 128 + 127 * math.abs(math.sin(RealTime() * 4)))
    H.Texte("Braquage en cours · " .. math.ceil(reste) .. " s", P.Gras, x + S(34), y + S(12), IVOIRE, 255)
    local loin = moi:GetPos():DistToSqr(pnj:GetPos()) > (cfg.Braquage.Rayon * 0.8) ^ 2
    local consigne = (not M.ArmeEnMain(moi) and "Garde ton arme en main !") or (loin and "Ne t'éloigne pas du vendeur !")
        or "Reste près du vendeur, arme en main."
    H.Texte(consigne, P.Petit, x + S(34), y + S(12) + LH.Gras + S(2), consigne:sub(-1) == "!" and ROUGE or GRIS, 255)
    local p = 1 - reste / cfg.Braquage.Duree
    H.Boite(x + S(16), y + h - S(9), w - S(32), S(3), S(1), BORD, 255)
    H.Boite(x + S(16), y + h - S(9), (w - S(32)) * p, S(3), S(1), ROUGE, 255)
    if disposition then disposition.Fin() end
end)

