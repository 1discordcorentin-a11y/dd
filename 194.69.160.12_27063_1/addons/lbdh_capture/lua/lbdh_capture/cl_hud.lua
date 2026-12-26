-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_hud.lua
--[[ LBDH Capture - client : affichage de capture (direction « Front »).

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : textes en UI.TextMid avec UI.Font aux tailles
     sûres (24, 20, 14, 13), barres et cartes en UI.RoundRect, couleurs lues dans UI.Colors au dessin, tailles en
     UI.S. Avant : police Oswald en trois graisses créée ici, capitales espacées lettre par lettre, ombre par
     police floutée, textures de dégradé du jeu pour la vignette.

     Ce qui s'affiche ne change pas :
       - points proches dans la boussole (une pastille à la lettre du secteur, à son cap) ;
       - panneau de capture quand on est dans une zone : insigne, nom, état, barre, pourcentage ou cadenas ;
       - bannières (objectif capturé / perdu, secteur pris / perdu), bilan de manche ;
       - fil d'événements (secteurs) dans la colonne de droite, vignette rouge quand l'ennemi prend ma zone.
     Les textes sont en casse normale (« Objectif capturé », « Sécurisation en cours »). Les pastilles, l'insigne
     du camp et le cadenas restent les maillages anticrénelés de cl_aa.lua : ce sont des marqueurs, pas du texte.

     Tout se dessine dans HUDPaint, comme avant ; rien avec cl_drawhud 0. Sans la lib v3 : une ligne de texte du
     jeu pour la zone où l'on est et pour la bannière, afin que l'information reste lisible. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local E = C.EVT
local STATE_CAPTURED, STATE_CAPTURING, STATE_UNCAPTURING = 2, 3, 4

local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local OR = Color(210, 160, 50)            -- anneau du secteur à prendre (marqueur, comme sur la carte)
local GRIS_NEUTRE = Color(120, 120, 125)  -- barre d'un point neutre

--[[----------------------------------------------------------------------------
    Marqueurs (maillages anticrénelés de cl_aa.lua)
------------------------------------------------------------------------------]]

-- Insigne rond du camp : anneau blanc, fond coloré, étoile / croix / losange, autour du même centre.
-- `cercle` : anneau extérieur facultatif (or = secteur à prendre, blanc = à défendre).
local NOIR_CROIX = Color(20, 20, 20)
local LOSANGE = { 0, 0, 0, 0, 0, 0, 0, 0 }   -- contour du losange neutre (réutilisé)
local function FormesInsigne(x, y, R, ep, faction, alpha, cercle)
    local AA = C.AA
    AA.Disque(x, y, R + 1.2, NOIR, alpha * 0.28)        -- ombre douce, centrée
    if cercle then AA.Anneau(x, y, R + 1.2, R + math.max(2.2, R * 0.28), cercle, alpha) end
    AA.Disque(x, y, R, BLANC, alpha)
    AA.Disque(x, y, R - ep, C.CouleurFaction(faction), alpha)
    local d = C.Faction(faction)
    if d and d.insigne == "etoile" then
        -- Centrée sur sa boîte (pointe en haut : le centre géométrique la ferait paraître trop haute).
        local rs = (R - ep) * 0.74
        AA.Etoile(x, y + rs * 0.095, rs, BLANC, alpha, 0.4)
    elseif d and d.insigne == "croix" then
        local L = (R - ep) * 1.46
        AA.Croix(x, y, L, L * 0.36, BLANC, alpha)
        AA.Croix(x, y, L * 0.84, L * 0.15, NOIR_CROIX, alpha)
    else
        local r = (R - ep) * 0.52
        local p = LOSANGE
        p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8] = x, y - r, x + r, y, x, y + r, x - r, y
        AA.Polyligne(p, math.max(1.3, R * 0.15), BLANC, alpha, nil, nil, true)
    end
end

local function Insigne(x, y, taille, faction, alpha, cercle)
    alpha = alpha or 255
    local R = math.max(4, taille / 2)
    local ep = math.max(1.4, R * 0.16)          -- épaisseur de l'anneau blanc
    x, y = math.Round(x), math.Round(y)
    C.AA.Lot(FormesInsigne, x, y, R, ep, faction, alpha, cercle)
end
C.UI.Insigne = Insigne   -- partagé (carte M)

--[[----------------------------------------------------------------------------
    État du HUD (bannière, fil, bilan)
------------------------------------------------------------------------------]]

C.HUDEtat = C.HUDEtat or { fil = {}, banniere = nil }
local H = C.HUDEtat

local function Fil(texte, faction)
    table.insert(H.fil, 1, { t0 = RealTime(), heure = os.date("%H:%M:%S"), texte = texte, faction = faction or false })
    while #H.fil > 6 do table.remove(H.fil) end
end

-- `faction` : camp dont la couleur souligne le titre.
local function Banniere(titre, sous, faction)
    H.banniere = { t0 = RealTime(), titre = titre, sous = sous, faction = faction }
end

local function NomFaction(f, article)
    if f == "Alliés" then return article and "les Alliés" or "Alliés" end
    if f == "Axe" then return article and "l'Axe" or "Axe" end
    return "personne"
end

C.Ecouter("hud", function(evt)
    local moi = C.MaFaction()
    local z = evt.zone
    local t = evt.type

    -- Un simple point ne s'annonce plus au fil (30/09) : seulement les secteurs.
    if t == E.CAPTURE then
        if evt.faction and evt.faction == moi then
            Banniere("Objectif capturé", z.nom .. " · passe " .. (moi == "Axe" and "à l'Axe" or "aux Alliés"), moi)
        elseif evt.ancien and evt.ancien == moi then
            Banniere("Objectif perdu", z.nom .. " · neutralisé par l'ennemi", C.AutreFaction(moi) or "Axe")
        elseif evt.faction then
            Banniere(moi and "Objectif ennemi" or (evt.faction == "Axe" and "L'Axe prend" or "Les Alliés prennent"),
                z.nom .. " · pris par " .. NomFaction(evt.faction, true), evt.faction)
        end
    elseif t == E.SECTEUR then
        local nom = C.NomSecteur(evt.secteur)
        Fil("Secteur " .. nom .. " tombe aux mains " .. (evt.faction == "Axe" and "de l'Axe" or "des Alliés"), evt.faction)
        local nAl, nAx = C.ScoreSecteurs(C.ProprietairesZones())
        local score = (evt.faction == "Axe" and nAx or nAl) .. " / " .. C.NbSecteurs()
        if evt.faction == moi then
            Banniere("Secteur " .. C.Lettre(evt.secteur) .. " pris", nom .. " · " .. score .. " secteurs", moi)
        elseif moi then
            Banniere("Secteur " .. C.Lettre(evt.secteur) .. " perdu", nom .. " · l'ennemi tient " .. score, evt.faction)
        else
            -- spectateur, staff sans camp : le même titre, le camp est dit dessous
            Banniere("Secteur " .. C.Lettre(evt.secteur) .. " pris", nom .. " · " .. NomFaction(evt.faction, true) .. " " .. score, evt.faction)
        end
    elseif t == E.SNAPSHOT then
        H.objEnVu = nil
    end
end)

local function DureeTexte(sec)
    sec = math.max(0, math.floor(sec or 0))
    local h, m = math.floor(sec / 3600), math.floor((sec % 3600) / 60)
    if h > 0 then return string.format("%d h %02d", h, m) end
    if m > 0 then return string.format("%d min %02d", m, sec % 60) end
    return sec .. " s"
end

-- Bilan : un camp tient tous les secteurs (sv_manche.lua).
net.Receive("lbdh_capture_bilan", function()
    local v = C.FactionCode(net.ReadUInt(2))
    local duree = net.ReadUInt(16)
    local capAl, capAx = net.ReadUInt(8), net.ReadUInt(8)
    local n = net.ReadUInt(2)
    local meilleurs = {}
    for i = 1, n do meilleurs[i] = { nom = net.ReadString(), n = net.ReadUInt(8) } end
    H.bilan = { t0 = RealTime(), vainqueur = v, duree = duree, capAl = capAl, capAx = capAx, meilleurs = meilleurs }
    H.banniere = nil
    Fil((v == "Axe" and "L'Axe tient" or "Les Alliés tiennent") .. " tous les secteurs : fin de la manche", v)
    local moi = C.MaFaction()
    if C.Son then
        if moi and v ~= moi then C.Son("defaite", moi) else C.Son("victoire", v) end
    end
end)

--[[----------------------------------------------------------------------------
    Boussole : géométrie de celle du serveur (Mojito), et repli dessiné ici
    quand elle est absente (partie solo), pour que la pile garde sa forme.
------------------------------------------------------------------------------]]

local function Boussole()
    local M = Mojito and Mojito.Compass
    local X, Y, W, Hh, SP = 0.5, 0.05, 0.25, 0.03, 2
    if istable(M) then
        X, Y, W, Hh, SP = M.X or X, M.Y or Y, M.Width or W, M.Height or Hh, M.Spacing or SP
    end
    local w = ScrW() * W
    return ScrW() * X, ScrH() * Y, w, ScrH() * Hh, w * SP / 360, istable(M)
end

local LETTRES = { [0] = "N", [90] = "E", [180] = "S", [270] = "W" }
local POINTE = { 0, 0, 0, 0, 0, 0 }

local function DessinerBoussoleRepli(UI, ply, cx, cy, w, h, spacing)
    local S = UI.S
    local heading = (-ply:EyeAngles().y) % 360
    local fLettre, fChiffre = UI.Font(14, 600), UI.Font(13, 500)
    for b = 0, 355, 5 do
        local delta = math.AngleDifference(b, heading)
        local x = math.Round(cx + delta * spacing)
        local fade = math.Clamp(2 - 4 * math.abs(x - cx) / w, 0, 1)
        if fade > 0.02 then
            local a = 255 * fade
            local grand = b % 30 == 0
            surface.SetDrawColor(255, 255, 255, a)
            surface.DrawRect(x, cy, 1, h * (grand and 0.5 or 0.25))
            if grand then
                C.Texte(UI, LETTRES[b] or tostring(b), LETTRES[b] and fLettre or fChiffre, x, cy + h * 0.55 + S(9),
                    BLANC, TEXT_ALIGN_CENTER, a)
            end
        end
    end
    local p = POINTE
    p[1], p[2], p[3], p[4], p[5], p[6] = cx - S(5), cy - S(14), cx + S(5), cy - S(14), cx, cy - S(6)
    C.AA.PolyConvexe(p, BLANC, 220)
    C.Texte(UI, tostring(math.Round(heading)), fChiffre, cx, cy - S(25), BLANC, TEXT_ALIGN_CENTER)
end

--[[----------------------------------------------------------------------------
    Points dans la boussole
------------------------------------------------------------------------------]]

-- Pastille d'un point (passée à AA.Lot avec ses valeurs, sans fermeture).
local function FormesPastille(x, y, R, ep, col, a, anneauOr)
    local AA = C.AA
    if anneauOr then AA.Anneau(x, y, R + 1, R + math.max(2.2, R * 0.3), OR, a) end
    AA.Disque(x, y, R, BLANC, a)
    AA.Disque(x, y, R - ep, col, a)
end

local vCap = Vector()   -- z.pos - œil, sans nouveau vecteur par point et par image

-- Points de capture proches DANS la boussole : une pastille à la lettre du secteur, dans la bande des
-- graduations, à son cap. Seulement ceux à moins de HUD.BoussolePortee mètres. Cerclée d'or si c'est le
-- secteur à prendre, clignotante si contestée.
local function DessinerPointsBoussole(UI, ply, objectif, cx, cy, w, h, spacing)
    local S = UI.S
    local ang = ply:EyeAngles().y
    local eye = ply:EyePos()
    local portee = C.Config.HUD.BoussolePortee or 150
    local y = math.Round(cy + h * 0.25)
    local d0 = math.Round(math.max(S(17), h * 0.55))
    local AA = C.AA
    local police = UI.Font(13, 700)
    for _, z in pairs(C.Zones) do
        local dist = C.Distance(z)
        if dist <= portee then
            vCap:Set(z.pos)
            vCap:Sub(eye)
            local delta = math.AngleDifference(ang, vCap:Angle().y)
            if math.abs(delta) < 90 then
                local x = math.Round(cx + delta * spacing)
                local a = 255 * math.Clamp(2 - 4 * math.abs(x - cx) / w, 0, 1)
                -- Le dernier quart de la portée : la pastille s'efface.
                a = a * math.Clamp((portee - dist) / (portee * 0.25), 0, 1)
                if a > 8 then
                    local col = C.CouleurFaction(z.owner)
                    if z.contested then
                        col = (math.floor(RealTime() * 4) % 2 == 0) and C.CouleurFaction("Axe") or C.CouleurFaction("Alliés")
                    end
                    local R = d0 / 2 + S(2)
                    local ep = math.max(1.3, R * 0.16)
                    AA.Lot(FormesPastille, x, y, R, ep, col, a, objectif and z.secteur == objectif)
                    if z.secteur then
                        UI.TextMid(C.Lettre(z.secteur), police, x, y, UI.Alpha(BLANC, a), TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
    end
end

--[[----------------------------------------------------------------------------
    Panneau de capture (dans une zone)
------------------------------------------------------------------------------]]

-- État de la zone pour mon camp : texte et ton ("calme", "alerte", "gris").
-- `tient(texte)` dit si un texte tient dans la largeur du panneau (nil : on prend le plus court).
local function EtatTexte(z, moi, verrou, voisin, tient)
    -- Drapeau figé pour tout le front (lbdh_activite : « Trêve : drapeau figé ») : ça prime sur tout le reste.
    if z.disabled then
        local raison = hook.Run("LBDH_Capture_TexteDesactive", z)
        if isstring(raison) and raison ~= "" then return raison, "gris" end
    end
    if z.contested then return "Contesté", "alerte" end
    if z.state == STATE_CAPTURING then
        if z.raider == moi then return "Sécurisation en cours", "calme" end
        return "L'ennemi capture", "alerte"
    elseif z.state == STATE_UNCAPTURING then
        if z.owner == moi then return "Perte en cours", "alerte" end
        return "Neutralisation en cours", "calme"
    end
    if verrou then
        -- le secteur à prendre d'abord est nommé si la phrase tient dans le panneau
        local t = voisin and ("Verrouillé · prenez d'abord " .. voisin)
        if t and tient and tient(t) then return t, "gris" end
        return "Secteur verrouillé", "gris"
    end
    -- Après le verrou (30/09) : « joueurs insuffisants » le masquait alors que le verrou est l'information utile.
    if z.disabled then return "Capture fermée · joueurs insuffisants", "gris" end
    if z.owner == moi and moi then return "Sécurisé", "calme" end
    if z.owner then return z.owner == "Axe" and "Tenu par l'Axe" or "Tenu par les Alliés", "gris" end
    return "Neutre", "gris"
end

local function Verrou(z, moi, owners)
    if z.secteur and moi and z.owner ~= moi and not C.SecteurAttaquable(z.secteur, moi, owners) then
        local v = z.secteur - C.CoteDe(moi)
        return true, (v >= 1 and v <= C.NbSecteurs()) and C.NomSecteur(v) or nil
    end
    return false, nil
end

--[[ Barre de progression : fond sombre, remplissage à la couleur du camp, bouts ronds.
       reste    couleur du camp qui neutralise (la part pas encore reprise)
       contest  contestée : le contour bat en rouge (variante choisie sur ébauches le 03/10) ]]
local function Barre(UI, x, y, w, h, frac, col, reste, contest)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.max(4, math.Round(h))
    local r = math.floor(h / 2)
    if contest then
        local bat = 0.5 - 0.5 * math.cos(RealTime() * math.pi * 2)   -- 0 → 1 → 0 en 1 s
        local e = math.max(2, UI.S(2))
        UI.RoundRect(x - e, y - e, w + e * 2, h + e * 2, r + e, UI.Alpha(UI.Colors.Bad, 70 + 170 * bat))
    end
    UI.RoundRect(x, y, w, h, r, UI.Alpha(NOIR, contest and 235 or 150))
    if reste then UI.RoundRect(x, y, w, h, r, UI.Alpha(reste, 130)) end
    local fw = math.Round(w * math.Clamp(frac, 0, 1))
    if fw > 0 then UI.RoundRect(x, y, math.max(fw, h), h, r, col) end
end

local function DessinerPanneau(UI, z, moi, owners, py)
    local S = UI.S
    local cx = math.Round(ScrW() / 2)
    local pw = S(490)
    local verrou, voisin = Verrou(z, moi, owners)

    -- Titre : insigne du camp + nom du point.
    local fTitre = UI.Font(20, 700)
    local nom = tostring(z.nom or "")
    local tw = UI.TextW(nom, fTitre)
    local ins = S(24)
    local x0 = math.Round(cx - (ins + S(10) + tw) / 2)
    local ty = py + S(12)
    Insigne(x0 + ins / 2, ty, ins, z.owner)
    C.Texte(UI, nom, fTitre, x0 + ins + S(10), ty, BLANC)

    local fEtat = UI.Font(14, 600)
    local etat, ton = EtatTexte(z, moi, verrou, voisin, function(t) return UI.TextW(t, fEtat) <= pw end)
    local cEtat = ton == "alerte" and UI.Colors.Bad or BLANC
    C.Texte(UI, etat, fEtat, cx, py + S(38), cEtat, TEXT_ALIGN_CENTER, ton == "gris" and 215 or 255)

    -- Barre.
    local by, bh = py + S(54), S(10)
    local prog = C.ProgressionAffichee(z)
    local col = C.CouleurFaction(z.owner or z.raider)
    if not z.owner and not z.raider then col = GRIS_NEUTRE end
    local reste = (z.state == STATE_UNCAPTURING and z.raider) and C.CouleurFaction(z.raider) or nil
    Barre(UI, cx - pw / 2, by, pw, bh, prog / 100, col, reste, z.contested)

    -- Sous la barre : l'avancement, ou le cadenas d'un point tenu. (Les effectifs des deux camps ont été retirés
    -- le 03/10 : savoir combien d'ennemis tiennent le point renseignait trop.)
    local cy = by + bh + S(15)
    if z.state == STATE_CAPTURED and not z.contested then
        C.UI.CadenasCentre(cx, cy, S(13))
    elseif z.state == STATE_CAPTURING or z.state == STATE_UNCAPTURING or z.contested then
        C.Texte(UI, math.floor(prog + 0.5) .. " %", UI.Font(14, 700), cx, cy, BLANC, TEXT_ALIGN_CENTER)
    end
end

--[[----------------------------------------------------------------------------
    Bannière, bilan, fil, vignette
------------------------------------------------------------------------------]]

-- Titre centré, filet à la couleur du camp qui se déploie, puis les lignes du dessous ({ texte, police, couleur }).
local function Annonce(UI, y, alpha, titre, faction, k, lignes)
    local S = UI.S
    local cx = math.Round(ScrW() / 2)
    C.Texte(UI, titre, UI.Font(24, 700), cx, y, BLANC, TEXT_ALIGN_CENTER, alpha)
    local lw, lh = S(360), math.max(2, S(3))
    local ly = y + S(24)
    UI.RoundRect(cx - lw / 2, ly, lw, lh, lh, UI.Alpha(NOIR, 110 * alpha / 255))
    if k > 0 then UI.RoundRect(cx - lw / 2, ly, lw * k, lh, lh, UI.Alpha(C.CouleurFaction(faction), alpha)) end
    local ty = ly + S(22)
    for _, l in ipairs(lignes) do
        C.Texte(UI, l[1], l[2], cx, ty, l[3], TEXT_ALIGN_CENTER, alpha * (l[4] or 1))
        ty = ty + S(l[5] or 24)
    end
end

local LIGNES = {}
local function DessinerBanniere(UI)
    local b = H.banniere
    if not b then return end
    local t = RealTime() - b.t0
    local duree = C.Config.HUD.BanniereDuree or 5
    if t > duree then H.banniere = nil return end
    local alpha = 255
    if t < 0.4 then alpha = 255 * t / 0.4 elseif t > duree - 0.5 then alpha = 255 * (duree - t) / 0.5 end
    local y = math.Round(ScrH() * 0.36 - (t < 0.4 and (0.4 - t) * UI.S(14) or 0))
    LIGNES[1] = { b.sous, UI.Font(14, 500), BLANC, 0.9 }
    LIGNES[2], LIGNES[3] = nil, nil
    Annonce(UI, y, alpha, b.titre, b.faction, math.Clamp((t - 0.15) / 0.8, 0, 1), LIGNES)
end

local function TitreBilan(b, moi)
    if moi then return b.vainqueur == moi and "Victoire" or "Défaite" end
    return b.vainqueur == "Axe" and "Victoire de l'Axe" or "Victoire des Alliés"
end

-- Bilan de manche : 10 s, texte seul au style des bannières.
local function DessinerBilan(UI)
    local b = H.bilan
    if not b then return end
    local t = RealTime() - b.t0
    local duree = 10
    if t > duree then H.bilan = nil return end
    local alpha = 255
    if t < 0.5 then alpha = 255 * t / 0.5 elseif t > duree - 0.8 then alpha = 255 * (duree - t) / 0.8 end
    local y = math.Round(ScrH() * 0.30 - (t < 0.5 and (0.5 - t) * UI.S(18) or 0))
    local cfg = C.GetMapConfig()
    local carte = cfg and cfg.titre or game.GetMap()
    LIGNES[1] = { carte .. (b.vainqueur == "Axe" and " tenue en entier par l'Axe" or " tenue en entier par les Alliés"),
        UI.Font(20, 600), BLANC, 1, 28 }
    LIGNES[2] = { "Manche de " .. DureeTexte(b.duree) .. " · " .. b.capAl .. " captures alliées · " .. b.capAx .. " de l'Axe",
        UI.Font(14, 600), BLANC, 0.85, 24 }
    LIGNES[3] = nil
    if #b.meilleurs > 0 then
        local noms = {}
        for _, m in ipairs(b.meilleurs) do noms[#noms + 1] = m.nom .. " " .. m.n end
        LIGNES[3] = { "Meilleurs preneurs · " .. table.concat(noms, " · "), UI.Font(14, 600), UI.Colors.Accent }
    end
    Annonce(UI, y, alpha, TitreBilan(b, C.MaFaction()), b.vainqueur, math.Clamp((t - 0.2) / 0.9, 0, 1), LIGNES)
end

local function PurgerFil(duree)
    local now = RealTime()
    for i = #H.fil, 1, -1 do
        if now - H.fil[i].t0 > duree then table.remove(H.fil, i) end
    end
end

-- Fil d'événements : une carte par ligne, heure à gauche, pastille à la couleur du camp.
local function DessinerFil(UI)
    local duree = C.Config.HUD.FilDuree or 11
    PurgerFil(duree)
    if #H.fil == 0 then return end
    local S, Cl = UI.S, UI.Colors
    local w = S(384)
    local x = ScrW() - S(42) - w
    -- Sous la colonne de droite (activité, escouade, NLR, vote) : elle s'arrête à 38 % de la hauteur.
    local y = math.Round(ScrH() * 0.40)
    local police, policeHeure = UI.Font(13, 500), UI.Font(13, 600)
    local lh, pad = S(19), S(12)
    local now = RealTime()
    for _, l in ipairs(H.fil) do
        local age = now - l.t0
        local alpha = 1
        if age < 0.35 then alpha = age / 0.35 elseif age > duree - 1 then alpha = math.max(0, duree - age) end
        local dx = math.Round(age < 0.35 and (0.35 - age) * S(80) or 0)
        local tx = x + dx + pad + S(12)
        local hw = UI.TextW(l.heure or "", policeHeure) + S(10)
        local lignes = UI.Wrap(C.Tr(l.texte), police, w - pad - S(12) - hw - pad)
        local hh = #lignes * lh + S(14)
        UI.RoundRect(x + dx, y, w, hh, S(8), UI.Alpha(Cl.Surface1, 225 * alpha))
        UI.RoundRect(x + dx + pad - S(2), y + S(9), S(4), hh - S(18), S(2),
            UI.Alpha(C.CouleurFaction(l.faction or nil), 255 * alpha))
        UI.TextMid(l.heure or "", policeHeure, tx, y + S(7) + lh / 2, UI.Alpha(Cl.Text3, 255 * alpha))
        for j, ligne in ipairs(lignes) do
            UI.TextMid(ligne, police, tx + hw, y + S(7) + (j - 1) * lh + lh / 2, UI.Alpha(Cl.Text, 255 * alpha))
        end
        y = y + hh + S(6)
    end
end

-- L'ennemi prend la zone où je suis : bords de l'écran rouges, qui battent (maillage à bord fondu de cl_aa.lua).
local function DessinerVignette(UI, z, moi)
    if not z or not moi then return end
    local menace = (z.owner == moi and z.state == STATE_UNCAPTURING and z.raider ~= moi)
        or (z.owner == nil and z.state == STATE_CAPTURING and z.raider and z.raider ~= moi)
    if not menace then return end
    local a = 70 + 60 * math.sin(RealTime() * 5)
    local w, h = ScrW(), ScrH()
    local e = h * 0.22
    local col = UI.Colors.Bad
    local AA = C.AA
    AA.RectFlou(0, -4, w, 4, e, col, a)
    AA.RectFlou(0, h, w, 4, e, col, a)
    AA.RectFlou(-4, 0, 4, h, e, col, a)
    AA.RectFlou(w, 0, 4, h, e, col, a)
end

--[[----------------------------------------------------------------------------
    Sans LimuleLib v3 : la zone et la bannière sur une ligne, police du jeu
------------------------------------------------------------------------------]]

local function DessinerSansLib(z, moi, owners, yPanneau)
    if z then
        local verrou = Verrou(z, moi, owners)
        local texte = tostring(z.nom or "") .. " · " .. EtatTexte(z, moi, verrou)
        if z.state == STATE_CAPTURING or z.state == STATE_UNCAPTURING or z.contested then
            texte = texte .. " · " .. math.floor(C.ProgressionAffichee(z) + 0.5) .. " %"
        end
        draw.SimpleTextOutlined(texte, "Trebuchet24", ScrW() / 2, yPanneau + 12, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end
    local b = H.banniere
    if b and RealTime() - b.t0 > (C.Config.HUD.BanniereDuree or 5) then
        H.banniere = nil
    elseif b then
        draw.SimpleTextOutlined(b.titre .. " · " .. b.sous, "Trebuchet24", ScrW() / 2, ScrH() * 0.36, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end
    local bl = H.bilan
    if bl and RealTime() - bl.t0 > 10 then
        H.bilan = nil
    elseif bl then
        draw.SimpleTextOutlined(TitreBilan(bl, moi), "Trebuchet24", ScrW() / 2, ScrH() * 0.30, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end
    PurgerFil(C.Config.HUD.FilDuree or 11)
end

--[[----------------------------------------------------------------------------
    Passe de dessin
------------------------------------------------------------------------------]]

local erreurs = 0
local function Peindre()
    if C.HUDCoupe() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    if next(C.Zones) == nil then return end

    local moi = C.MaFaction()
    local owners = C.ProprietairesZones()
    local objectif = moi and C.ObjectifDe(moi, owners) or nil
    local courante = C.ZoneCourante and C.Zones[C.ZoneCourante] or nil

    -- L'ennemi peut attaquer un de mes secteurs : une ligne au fil.
    local objEn = moi and C.ObjectifDe(C.AutreFaction(moi), owners) or nil
    if not H.objEnVu then
        H.objEnVu, H.objEnPrec = true, objEn
    elseif objEn ~= H.objEnPrec then
        H.objEnPrec = objEn
        if objEn and C.ProprietaireSecteur(objEn, owners) == moi then
            Fil("L'ennemi peut attaquer le secteur " .. C.Lettre(objEn) .. " · " .. C.NomSecteur(objEn), C.AutreFaction(moi))
        end
    end

    local cx, cy, w, h, spacing, mojito = Boussole()
    local UI = C.UIv3()
    if not UI then
        DessinerSansLib(courante, moi, owners, cy + h * 1.9 + 14)
        return
    end
    local yPanneau = math.Round(cy + h * 1.9 + UI.S(14))

    C.AA.Decalage(0, 0)
    DessinerVignette(UI, courante, moi)
    if not mojito then DessinerBoussoleRepli(UI, ply, cx, cy, w, h, spacing) end
    DessinerPointsBoussole(UI, ply, objectif, cx, cy, w, h, spacing)
    if courante then DessinerPanneau(UI, courante, moi, owners, yPanneau) end
    DessinerFil(UI)
    DessinerBanniere(UI)
    DessinerBilan(UI)
end

hook.Add("HUDPaint", "lbdh_capture_hud", function()
    local ok, err = pcall(Peindre)
    if not ok then
        erreurs = erreurs + 1
        if erreurs == 1 or erreurs % 300 == 0 then
            ErrorNoHalt("[LBDH Capture] HUD (" .. erreurs .. ") : " .. tostring(err) .. "\n")
        end
    end
end)

