-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_change.lua
--[[
    LBDH - Caisses : ecran « Conversion » (22/11, sa demande : « un onglet dans les points de caisses pour convertir
    l'argent en points, genre 100 000 = 100 points et 500 000 = 600 points »).

    Colonne de gauche : mon argent, mes points, ce qu'il me reste a convertir cette semaine (si C.Change.plafond).
    A droite : une carte par palier de C.Change.paliers (montant, points, bonus par rapport au premier palier, prix
    du point) avec son bouton « Convertir » ; un palier impossible est grise avec sa raison. Le clic ouvre une
    confirmation (c'est definitif), puis le serveur revalide tout (sv_change.lua) et repond par lbdh_caisses_retour.
    Argent et points se relisent a chaque image (DarkRP, etat des caisses) ; le reste de la semaine arrive du
    serveur (lbdh_caisses_change_etat), demande a l'ouverture de l'onglet.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local M, Police, Titre = ST.M, ST.Police, ST.Titre
local Nombre = LBDH_Caisses.Nombre
local ETAT = LBDH_Caisses.Etat

LBDH_Caisses.ChangeEtat = LBDH_Caisses.ChangeEtat or { reste = 0, remise = 0, recu = false, t = 0 }
local CH = LBDH_Caisses.ChangeEtat

local function Plafond()
    return math.max(0, math.floor(tonumber(C.Change and C.Change.plafond) or 0))
end

local function Argent()
    local lp = LocalPlayer()
    return IsValid(lp) and lp.getDarkRPVar and (tonumber(lp:getDarkRPVar("money")) or 0) or 0
end

-- Raison qui empeche le palier (texte court pour la carte), ou nil s'il est possible.
local function Empechement(palier)
    if Plafond() > 0 and CH.recu and palier.montant > (CH.reste or 0) then
        return (CH.reste or 0) <= 0 and "Plafond de la semaine atteint" or "Au-delà du plafond de la semaine"
    end
    local manque = palier.montant - Argent()
    if manque > 0 then return "Il te manque " .. Nombre(manque) .. " $" end
    return nil
end

local DernierDemande = 0
local function Demander()
    if CurTime() - DernierDemande < 1 then return end
    DernierDemande = CurTime()
    net.Start("lbdh_caisses_change_demande")
    net.SendToServer()
end

net.Receive("lbdh_caisses_change_etat", function()
    CH.reste, CH.remise, CH.recu, CH.t = net.ReadUInt(32), net.ReadUInt(32), true, CurTime()
    local fr = LBDH_Caisses.Menu
    if IsValid(fr) and ETAT.ecran == "change" and not IsValid(fr.dialogue) then LBDH_Caisses.Rafraichir() end
end)

-- Conversion reussie : des points de lumiere partent de la carte convertie vers le solde de la barre.
hook.Add("LBDH_Caisses_Retour", "lbdh_caisses_change", function(ok, code)
    if code ~= "change" then return end
    local fr = LBDH_Caisses.Menu
    local envoi = CH.envoi
    CH.envoi = nil
    if not ok or not envoi or not IsValid(fr) or not fr.changeCartes then return end
    local carte = fr.changeCartes[envoi.i]
    if IsValid(carte) then LBDH_Caisses.PointsVersSolde(carte, envoi.points * 4) end
end)

--------------------------------------------------------------------------------
--                               CONFIRMATION                                  --
--------------------------------------------------------------------------------
-- C'est definitif (les points ne redeviennent pas de l'argent) : une fenetre avant d'envoyer.
local function Confirmer(i, palier)
    local p = LBDH_Caisses.Dialogue(M(600), M(372))
    if not IsValid(p) then return end
    local x0 = M(34)
    p.Contenu = function(s, w, h)
        local y = LBDH_Caisses.TitreDialogue("Convertir en points ?", x0, M(30))
        -- le montant, une fleche, les points
        local bh = M(96)
        if ST.V3() then ST.BoiteFilet(x0, y, w - x0 * 2, bh, P.s2, P.ligne, M(8))
        else ST.Cadre(x0, y, w - x0 * 2, bh, P.noir, P.i10) end
        local cy = y + bh / 2
        local fm = Titre(30, 600)
        ST.Texte(Nombre(palier.montant) .. " $", fm, x0 + M(26), cy, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if not (ST.V3() and ST.Icone("arrow-right", w / 2, cy, M(26), P.dim)) then
            ST.Texte(">", Titre(24, 500), w / 2, cy, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local fl = Police(16, 500)
        local lw = ST.Largeur("points", fl)
        ST.Texte("points", fl, w - x0 - M(26), cy + M(5), P.texte2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        ST.Texte(Nombre(palier.points), fm, w - x0 - M(26) - lw - M(8), cy, P.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        -- l'avertissement, coupe a la largeur de la fenetre
        local f = Police(15, 400)
        local ty = y + bh + M(20)
        for ligne in string.gmatch(ST.Couper("La conversion est définitive : les points de caisses ne se rechangent pas en argent.", f, w - x0 * 2), "[^\n]+") do
            ST.Texte(ligne, f, x0, ty, P.texte2)
            ty = ty + M(21)
        end
    end
    LBDH_Caisses.BoutonsDialogue(p, "Convertir", "plein", function()
        if Empechement(palier) then ST.Son("erreur", 0.5) LBDH_Caisses.FermerDialogue() return end
        CH.envoi = { i = i, points = palier.points }
        net.Start("lbdh_caisses_change")
        net.WriteUInt(i, 4)
        net.WriteUInt(palier.montant, 32)
        net.SendToServer()
        LBDH_Caisses.FermerDialogue()
    end)
end

--------------------------------------------------------------------------------
--                              CARTE D'UN PALIER                              --
--------------------------------------------------------------------------------
local HAUTEUR_CARTE = 404

local function CartePalier(parent, i, palier, bonus, phare)
    local carte = vgui.Create("DPanel", parent)
    carte.t0, carte.rang = LBDH_Caisses.DebutCascade(), i
    local taux = math.Round(palier.montant / palier.points)
    carte.Paint = function(s, w, h)
        ST.Entree(s, 0.32, 0.08)
        local raison = Empechement(palier)
        local he = ST.Lisser(s, "survolE", (not raison and (s:IsHovered() or s:IsChildHovered())) and 1 or 0, 12)
        local ke = ST.Lisser(s, "possibleE", raison and 0 or 1, 10)   -- 1 : possible ; 0 : grise

        -- fond : la carte du meilleur taux est teintee d'accent ; le filet passe a l'accent au survol
        if ST.V3() then
            local fond = phare and ST.Melange(P.s1, P.accent, 0.07) or P.s1
            local filet = phare and ST.Melange(P.ligne, P.accent, 0.55) or P.ligne
            ST.BoiteFilet(0, 0, w, h, ST.Melange(fond, P.s2, he * 0.5), ST.Melange(filet, P.accent, he), M(12))
        else
            ST.Cadre(0, 0, w, h, ST.V(P.texte, 0.03 + 0.04 * he), phare and P.a60 or ST.Melange(P.i10, P.a60, he))
            if phare then
                ST.DegradeBas(1, 1, w - 2, h * 0.5, ST.V(P.accent, 0.10))
                ST.Rect(0, 0, w, M(2), P.accent)
            end
        end
        -- halo derriere les points
        ST.Lueur(w / 2, M(214), w * 0.95, M(230), P.accent, ((phare and 30 or 14) + 22 * he) * ke)

        -- en-tete : rang du palier, bonus
        ST.Sur(phare and "Meilleur taux" or "Conversion", M(24), M(22), phare and P.accent or P.dim)
        if bonus > 0 then
            local fb = Police(13, 700)
            local tb = "+" .. bonus .. " % offerts"
            local bw, bh = ST.Largeur(tb, fb) + M(22), M(26)
            local bx, by = w - M(22) - bw, M(18)
            if ST.V3() then ST.Pilule(bx, by, bw, bh, ST.Melange(P.s3, P.accent, ke))
            else ST.Rect(bx, by, bw, bh, ST.Melange(P.accent3, P.accent, ke)) end
            ST.Texte(tb, fb, bx + bw / 2, by + bh / 2, ST.Melange(P.texte2, P.accentFg, ke), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- le montant, la fleche, les points (ils comptent jusqu'a leur valeur a l'arrivee de la carte)
        local fm = Titre(36, 600)
        ST.Texte(Nombre(palier.montant) .. " $", fm, w / 2, M(104), ST.Melange(P.texte2, P.texte, ke), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local fy = M(154) + M(3) * he
        if not (ST.V3() and ST.Icone("arrow-down", w / 2, fy, M(24), ST.Melange(P.dim, P.accent, he))) then
            surface.SetDrawColor(ST.Melange(P.dim, P.accent, he))
            for k = 0, 1 do
                surface.DrawLine(w / 2 - M(8), fy - M(4) + k, w / 2, fy + M(4) + k)
                surface.DrawLine(w / 2 + M(8), fy - M(4) + k, w / 2, fy + M(4) + k)
            end
        end
        local e = ST.Ease((CurTime() - s.t0 - i * 0.08) / 0.7)
        local fp, fl = Titre(62, 600), Police(18, 600)
        local tp = Nombre(math.Round(palier.points * e))
        local pw, lw = ST.Largeur(Nombre(palier.points), fp), ST.Largeur("points", fl)
        local px = (w - pw - M(10) - lw) / 2
        ST.Texte(tp, fp, px + pw, M(214), ST.Melange(P.accent3, P.accent, ke), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        ST.Texte("points", fl, px + pw + M(10), M(214) + M(14), ST.Melange(P.dim, P.texte2, ke), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- le prix du point, ou ce qui empeche la conversion
        ST.Texte("soit " .. Nombre(taux) .. " $ le point", Police(15, 400), w / 2, M(272), P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if raison then
            ST.Texte(raison, Police(14, 600), w / 2, M(302), P.rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local bouton = LBDH_Caisses.BoutonTexte(carte, "Convertir", phare and "plein" or "contour", 16, function()
        if Empechement(palier) then ST.Son("erreur", 0.5) return end
        Confirmer(i, palier)
    end, nil, function() return Empechement(palier) == nil end)
    carte.PerformLayout = function(s, w, h)
        bouton:SetPos(M(24), h - M(24) - M(52))
        bouton:SetSize(w - M(48), M(52))
    end
    return carte
end

--------------------------------------------------------------------------------
--                                  ECRAN                                      --
--------------------------------------------------------------------------------
LBDH_Caisses.Ecrans.change = function(corps, fr)
    local plafond = Plafond()
    -- le reste de la semaine : a l'ouverture de l'onglet, puis s'il date (le plafond se libere avec le temps)
    if plafond > 0 and (not CH.recu or CurTime() - (CH.t or 0) > 30) then Demander() end

    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.CarteValeur(col, "Ton argent", function() return Nombre(Argent()) .. " $" end, "argent du serveur")
    LBDH_Caisses.CarteValeur(col, "Tes points", function() return Nombre(LBDH_Caisses.Moi.points or 0) end, "points de caisses", "accent")
    if plafond > 0 then
        LBDH_Caisses.CarteValeur(col, "Reste cette semaine", function()
            return CH.recu and (Nombre(CH.reste or 0) .. " $") or "…"
        end, function()
            if CH.recu and (CH.remise or 0) > 0 and (CH.reste or 0) < plafond then
                return "se libère le " .. os.date("%d/%m à %Hh%M", CH.remise)
            end
            return "sur " .. Nombre(plafond) .. " $ par 7 jours"
        end, nil, function() return CH.recu and (CH.reste or 0) / plafond or 1 end)
    end
    LBDH_Caisses.Aide(col, "La conversion est définitive : les points ne se rechangent pas en argent.")

    LBDH_Caisses.Tete(zone, "Conversion", "ton argent du serveur contre des points de caisses")

    local paliers = LBDH_Caisses.PaliersChange()
    if #paliers == 0 then
        LBDH_Caisses.MessageVide(zone, "Aucune conversion n'est proposée pour l'instant.")
        return
    end
    -- la carte « meilleur taux » : le plus gros bonus (aucune si tous les paliers ont le meme taux)
    local bonus, phare, meilleur = {}, nil, 0
    for i, p in ipairs(paliers) do
        bonus[i] = LBDH_Caisses.BonusChange(p, paliers)
        if bonus[i] > meilleur then phare, meilleur = i, bonus[i] end
    end

    local defil = ST.Defilement(zone)
    defil:Dock(FILL)

    -- les cartes : quatre par rangee au plus, 440 px de large au plus, alignees a gauche sous le titre
    fr.changeCartes = {}
    local PAR_RANGEE, ecart = 4, M(24)
    for debut = 1, #paliers, PAR_RANGEE do
        local rangee = vgui.Create("DPanel")
        defil:AddItem(rangee)
        rangee:Dock(TOP)
        rangee:SetTall(M(HAUTEUR_CARTE))
        rangee:DockMargin(0, 0, 0, ecart)
        rangee.Paint = function() end
        local cartes = {}
        for i = debut, math.min(debut + PAR_RANGEE - 1, #paliers) do
            local c = CartePalier(rangee, i, paliers[i], bonus[i], phare == i)
            cartes[#cartes + 1] = c
            fr.changeCartes[i] = c
        end
        rangee.PerformLayout = function(s, w, h)
            local n = math.max(#cartes, math.min(#paliers, 2))
            local cw = math.min(M(440), math.floor((w - ecart * (n - 1)) / n))
            for k, c in ipairs(cartes) do
                c:SetPos((k - 1) * (cw + ecart), 0)
                c:SetSize(cw, h)
            end
        end
    end

    -- bon a savoir : trois rappels sous les cartes
    local notes = {
        { "lock-simple", "Définitif", "Une fois convertis, les points ne redeviennent pas de l'argent." },
        { "package", "Pour les caisses", "Les points ouvrent les caisses et achètent les pièces du marché." },
    }
    if plafond > 0 then
        notes[#notes + 1] = { "clock", "Plafond de la semaine", "Au plus " .. Nombre(plafond) .. " $ convertis par période de 7 jours." }
    end
    local bloc = vgui.Create("DPanel")
    defil:AddItem(bloc)
    bloc:Dock(TOP)
    bloc:SetTall(M(96))
    bloc:DockMargin(0, M(6), 0, 0)
    bloc.t0 = LBDH_Caisses.DebutCascade()
    bloc.Paint = function(s, w, h)
        local a = 255 * ST.Ease((CurTime() - s.t0 - 0.25) / 0.4)
        ST.Rect(0, 0, w, 1, ST.V3() and ST.A(P.ligne, a) or ST.A(P.i10, a))
        local cw = math.min(M(440), math.floor((w - ecart * (#notes - 1)) / #notes))
        local ft, fd = Police(15, 700), Police(14, 400)
        for k, n in ipairs(notes) do
            local x, y = (k - 1) * (cw + ecart), M(22)
            local tx = x
            if ST.V3() and ST.Icone(n[1], x + M(11), y + M(10), M(22), ST.A(P.accent, a)) then tx = x + M(34) end
            ST.Texte(n[2], ft, tx, y, ST.A(P.texte, a))
            local ty = y + M(24)
            for ligne in string.gmatch(ST.Couper(n[3], fd, cw - (tx - x) - M(8)), "[^\n]+") do
                ST.Texte(ligne, fd, tx, ty, ST.A(P.dim, a))
                ty = ty + M(19)
            end
        end
    end
end

