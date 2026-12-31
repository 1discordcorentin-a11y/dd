-- oink.industries
-- lua source: addons/lp_armurier/lua/lp_armurier/cl_annonce.lua
--[[-------------------------------------------------------------------------
    lp_armurier : annonces et repères (client)
    - Carte d'annonce en haut de l'écran (arrivée, départ proche, départ), qui se replie en pastille discrète
      « Vendeur d'armes · secteur · m:ss » tant qu'il est en ville (lp_armurier_pastille 0 pour la masquer) ;
    - Étiquette au-dessus du vendeur, seulement de près.
    Coût : rien n'est dessiné quand il n'est pas en ville ; une seule carte à la fois.
---------------------------------------------------------------------------]]
local A = LPArm
local cfg = A.Config
local H = LPHud
if not H then return end
local S = H.S
local C = H.Config.Couleurs

local MARINE  = C.Marine or { 11, 20, 40 }
local CARTE   = C.MarineCarte or { 19, 30, 54 }
local BORD    = C.MarineBord or { 34, 48, 77 }
local IVOIRE  = C.Ivoire or { 243, 239, 227 }
local OR      = C.Or or { 198, 163, 94 }
local GRIS    = C.TexteMarine or { 155, 164, 185 }
local ROUGE   = C.Rouge or { 229, 72, 77 }

local pastille = CreateClientConVar("lp_armurier_pastille", "1", true, false, "Affiche la pastille du vendeur d'armes (0 / 1)")

local P, LH = {}, {}
local function polices()
    P.Label = H.Police("LPArmALabel", 800, 11)
    P.Titre = H.Police("LPArmATitre", 800, 19)
    P.Texte = H.Police("LPArmATexte", 600, 13)
    P.Pill  = H.Police("LPArmAPill", 700, 13)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
    -- polices de l'étiquette 3D (taille fixe, pas d'échelle d'écran)
    local f = (H.Config and H.Config.Polices) or {}
    surface.CreateFont("LPArm3DNom", { font = f[800] or "Roboto", size = 46, weight = 800, extended = true, antialias = true })
    surface.CreateFont("LPArm3DSous", { font = f[600] or "Roboto", size = 30, weight = 600, extended = true, antialias = true })
end
polices()
hook.Add("LPHud_Echelle", "LPArm.Annonce", polices)

local function mmss(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

---------------------------------------------------------------- carte d'annonce
-- { titre, ligne, sous, icone, couleur, debut, duree }
local carte
local VISIBLE = 8

net.Receive("LPArm.Annonce", function()
    local typ = net.ReadUInt(2)
    local zone = net.ReadString()
    if typ == 1 then
        carte = { label = "MARCHÉ NOIR", titre = "Un vendeur d'armes est en ville",
            ligne = cfg.AnnoncerZone and ("Secteur : " .. zone) or "Personne ne sait où. À vous de le trouver.",
            sous = "Il repart dans " .. math.floor(cfg.Duree / 60) .. " min · paiement en liquide", icone = "target", couleur = OR }
        surface.PlaySound("buttons/blip1.wav")
    elseif typ == 2 then
        carte = { label = "MARCHÉ NOIR", titre = "Le vendeur d'armes va bientôt partir",
            ligne = cfg.AnnoncerZone and ("Secteur : " .. zone) or "Dernière chance de le trouver.",
            sous = "Plus que " .. math.floor(cfg.RappelDepart / 60) .. " minutes", icone = "timer", couleur = OR }
        surface.PlaySound("buttons/blip1.wav")
    else
        carte = { label = "MARCHÉ NOIR", titre = "Le vendeur d'armes a quitté la ville", ligne = "Prochain passage dans environ une heure",
            sous = nil, icone = "cross", couleur = GRIS }
    end
    carte.debut = RealTime()
    carte.duree = typ == 3 and 5 or VISIBLE
end)

local function ease(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end

local function dessinerCarte()
    if not carte then return end
    local t = RealTime() - carte.debut
    if t > carte.duree + 0.4 then carte = nil return end
    local entree = ease(t / 0.35)
    local sortie = t > carte.duree and ease((t - carte.duree) / 0.4) or 0
    local a = 255 * entree * (1 - sortie)
    local w, h = S(460), carte.sous and S(92) or S(76)
    local x = ScrW() / 2 - w / 2
    local base = (H.HautY and H.HautY("armurier", h, 40)) or S(18)          -- file commune (lp_hud 2.3.11)
    local y = base - S(24) * (1 - entree) - S(12) * sortie
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("armurier", x, y, w, h, 0.5, 0) end
    H.BoiteBord(x, y, w, h, S(16), MARINE, BORD, a * 0.97)
    -- pastille d'icône
    local r = S(22)
    local cx, cy = x + S(18) + r, y + h / 2
    H.Rond(cx, cy, r, CARTE, a)
    H.Rond(cx, cy, r - S(1), carte.couleur, a * 0.16)
    H.Icone(carte.icone, cx, cy, S(20), carte.couleur, a)
    -- textes
    local tx = cx + r + S(16)
    local ty = y + (h - (LH.Label + S(3) + LH.Titre + S(2) + LH.Texte + (carte.sous and (S(1) + LH.Texte) or 0))) / 2
    H.Texte(carte.label, P.Label, tx, ty, carte.couleur, a)
    ty = ty + LH.Label + S(3)
    H.Texte(H.Couper(carte.titre, P.Titre, w - (tx - x) - S(18)), P.Titre, tx, ty, IVOIRE, a)
    ty = ty + LH.Titre + S(2)
    H.Texte(H.Couper(carte.ligne, P.Texte, w - (tx - x) - S(18)), P.Texte, tx, ty, IVOIRE, a * 0.85)
    if carte.sous then
        ty = ty + LH.Texte + S(1)
        H.Texte(carte.sous, P.Texte, tx, ty, GRIS, a)
    end
    -- filet de temps restant
    local f = 1 - math.Clamp(t / carte.duree, 0, 1)
    H.Boite(x + S(16), y + h - S(4), (w - S(32)) * f, S(2), S(1), carte.couleur, a * 0.7)
    if disposition then disposition.Fin() end
end

---------------------------------------------------------------- pastille (tant qu'il est en ville)
local largeur = 0
local function dessinerPastille()
    if not A.Actif() or not pastille:GetBool() then return end
    if carte and RealTime() - carte.debut < carte.duree then return end
    local reste = A.Fin() - CurTime()
    local texte = cfg.AnnoncerZone and ("Vendeur d'armes · " .. A.Zone()) or "Vendeur d'armes en ville"
    local temps = mmss(reste)
    local wT = H.Largeur(texte, P.Pill)
    local wM = H.Largeur(temps, P.Pill)
    local cible = S(14) + S(8) + S(10) + wT + S(14) + wM + S(14)
    largeur = largeur == 0 and cible or H.Lisser(largeur, cible, 10)
    local h = S(28)
    local x, y = ScrW() / 2 - largeur / 2, (H.HautY and H.HautY("armurier", h, 40)) or S(14)   -- file commune (lp_hud 2.3.11)
    local disposition = LPHud and LPHud.Disposition
    if disposition then disposition.Debut("armurier", x, y, largeur, h, 0.5, 0) end
    H.BoiteBord(x, y, largeur, h, h / 2, MARINE, BORD, 235)
    -- point qui pulse (rouge dans les 2 dernières minutes)
    local col = reste <= cfg.RappelDepart and ROUGE or OR
    local pulse = 0.55 + 0.45 * math.abs(math.sin(RealTime() * 2.2))
    H.Rond(x + S(14) + S(4), y + h / 2, S(4), col, 255 * pulse)
    H.Texte(texte, P.Pill, x + S(14) + S(8) + S(10), y + (h - LH.Pill) / 2, IVOIRE, 255)
    H.Texte(temps, P.Pill, x + largeur - S(14), y + (h - LH.Pill) / 2, col, 255, TEXT_ALIGN_RIGHT)
    if disposition then disposition.Fin() end
end

hook.Add("HUDPaint", "LPArm.Annonce", function()
    if not carte and not A.Actif() then return end
    dessinerPastille()
    dessinerCarte()
end)

---------------------------------------------------------------- étiquette au-dessus du vendeur
local FOND = Color(11, 20, 40, 225)
local LISERE = Color(198, 163, 94)
local BLANC = Color(243, 239, 227)
function A.DessinerPNJ(ent)
    local ep = EyePos()
    local d2 = ep:DistToSqr(ent:GetPos())
    if d2 > 300 ^ 2 then return end
    local a = math.Clamp(1 - (math.sqrt(d2) - 220) / 80, 0, 1)
    local pos = ent:GetPos() + Vector(0, 0, 82)
    local ang = Angle(0, (ep - pos):Angle().y + 90, 90)
    local nom = cfg.Nom
    local sous = "Marché noir · part dans " .. mmss(A.Fin() - CurTime())
    cam.Start3D2D(pos, ang, 0.07)
        surface.SetFont("LPArm3DNom")
        local w1 = surface.GetTextSize(nom)
        surface.SetFont("LPArm3DSous")
        local w2 = surface.GetTextSize(sous)
        local w = math.max(w1, w2) + 64
        local h = 110
        draw.RoundedBox(18, -w / 2, -h, w, h, ColorAlpha(FOND, 225 * a))
        draw.RoundedBox(2, -w / 2 + 24, -6, w - 48, 3, ColorAlpha(LISERE, 200 * a))
        draw.SimpleText(nom, "LPArm3DNom", 0, -h + 14, ColorAlpha(BLANC, 255 * a), TEXT_ALIGN_CENTER)
        draw.SimpleText(sous, "LPArm3DSous", 0, -h + 64, ColorAlpha(LISERE, 255 * a), TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

