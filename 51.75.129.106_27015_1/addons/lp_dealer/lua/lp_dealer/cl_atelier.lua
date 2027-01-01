-- oink.industries
-- lua source: addons/lp_dealer/lua/lp_dealer/cl_atelier.lua
--[[-------------------------------------------------------------------------
    lp_dealer : la séance de conditionnement vue par le joueur (client)
    Caméra au-dessus de la table, côté joueur. Tout se fait à la souris sur les vrais objets :
      1. préparer   : cliquer les repères sur le produit brut (la lame coupe, les morceaux rejoignent le tas) ;
      2. peser      : maintenir le clic gauche sur la balance : la pelle doseuse prend du produit dans le tas et le verse sur
                      le plateau ; relâcher pour arrêter ; clic droit : retirer une pincée ; E ou clic sur le sachet : ensacher ;
      3. sceller    : le sachet se redresse, la dose y tombe, il se recouche ; maintenir le clic pour fermer le zip ;
                      le pochon rejoint la pile des pochons faits.
    0.2.0 : plus de billes. Tas, dose, fragments = vrais modèles du produit (vrac_*), sachet vide translucide, pelle doseuse.
    Le serveur décide de tout (coups, poids, qualité) ; ici on ne fait que montrer. Les hooks n'existent que pendant la séance.
---------------------------------------------------------------------------]]
local D = LPDealer
local cfg = D.Config
local A = D.Anim
local PH, Q = D.Phase, D.Qualite
local G = { COUP = 1, VERSE_DEBUT = 2, VERSE_FIN = 3, PINCEE = 4, ENSACHER = 5, SCELLE_DEBUT = 6, SCELLE_FIN = 7, QUITTER = 8 }

surface.CreateFont("LPDealer.Titre",  { font = "Montserrat", size = 26, weight = 700, extended = true })
surface.CreateFont("LPDealer.Texte",  { font = "Montserrat", size = 19, weight = 500, extended = true })
surface.CreateFont("LPDealer.Petit",  { font = "Montserrat", size = 15, weight = 500, extended = true })
surface.CreateFont("LPDealer.Poids",  { font = "Montserrat", size = 44, weight = 700, extended = true })

local C = {
    fond = Color(11, 20, 40, 225), trait = Color(255, 255, 255, 22), texte = Color(243, 239, 227), doux = Color(155, 164, 185),
    vert = Color(84, 200, 120), ambre = Color(236, 176, 64), rouge = Color(226, 78, 66), accent = Color(198, 163, 94),
}

local S          -- séance en cours (nil sinon)

local function geste(g)
    net.Start("LPDealer.Geste")
        net.WriteUInt(g, 4)
    net.SendToServer()
end
local function son(s, vol, ton)
    if istable(s) then s = s[math.random(#s)] end
    if S and IsValid(S.tbl) then S.tbl:EmitSound(s, 55, ton or 100, vol or 0.6) end
end

---------------------------------------------------------------- repère de la table (côté joueur)
local function repere()
    local tbl = S.tbl
    local haut = tbl:GetUp()
    local long = cfg.Table.AxeLong == "y" and tbl:GetRight() or tbl:GetForward()
    local court = long:Cross(haut)
    local O = tbl:LocalToWorld(Vector(0, 0, cfg.Table.Hauteur))
    local F = court
    if (S.posJoueur - O):Dot(court) > 0 then F = -court end       -- F : du joueur vers le fond de la table
    S.O, S.F, S.U = O, F, haut
    S.R = F:Cross(haut)
    S.angObjet = S.R:AngleEx(haut)                                 -- objets posés : longueur de gauche à droite
end
local function P(r, f, h) return S.O + S.R * r + S.F * f + S.U * (h or 0) end

-- emplacements sur le plateau (droite, fond), en unités
local LIEU = {            -- 0.2.0 : resserré (le brut et la lame sortaient du cadre à gauche, les pochons faits en bas)
    brut    = { -5.4,  1.7 },
    tas     = { -4.6, -2.0 },      -- 0.2.1 : sous le produit brut (il était loin, en bas)
    lame    = { -6.9, -2.3 },
    pelle   = { -2.2, -2.3 },      -- 0.2.1 : à côté du tas (elle était sous la consigne)
    balance = {  0.0,  0.4 },
    sachet  = {  5.6,  1.2 },
    finis   = {  3.4, -2.2 },
}
local function lieu(n, h) return P(LIEU[n][1], LIEU[n][2], h) end
local function plateau(h) return lieu("balance", h) + S.R * cfg.Balance.Plateau end     -- centre du plateau de pesée

---------------------------------------------------------------- modèles
local function modele(chemin)
    local m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if IsValid(m) then m:SetNoDraw(true) end
    return m
end
local MAT = Matrix()
local function dessiner(m, pos, ang, ex, ey, ez, couleur)
    if not IsValid(m) then return end
    MAT:Identity()
    MAT:Scale(Vector(ex or 1, ey or ex or 1, ez or ex or 1))
    m:EnableMatrix("RenderMultiply", MAT)
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetupBones()
    -- 0.1.1 : opacité forcée. Une arme qui masque son modèle de vue (render.SetBlend(0), ex. téléphone jetable, LBD)
    -- peut laisser l'opacité à 0 quand la vue de la table empêche ses mains d'être dessinées : nos objets devenaient invisibles.
    render.SetBlend(1)
    if couleur then render.SetColorModulation(couleur.r / 255, couleur.g / 255, couleur.b / 255) else render.SetColorModulation(1, 1, 1) end
    m:DrawModel()
    if couleur then render.SetColorModulation(1, 1, 1) end
end
local MAT_UNI = Material("color")

-- tailles : le modèle de vrac fait 1,57 u de large (4 cm)
local function echDose(p)      -- échelle du tas pour UNE dose : il doit tenir dans le sachet du produit
    return math.min(p.sachet[1] * 1.3, p.sachet[2] * 1.15) / 1.57
end
local PE = 0.72                -- 0.2.1 : taille de la pelle (elle faisait la taille d'une cuillère à soupe)

-- 0.2.1 — produit brut : ce qu'il en reste. Chaque coup en retire un morceau (un tiers de dose), chaque pochon une dose :
-- le brut DIMINUE pendant que le tas grossit. Renvoie le centre, les échelles (longueur, largeur, hauteur) et le point de coupe.
local function resteBrut()
    local p = S.p
    local pris = S.phase == PH.PREPARER and S.coups / p.coups or (S.phase == PH.ATTENTE and 0 or 1)
    return math.Clamp((S.restant - pris) / cfg.PochonsParColis, 0, 1)
end
local function poseBrut()
    local p = S.p
    local part = S.brutVu or resteBrut()
    local e0 = p.brutEchelle
    if p.tranche then           -- pain, plaquette : on coupe des tranches au bout droit, le bout gauche ne bouge pas
        local ex = e0 * (0.08 + 0.92 * part)
        local gauche = lieu("brut", 0.02) - S.R * (p.tranche * e0 / 2)
        local demi = p.tranche * ex / 2
        return gauche + S.R * demi, ex, e0, e0, gauche + S.R * (demi * 2 - 0.15) + S.U * (p.brutHaut or 0.4) * e0
    end
    local e = e0 * (0.3 + 0.7 * part)      -- sachet de têtes ou de cristaux : il se vide
    local n = S.coups + 1
    return lieu("brut", 0.02), e, e, e, lieu("brut", 0.5) + S.R * ((n - (p.coups + 1) / 2) * 0.75 * e)
end
local function echMiette(p) return (p.miettes or 1) * 0.2 end

---------------------------------------------------------------- grains animés (morceaux qui volent d'un lieu à un autre)
local function lancerGrain(de, vers, hauteur, duree, delai, taille, fin)
    local g = { pos = de, t = taille or 1, vivant = true, ang = Angle(math.Rand(0, 360), math.Rand(0, 360), math.Rand(0, 360)) }
    S.grains[#S.grains + 1] = g
    local haut = S.U
    A.Jouer(duree, function(k) g.pos = A.Arc(de, vers, haut, hauteur, k) end, function()
        g.vivant = false
        if fin then fin() end
    end, delai, "droit")
end
local function alea(e) return S.R * math.Rand(-e, e) + S.F * math.Rand(-e, e) end

---------------------------------------------------------------- pelle doseuse
local function pelleRepos() return lieu("pelle", 0.03), (S.R * 0.82 + S.F * 0.57):GetNormalized() end
local function pelle()
    if not S.pelle then
        local pos, dir = pelleRepos()
        S.pelle = { pos = pos, dir = dir, incl = 0, charge = 0 }
    end
    return S.pelle
end
-- déplace la pelle (position, direction du bec, inclinaison du bec vers le bas en degrés, charge 0..1). Un nouveau
-- déplacement annule le précédent : chaque appel a son numéro.
local function pelleVers(pos, dir, incl, charge, duree, courbe, fin)
    local pl = pelle()
    S.pelleId = (S.pelleId or 0) + 1
    local id = S.pelleId
    local p0, d0, i0, c0, haut = pl.pos, pl.dir, pl.incl, pl.charge, S.U
    A.Jouer(duree, function(k)
        if not S or S.pelleId ~= id then return end
        pl.pos = A.Arc(p0, pos, haut, 0.8, k)
        pl.dir = LerpVector(k, d0, dir):GetNormalized()
        pl.incl = Lerp(k, i0, incl)
        pl.charge = Lerp(k, c0, charge)
    end, function()
        if S and S.pelleId == id and fin then fin() end
    end, 0, courbe)
end
local function pelleBec()          -- direction réelle du bec (inclinée) et position de son extrémité
    local pl = pelle()
    local r = math.rad(pl.incl)
    local d = (pl.dir * math.cos(r) - S.U * math.sin(r)):GetNormalized()
    return d, pl.pos + d * (0.85 * PE) + S.U * (0.12 * PE)
end
local function pelleRange()
    if not S then return end
    S.pelleVerse = nil
    local pos, dir = pelleRepos()
    pelleVers(pos, dir, 0, 0, 0.3, "lisse")
end
local function pelleVerser()       -- prend dans le tas, vient au-dessus du plateau, bec incliné
    local dir = (S.R * 0.75 + S.F * 0.66):GetNormalized()
    S.pelleVerse = nil
    pelleVers(lieu("tas", 0.3) - dir * (0.5 * PE), dir, 16, 1, 0.1, "sortie", function()
        pelleVers(plateau(cfg.Balance.Haut + 0.9) - dir * (0.8 * PE), dir, 34, 1, 0.14, "lisse", function()
            if S then S.pelleVerse = true end
        end)
    end)
end

---------------------------------------------------------------- sachet en cours : pose, et animation d'ensachage
-- centre, direction (du fond vers le zip), normale (dessus du sachet), échelles en longueur / largeur
local function poseSachet()
    local sc = S.p.sachet
    local demi = 1.4 * sc[1]
    local a = S.ens and S.ens.leve or 0
    local r = math.rad(cfg.Sachet.Inclinaison * a)
    local d = S.R * -math.cos(r) + S.U * math.sin(r)
    local n = S.U * math.cos(r) + S.R * math.sin(r)
    local fond = lieu("sachet", 0.02) - S.R * (cfg.Sachet.Approche * a) + S.R * demi      -- le fond du sachet reste sur la table
    return fond + d * demi, d, n, sc[1], sc[2]
end
local function ensacher()
    local e = { leve = 0, plein = 0 }
    S.ens = e
    S.rempli = 0
    local poids0 = S.poids
    son(cfg.Sons.Sachet, 0.5, 130)
    -- 1. le sachet se redresse, ouverture vers la balance
    A.Jouer(0.22, function(k) e.leve = k end, function()
        if not S or S.ens ~= e then return end
        -- 2. la dose quitte le plateau et tombe dans le sachet
        local c, d, n, ex = poseSachet()
        local bouche = c + d * (0.75 * ex) + n * 0.12
        for i = 1, 16 do
            lancerGrain(plateau(cfg.Balance.Haut + 0.1) + alea(0.25), bouche + alea(0.08), 1.5, 0.3, i * 0.03, math.Rand(0.8, 1.4), i % 4 == 0 and function()
                if S then son(cfg.Sons.Verser, 0.2, math.random(160, 200)) end
            end or nil)
        end
        A.Jouer(0.6, function(k)
            if not S or S.ens ~= e then return end
            e.plein = k
            S.poidsVu = poids0 * (1 - k)
        end, function()
            if not S or S.ens ~= e then return end
            -- 3. le sachet se recouche, plein
            A.Jouer(0.26, function(k) e.leve = 1 - k end, function()
                if not S or S.ens ~= e then return end
                S.rempli = 1
                son(cfg.Sons.Pose, 0.4, 130)
            end, 0.05, "lisse")
        end, 0.18, "lisse")
    end, 0, "sortie")
end

---------------------------------------------------------------- événements du serveur
local function coupAccepte()
    local p = S.p
    local n = S.coups
    local repereCoup = S.mondeCoup or lieu("brut", 0.6)
    for i = 1, 5 do
        lancerGrain(repereCoup + alea(0.25), lieu("tas", 0.2) + alea(0.45), 1.6, 0.34, 0.05 + i * 0.035, math.Rand(0.8, 1.5), function()
            if S then S.tas = S.tas + 1 end
        end)
    end
    S.brutSecousse = RealTime()
end

local function pochonFait(qualite)
    S.qualite, S.qualiteT = qualite, RealTime()
    local de, vers = lieu("sachet", 0.3), S.posFini(S.faits)
    S.vol = { pos = de, k = 0, e = 1.18 }
    S.ens = nil
    local vol, haut = S.vol, S.U
    A.Jouer(0.14, function(k) vol.e = 1.18 - 0.18 * k end, nil, 0, "sortie")       -- le sachet scellé « claque » en place
    A.Jouer(0.5, function(k) vol.pos = A.Arc(de, vers, haut, 3.2, k) vol.k = k end, function()
        if not S then return end
        S.vol = nil
        S.finisAffiches = S.faits
        son(cfg.Sons.Pose, 0.5, 120)
    end, 0.16, "lisse")
    S.rempli, S.scelle, S.scelleT = 0, 0, nil
    S.tas = 0
    if qualite == Q.RATE then surface.PlaySound(cfg.Sons.Rate) end
end

net.Receive("LPDealer.Seance", function()
    if not net.ReadBool() then return D.FermerAtelier() end
    local tbl = net.ReadEntity()
    local produit, restant, phase, coups = net.ReadUInt(3), net.ReadUInt(6), net.ReadUInt(2), net.ReadUInt(3)
    local poids, evt, qualite, faits = net.ReadUInt(16) / 100, net.ReadUInt(3), net.ReadUInt(2), net.ReadUInt(6)
    if not IsValid(tbl) then return end
    if not S or S.tbl ~= tbl then D.OuvrirAtelier(tbl) end
    if not S then return end
    local p = D.Produit(produit)
    if p and S.p ~= p then S.p = p D.ChargerModelesProduit() end
    local avant = S.phase
    S.restant, S.phase, S.coups, S.poids, S.faits = restant, phase, coups, poids, faits
    S.attente = nil
    if evt == 1 then
        S.tas, S.rempli, S.scelle, S.poidsVu, S.finisAffiches, S.ens, S.brutVu = 0, 0, 0, 0, faits, nil, nil
        S.message, S.messageT = "Colis ouvert : " .. (p and p.nom or "") .. " · " .. restant .. " pochons à faire", RealTime()
        son(cfg.Sons.Colis, 0.5)
    elseif evt == 2 then
        coupAccepte()
    elseif evt == 3 then
        surface.PlaySound(cfg.Sons.Stable)
        S.stableT = RealTime()
    elseif evt == 4 then
        S.message, S.messageT, S.messageC = "Trop versé : la dose a débordé, elle est perdue.", RealTime(), C.rouge
        surface.PlaySound(cfg.Sons.Rate)
        for i = 1, 16 do lancerGrain(plateau(cfg.Balance.Haut + 0.1), plateau(0) + alea(3.6), 1.2, 0.4, i * 0.015, math.Rand(0.8, 1.6)) end
        S.tas, S.poidsVu = 0, 0
        pelleRange()
    elseif evt == 5 then
        pochonFait(qualite)
    elseif evt == 6 then
        pochonFait(qualite)
        S.message, S.messageT, S.messageC = "Colis terminé : " .. faits .. " pochons rangés dans ton sac.", RealTime(), C.vert
    end
    -- passage à l'ensachage : le sachet se redresse, la dose y tombe, il se recouche
    if phase == PH.SCELLER and avant ~= PH.SCELLER then ensacher() end
    if phase ~= PH.SCELLER and S.ens and evt ~= 5 and evt ~= 6 then S.ens = nil end
end)

---------------------------------------------------------------- entrées (panneau transparent plein écran)
local function pres(ecran, x, y, rayon)
    return ecran and ecran.visible and (ecran.x - x) ^ 2 + (ecran.y - y) ^ 2 <= rayon * rayon
end

local function clic(bouton)
    if not S or S.attente then return end
    local x, y = input.GetCursorPos()
    local k = ScrH() / 1080
    if S.phase == PH.PREPARER and bouton == MOUSE_LEFT then
        if RealTime() - (S.dernierCoup or 0) < cfg.CoupMin + 0.05 then return end
        if not pres(S.ecran.coup, x, y, 70 * k) and not pres(S.ecran.brut, x, y, 110 * k) then return end
        S.dernierCoup = RealTime()
        geste(G.COUP)
        -- la lame part tout de suite (le morceau ne se détache que si le serveur accepte le coup)
        local repos, cible = lieu("lame", 0.05), S.mondeCoup or lieu("brut", 1.2)
        local l = { pos = repos, incl = 0 }          -- 0.1.1 : propre à ce geste (avant : S.lame partagé, effacé par le geste précédent → erreur)
        S.lame = l
        local haut = S.U
        A.Jouer(0.13, function(q) l.pos = A.Arc(repos, cible + haut * 1.6, haut, 1.2, q) l.incl = 70 * q end, function()
            A.Jouer(0.07, function(q) l.pos = cible + haut * (1.6 - 1.5 * q) end, function()
                A.Jouer(0.22, function(q) l.pos = A.Arc(cible + haut * 0.1, repos, haut, 1.4, q) l.incl = 70 * (1 - q) end, function()
                    if S and S.lame == l then S.lame = nil end
                end, 0.05, "lisse")
            end, 0, "entree")
        end, 0, "sortie")
    elseif S.phase == PH.PESER then
        if bouton == MOUSE_LEFT then
            if pres(S.ecran.sachet, x, y, 90 * k) then
                if S.poids > 0 and not S.verse then S.attente = RealTime() geste(G.ENSACHER) end
            elseif pres(S.ecran.balance, x, y, 150 * k) and not S.verse then
                S.verse = RealTime()
                geste(G.VERSE_DEBUT)
                pelleVerser()
            end
        elseif bouton == MOUSE_RIGHT and not S.verse and S.poids > 0 then
            geste(G.PINCEE)
            for i = 1, 2 do lancerGrain(plateau(cfg.Balance.Haut + 0.1) + alea(0.15), lieu("tas", 0.2) + alea(0.4), 1.4, 0.3, (i - 1) * 0.05, 1.1) end
        end
    elseif S.phase == PH.SCELLER and bouton == MOUSE_LEFT then
        if pres(S.ecran.sachet, x, y, 110 * k) and not S.scelleT and (S.rempli or 0) >= 0.99 then
            S.scelleT = RealTime()
            geste(G.SCELLE_DEBUT)
            S.sonScelle = CreateSound(S.tbl, cfg.Sons.Sceller)
            if S.sonScelle then S.sonScelle:PlayEx(0.35, 140) end
        end
    end
end

local function relache(bouton)
    if not S or bouton ~= MOUSE_LEFT then return end
    if S.verse then
        S.poidsVu = S.poids + D.TauxVerse(S.p) * math.min(cfg.VerseMax, RealTime() - S.verse)
        S.verse = nil
        S.attente = RealTime()
        geste(G.VERSE_FIN)
        pelleRange()
    end
    if S.scelleT then          -- relâché avant la fin : à refaire
        S.scelleT, S.scelle = nil, 0
        if S.sonScelle then S.sonScelle:Stop() S.sonScelle = nil end
        geste(G.SCELLE_FIN)
    end
end

---------------------------------------------------------------- image par image
local function penser()
    if not S then return end
    if not IsValid(S.tbl) then return D.FermerAtelier() end
    if S.attente and RealTime() - S.attente > 1.2 then S.attente = nil end     -- réponse du serveur perdue : on rend la main
    A.Pas()
    -- versement : filet de grains du tas vers le plateau, estimation locale du poids
    if S.verse then
        local t = RealTime()
        S.poidsVu = S.poids + D.TauxVerse(S.p) * math.min(cfg.VerseMax, t - S.verse)
        if S.pelleVerse and t >= (S.prochainGrain or 0) then
            S.prochainGrain = t + 0.04
            local _, bec = pelleBec()
            lancerGrain(bec + alea(0.06), plateau(cfg.Balance.Haut + 0.05) + alea(0.3), 0.15, 0.17, 0, math.Rand(0.7, 1.2))
            if t >= (S.prochainSon or 0) then S.prochainSon = t + 0.12 son(cfg.Sons.Verser, 0.25, math.random(150, 190)) end
        end
    elseif not S.attente and S.phase == PH.PESER then
        S.poidsVu = A.Suivre(S.poidsVu or 0, S.poids, 14)
    end
    -- scellage : la barre avance tant que le clic est maintenu, puis le serveur est prévenu
    if S.scelleT then
        S.scelle = math.min(1, (RealTime() - S.scelleT) / (cfg.ScelleMin + 0.12))
        if S.scelle >= 1 then
            S.scelleT = nil
            if S.sonScelle then S.sonScelle:Stop() S.sonScelle = nil end
            S.attente = RealTime()
            geste(G.SCELLE_FIN)
        end
    end
    for i = #S.grains, 1, -1 do if not S.grains[i].vivant then table.remove(S.grains, i) end end
end

local function vue(ply, origine, angles, fov)
    if not S or not IsValid(S.tbl) then return end
    repere()
    local k = math.Clamp((RealTime() - S.debut) / cfg.Vue.Transition, 0, 1)
    k = k * k * (3 - 2 * k)
    local pos = P(0, -cfg.Vue.Recul, cfg.Vue.Hauteur)
    local ang = (P(0, 0.4, 0) - pos):Angle()
    return { origin = LerpVector(k, origine, pos), angles = LerpAngle(k, angles, ang), fov = Lerp(k, fov, cfg.Vue.Fov), drawviewer = false }      -- 0.2.1 : notre personnage n'est pas dans l'image (ni son nom au-dessus de sa tête)
end

local function scene()
    if not S or not S.O or not IsValid(S.tbl) then return end
    local p, ang = S.p, S.angObjet
    if not p then return end
    local t = RealTime()
    dessiner(S.m.balance, lieu("balance"), ang)
    -- produit brut : diminue à chaque coup (voir poseBrut), tressaille quand on le coupe
    S.brutVu = A.Suivre(S.brutVu or resteBrut(), resteBrut(), 7)
    if S.brutVu > 0.004 then
        local sec = math.max(0, 1 - (t - (S.brutSecousse or 0)) / 0.18)
        local c, ex, ey, ez = poseBrut()
        dessiner(S.m.brut, c + S.R * (math.sin(t * 90) * 0.04 * sec), ang, ex, ey, ez * (1 - 0.06 * sec))
    end
    -- tas de produit préparé : grossit à chaque coup, fond quand on verse
    local attendu = p.coups * 5
    local partTas = math.Clamp(S.tas / attendu, 0, 1)
    local vu = S.poidsVu or 0
    if partTas > 0 then
        local reste = S.phase == PH.SCELLER and 0.45 or (1 - 0.55 * math.Clamp(vu / p.cible, 0, 1))
        local e = math.max(echDose(p) * 1.45, 0.78) * math.pow(partTas * reste, 1 / 3)
        local at = Angle(ang.p, ang.y, ang.r)
        at:RotateAroundAxis(S.U, 70)
        dessiner(S.m.vrac, lieu("tas", 0.01), at, e, e, e * 0.9)
    end
    -- dose sur le plateau : un vrai petit tas du produit, qui grossit avec le poids
    if vu > 0.005 then
        local e = echDose(p) * math.pow(math.min(vu / p.cible, 2.2), 1 / 3)
        dessiner(S.m.vrac, plateau(cfg.Balance.Haut), ang, e, e, e)
    end
    local em = echMiette(p)
    for _, g in ipairs(S.grains) do dessiner(S.m.miette, g.pos, g.ang, em * g.t) end
    -- lame
    if p.lame then
        local l = S.lame
        local la = Angle(ang.p, ang.y, ang.r)
        if l then la:RotateAroundAxis(S.R, l.incl) end
        dessiner(S.m.lame, l and l.pos or lieu("lame", 0.05), la)
    end
    -- pelle doseuse (et ce qu'elle porte)
    do
        local pl = pelle()
        local d, bec = pelleBec()
        local tremble = S.pelleVerse and S.U * (math.sin(t * 41) * 0.035) or vector_origin
        dessiner(S.m.pelle, pl.pos + tremble, d:AngleEx(S.U), PE)
        if pl.charge > 0.05 then
            local e = 0.3 * PE * pl.charge
            dessiner(S.m.vrac, pl.pos + tremble + d * (0.28 * PE) + S.U * (0.06 * PE), d:AngleEx(S.U), e, e, e * 0.8)
        end
    end
    -- pochons faits, rangés en lignes
    for i = 1, math.min(S.finisAffiches or 0, 30) do dessiner(S.m.pochon, S.posFini(i), ang) end
    if S.vol then
        local a2 = Angle(ang.p, ang.y, ang.r)
        a2:RotateAroundAxis(S.F, 360 * S.vol.k)
        dessiner(S.m.pochon, S.vol.pos, a2, S.vol.e)
    end
    -- sachet en cours : vide et plat, puis redressé pendant qu'on le remplit, puis plein. Translucide : dessiné en dernier,
    -- après son contenu.
    if S.phase ~= PH.ATTENTE and not S.vol then
        local c, d, n, ex, ey = poseSachet()
        local as = (cfg.Sachet.Retourne and -d or d):AngleEx(n)
        local plein = S.ens and S.ens.plein or 0
        if S.phase == PH.SCELLER and (S.rempli or 0) >= 0.99 then plein = 1 end
        if plein > 0.02 then
            local e = echDose(p) * math.pow(plein, 1 / 3)
            dessiner(S.m.vrac, c - d * (0.2 * ex) + n * 0.03, d:AngleEx(n), e, e, e * 0.8)
        end
        local presse = (S.scelle or 0) > 0 and (1 - 0.12 * math.sin((S.scelle or 0) * math.pi)) or 1
        dessiner(S.m.sachet, c, as, ex, ey, (0.1 + 0.9 * math.pow(plein, 0.6) * echDose(p) / 0.76) * presse)
        -- zip qui se ferme pendant le scellage
        local sc = S.scelle or 0
        if sc > 0 then
            local w = n:Cross(d)
            local z = c + d * (1.13 * ex) + n * 0.05
            local za, zb = z - w * (0.95 * ey), z + w * (0.95 * ey)
            render.SetMaterial(MAT_UNI)
            render.DrawBeam(za, LerpVector(sc, za, zb), 0.09, 0, 1, C.accent)
        end
    end
end

local function barre(x, y, w, h, part, couleur)
    surface.SetDrawColor(255, 255, 255, 26)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(couleur)
    surface.DrawRect(x, y, w * math.Clamp(part, 0, 1), h)
end

local function anneau(x, y, r, couleur, n)
    surface.SetDrawColor(couleur)
    local px, py
    for i = 0, n do
        local a = i / n * math.pi * 2
        local cx, cy = x + math.cos(a) * r, y + math.sin(a) * r
        if px then surface.DrawLine(px, py, cx, cy) end
        px, py = cx, cy
    end
end

local ETAPES = { "Préparer", "Peser", "Sceller" }
local function hud()
    if not S or not S.O or not S.p then return end
    local p, k, t = S.p, ScrH() / 1080, RealTime()
    local w, h = ScrW(), ScrH()
    -- positions à l'écran des objets cliquables (relues par les clics)
    S.ecran.brut = lieu("brut", 0.6):ToScreen()
    S.ecran.balance = lieu("balance", 0.9):ToScreen()
    S.ecran.plateau = plateau(0.9):ToScreen()
    S.ecran.sachet = lieu("sachet", 0.3):ToScreen()
    S.ecran.coup = nil

    -- bandeau du haut : produit, étapes, avancement du colis
    local bw, bh = 620 * k, 78 * k
    local bx, by = (w - bw) / 2, 26 * k
    draw.RoundedBox(8, bx, by, bw, bh, C.fond)
    draw.SimpleText(p.nom, "LPDealer.Titre", bx + 20 * k, by + 10 * k, C.texte)
    draw.SimpleText(S.faits .. " / " .. (S.faits + S.restant) .. " pochons", "LPDealer.Texte", bx + bw - 20 * k, by + 14 * k, C.doux, TEXT_ALIGN_RIGHT)
    for i, nom in ipairs(ETAPES) do
        local actif = S.phase == i
        local ex = bx + 20 * k + (i - 1) * 196 * k
        surface.SetDrawColor(actif and C.accent or C.trait)
        surface.DrawRect(ex, by + bh - 24 * k, 186 * k, 3)
        draw.SimpleText(i .. ". " .. nom, "LPDealer.Petit", ex, by + bh - 20 * k, actif and C.texte or C.doux)
    end

    -- consigne de l'étape
    local consigne
    if S.phase == PH.PREPARER then
        consigne = p.geste .. " : clique sur le repère (" .. S.coups .. " / " .. p.coups .. ")"
        local n = S.coups + 1
        local _, _, _, _, monde = poseBrut()
        S.mondeCoup = monde
        local e = monde:ToScreen()
        S.ecran.coup = e
        if e.visible then
            local r = (16 + math.sin(t * 6) * 3) * k
            anneau(e.x, e.y, r, C.accent, 28)
            anneau(e.x, e.y, r + 1, C.accent, 28)
            surface.SetDrawColor(C.accent)
            surface.DrawRect(e.x - 1, e.y - 1, 3, 3)
        end
    elseif S.phase == PH.PESER then
        consigne = "Maintiens le clic gauche sur la balance pour verser · clic droit : retirer une pincée · E : ensacher"
    elseif S.phase == PH.SCELLER then
        consigne = (S.rempli or 0) >= 0.99 and "Maintiens le clic sur le sachet pour fermer le zip" or "La dose tombe dans le sachet…"
    end
    if consigne then
        surface.SetFont("LPDealer.Texte")
        local tw, th = surface.GetTextSize(consigne)
        draw.RoundedBox(6, (w - tw) / 2 - 16, h - 120 * k, tw + 32, th + 16, C.fond)
        draw.SimpleText(consigne, "LPDealer.Texte", w / 2, h - 120 * k + 8, C.texte, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText("R · quitter la table", "LPDealer.Petit", w / 2, h - 66 * k, C.doux, TEXT_ALIGN_CENTER)

    -- afficheur de la balance : poids, cible, jauge avec les zones de qualité
    if S.phase == PH.PESER then
        local e = S.ecran.balance
        if e.visible then
            local vu = S.poidsVu or 0
            -- pendant le versement et juste après, l'afficheur tremble puis se stabilise (comme une vraie balance)
            local agite = (S.verse or S.attente) and 1 or math.max(0, 1 - (t - (S.stableT or 0)) / 0.35) * 0.5
            local montre = math.max(0, vu + math.sin(t * 47) * 0.012 * p.cible * agite)
            local ecart = math.abs(montre - p.cible) / p.cible
            local coul = ecart <= cfg.Parfait and C.vert or (ecart <= cfg.Correct and C.ambre or C.rouge)
            local pw, ph = 250 * k, 118 * k
            local px, py = e.x - pw / 2, e.y - 250 * k
            draw.RoundedBox(8, px, py, pw, ph, C.fond)
            draw.SimpleText(string.format("%.2f %s", montre, p.unite), "LPDealer.Poids", px + pw / 2, py + 8 * k, coul, TEXT_ALIGN_CENTER)
            draw.SimpleText(string.format("cible %.2f %s", p.cible, p.unite), "LPDealer.Petit", px + pw / 2, py + 58 * k, C.doux, TEXT_ALIGN_CENTER)
            -- jauge : 0 → 2 × la cible ; zones correct (ambre) et parfait (vert) autour de la cible
            local jx, jy, jw, jh = px + 18 * k, py + ph - 26 * k, pw - 36 * k, 8 * k
            surface.SetDrawColor(255, 255, 255, 26) surface.DrawRect(jx, jy, jw, jh)
            surface.SetDrawColor(C.ambre.r, C.ambre.g, C.ambre.b, 120)
            surface.DrawRect(jx + jw * (1 - cfg.Correct) / 2, jy, jw * cfg.Correct, jh)
            surface.SetDrawColor(C.vert.r, C.vert.g, C.vert.b, 200)
            surface.DrawRect(jx + jw * (1 - cfg.Parfait) / 2, jy, jw * cfg.Parfait, jh)
            surface.SetDrawColor(C.texte)
            surface.DrawRect(jx + jw * math.Clamp(montre / (p.cible * 2), 0, 1) - 1, jy - 4 * k, 3, jh + 8 * k)
        end
    end

    -- scellage : barre au-dessus du sachet
    if S.phase == PH.SCELLER and (S.rempli or 0) >= 0.99 then
        local e = S.ecran.sachet
        if e.visible then barre(e.x - 70 * k, e.y - 70 * k, 140 * k, 6 * k, S.scelle or 0, C.accent) end
    end

    -- qualité du dernier pochon : étiquette qui monte et s'efface
    if S.qualite and t - S.qualiteT < 1.4 then
        local q = (t - S.qualiteT) / 1.4
        local txt = S.qualite == Q.PARFAIT and "Parfait" or (S.qualite == Q.CORRECT and "Correct" or "Mal dosé")
        local coul = S.qualite == Q.PARFAIT and C.vert or (S.qualite == Q.CORRECT and C.ambre or C.rouge)
        local e = S.ecran.sachet
        if e.visible then
            draw.SimpleText(txt, "LPDealer.Titre", e.x, e.y - (90 + 50 * q) * k, Color(coul.r, coul.g, coul.b, 255 * (1 - q * q)), TEXT_ALIGN_CENTER)
        end
    end

    -- message passager (colis ouvert, débordement, colis terminé)
    if S.message and t - S.messageT < 2.6 then
        local a = math.Clamp((2.6 - (t - S.messageT)) / 0.4, 0, 1)
        surface.SetFont("LPDealer.Texte")
        local tw, th = surface.GetTextSize(S.message)
        draw.RoundedBox(6, (w - tw) / 2 - 16, by + bh + 14 * k, tw + 32, th + 14, Color(11, 20, 40, 225 * a))
        local mc = S.messageC or C.texte
        draw.SimpleText(S.message, "LPDealer.Texte", w / 2, by + bh + 21 * k, Color(mc.r, mc.g, mc.b, 255 * a), TEXT_ALIGN_CENTER)
    elseif S.message then
        S.message, S.messageC = nil, nil
    end
end

---------------------------------------------------------------- ouverture / fermeture
function D.ChargerModelesProduit()
    if not S or not S.p then return end
    for _, n in ipairs({ "brut", "pochon", "vrac", "miette" }) do if IsValid(S.m[n]) then S.m[n]:Remove() end end
    S.m.brut = modele(S.p.brut)
    S.m.pochon = modele(S.p.pochon)
    S.m.vrac = modele(S.p.vrac)
    S.m.miette = modele(S.p.miette)
end

function D.OuvrirAtelier(tbl)
    if S then D.FermerAtelier() end
    S = { tbl = tbl, debut = RealTime(), posJoueur = LocalPlayer():GetPos(), grains = {}, ecran = {}, m = {},
          phase = PH.ATTENTE, coups = 0, poids = 0, poidsVu = 0, restant = 0, faits = 0, tas = 0, rempli = 0, scelle = 0, finisAffiches = 0 }
    D.Atelier = S
    S.m.balance = modele(cfg.Modeles.Balance)
    S.m.lame = modele(cfg.Modeles.Lame)
    S.m.sachet = modele(cfg.Modeles.Sachet)
    S.m.pelle = modele(cfg.Modeles.Pelle)
    S.posFini = function(i)        -- lignes de 5, trois lignes, puis on empile
        local col, lig = (i - 1) % 5, math.floor((i - 1) / 5)
        local pas = S.p and S.p.sachet or { 1, 1 }
        return lieu("finis", 0.02 + math.floor((i - 1) / 15) * 0.45) + S.R * (col * (0.5 + 0.75 * pas[1])) + S.F * (-(lig % 3) * (0.35 + 0.6 * pas[2]))
    end
    A.Vider()
    hook.Add("Think", "LPDealer.Atelier", penser)
    hook.Add("CalcView", "LPDealer.Atelier", vue)
    -- 0.1.2 : on ne saute que le passage du ciel en 3D. Sur une carte à ciel simple (2D), le jeu annonce « ciel » à
    -- chaque appel : avec l'ancien test, la scène n'était jamais dessinée (table vide en jeu).
    hook.Add("PostDrawOpaqueRenderables", "LPDealer.Atelier", function(profondeur, ciel, ciel3d)
        if ciel3d or profondeur then return end
        S.dessins = (S.dessins or 0) + 1
        scene()
    end)
    hook.Add("HUDPaint", "LPDealer.Atelier", hud)
    -- 0.2.0 : notre propre personnage n'est pas dessiné pendant la séance (son bras entrait dans le cadre, vu en jeu).
    -- Retour volontaire : bloquer le dessin de ce joueur-là seulement.
    hook.Add("PrePlayerDraw", "LPDealer.Atelier", function(ply) if ply == LocalPlayer() then return true end end)
    -- 0.2.1 : la vue n'est plus « à la troisième personne » ; l'arme et les mains de la vue ne doivent pas apparaître. Retours volontaires.
    hook.Add("PreDrawViewModel", "LPDealer.Atelier", function() return true end)
    hook.Add("PreDrawPlayerHands", "LPDealer.Atelier", function() return true end)

    local pan = vgui.Create("DPanel")
    S.panneau = pan
    pan:SetPos(0, 0)
    pan:SetSize(ScrW(), ScrH())
    pan:SetCursor("hand")
    pan.Paint = function() end
    pan.OnMousePressed = function(_, b) clic(b) end
    pan.OnMouseReleased = function(_, b) relache(b) end
    pan.OnKeyCodePressed = function(_, touche)
        if not S then return end
        if touche == KEY_R or touche == KEY_ESCAPE then
            geste(G.QUITTER)
        elseif touche == KEY_E and S.phase == PH.PESER and S.poids > 0 and not S.verse and not S.attente then
            S.attente = RealTime()
            geste(G.ENSACHER)
        end
    end
    pan:MakePopup()
    pan:SetKeyboardInputEnabled(true)
end

function D.FermerAtelier()
    if not S then return end
    if S.sonScelle then S.sonScelle:Stop() end
    for _, m in pairs(S.m) do if IsValid(m) then m:Remove() end end
    if IsValid(S.panneau) then S.panneau:Remove() end
    hook.Remove("Think", "LPDealer.Atelier")
    hook.Remove("CalcView", "LPDealer.Atelier")
    hook.Remove("PostDrawOpaqueRenderables", "LPDealer.Atelier")
    hook.Remove("HUDPaint", "LPDealer.Atelier")
    hook.Remove("PrePlayerDraw", "LPDealer.Atelier")
    hook.Remove("PreDrawViewModel", "LPDealer.Atelier")
    hook.Remove("PreDrawPlayerHands", "LPDealer.Atelier")
    A.Vider()
    S = nil
    D.Atelier = nil
end

-- diagnostic (console du joueur, pendant une séance) : état des modèles et du rendu
concommand.Add("lp_dealer_diag_cl", function()
    if not S then return print("[lp_dealer] aucune séance ouverte") end
    print(string.format("[lp_dealer %s] phase %d · restant %d · opacité du rendu %.2f · animations %d · scène dessinée %d fois", D.Version, S.phase, S.restant, render.GetBlend(), A.Nombre(), S.dessins or 0))
    for nom, m in pairs(S.m) do
        local mi, ma = Vector(), Vector()
        if IsValid(m) then mi, ma = m:GetRenderBounds() end
        print(string.format("  %-8s valide %s · %s · taille %s", nom, tostring(IsValid(m)), IsValid(m) and m:GetModel() or "-", tostring(ma - mi)))
    end
    if S.O then print("  plateau " .. tostring(S.O) .. " · balance à l'écran " .. tostring(S.ecran.balance and S.ecran.balance.x) .. ", " .. tostring(S.ecran.balance and S.ecran.balance.y)) end
end)

