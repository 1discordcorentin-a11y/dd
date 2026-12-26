-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_caisses.lua
--[[
    LBDH - Intendance : ecrans « Caisses » (02/10 : la vitrine, une caisse a la fois, fiche, rail des 5
    caisses ; la roulette et le resultat s'y jouent), « La caisse » (page qui defile : scene, toutes les
    pieces avec leur chance, ouverte par « Voir le contenu ») et « Contenu ». Direction E.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj
local Nombre, Pct = LBDH_Caisses.Nombre, LBDH_Caisses.Pct
local ETAT = LBDH_Caisses.Etat

local function Caisse() return LBDH_Caisses.CaisseChoisie() end

-- Progression dans une caisse : possedes, total.
local function Progression(caisse)
    local tot, eu = 0, 0
    for _, o in ipairs(LBDH_Caisses.Contenu(caisse)) do
        if not o.repetable then
            tot = tot + 1
            if LBDH_Caisses.JePossede(o.id) then eu = eu + 1 end
        end
    end
    return eu, tot
end
LBDH_Caisses.Progression = Progression

-- Objet le plus precieux de la caisse (la « piece phare »).
local function PiecePhare(caisse)
    local meilleur
    for _, o in ipairs(LBDH_Caisses.Contenu(caisse)) do
        if o.type == "skin" and (not meilleur or LBDH_Caisses.RangRarete[o.rarete] > LBDH_Caisses.RangRarete[meilleur.rarete]
            or (o.rarete == meilleur.rarete and (o.titre or "") .. o.nom < (meilleur.titre or "") .. meilleur.nom)) then
            meilleur = o
        end
    end
    return meilleur
end
LBDH_Caisses.PiecePhare = PiecePhare

local function NomComplet(o)
    if o.titre and o.titre ~= "" and o.titre ~= "Extra" and o.titre ~= "Lot" then return o.titre .. " · " .. o.nom end
    return o.nom
end
LBDH_Caisses.NomComplet = NomComplet

-- Ouverture rapide (02/10 soir, ebauches CAISSES-RETOUCHES-EBAUCHES.html, son choix « B, tu mets juste l'éclair ») :
-- un carre comme les quantites, a cote d'OUVRIR, eteint ou allume (laiton) ; plus d'interrupteur ni de texte, le
-- libelle passe dans l'infobulle. L'eclair (concave) : ST.PolyAAConcave, en coordonnees ECRAN, decoupe a la zone
-- visible (defil : la page qui defile, s'il y en a une).
local ECLAIR = { { x = 13.5, y = 2 }, { x = 4.5, y = 13.6 }, { x = 10.6, y = 13.6 }, { x = 9.8, y = 22 }, { x = 19.5, y = 9.8 }, { x = 13.2, y = 9.8 } }
local ECLAIR_TRIS = { { 1, 2, 3 }, { 1, 3, 6 }, { 3, 4, 5 }, { 3, 5, 6 } }
local function BulleRapide() return ETAT.rapide and "Ouverture rapide : activée (la roulette s'arrête tout de suite)" or "Ouverture rapide : désactivée" end
local function BoutonRapide(parent, accent, defil)
    local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
        local on = ETAT.rapide == true
        if s.bulle ~= on then s.bulle = on s:SetTooltip(BulleRapide()) end   -- (aussi change par les reglages)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local eo = ST.Lisser(s, "onE", on and 1 or 0, 12)
        if ST.V3() then
            ST.BoiteFilet(0, 0, w, h, ST.Melange(ST.Melange(P.s2, P.s3, e), ST.Melange(P.s2, accent, 0.22), eo),
                ST.Melange(ST.Melange(P.ligne, P.ligne2, e), accent, eo), M(6))
            -- (sans la police Phosphor chez le joueur : l'eclair dessine, plus bas)
            if ST.Icone("lightning", w / 2, h / 2 + (s.Depressed and 1 or 0), math.floor(math.min(w, h) * 0.46),
                ST.Melange(ST.Melange(P.texte2, P.texte, e), accent, eo), on) then return end
        else
            ST.Rect(0, 0, w, h, on and ST.A(accent, 60) or ST.Melange(P.i8, P.i16, e))
            if on then ST.Contour(0, 0, w, h, accent) end
        end
        local ox, oy = s:LocalToScreen(0, 0)
        local clip = { ox, oy, ox + w, oy + h }
        if IsValid(defil) then
            local v = LBDH_Caisses.Clip(defil)
            clip = { math.max(clip[1], v[1]), math.max(clip[2], v[2]), math.min(clip[3], v[3]), math.min(clip[4], v[4]) }
            if clip[3] <= clip[1] or clip[4] <= clip[2] then return end
        end
        local d = math.floor(math.min(w, h) * 0.5)
        local k = d / 24
        local x0, y0 = (w - d) / 2, (h - d) / 2 + (s.Depressed and 1 or 0)
        local pts = {}
        for i, p in ipairs(ECLAIR) do pts[i] = { x = x0 + p.x * k, y = y0 + p.y * k } end
        local col = ST.Melange(ST.Melange(P.dim, P.texte2, e), P.accent2 or accent, eo)
        ST.PolyAAConcave(pts, ECLAIR_TRIS, ox, oy, col, clip)
    end, function()
        ETAT.rapide = not ETAT.rapide
        cookie.Set("lbdh_caisses_rapide", ETAT.rapide and "1" or "0")
    end, true)
    b.rapide = true
    return b
end

-- Raretes que la caisse donne, dans l'ordre : { rarete, part 0..1 }.
local function Repartition(c)
    local out, total = {}, 0
    for _, r in ipairs(C.Raretes) do total = total + (c.chances[r.id] or 0) end
    for _, r in ipairs(C.Raretes) do
        local v = c.chances[r.id] or 0
        if v > 0 then out[#out + 1] = { r, v / total } end
    end
    return out
end

-- Largeur de la rangee de chances d'une caisse.
local function LargeurChances(c)
    local fp, fn = Titre(24, 600), Police(11, 500)
    local total = 0
    for i, l in ipairs(Repartition(c)) do
        total = total + math.max(ST.Largeur("00,0 %", fp), ST.LargeurEtiquette(l[1].nom, fn, M(2.4))) + M(15) + (i > 1 and M(34) or 0)
    end
    return total
end

-- Rangee de chances : lisere de rarete a gauche, pourcentage Oswald, nom en petit.
-- Centree sur cx ; e : 0..1 (les pourcentages montent). Renvoie la largeur.
local function RangeeChances(c, cx, y, e, a, aGauche)
    local liste = Repartition(c)
    local fp, fn = Titre(24, 600), Police(11, 500)
    local larg, total = {}, 0
    for i, l in ipairs(liste) do
        larg[i] = math.max(ST.Largeur("00,0 %", fp), ST.LargeurEtiquette(l[1].nom, fn, M(2.4))) + M(15)
        total = total + larg[i] + (i > 1 and M(34) or 0)
    end
    local x = aGauche and cx or (cx - total / 2)
    for i, l in ipairs(liste) do
        local ai = a * ST.Ease(e * 1.6 - (i - 1) * 0.15)
        if ST.V3() then ST.Pilule(x, y, M(3), M(46), ST.A(ST.CouleurRarete(l[1].id), 255 * ai))
        else ST.Rect(x, y, M(3), M(46), ST.A(ST.CouleurRarete(l[1].id), 255 * ai)) end
        ST.Texte(Pct(l[2] * ST.Ease(e)), fp, x + M(15), y - M(4), ST.A(P.texte, 255 * ai))
        ST.Etiquette(l[1].nom, fn, x + M(15), y + M(31), ST.A(P.dim, 255 * ai), M(2.4))
        x = x + larg[i] + M(34)
    end
    return total
end

--------------------------------------------------------------------------------
--                                OUVERTURE                                    --
--------------------------------------------------------------------------------
-- (02/10, sa demande : plus de volatilite affichee nulle part ; le calcul reste dans sh_catalogue.lua)
-- Ouvre tout de suite (x1) : on passe sur la page de la caisse, la bande part.
local function PeutOuvrir(c)
    if c.bientot then ST.Son("erreur", 0.5) return false end
    local manque = c.prix - (LBDH_Caisses.Moi.points or 0)
    if manque > 0 then
        ST.Son("erreur", 0.5)
        LBDH_Caisses.Toast("Il te manque " .. Nombre(manque) .. " pts pour ouvrir cette caisse.", false)
        return false
    end
    return true
end

-- dejaOuverte : l'ouverture du couvercle vient d'etre jouee, la page ne la rejoue pas.
local function OuvrirDepuisVitrine(c, dejaOuverte)
    if not PeutOuvrir(c) then return end
    ETAT.ouvertureJouee = dejaOuverte or nil
    ETAT.caisse = c.id
    ETAT.resultat = nil
    ETAT.multiple = 1
    LBDH_Caisses.Aller("caisse")
    LBDH_Caisses.LancerOuverture()
end

local function VoirCaisse(c, ecran)
    ETAT.caisse = c.id
    LBDH_Caisses.Aller(ecran or "caisse")
end

--------------------------------------------------------------------------------
--                              PAGE D'UNE CAISSE                              --
--------------------------------------------------------------------------------
-- Bloc du milieu, entre deux filets laiton : le resultat d'une ouverture (grande
-- piece, titre, Garder / Vendre / Mettre en vente), sinon la presentation de la caisse.
local function BlocMilieu(scene, c)
    local pan = vgui.Create("DPanel", scene)
    pan:SetTall(M(246))
    local r = ETAT.resultat
    if r and r.caisse == c.id and #r.objets > 0 then
        local n = #r.objets
        local objets = r.objets
        local meilleur = objets[1].o
        for _, t in ipairs(objets) do
            if LBDH_Caisses.RangRarete[t.o.rarete] > LBDH_Caisses.RangRarete[meilleur.rarete] then meilleur = t.o end
        end
        local col = ST.CouleurRarete(meilleur.rarete)
        local vendables, total = {}, 0
        for _, t in ipairs(objets) do
            if LBDH_Caisses.Vendable(t.o) then
                vendables[#vendables + 1] = t.o.id
                total = total + LBDH_Caisses.ValeurObjet(t.o)
            end
        end
        local LB = M(260)
        pan.Paint = function(s, w, h)
            -- le bloc glisse depuis la gauche, le laiton s'allume
            local a = ST.Ease((CurTime() - (r.t or 0)) / 0.45)
            if ST.V3() then
                -- v3 (07/11, vérif v3) : carte opaque à coins ronds qui apparaît (le contenu glisse depuis la gauche) ;
                -- plus de dégradé ni de filets dorés. Le filet prend un peu de la couleur de la pièce.
                ST.BoiteFilet(0, 0, w, h, ST.A(P.s1, 255 * a), ST.A(ST.Melange(P.ligne, col, 0.35), 255 * a), M(10))
            else
                ST.DegradeH(0, 0, w * 0.6, h, ST.V(P.accent, 0.16 * a))
                ST.Rect(0, 0, w * a, 1, P.a60)
                ST.Rect(w * (1 - a), h - 1, w * a, 1, P.a60)
            end
            local ox, oy = s:LocalToScreen(0, 0)
            local clip = { ox, oy, ox + w, oy + h }
            local dx = -M(40) * (1 - a)
            if n == 1 then
                local o = meilleur
                local vw = M(370)
                ST.Lueur(M(50) + vw / 2 + dx, h / 2, vw * 1.5, h * 1.5, col, 70 * a, clip)
                LBDH_Caisses.DessinerVisuelAnime(o, ox + M(50) + dx, oy + M(16), vw, h - M(32), clip, a, M(50) + dx, M(16), CurTime())
                local x = M(50) + vw + M(50) + dx
                local maxW = w - x - LB - M(90)
                local chance = LBDH_Caisses.ChanceRarete(c, o.rarete)
                ST.Sur(ST.Rarete(o.rarete).nom .. " · " .. Pct(chance) .. " de chance", x, M(44), ST.A(col, 255 * a))
                local arme, nom = LBDH_Caisses.ArmeEtNom(o)
                local ft = Titre(48, 600)
                if arme then
                    ST.Etiquette(ST.Tronquer(Maj(arme), ft, maxW), ft, x, M(66), ST.A(P.texte, 255 * a), M(1.9))
                    ST.Etiquette(ST.Tronquer(Maj(nom), ft, maxW * 0.92), ft, x, M(66) + M(52), ST.A(P.texte, 255 * a), M(1.9))
                else
                    ST.Etiquette(ST.Tronquer(Maj(nom), ft, maxW * 0.92), ft, x, M(90), ST.A(P.texte, 255 * a), M(1.9))
                end
                local ligne
                if o.type == "skin" then
                    ligne = "S'équipe dans le menu de l'arme (C → Personnalise) · se revend au marché"
                elseif o.lot == "medaille" then
                    ligne = "Réclame-le, puis tape !mamedaille pour choisir ta médaille : elle s'affichera une fois validée."
                elseif o.lot == "niveaux" then
                    ligne = "+" .. (o.valeur or 1) .. " niveau" .. ((o.valeur or 1) > 1 and "x" or "") .. " · à réclamer ici, ou plus tard dans ton Paquetage."
                elseif o.lot == "biere" then
                    -- 18/12 : biere de la Valise, une bouteille par reclamation
                    ligne = "Réclame-la ici ou dans ton Paquetage : elle arrive en main, et se perd si tu changes de poste."
                elseif o.extra == "cigarettes" then
                    ligne = "Dans ton paquetage : un paquet neuf et un briquet à chaque déploiement."
                elseif o.arme then
                    ligne = "Dans ton paquetage : tu la reçois à chaque déploiement."
                elseif o.type == "extra" then
                    ligne = "Ajouté à ta collection : tu le retrouves dans tes extras."
                else
                    ligne = objets[1].repli and "Tu possèdes déjà tout ce que cette rareté donne : ce lot t'attend à la place, à réclamer."
                        or "À réclamer ici, ou plus tard dans ton Paquetage."
                end
                ST.Texte(ST.Tronquer(ligne, Police(17, 400), maxW), Police(17, 400), x, M(184), ST.A(P.texte2, 255 * a))
            else
                -- une carte par piece, en cascade
                local gap = M(14)
                local dispo = w - M(30) - LB - M(60)
                local cw = math.min(M(230), math.floor((dispo - gap * (n - 1)) / n))
                local x = M(30)
                for i, t in ipairs(objets) do
                    local ai = ST.Ease((CurTime() - (r.t or 0) - 0.09 * (i - 1)) / 0.35)
                    ST.CarteObjet(t.o, x, M(16) + M(14) * (1 - ai), cw, h - M(32), ox, oy, { alpha = ai, clip = clip, gagne = t.o == meilleur and LBDH_Caisses.RangRarete[meilleur.rarete] >= 4 })
                    x = x + cw + gap
                end
            end
        end
        -- boutons empiles a droite : [reclamer,] garder, vendre, mettre en vente
        local liste = {}
        -- lots (argent, niveaux, medaille) : ils attendent d'etre reclames (01/10) ; « Plus tard » les laisse au Paquetage
        local lots, vus = {}, {}
        for _, t in ipairs(objets) do
            if t.o.type == "lot" and not vus[t.o.id] then lots[#lots + 1], vus[t.o.id] = t.o.id, true end
        end
        if #lots > 0 then
            liste[#liste + 1] = LBDH_Caisses.BoutonTexte(pan, "Réclamer", "plein", 16, function()
                LBDH_Caisses.Reclamer(lots)
                LBDH_Caisses.FermerGain()
            end)
        end
        liste[#liste + 1] = LBDH_Caisses.BoutonTexte(pan, #lots > 0 and "Plus tard" or (n == 1 and "Garder" or "Tout garder"), #lots > 0 and "gris" or "plein", 16,
            function() LBDH_Caisses.FermerGain() end)
        -- (plus de « Vendre » depuis le 25/09 : la vente instantanee est coupee, C.VenteInstantanee)
        if #vendables > 0 and C.VenteInstantanee then
            liste[#liste + 1] = LBDH_Caisses.BoutonTexte(pan, (n == 1 and "Vendre" or "Tout vendre") .. " · " .. Nombre(total) .. " pts", "gris", 16, function()
                LBDH_Caisses.ConfirmerVente(vendables)
            end)
        end
        if n == 1 and #vendables == 1 and LBDH_Caisses.DialogueVente then
            liste[#liste + 1] = LBDH_Caisses.BoutonTexte(pan, "Mettre en vente", "gris", 16, function() LBDH_Caisses.DialogueVente(meilleur) end)
        end
        pan.PerformLayout = function(s, w, h)
            local bh = M(50)
            local y = math.floor((h - (#liste * bh + (#liste - 1) * M(10))) / 2)
            for _, b in ipairs(liste) do
                b:SetSize(LB, bh)
                b:SetPos(w - M(50) - LB, y)
                y = y + bh + M(10)
            end
        end
        -- les boutons arrivent apres le bloc
        pan.Think = function(s)
            local a = ST.Ease((CurTime() - (r.t or 0) - 0.2) / 0.35)
            for _, b in ipairs(liste) do b:SetAlpha(255 * a) end
        end
    else
        pan.t0 = LBDH_Caisses.DebutCascade()
        local phare = PiecePhare(c)
        pan.Paint = function(s, w, h)
            local e = ST.Ease((CurTime() - s.t0) / 0.6)
            if ST.V3() then
                ST.BoiteFilet(0, 0, w, h, P.s1, P.ligne, M(10))   -- v3 : la présentation dans une carte opaque
            else
                ST.Rect(0, 0, w, 1, P.a30)
                ST.Rect(0, h - 1, w, 1, P.a30)
                ST.DegradeH(0, 0, w * 0.5, h, ST.V(P.accent, 0.07))
            end
            local ox, oy = s:LocalToScreen(0, 0)
            local clip = { ox, oy, ox + w, oy + h }
            -- la caisse, a gauche
            local vw = M(300)
            ST.Lueur(M(40) + vw / 2, h * 0.62, vw * 1.5, h * 1.2, c.prestige and ST.OR or P.accent, c.prestige and 75 or 40, clip)
            if c.prestige then ST.Rayons(M(40) + vw / 2, h * 0.50, M(360), e, CurTime()) end
            -- meme ouverture que la vitrine : la caisse tremble (ouv = nil), puis le couvercle bascule
            local ouv, sx, sy, sl = LBDH_Caisses.ProgresOuverture(c)
            if c.prestige then
                if not ouv then ST.EclatsSur(s, ox + M(40), oy + M(10), vw, h - M(20), 5) end
                -- la gerbe doree quand le couvercle decolle (pas si la vitrine vient deja de la jouer)
                local o = LBDH_Caisses.Ouverture
                if ouv and ouv > 0.12 and o and not o.deja and not o.gerbe then
                    o.gerbe = true
                    ST.GerbePrestige(ox + M(40) + vw / 2, oy + h * 0.42)
                end
            end
            LBDH_Caisses.DessinerCaisse(c, ox + M(40) + M(sx or 0), oy + M(10) + M(sy or 0), vw, h - M(20), clip,
                math.sin(CurTime() * 0.35) * 10 + (sl or 0), 1.05, c.bientot and 0.5 or 1, ouv)
            if ouv then
                local eo = ST.Ease(ouv)
                ST.Lueur(M(40) + vw / 2, h * 0.42, vw * (0.6 + 1.0 * eo), h * (0.5 + 0.8 * eo), P.accent2, 140 * eo, clip)
            end
            local x = M(40) + vw + M(44)
            local droite = math.max(M(430), LargeurChances(c))
            local maxW = w - x - droite - M(60)
            ST.Sur(c.etiquette or "", x, M(40), c.prestige and ST.OR2 or P.accent)
            ST.Etiquette(ST.Tronquer(Maj(c.nom), Titre(44, 600), maxW * 0.9), Titre(44, 600), x, M(62), c.prestige and ST.OR2 or P.texte, M(1.8))
            local y = M(124)
            for ligne in string.gmatch(ST.Couper(c.desc or "", Police(17, 400), maxW), "[^\n]+") do
                ST.Texte(ligne, Police(17, 400), x, y, P.texte2)
                y = y + M(23)
            end
            if phare then
                ST.Texte("Pièce phare : " .. NomComplet(phare), Police(15, 400), x, h - M(52), P.dim)
            end
            -- a droite : les chances, puis ma progression (la jauge se remplit)
            local rx = w - M(50) - droite
            if not c.bientot then
                RangeeChances(c, rx, M(40), (CurTime() - s.t0) / 0.7, 1, true)
                local eu, tot = Progression(c)
                ST.Sur("Tu possèdes", rx, M(122), P.dim)
                ST.Texte(eu .. " / " .. tot, Titre(30, 600), rx, M(140), P.texte)
                ST.Texte(Pct(tot > 0 and eu / tot or 0) .. " de la caisse", Police(15, 400), rx + droite, M(156), P.dim, TEXT_ALIGN_RIGHT)
                if ST.V3() then
                    ST.Pilule(rx, M(190), droite, M(4), P.s3)
                    if tot > 0 and eu > 0 then ST.Pilule(rx, M(190), math.max(M(4), droite * eu / tot * e), M(4), P.accent) end
                else
                    ST.Rect(rx, M(190), droite, M(3), P.i10)
                    if tot > 0 and eu > 0 then ST.Rect(rx, M(190), math.max(M(3), droite * eu / tot * e), M(3), P.accent) end
                end
            end
        end
    end
    return pan
end

-- Page d'une caisse (28/09, d'apres ses captures d'un site de caisses) : une page qui defile. En haut la fleche
-- de retour seule (plus de rangee de boutons vers les autres caisses : elle debordait sur la fleche), le nom
-- centre, la scene (la caisse en grand dans un cadre a pans coupes, reperes au centre : la roulette part la),
-- le prix et OUVRIR, puis les derniers gains et toutes les pieces de la caisse avec leur chance.
-- `scene` reste le cadre fixe que la roulette recouvre ; scene.PositionBande lui dit ou est la scene.


-- Grille des pieces, dans la page qui defile : rangees visibles d'abord, puis un lot par image (meme
-- methode que LBDH_Caisses.Grille, mais sans son propre defilement). Tri par rarete, la plus haute d'abord.
local function GrilleContenu(parent, defil, c)
    local chances = LBDH_Caisses.ChancesObjets(c)
    local liste = {}
    for _, o in ipairs(LBDH_Caisses.Contenu(c)) do liste[#liste + 1] = o end
    table.sort(liste, function(a, b)
        local ra, rb = LBDH_Caisses.RangRarete[a.rarete] or 0, LBDH_Caisses.RangRarete[b.rarete] or 0
        if ra ~= rb then return ra > rb end
        return ((a.titre or "") .. a.nom) < ((b.titre or "") .. b.nom)
    end)
    local g = vgui.Create("DPanel", parent)
    g:Dock(TOP)
    g:DockMargin(ST.MARGE, 0, ST.MARGE, 0)
    g:SetTall(M(240))
    g.Paint = function() end
    local cartes, i = {}, 0
    local function Carte(o)
        local carte = LBDH_Caisses.Bouton(g, nil, function()
            if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "contenu") end
        end)
        local possede = not o.repetable and LBDH_Caisses.JePossede(o.id)
        carte.t0, carte.rang = LBDH_Caisses.DebutCascade(), math.min(#cartes, 21)
        -- carte compacte (29/09, « les cartes des skins sont trop grosses », capture d'un site) : filet de
        -- rarete en haut, « Chance » en petit, l'arme au milieu, l'arme et le skin en bas a gauche
        local col = ST.CouleurRarete(o.rarete)
        local chance = chances[o.id] and Pct(chances[o.id]) or "—"
        local arme, nom = LBDH_Caisses.ArmeEtNom(o)
        carte.Paint = function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local vue = LBDH_Caisses.Clip(defil)
            if oy + h < vue[2] or oy > vue[4] then return end   -- hors de la page visible
            local ap = ST.Entree(s, 0.36, 0.03)
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 12)
            local a = possede and 0.45 or 1
            if ST.V3() then
                -- v3 : carte opaque à coins ronds, trait de rareté en pilule en haut
                ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s1, P.s2, e), ST.Melange(P.ligne, P.ligne2, e), M(8))
                ST.Pilule(M(8), M(4), w - M(16), M(3), ST.A(col, 255 * a))
            else
                ST.Rect(0, 0, w, h, ST.A(P.noir, 150 + 40 * e))
                ST.Rect(0, 0, w, M(3), ST.A(col, 255 * a))
                ST.DegradeBas(0, M(3), w, h * 0.5, ST.V(col, (0.06 + 0.06 * e) * a))
            end
            local fp = Police(12, 500)
            ST.Texte("Chance : ", fp, M(10), M(10), ST.A(P.dim, 255 * a))
            ST.Texte(chance, Police(12, 700), M(10) + ST.Largeur("Chance : ", fp), M(10), ST.A(P.texte, 255 * a))
            if possede then
                ST.Texte("possédée", fp, w - M(10), M(10), P.accent, TEXT_ALIGN_RIGHT)
            end
            local vx, vy, vw, vh = M(14), M(28), w - M(28), h - M(28) - M(44)
            ST.Lueur(w / 2, vy + vh * 0.55, w * 0.8, vh * 1.1, col, (18 + 22 * e) * a, { math.max(vue[1], ox), math.max(vue[2], oy), math.min(vue[3], ox + w), math.min(vue[4], oy + h) })
            LBDH_Caisses.DessinerVisuel(o, ox + vx, oy + vy, vw, vh, { math.max(vue[1], ox), math.max(vue[2], oy), math.min(vue[3], ox + w), math.min(vue[4], oy + h) }, ap * a, vx, vy)
            ST.Texte(ST.Tronquer(arme or "", Police(12, 400), w - M(20)), Police(12, 400), M(10), h - M(38), ST.A(P.dim, 255 * a))
            ST.Texte(ST.Tronquer(arme and nom or nom, Titre(15, 600), w - M(20)), Titre(15, 600), M(10), h - M(22), ST.A(P.texte, 255 * a))
        end
        cartes[#cartes + 1] = carte
        return carte
    end
    local function Placer(w)
        local cols = w >= M(1500) and 8 or (w >= M(1150) and 7 or 6)
        local gap = M(10)
        local cw = math.floor((w - gap * (cols - 1)) / cols)
        local ch = M(150)
        for k, carte in ipairs(cartes) do
            local col, lig = (k - 1) % cols, math.floor((k - 1) / cols)
            carte:SetPos(col * (cw + gap), lig * (ch + gap))
            carte:SetSize(cw, ch)
        end
        local lignes = math.ceil(#liste / cols)   -- la hauteur finale d'emblee : la barre ne saute pas
        return math.max(ch, lignes * ch + (lignes - 1) * gap)
    end
    g.PerformLayout = function(s, w, h)
        local besoin = Placer(w)
        if h ~= besoin then
            s:SetTall(besoin)
            if IsValid(defil) then defil:InvalidateLayout() end   -- la page reprend sa hauteur
        end
    end
    -- premier lot : trois rangees ; ensuite un lot par image (LOT_BUDGET s)
    local function Lot(premier)
        local debut = SysTime()
        while i < #liste do
            i = i + 1
            Carte(liste[i])
            if premier then
                if i >= 32 then break end
            elseif SysTime() - debut > 0.004 then
                break
            end
        end
        Placer(g:GetWide())
    end
    Lot(true)
    if i < #liste then
        g.Think = function(s)
            Lot(false)
            if i >= #liste then s.Think = nil end
        end
    end
    return g, #liste
end

-- Titre de section centre, entre deux points laiton (« • DERNIERS GAINS • »).
local function TitreCentre(parent, texte, sous)
    local t = vgui.Create("DPanel", parent)
    t:Dock(TOP)
    t:DockMargin(0, M(34), 0, M(14))
    t:SetTall(sous and M(58) or M(38))
    t.Paint = function(s, w, h)
        local ft = Titre(28, 700)
        local tw = ST.LargeurEtiquette(texte, ft, M(1.2))
        ST.Etiquette(texte, ft, w / 2, M(18), P.texte, M(1.2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- (v3 : plus les deux carrés dorés de part et d'autre, décor de la v2)
        if not ST.V3() then
            for _, sx in ipairs({ -1, 1 }) do
                ST.Rect(w / 2 + sx * (tw / 2 + M(22)) - M(3), M(18) - M(3), M(6), M(6), P.accent)
            end
        end
        if sous then
            ST.Etiquette(Maj(sous), Titre(13, 500), w / 2, M(46), P.dim, M(1.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    return t
end

-- Quantite choisie (1, 2, 3, 5) : elle multiplie le prix du bouton (29/09, sa demande).
local function Quantite()
    local n = ETAT.quantite or 1
    for _, x in ipairs(C.Multiples) do if x == n then return n end end
    return 1
end

-- Braises qui montent dans la scene (calculees sur l'heure, sans particules : elles restent dans le cadre et
-- suivent la page quand elle defile).
local function Braises(w, h, a, col)
    local t = RealTime()
    draw.NoTexture()
    for i = 1, 26 do
        local g = (i * 0.6180339) % 1
        local v = 0.05 + ((i * 0.37) % 1) * 0.07          -- vitesse de montee (hauteurs par seconde)
        local f = (t * v + g) % 1                          -- 0 en bas, 1 en haut
        local x = (g * 0.93 + 0.035) * w + math.sin(t * (0.6 + g) + i) * M(18)
        local y = h * (1 - f)
        local k = math.sin(f * math.pi) * a
        local r = M(1.5 + ((i * 0.53) % 1) * 2.2)
        surface.SetDrawColor(col.r, col.g, col.b, 200 * k)
        surface.DrawRect(x - r / 2, y - r / 2, r, r)
    end
end

-- La scene (29/09, d'apres sa capture) : un grand cadre sombre ou montent des braises, la caisse au centre
-- (elle tremble et s'ouvre a l'ouverture) avec la quantite choisie en pastille, et en bas la barre d'achat :
-- quantites, OUVRIR au prix x quantite, ouverture rapide. A gauche ce que je possede.
-- compacte : seulement la barre d'achat (sous la bande arretee, pour relancer).
local function Scene(parent, c, defil, compacte)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:DockMargin(ST.MARGE, 0, ST.MARGE, 0)
    p:SetTall(compacte and M(96) or (M(ST.Design.bandeH or 360) + M(18) * 2))
    p.t0 = LBDH_Caisses.DebutCascade()
    local eu, tot = Progression(c)
    local dore = c.prestige
    local accent = dore and ST.OR or P.accent
    local lueur = dore and ST.OR or (c.lueur or P.accent)
    local function Occupe() return LBDH_Caisses.RouletteEnCours or LBDH_Caisses.OuvertureEnAttente() end
    p.Paint = function(s, w, h)
        if compacte then return end
        local e = ST.Ease((CurTime() - s.t0) / 0.6)
        local ox, oy = s:LocalToScreen(0, 0)
        local clip = { ox, oy, ox + w, oy + h }
        -- fond : voile sombre, halo de la caisse, vignette, braises, filet
        if ST.V3() then
            -- v3 : cadre opaque à coins ronds (fond de page, filet Line, un peu d'or pour une caisse de prestige) ;
            -- plus de vignette carrée sur les côtés
            ST.BoiteFilet(0, 0, w, h, P.fond, dore and ST.Melange(P.ligne, ST.OR, 0.4 * e) or P.ligne, M(10))
            ST.Lueur(w / 2, h * 0.42, w * 0.9, h * 1.5, lueur, (dore and 70 or 50) * e, clip)
            Braises(w, h, e, dore and ST.OR2 or P.accent2)
        else
            ST.Rect(0, 0, w, h, ST.A(P.noir, 150))
            ST.Lueur(w / 2, h * 0.42, w * 0.9, h * 1.5, lueur, (dore and 70 or 50) * e, clip)
            ST.DegradeH(0, 0, w * 0.25, h, P.fond, 200)
            ST.DegradeH(w * 0.75, 0, w * 0.25, h, P.fond, 200, true)
            Braises(w, h, e, dore and ST.OR2 or P.accent2)
            ST.Contour(0, 0, w, h, ST.A(accent, 60 * e))
        end
        -- la caisse : cadre de vue haut, taille reglee par le cadrage (jamais coupee)
        local cx = w / 2
        local vw, vh = math.min(M(520), w * 0.34), h - M(110)
        local vy = M(14)
        if dore then ST.Rayons(cx, vy + vh * 0.5, M(300), e, CurTime()) end
        local ouv, sx, sy, sl = LBDH_Caisses.ProgresOuverture(c)
        if dore and not ouv then ST.EclatsSur(s, ox + cx - vw * 0.25, oy + vy + vh * 0.2, vw * 0.5, vh * 0.6, 4) end
        if dore then
            local o = LBDH_Caisses.Ouverture
            if ouv and ouv > 0.12 and o and not o.deja and not o.gerbe then
                o.gerbe = true
                ST.GerbePrestige(ox + cx, oy + vy + vh * 0.45)
            end
        end
        LBDH_Caisses.DessinerCaisse(c, ox + cx - vw / 2 + M(sx or 0), oy + vy + M(sy or 0), vw, vh, clip,
            math.sin(CurTime() * 0.35) * 10 + (sl or 0), 1.25, c.bientot and 0.5 or 1, ouv)
        if ouv then
            local eo = ST.Ease(ouv)
            ST.Lueur(cx, vy + vh * 0.45, vw * (0.4 + 0.8 * eo), vh * (0.5 + 0.8 * eo), P.accent2, 140 * eo, clip)
        end
        -- a gauche : ma progression
        local gx = M(40)
        local my = (h - M(96)) / 2
        if not c.bientot then
            ST.Sur("Tu possèdes", gx, my - M(40), P.dim)
            ST.Texte(eu .. " / " .. tot, Titre(30, 600), gx, my - M(22), P.texte)
            local jw = M(180)
            if ST.V3() then
                ST.Pilule(gx, my + M(22), jw, M(4), P.s3)
                if tot > 0 and eu > 0 then ST.Pilule(gx, my + M(22), math.max(M(4), jw * eu / tot * e), M(4), accent) end
            else
                ST.Rect(gx, my + M(22), jw, M(3), P.i10)
                if tot > 0 and eu > 0 then ST.Rect(gx, my + M(22), math.max(M(3), jw * eu / tot * e), M(3), accent) end
            end
            ST.Texte(Pct(tot > 0 and eu / tot or 0) .. " de la caisse", Police(14, 400), gx, my + M(32), P.dim)
        end
    end

    -- barre d'achat, en bas au centre de la scene
    -- (v3, 07/11 vérif v3 : comme la vitrine, carte à coins ronds, quantités dans un sélecteur segmenté s.seg,
    -- bouton « Ouvrir · 250 pts » / « Relancer · 250 pts » ; c'est la barre qu'on voit après chaque ouverture)
    local barre = vgui.Create("DPanel", p)
    barre.Paint = function(s, w, h)
        if ST.V3() then
            ST.BoiteFilet(0, 0, w, h, P.s1, P.ligne, M(10))
            if s.seg then ST.BoiteFilet(s.seg[1], s.seg[2], s.seg[3], s.seg[4], P.s2, P.ligne, M(6)) end
            return
        end
        ST.Rect(0, 0, w, h, ST.A(P.fond, 235))
        ST.Contour(0, 0, w, h, P.i10)
    end
    local function Ouvrir()
        if c.bientot then ST.Son("erreur", 0.5) return end
        if Occupe() then return end
        local n = Quantite()
        -- caisses offertes (02/10) : assez pour la serie, aucun point
        local manque = LBDH_Caisses.Offertes(c.id) >= n and 0 or (c.prix * n - (LBDH_Caisses.Moi.points or 0))
        if manque > 0 then
            ST.Son("erreur", 0.5)
            LBDH_Caisses.Toast("Il te manque " .. Nombre(manque) .. " pts.", false)
            return
        end
        -- la scene doit etre a l'ecran : la roulette part la
        if IsValid(defil) then defil:GetVBar():SetScroll(0) end
        ETAT.multiple = n
        LBDH_Caisses.LancerOuverture()
    end
    local quantites = {}
    for _, n in ipairs(C.Multiples) do
        local b = LBDH_Caisses.Bouton(barre, function(s, w, h)
            local on = Quantite() == n
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            if ST.V3() then
                if on or e > 0.01 then ST.Boite(0, 0, w, h, on and P.s3 or ST.Melange(P.s2, P.s3, e * 0.6), M(2)) end   -- (rayon concentrique au cadre : 6 - 4)
                ST.Texte("×" .. n, Police(16, 700), w / 2, h / 2, on and P.texte or P.texte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end
            ST.Rect(0, 0, w, h, on and ST.A(accent, 60) or ST.Melange(P.i8, P.i16, e))
            if on then ST.Contour(0, 0, w, h, accent) end
            ST.Texte(n, Titre(17, 600), w / 2, h / 2, on and P.texte or P.texte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end, function()
            ETAT.quantite = n
        end)
        b.quantite = n
        quantites[#quantites + 1] = b
    end
    local relance = ETAT.resultat and ETAT.resultat.caisse == c.id
    local ouvrir = LBDH_Caisses.Bouton(barre, function(s, w, h)
        local n = Quantite()
        local offerte = LBDH_Caisses.Offertes(c.id) >= n
        local peut = not c.bientot and (offerte or (LBDH_Caisses.Moi.points or 0) >= c.prix * n) and not Occupe()
        if ST.V3() then
            local t = c.bientot and "Bientôt" or ((relance and "Relancer" or "Ouvrir") .. " · "
                .. (offerte and ("offerte" .. (n > 1 and "s" or "")) or (Nombre(c.prix * n) .. " pts")))
            ST.Bouton(s, w, h, t, dore and "or" or "plein", 18, peut)
            return
        end
        local t = c.bientot and "BIENTÔT" or ((relance and "RELANCER" or "OUVRIR") .. " — " .. (offerte and ("OFFERTE" .. (n > 1 and "S" or "")) or (Nombre(c.prix * n) .. " PTS")))
        local e = ST.Lisser(s, "survolE", (peut and s:IsHovered()) and 1 or 0, 14)
        local f = peut and ST.Melange(accent, dore and ST.OR2 or P.accent2, e) or ST.A(accent, 90)
        ST.Rect(0, 0, w, h, f)
        ST.Etiquette(t, Titre(17, 700), w / 2, h / 2 + ((s.Depressed and peut) and 1 or 0), peut and P.accentFg or ST.A(P.accentFg, 160), M(1.6), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end, function() Ouvrir() end, true)
    ouvrir.ouvrir = true
    local rapide = BoutonRapide(barre, accent, defil)
    p.PerformLayout = function(s, w, h)
        local pad, q, gap = M(12), M(44), M(8)
        local ow = M(270)
        local x = pad
        if ST.V3() then
            -- sélecteur segmenté (comme la vitrine) : boutons de 40 px collés dans un cadre rentré de 4 px
            local qb, pi = M(40), M(4)
            ow = math.max(ow, ST.LargeurBouton("Relancer · 0 000 pts", 18) + M(10))
            local segW = #quantites * (qb + M(2)) - M(2) + pi * 2
            local bw = pad + segW + gap + ow + gap + q + pad
            local bh = q + pad * 2
            barre:SetSize(bw, bh)
            barre:SetPos(math.floor((w - bw) / 2), h - bh - M(14))
            for _, b in ipairs(quantites) do
                b:SetPos(x + pi, pad + pi)
                b:SetSize(qb, q - pi * 2)
                x = x + qb + M(2)
            end
            barre.seg = { pad, pad, segW, q }
            x = pad + segW + gap
        else
            local bw = pad + #quantites * (q + gap) + ow + gap + q + pad
            local bh = q + pad * 2
            barre:SetSize(bw, bh)
            barre:SetPos(math.floor((w - bw) / 2), h - bh - M(14))
            for _, b in ipairs(quantites) do
                b:SetSize(q, q)
                b:SetPos(x, pad)
                x = x + q + gap
            end
        end
        ouvrir:SetSize(ow, q)
        ouvrir:SetPos(x, pad)
        x = x + ow + gap
        rapide:SetSize(q, q)
        rapide:SetPos(x, pad)
    end
    return p
end

LBDH_Caisses.Ecrans.caisse = function(corps, fr)
    local c = Caisse()
    if ETAT.resultat and ETAT.resultat.caisse ~= c.id then ETAT.resultat = nil end
    local r = ETAT.resultat
    local avecResultat = r and r.caisse == c.id and #r.objets > 0

    -- la scene (cadre fixe) : la roulette la recouvre ; la page defile dedans
    local scene = vgui.Create("DPanel", corps)
    scene:Dock(FILL)
    scene.Paint = function() end
    fr.scene = scene
    scene.caisse = c

    local defil = ST.Defilement(scene)
    defil:Dock(FILL)

    -- fleche de retour, seule a gauche
    local haut = vgui.Create("DPanel", defil)
    haut:Dock(TOP)
    haut:DockMargin(ST.MARGE, M(14), ST.MARGE, 0)
    haut:SetTall(M(36))
    haut.Paint = function() end
    local f = Titre(14, 500)
    local retour = LBDH_Caisses.Bouton(haut, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local col = ST.Melange(P.dim, P.accent, e)
        LBDH_Caisses.FlecheRetour(M(4) - M(3) * e, math.floor(h / 2), col)   -- (cl_menu : icone en v3)
        ST.Etiquette("Caisses", f, M(28), h / 2, col, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.Aller("caisses") end, true)
    retour:Dock(LEFT)
    retour:SetWide(M(28) + ST.LargeurEtiquette("Caisses", f, M(3.6)) + M(14))

    -- nom centre et etiquette
    local titre = vgui.Create("DPanel", defil)
    titre:Dock(TOP)
    titre:SetTall(M(74) + M(70))
    local eu, tot = Progression(c)
    titre.t0 = LBDH_Caisses.DebutCascade()
    titre.Paint = function(s, w, h)
        local ft = Titre(40, 700)
        ST.Etiquette(Maj(c.nom), ft, w / 2, M(22), c.prestige and ST.OR2 or P.texte, M(2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local sous = Maj((c.etiquette or "") .. "  ·  " .. tot .. " pièces")
        ST.Etiquette(sous, Titre(14, 500), w / 2, M(56), c.prestige and ST.OR or P.accent, M(2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- chances de chaque rarete (29/09 : « y'a plus d'afficher la proba d'avoir les raretes »)
        if not c.bientot then RangeeChances(c, w / 2, M(80), (CurTime() - (s.t0 or 0)) / 0.7, 1) end
    end

    -- la scene : la caisse, ou apres une ouverture x1 la bande arretee sur le gagnant
    local zone
    if avecResultat and r.cartes then
        zone = LBDH_Caisses.BandeStatique(defil, c)
        zone:Dock(TOP)
    else
        zone = Scene(defil, c, defil)
    end
    if avecResultat and r.cartes then
        zone:DockMargin(0, M(10), 0, 0)                  -- la bande va d'un bord a l'autre
    else
        zone:DockMargin(ST.MARGE, M(10), ST.MARGE, 0)
    end
    -- la roulette x1 se pose exactement sur la scene (coordonnees de `scene`)
    scene.PositionBande = function(s)
        if not IsValid(zone) then return nil end
        local _, y = s:ScreenToLocal(zone:LocalToScreen(0, 0))
        return y
    end

    -- resultat : le bloc Garder / Mettre en vente, puis la barre d'achat seule pour relancer (x1 : la bande
    -- arretee n'a pas de barre ; en serie, la scene l'a deja)
    if avecResultat then
        local milieu = BlocMilieu(defil, c)
        milieu:Dock(TOP)
        milieu:DockMargin(ST.MARGE, M(16), ST.MARGE, 0)
        if r.cartes then
            local sc = Scene(defil, c, defil, true)
            sc:DockMargin(ST.MARGE, M(10), ST.MARGE, 0)
        end
    end

    if not c.bientot then
        local titreContenu = TitreCentre(defil, "Pièces dans cette caisse","les chances affichées sont les tiennes : ce que tu possèdes déjà ne sort plus")
        GrilleContenu(defil, defil, c)
        -- « Voir le contenu » (accueil) : on arrive sur les pieces
        if ETAT.allerContenu then
            ETAT.allerContenu = nil
            defil.cree = FrameNumber()
            defil.Think = function(s)
                if FrameNumber() > s.cree + 2 then
                    s:GetVBar():SetScroll(titreContenu:GetY() - M(10))
                    s.Think = nil
                end
            end
        end
    end
    local pied = vgui.Create("DPanel", defil)
    pied:Dock(TOP)
    pied:SetTall(M(50))
    pied.Paint = function() end
end

--------------------------------------------------------------------------------
--                           CONTENU D'UNE CAISSE                              --
--------------------------------------------------------------------------------
LBDH_Caisses.Ecrans.contenu = function(corps, fr)
    -- (28/09) les pieces sont sur la page de la caisse : on y descend
    ETAT.allerContenu = true
    ETAT.ecran = "caisse"
    do return LBDH_Caisses.Ecrans.caisse(corps, fr) end
    local c = Caisse()
    local Rafraichir = LBDH_Caisses.Rafraichir
    local contenu = LBDH_Caisses.Contenu(c)
    local chances = LBDH_Caisses.ChancesObjets(c)
    local eu, tot = Progression(c)

    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.CarteValeur(col, c.nom, eu .. " / " .. tot, "pièces possédées · " .. Nombre(c.prix) .. " pts l'ouverture", "accent", tot > 0 and eu / tot or 0)
    LBDH_Caisses.Section(col, "Rareté")
    local choix = { { nil, "Toutes", nil, #contenu } }
    for _, l in ipairs(Repartition(c)) do
        choix[#choix + 1] = { l[1].id, l[1].nom, ST.CouleurRarete(l[1].id), Pct(l[2]) }
    end
    LBDH_Caisses.ListeFiltre(col, choix, function() return ETAT.rareteContenu end, function(v) ETAT.rareteContenu = v Rafraichir() end)
    local ouvrir = LBDH_Caisses.BoutonTexte(col, "Ouvrir — " .. Nombre(c.prix) .. " pts", "plein", 16, function() OuvrirDepuisVitrine(c) end)
    ouvrir:Dock(BOTTOM)
    LBDH_Caisses.Aide(col, "La chance affichée est la tienne : une pièce que tu possèdes déjà sort du tirage, les autres montent d'autant.", BOTTOM)

    local fil = LBDH_Caisses.FilAriane(zone, c.nom, "contenu")
    fil:DockMargin(0, 0, 0, M(2))
    fil:Ajouter(LBDH_Caisses.BoutonTexte(nil, "Page de la caisse", "texte", 14, function() LBDH_Caisses.Aller("caisse") end))
    local tete = LBDH_Caisses.Tete(zone, "Contenu", #contenu .. " pièces")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(250), "Chercher une arme, un skin…", function() Rafraichir() end, "rechercheCaisse"))

    local liste = {}
    for _, o in ipairs(contenu) do
        if (ETAT.rareteContenu == nil or o.rarete == ETAT.rareteContenu) and LBDH_Caisses.Correspond(o, ETAT.rechercheCaisse) then liste[#liste + 1] = o end
    end
    LBDH_Caisses.TrierObjets(liste, "rarete")
    if #liste == 0 then
        LBDH_Caisses.MessageVide(zone, "Aucune pièce ne correspond à ces filtres.")
        return
    end
    LBDH_Caisses.Grille(zone, liste, true, function(o, defil)
        -- un clic ouvre la piece en grand (visionneuse), comme dans la collection
        local carte = LBDH_Caisses.Bouton(nil, nil, function()
            if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "contenu") end
        end)
        local possede = not o.repetable and LBDH_Caisses.JePossede(o.id)
        carte.Paint = function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local ap = ST.Entree(s, 0.36, 0.03)
            ST.CarteObjet(o, 0, (1 - ap) * M(14), w, h, ox, oy, { possede = possede or nil, alpha = ap * (possede and 0.45 or 1),
                chance = chances[o.id] and Pct(chances[o.id]) or "—",
                survolE = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 12), clip = LBDH_Caisses.Clip(defil) })
        end
        return carte
    end)
end

--------------------------------------------------------------------------------
--                    ACCUEIL : LA VITRINE (02/10, ebauche B)                  --
--------------------------------------------------------------------------------
-- Son choix du 02/10 (CAISSES-ACCUEIL-5-EBAUCHES.html, « B · La vitrine »), avec la gamme a 5 caisses :
-- plus de page qui defile ni de rayons. Une caisse a la fois en grand a gauche, sa fiche a droite (chances
-- de chaque rarete et « 1 sur N », pieces phares, quantite, OUVRIR, contenu) ; en bas le fil EN DIRECT et un
-- rail d'une tuile par caisse. L'accueil et la page de la caisse ne font plus qu'un : la roulette part ici
-- (`scene`, comme sur la page), le resultat (bande arretee, Reclamer / Garder, relance) s'affiche ici.
-- « Voir le contenu » mene a la page de la caisse, qui liste toutes ses pieces.

local function CaissesOuvertes()
    local l = {}
    for _, c in ipairs(C.Caisses) do if not c.bientot then l[#l + 1] = c end end
    return #l > 0 and l or C.Caisses
end

-- Caisse montree : la derniere choisie si elle s'ouvre encore, sinon la premiere ouverte.
local function CaisseVitrine()
    local c = LBDH_Caisses.CaisseInfo(ETAT.caisse or "")
    if c and not c.bientot then return c end
    return CaissesOuvertes()[1]
end

local function Occupe() return LBDH_Caisses.RouletteEnCours or LBDH_Caisses.OuvertureEnAttente() end

-- « 1 sur 25 » pour une part 0..1.
local function UnSur(part)
    if part <= 0 then return "" end
    return "1 sur " .. Nombre(math.max(1, math.Round(1 / part)))
end
LBDH_Caisses.UnSur = UnSur

-- Pieces phares : les plus rares de la caisse, une par arme ou par char, la plus haute rarete d'abord.
local function PiecesPhares(c, n)
    local liste = {}
    for _, o in ipairs(LBDH_Caisses.Contenu(c)) do liste[#liste + 1] = o end
    table.sort(liste, function(a, b)
        local ra, rb = LBDH_Caisses.RangRarete[a.rarete] or 0, LBDH_Caisses.RangRarete[b.rarete] or 0
        if ra ~= rb then return ra > rb end
        return ((a.titre or "") .. a.nom) < ((b.titre or "") .. b.nom)
    end)
    local out, vus = {}, {}
    for _, o in ipairs(liste) do
        local cle = o.famille or o.vehicule or o.id
        if not vus[cle] then
            vus[cle] = true
            out[#out + 1] = o
            if #out >= n then break end
        end
    end
    return out
end
LBDH_Caisses.PiecesPhares = PiecesPhares

-- Rail du bas : une tuile par caisse (petite caisse en 3D, nom, prix) ; la caisse montree est soulevee et
-- doree ou laiton. Un clic la montre (pas pendant une ouverture).
local function Rail(parent, courante)
    local rail = vgui.Create("DPanel", parent)
    rail:Dock(BOTTOM)
    rail:DockMargin(ST.MARGE, 0, ST.MARGE, M(26))
    rail:SetTall(M(118))
    rail.Paint = function() end
    local tuiles = {}
    for i, c in ipairs(CaissesOuvertes()) do
        local sel = c.id == courante.id
        local dore = c.prestige
        local accent = dore and ST.OR or P.accent
        local b = LBDH_Caisses.Bouton(rail, function(s, w, h)
            local e = ST.Lisser(s, "survolE", (sel or s:IsHovered()) and 1 or 0, 12)
            local ox, oy = s:LocalToScreen(0, 0)
            local y0 = sel and 0 or M(10)
            local hh = h - y0
            -- sur le depot anime (02/10), un fond sombre sous la tuile : le voile clair ne suffit plus
            if ST.V3() then
                -- tuile v3 : carte opaque à coins ronds, la caisse montrée en Surface3 bordée d'or
                if sel then ST.BoiteFilet(0, y0, w, hh, P.s3, accent, M(8))
                else ST.BoiteFilet(0, y0, w, hh, ST.Melange(P.s1, P.s2, e), ST.Melange(P.ligne, P.ligne2, e), M(8)) end
            elseif LBDH_Caisses.Decor and LBDH_Caisses.Decor.Actif("caisses") then ST.Rect(0, y0, w, hh, ST.A(P.panneau, ST.Ombre(0.66))) end
            if ST.V3() then
            elseif sel then
                ST.DegradeBas(0, y0, w, hh, ST.V(accent, 0.16))
                ST.Contour(0, y0, w, hh, accent)
            else
                ST.Rect(0, y0, w, hh, ST.Melange(P.i4, P.i8, e))
                ST.Contour(0, y0, w, hh, ST.Melange(P.i8, ST.A(accent, 150), e))
            end
            local clip = { ox, oy, ox + w, oy + h }
            local vw = math.min(M(140), math.floor(w * 0.4))
            ST.Lueur(M(12) + vw / 2, y0 + hh * 0.6, vw * 1.3, hh * 1.1, dore and ST.OR or (c.lueur or P.accent), (sel and 70 or 25) + 25 * e, clip)
            LBDH_Caisses.DessinerCaisse(c, ox + M(12), oy + y0 + M(6), vw, hh - M(12), clip, math.sin(CurTime() * 0.35 + i) * 6 + 10 * e, 1.1, 1)
            local tx = M(12) + vw + M(14)
            local maxW = w - tx - M(12)
            local fn, fp = Titre(17, 600), Police(15, 400)
            if ST.V3() then fn, fp = Police(16, 700), Police(14, 500) end
            local lignes = {}
            for l in string.gmatch(ST.Couper(Maj(c.nom), fn, maxW), "[^\n]+") do
                if #lignes < 2 then lignes[#lignes + 1] = l end
            end
            local lh = M(22)
            local y = y0 + hh / 2 - (#lignes * lh + M(22)) / 2
            for _, l in ipairs(lignes) do
                ST.Texte(l, fn, tx, y + lh / 2, sel and (dore and ST.OR2 or P.texte) or ST.Melange(P.texte2, P.texte, e), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                y = y + lh
            end
            local off = LBDH_Caisses.Offertes(c.id)
            local prixT = off > 0 and (off .. " offerte" .. (off > 1 and "s" or "")) or (Nombre(c.prix) .. " pts")
            ST.Texte(prixT, off > 0 and Police(15, 600) or fp, tx, y + M(12), (sel or off > 0) and accent or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end, function()
            if Occupe() then return end
            -- 11/11 : la tuile de la caisse montrée ramène du résultat à la vitrine
            if sel then
                if ETAT.resultat then LBDH_Caisses.FermerGain() end
                return
            end
            ETAT.caisse = c.id
            ETAT.resultat = nil
            LBDH_Caisses.Rafraichir()
        end, true)
        b.caisse = c
        tuiles[#tuiles + 1] = b
    end
    rail.PerformLayout = function(s, w, h)
        local gap = M(18)
        local tw = math.floor((w - gap * (#tuiles - 1)) / math.max(1, #tuiles))
        for i, b in ipairs(tuiles) do
            b:SetPos((i - 1) * (tw + gap), 0)
            b:SetSize(tw, h)
        end
    end
    rail.tuiles = tuiles
    return rail
end

-- Fil EN DIRECT sur une ligne, au-dessus du rail : les derniers gains du serveur, tant qu'ils tiennent.
local function LigneDirect(parent)
    local p = vgui.Create("DPanel", parent)
    p:Dock(BOTTOM)
    p:DockMargin(ST.MARGE, 0, ST.MARGE, M(12))
    p:SetTall(M(30))
    p:SetMouseInputEnabled(false)
    if ST.V3() then p:SetTall(M(40)) end
    p.Paint = function(s, w, h)
        local cy = h / 2
        if ST.V3() then
            -- v3 : les entrées qui tiennent, posées dans une pastille sombre (lisible sur le décor)
            local fn, fo, fl = Police(14, 700), Police(14, 500), Police(14, 700)
            local fil = LBDH_Caisses.Fil or {}
            local x = M(18) + M(16) + ST.Largeur("En direct", fl) + M(22)
            local items = {}
            for _, g in ipairs(fil) do
                local nom, objet = g.nom or "", NomComplet(g.o)
                local lw = M(15) + ST.Largeur(nom, fn) + M(6) + ST.Largeur(objet, fo)
                if x + lw + M(18) > w then
                    -- le premier gain ne tient pas en entier (écran étroit, nom long) : on tronque le nom de la pièce
                    -- plutôt que de laisser la pastille vide
                    local reste = w - M(18) - x - M(15) - ST.Largeur(nom, fn) - M(6)
                    if #items > 0 or reste < M(60) then break end
                    objet = ST.Tronquer(objet, fo, reste)
                    lw = M(15) + ST.Largeur(nom, fn) + M(6) + ST.Largeur(objet, fo)
                    items[1] = { g, nom, objet, x }
                    x = x + lw + M(24)
                    break
                end
                items[#items + 1] = { g, nom, objet, x }
                x = x + lw + M(24)
            end
            local vide = #fil == 0
            if vide then x = x + ST.Largeur("Les gains du serveur s'affichent ici.", fo) + M(24) end
            ST.PiluleFilet(0, 0, math.min(w, x - M(24) + M(18)), h, P.s1, P.ligne)
            ST.Point(M(22), cy, M(8), P.rouge)
            ST.Texte("En direct", fl, M(34), cy, P.rouge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local x0 = M(34) + ST.Largeur("En direct", fl) + M(22)
            if vide then
                ST.Texte("Les gains du serveur s'affichent ici.", fo, x0, cy, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                return
            end
            for _, it in ipairs(items) do
                local g, nom, objet, ix = it[1], it[2], it[3], it[4]
                ST.Point(ix + M(4), cy, M(8), ST.CouleurRarete(g.o.rarete))
                ix = ix + M(15)
                ST.Texte(nom, fn, ix, cy, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(objet, fo, ix + ST.Largeur(nom, fn) + M(6), cy, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            return
        end
        ST.Rect(0, cy - M(3), M(6), M(6), P.rouge)
        local x = M(16) + ST.Sur("En direct", M(16), cy, P.rouge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + M(26)
        local fn, fo = Police(15, 600), Police(15, 400)
        local fil = LBDH_Caisses.Fil or {}
        if #fil == 0 then
            ST.Texte("Les gains du serveur s'affichent ici.", fo, x, cy, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            return
        end
        for _, g in ipairs(fil) do
            local nom, objet = g.nom or "", NomComplet(g.o)
            local lw = M(17) + ST.Largeur(nom, fn) + M(6) + ST.Largeur(objet, fo)
            if x + lw > w then break end
            ST.Rect(x, cy - M(4), M(8), M(8), ST.CouleurRarete(g.o.rarete))
            x = x + M(17)
            ST.Texte(nom, fn, x, cy, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + ST.Largeur(nom, fn) + M(6)
            ST.Texte(objet, fo, x, cy, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + ST.Largeur(objet, fo) + M(30)
        end
    end
    return p
end

-- La vitrine d'une caisse (pas de resultat a montrer) : la caisse en grand a gauche, sa fiche a droite.
local function Vitrine(parent, c)
    local main = vgui.Create("DPanel", parent)
    main:Dock(FILL)
    main.Paint = function() end
    main.t0 = LBDH_Caisses.DebutCascade()
    local dore = c.prestige
    local accent = dore and ST.OR or P.accent
    local lueur = dore and ST.OR or (c.lueur or P.accent)

    -- a gauche : la caisse (elle tremble puis s'ouvre a l'ouverture, comme sur la page)
    local gauche = vgui.Create("DPanel", main)
    gauche:Dock(LEFT)
    gauche.Paint = function(s, w, h)
        local e = ST.Ease((CurTime() - main.t0) / 0.6)
        local ox, oy = s:LocalToScreen(0, 0)
        local clip = { ox, oy, ox + w, oy + h }
        local cx, cy = w / 2, h * 0.53
        -- avec le depot anime (02/10), pas de halo, de rayons ni de braises : la lumiere est celle du decor
        local DEC = LBDH_Caisses.Decor
        local decor = DEC and DEC.Actif("caisses")
        if not decor then
            ST.Lueur(cx, cy, w * 0.95, h * 0.9, lueur, (dore and 80 or 55) * e, clip)
            if dore then ST.Rayons(cx, cy, math.min(w, h) * 0.6, e, CurTime()) end
            Braises(w, h, e * 0.8, dore and ST.OR2 or P.accent2)
        end
        local vw, vh = math.min(w - M(120), M(760)), math.min(h - M(140), M(500))
        local ouv, sx, sy, sl = LBDH_Caisses.ProgresOuverture(c)
        -- caisse en image : une bouffee de poussiere quand elle cede (une fois par ouverture)
        local o = LBDH_Caisses.Ouverture
        if ouv and o and not o.deja and not o.poussiere and DEC and DEC.ImageCaisse(c) then
            o.poussiere = true
            local bx, by = ox + cx, oy + cy + vh * 0.32
            ST.Emettre(40, function()
                return { x = bx + math.Rand(-vw * 0.4, vw * 0.4), y = by - math.Rand(0, M(20)), vx = math.Rand(-M(90), M(90)), vy = -math.Rand(M(30), M(120)),
                    frein = 1.6, g = M(20), r = M(math.Rand(3, 7)), a = math.Rand(0.25, 0.5), vie = math.Rand(0.9, 1.6), col = Color(205, 172, 125) }
            end)
        end
        if dore and not ouv then ST.EclatsSur(s, ox + cx - vw * 0.3, oy + cy - vh * 0.3, vw * 0.6, vh * 0.6, 4) end
        if dore then
            local o = LBDH_Caisses.Ouverture
            if ouv and ouv > 0.12 and o and not o.deja and not o.gerbe then
                o.gerbe = true
                ST.GerbePrestige(ox + cx, oy + cy - vh * 0.05)
            end
        end
        if decor then DEC.teinte = DEC.TeinteCaisse() end
        LBDH_Caisses.DessinerCaisse(c, ox + cx - vw / 2 + M(sx or 0), oy + cy - vh / 2 + M(sy or 0), vw, vh, clip,
            math.sin(CurTime() * 0.35) * 12 + (sl or 0), 1.15, 1, ouv)
        if DEC then DEC.teinte = nil end
        if ouv then
            local eo = ST.Ease(ouv)
            ST.Lueur(cx, cy - vh * 0.05, vw * (0.4 + 0.8 * eo), vh * (0.5 + 0.8 * eo), P.accent2, 140 * eo, clip)
        end
        -- (plus d'etiquette en haut a gauche, « Tous les skins du serveur » : retiree le 02/10 a sa demande)
    end

    -- a droite : la fiche (v3 : posée dans une carte opaque à coins ronds, à la hauteur de son contenu)
    local fiche
    if ST.V3() then
        local carte = vgui.Create("DPanel", main)
        carte:Dock(FILL)
        carte:DockMargin(M(20), M(30), ST.MARGE, 0)
        local pad = M(30)
        carte.Paint = function(s, w, h)
            local hh = math.min(h, (fiche.hFin or h) + pad * 2)
            ST.BoiteFilet(0, 0, w, hh, P.s1, P.ligne, M(10))
        end
        fiche = vgui.Create("DPanel", carte)
        fiche:Dock(FILL)
        fiche:DockMargin(pad, pad, pad, 0)
    else
        fiche = vgui.Create("DPanel", main)
        fiche:Dock(FILL)
        fiche:DockMargin(M(20), 0, ST.MARGE, 0)
    end
    local rep = Repartition(c)
    local maxP = 0
    for _, l in ipairs(rep) do maxP = math.max(maxP, l[2]) end
    local eu, tot = Progression(c)
    local fd = Police(18, 400)
    local function LignesDesc(w)
        local l = {}
        for ligne in string.gmatch(ST.Couper(c.desc or "", fd, w), "[^\n]+") do
            if #l < 3 then l[#l + 1] = ligne end
        end
        return l
    end
    fiche.yChances, fiche.yPieces = M(220), M(440)
    fiche.Paint = function(s, w, h)
        local e = ST.Ease((CurTime() - main.t0) / 0.5)
        local ft = ST.V3() and Titre(46, 700) or Titre(60, 600)
        -- v3 : la carte a deja son rembourrage, le titre se pose en haut (les decalages de la fiche v2, posee sans
        -- fond, laissaient ~84 px de vide au-dessus du nom contre 34 sur les cotes)
        local v3 = ST.V3()
        ST.Etiquette(ST.Tronquer(Maj(c.nom), ft, w), ft, 0, v3 and 0 or M(34), dore and ST.OR2 or P.texte, M(1.6))
        local y = v3 and M(84) or M(118)
        for _, ligne in ipairs(LignesDesc(w)) do
            ST.Texte(ligne, fd, 0, y, P.texte2)
            y = y + M(25)
        end
        if tot > 0 then
            local ligne = "Tu possèdes " .. Nombre(eu) .. " / " .. Nombre(tot) .. " pièces de cette caisse"
            ST.Texte(ligne, Police(15, 400), 0, y + M(6), P.dim)
            -- caisses offertes (02/10)
            local off = LBDH_Caisses.Offertes(c.id)
            if off > 0 then
                ST.Texte("· " .. off .. " caisse" .. (off > 1 and "s" or "") .. " offerte" .. (off > 1 and "s" or "") .. " à ouvrir",
                    Police(15, 600), ST.Largeur(ligne, Police(15, 400)) + M(10), y + M(6), accent)
            end
        end
        -- chances : nom, barre (la rarete la plus frequente la remplit), part, « 1 sur N »
        local fn, fp, fs = Police(16, 500), Titre(17, 600), Police(14, 400)
        local nw, pw, sw = M(130), M(76), M(100)
        local bx = nw + M(10)
        local bw = math.max(M(60), w - bx - M(16) - pw - sw)
        for i, l in ipairs(rep) do
            local r, part = l[1], l[2]
            local col = ST.CouleurRarete(r.id)
            local ry = s.yChances + (i - 1) * M(30) + M(15)
            local ai = ST.Ease(e * 1.6 - (i - 1) * 0.12)
            ST.Texte(r.nom, fn, 0, ry, ST.A(col, 255 * ai), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if ST.V3() then
                ST.Pilule(bx, ry - M(3), bw, M(6), P.s3)
                ST.Pilule(bx, ry - M(3), math.max(M(6), bw * (maxP > 0 and part / maxP or 0) * ai), M(6), col)
            else
                ST.Rect(bx, ry - M(3), bw, M(6), P.i8)
                ST.Rect(bx, ry - M(3), math.max(M(3), bw * (maxP > 0 and part / maxP or 0) * ai), M(6), col)
            end
            ST.Texte(Pct(part), fp, bx + bw + M(16) + pw, ry, ST.A(P.texte, 255 * ai), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            ST.Texte(UnSur(part), fs, w, ry, ST.A(P.dim, 255 * ai), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        if s.nPieces > 0 then ST.Sur("Pièces phares", 0, s.yPieces - M(14), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        -- v3 : les quantités dans un sélecteur segmenté
        if ST.V3() and s.seg then ST.BoiteFilet(s.seg[1], s.seg[2], s.seg[3], s.seg[4], P.s2, P.ligne, M(6)) end   -- (Surface2 : il se detache de la carte)
    end

    -- pieces phares : un clic les ouvre en grand
    local phares = PiecesPhares(c, 4)
    fiche.nPieces = #phares
    local pieces = {}
    for i, o in ipairs(phares) do
        local col = ST.CouleurRarete(o.rarete)
        pieces[i] = LBDH_Caisses.Bouton(fiche, function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local clip = { ox, oy, ox + w, oy + h }
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 12)
            if ST.V3() then
                ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s2, P.s3, e), ST.Melange(P.ligne, col, e * 0.7), M(7))
            else
                ST.Rect(0, 0, w, h, ST.A(P.noir, 150 + 40 * e))
                ST.Contour(0, 0, w, h, ST.Melange(P.i8, ST.A(col, 170), e))
            end
            ST.Lueur(w / 2, h * 0.5, w * 0.9, h * 1.1, col, 18 + 22 * e, clip)
            LBDH_Caisses.DessinerVisuel(o, ox + M(8), oy + M(6), w - M(16), h - M(16), clip, 1, M(8), M(6))
            if ST.V3() then ST.Pilule(M(8), h - M(6), w - M(16), M(3), col) else ST.Rect(0, h - M(3), w, M(3), col) end
        end, function()
            if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, phares, "contenu") end
        end)
    end

    -- achat : quantite, OUVRIR (prix x quantite), contenu, ouverture rapide
    local function Ouvrir()
        if Occupe() then return end
        local n = Quantite()
        local manque = LBDH_Caisses.Offertes(c.id) >= n and 0 or (c.prix * n - (LBDH_Caisses.Moi.points or 0))
        if manque > 0 then
            ST.Son("erreur", 0.5)
            LBDH_Caisses.Toast("Il te manque " .. Nombre(manque) .. " pts.", false)
            return
        end
        ETAT.caisse = c.id
        ETAT.multiple = n
        LBDH_Caisses.LancerOuverture()
    end
    local quantites = {}
    for _, n in ipairs(C.Multiples) do
        local b = LBDH_Caisses.Bouton(fiche, function(s, w, h)
            local on = Quantite() == n
            local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
            if ST.V3() then
                if on or e > 0.01 then ST.Boite(0, 0, w, h, on and P.s3 or ST.Melange(P.s2, P.s3, e * 0.6), M(2)) end   -- (rayon concentrique au cadre : 6 - 4)
                ST.Texte("×" .. n, Police(16, 700), w / 2, h / 2, on and P.texte or P.texte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                return
            end
            ST.Rect(0, 0, w, h, on and ST.A(accent, 60) or ST.Melange(P.i8, P.i16, e))
            if on then ST.Contour(0, 0, w, h, accent) end
            ST.Texte("×" .. n, Titre(17, 600), w / 2, h / 2, on and P.texte or P.texte2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end, function() ETAT.quantite = n end)
        b.quantite = n
        quantites[#quantites + 1] = b
    end
    local ouvrir = LBDH_Caisses.Bouton(fiche, function(s, w, h)
        local n = Quantite()
        local offerte = LBDH_Caisses.Offertes(c.id) >= n
        local peut = (offerte or (LBDH_Caisses.Moi.points or 0) >= c.prix * n) and not Occupe()
        ST.Bouton(s, w, h, "Ouvrir " .. (ST.V3() and "· " or "— ") .. (offerte and ("offerte" .. (n > 1 and "s" or "")) or (Nombre(c.prix * n) .. " pts")), dore and "or" or "plein", 18, peut)
    end, Ouvrir, true)
    ouvrir.ouvrir = true
    local contenu = LBDH_Caisses.Bouton(fiche, function(s, w, h)
        ST.Bouton(s, w, h, "Voir le contenu", "gris", 16, true)
    end, function() VoirCaisse(c, "contenu") end, true)
    local rapide = BoutonRapide(fiche, accent)

    fiche.PerformLayout = function(s, w, h)
        local y = (ST.V3() and M(84) or M(118)) + #LignesDesc(w) * M(25) + (tot > 0 and M(30) or 0) + M(26)
        s.yChances = y
        y = y + #rep * M(30) + M(40)
        s.yPieces = y
        local gap = M(12)
        local pw = math.floor((w - gap * 3) / 4)
        local ph = M(108)
        for i, t in ipairs(pieces) do
            t:SetPos((i - 1) * (pw + gap), y)
            t:SetSize(pw, ph)
        end
        if #pieces > 0 then y = y + ph + M(28) end
        local q, qg = M(54), M(6)
        local x = 0
        if ST.V3() then
            -- sélecteur segmenté : boutons de 46 px collés dans un cadre de 4 px
            local qb, pi = M(46), M(4)
            for _, b in ipairs(quantites) do
                b:SetPos(x + pi, y + pi)
                b:SetSize(qb, q - pi * 2)
                x = x + qb + M(2)
            end
            x = x - M(2) + pi * 2
            s.seg = { 0, y, x, q }
            x = x + M(6)
        else
            for _, b in ipairs(quantites) do
                b:SetPos(x, y)
                b:SetSize(q, q)
                x = x + q + qg
            end
            x = x + M(10)
        end
        local ow = ST.LargeurBouton("Ouvrir — 0 000 pts", 18) + M(10)
        ouvrir:SetPos(x, y)
        ouvrir:SetSize(ow, q)
        x = x + ow + qg
        rapide:SetPos(x, y)
        rapide:SetSize(q, q)
        x = x + q + M(12)
        local cw = ST.LargeurBouton("Voir le contenu", 16)
        if x + cw > w then x, y = 0, y + q + M(10) end   -- fiche etroite (4:3) : a la ligne plutot que hors cadre
        contenu:SetPos(x, y)
        contenu:SetSize(cw, q)
        s.hFin = y + q
    end
    main.PerformLayout = function(s, w, h)
        gauche:SetWide(math.floor(w * 0.5))
    end
    return main
end

-- Hauteur laissee au-dessus de la bande (retour « ‹ Caisses ») ; la roulette x1 part au meme endroit.
local HAUT_RESULTAT = 52

-- Apres une ouverture : la bande arretee sur le gagnant (x1) ou la caisse ouverte (serie), le bloc du
-- resultat (Reclamer / Garder / Mettre en vente) et la barre d'achat pour relancer, comme sur la page.
local function ResultatVitrine(parent, c)
    local r = ETAT.resultat
    local main = vgui.Create("DPanel", parent)
    main:Dock(FILL)
    main.Paint = function() end
    local zone
    -- 11/11 : « ‹ Caisses » en haut à gauche ramène à la vitrine (sa demande : aucun retour visible)
    local f = Titre(14, 500)
    local retour = LBDH_Caisses.Bouton(main, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local col = ST.Melange(P.dim, P.accent, e)
        LBDH_Caisses.FlecheRetour(M(4) - M(3) * e, math.floor(h / 2), col)
        ST.Etiquette("Caisses", f, M(28), h / 2, col, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.FermerGain() end, true)
    retour:SetPos(ST.MARGE, M(10))
    retour:SetSize(M(28) + ST.LargeurEtiquette("Caisses", f, M(3.6)) + M(14), M(36))
    if r.cartes then
        zone = LBDH_Caisses.BandeStatique(main, c)
        zone:Dock(TOP)
        zone:DockMargin(0, M(HAUT_RESULTAT), 0, 0)
    else
        zone = Scene(main, c, nil)
        zone:DockMargin(ST.MARGE, M(HAUT_RESULTAT), ST.MARGE, 0)
    end
    local milieu = BlocMilieu(main, c)
    milieu:Dock(TOP)
    milieu:DockMargin(ST.MARGE, M(16), ST.MARGE, 0)
    if r.cartes then
        local sc = Scene(main, c, nil, true)
        sc:DockMargin(ST.MARGE, M(10), ST.MARGE, 0)
    end
    return main, zone
end

LBDH_Caisses.Ecrans.caisses = function(corps, fr)
    local c = CaisseVitrine()
    if not c then return end
    ETAT.caisse = c.id
    if ETAT.resultat and ETAT.resultat.caisse ~= c.id then ETAT.resultat = nil end
    local r = ETAT.resultat

    -- la scene (cadre fixe) : la roulette la recouvre, comme sur la page de la caisse
    local scene = vgui.Create("DPanel", corps)
    scene:Dock(FILL)
    scene.Paint = function() end
    fr.scene = scene
    scene.caisse = c

    scene.rail = Rail(scene, c)
    LigneDirect(scene)
    local main, zone
    if r and #r.objets > 0 then
        main, zone = ResultatVitrine(scene, c)
    else
        main = Vitrine(scene, c)
    end
    scene.vitrine = main
    -- la roulette x1 se pose en haut de la vitrine ; la bande arretee du resultat prend exactement sa place
    scene.PositionBande = function(s)
        local cible = IsValid(zone) and zone or main
        if not IsValid(cible) then return nil end
        local _, y = s:ScreenToLocal(cible:LocalToScreen(0, 0))
        if cible == main then y = y + M(HAUT_RESULTAT) end
        return y
    end
end

