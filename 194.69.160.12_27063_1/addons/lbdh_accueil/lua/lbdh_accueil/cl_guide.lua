-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_guide.lua
--[[ LBDH Accueil — guide complet (!guide). CLIENT.

     A.OuvrirGuide(page) ouvre la fenêtre sur une page de A.PAGES (Premiers pas, Règlement, Le front, Touches,
     Aide). Appelée par le serveur (!guide, !aide : net LBDH_Accueil_Ouvrir, reçu dans cl_etat.lua), par la
     fenêtre d'arrivée, par le menu Échap et le menu C, ou à la console : lbdh_guide [regles|front|touches|aide].

     Refait le 10/11 avec les composants de LimuleLib v3 seulement :
       - les onglets, les raccourcis des étapes et les boutons des pages sont des LimuleUIButton, la croix un
         LimuleUIIconButton, la page défile dans un LimuleUIScroll ;
       - la boîte, les encarts, les ronds et les pastilles des touches sont en UI.RoundRect / UI.Dot, les icônes
         Phosphor en UI.DrawIcon, les textes en UI.TextMid et en paragraphes A.Riche (cl_style.lua), UI.Font aux
         tailles sûres (13, 14, 20, 24), sans capitales ;
       - couleurs lues dans UI.Colors au dessin, tailles en UI.S ; sons d'ouverture et de fermeture par UI.Sound ;
         Échap passe par le hook OnPauseMenuShow (posé à l'ouverture, retiré quand la fenêtre part).
     Avant : page plein écran peinte à la main (flou du jeu, voile en dégradé, polices Windows en double,
     capitales espacées, icônes et boutons en maillage, défilement maison).

     La disposition validée reste : en haut la marque à gauche, les cinq onglets, la croix à droite ; dessous la
     page (titre et son filet, sous-titre, cellules sur deux colonnes, boutons en bas de page), qui défile si elle
     dépasse. Sur un écran étroit le contenu se resserre : les colonnes s'empilent.

     Les valeurs affichées sont celles du serveur (lbdh_activite, ww2_nlr, réglages de l'accueil) et les touches du
     joueur, lues en bâtissant la page puis revérifiées toutes les 2 s : la page ne se rebâtit que si l'une change.
     Addon absent = textes par défaut, jamais d'erreur. Sans la lib v3 : une ligne dans le chat. ]]

local A = LBDH_Accueil

-- Rechargement à chaud : l'ancienne fenêtre part avec l'ancien code.
if IsValid(A.GuidePanneau) then A.GuidePanneau:Remove() end
A.GuidePanneau = nil

local NBSP = "\194\160"

local ST_SOUS = { taille = 14, graisse = 500, interligne = 22, col = "Text2" }
local ST_CORPS = { taille = 14, graisse = 500, interligne = 22, col = "Text2", fort = "Text" }
local ST_CORPS_EQ = { taille = 14, graisse = 500, interligne = 22, col = "Text2", fort = "Text", equilibre = true }
local ST_FAIT = { taille = 14, graisse = 500, interligne = 22, col = "Text3", fort = "Text2" }
local ST_REGLE = { taille = 14, graisse = 500, interligne = 22, col = "Text", fort = "Text", equilibre = true }
local ST_PLUS = { taille = 14, graisse = 500, interligne = 22, col = "Text", fort = "Text" }
local ST_NOTE = { taille = 13, graisse = 500, interligne = 20, col = "Text3" }
local ST_GRAND = { taille = 20, graisse = 500, interligne = 30, col = "Text", fort = "Text" }

local erreursVues = {}

local function Signaler(err)
    err = tostring(err)
    if erreursVues[err] then return end
    erreursVues[err] = true
    ErrorNoHalt("[LBDH Accueil] guide : " .. err .. "\n")
end

--[[---------------------------------------------------------------------------
    Mise en page : une page = des dessins à positions figées (ctx.pg.blocs, appelés avec UI.Colors à chaque
    image) + des boutons de la lib. Toutes les mesures en UI.S (repère 1080p).
-----------------------------------------------------------------------------]]

local function Dessin(ctx, fn)
    ctx.pg.blocs[#ctx.pg.blocs + 1] = fn
end

-- Bouton de la lib posé sur la page. Renvoie le bouton (sa largeur suit son libellé).
local function Bouton(ctx, libelle, variante, icone, apres, action)
    local b = vgui.Create("LimuleUIButton", ctx.pg)
    b:SetVariant(variante)
    if icone then b:SetIcon(icone, apres) end
    b:SetLabel(A.T(libelle))
    b:SetTall(ctx.S(36))
    b.DoClick = action
    return b
end

-- Titre de page et son filet ; `droite` = mention au bout du filet.
local function Titre(ctx, texte, droite)
    local UI, S, x0, W = ctx.UI, ctx.S, ctx.x0, ctx.W
    local police, pD = UI.Font(24, 700), UI.Font(13, 600)
    local cy = ctx.y + S(18)
    local fx1 = x0 + UI.TextW(texte, police) + S(20)
    local fx2 = x0 + W - (droite and (UI.TextW(droite, pD) + S(16)) or 0)
    Dessin(ctx, function(C)
        UI.TextMid(texte, police, x0, cy, C.Text)
        if fx2 > fx1 then UI.Rect(fx1, cy, fx2 - fx1, 1, C.Line) end
        if droite then UI.TextMid(droite, pD, x0 + W, cy, C.Text2, TEXT_ALIGN_RIGHT) end
    end)
    ctx.y = ctx.y + S(36)
end

local function SousTitre(ctx, texte)
    local UI = ctx.UI
    local b = A.Riche(UI, texte, ST_SOUS, ctx.W)
    local x, y = ctx.x0, ctx.y + ctx.S(8)
    Dessin(ctx, function() A.DessinerRiche(UI, b, x, y) end)
    ctx.y = y + b.h
end

-- Intitulé de colonne : icône d'accent et titre, sur une ligne de S(24).
local function Intitule(ctx, icone, texte, x, y)
    local UI, S = ctx.UI, ctx.S
    local cy = y + S(12)
    Dessin(ctx, function(C)
        UI.DrawIcon(icone, x + S(9), cy, 18, C.Accent)
        UI.TextMid(texte, UI.Font(14, 700), x + S(28), cy, C.Text)
    end)
    return S(24)
end

-- Grille de cellules en colonnes : remplit d'abord la 1re colonne ; les rangées s'alignent d'une colonne à
-- l'autre. Pose c.x, c.rang et renvoie la largeur d'une colonne et de quoi poser les rangées.
local function Grille(ctx, cellules, y)
    local S, W, n = ctx.S, ctx.W, #cellules
    local deux = W >= S(760)
    local ecart = S(48)
    local cw = deux and (W - ecart) / 2 or W
    local rangs = deux and math.ceil(n / 2) or n
    for i, c in ipairs(cellules) do
        local col = deux and (i <= rangs and 1 or 2) or 1
        c.rang = deux and ((i - 1) % rangs + 1) or i
        c.x = ctx.x0 + (col - 1) * (cw + ecart)
    end
    return cw, function(hauteurs)
        local hauts = {}
        for r = 1, rangs do
            hauts[r] = y
            y = y + S(14) + (hauteurs[r] or 0) + S(14)
        end
        return hauts, y
    end
end

local function FermerPuis(ctx, fn)
    ctx.f:Fermer(true)
    timer.Simple(0.05, fn) -- le curseur est rendu avant d'ouvrir autre chose
end

local function OuvrirF4()
    local F4 = LBDH and LBDH.F4
    -- F4.Open referme un menu déjà ouvert : seulement s'il est fermé
    if F4 and F4.Open and not (F4.IsOpen and F4.IsOpen()) then F4.Open() end
end

--[[---------------------------------------------------------------------------
    Premiers pas : les étapes, comme la liste mais en grand, avec le détail de chacune.
-----------------------------------------------------------------------------]]

-- Détail d'une étape : traduit en entier d'abord, puis points séparateurs atténués et commandes en gras.
local function Detail(texte)
    return A.GrasCommandes((string.gsub(A.T(texte), " · ", " ~~·~~ ")))
end

-- Raccourci sous une étape pas faite, quand le guide peut y mener : libellé, icône, action.
local function LienEtape(ctx, e)
    if e.id == "langue" and LBDH_Langue and LBDH_Langue.Anglais then
        return LBDH_Langue.Anglais() and "Version française" or "English version", "translate",
            function() if LBDH_Langue.Choisir then LBDH_Langue.Choisir("basculer") end end
    elseif e.id == "camp" and LBDH and LBDH.F4 and LBDH.F4.Open then
        return "Ouvrir le menu des postes", "arrow-right", function() FermerPuis(ctx, OuvrirF4) end
    elseif e.id == "regles" then
        return "Lire l'essentiel", "arrow-right", function() ctx.f:Aller(A.PAGES.REGLEMENT) end
    end
end

local function PagePremiersPas(ctx)
    local UI, S, x0 = ctx.UI, ctx.S, ctx.x0
    local guide = A.Guide()
    local courante = guide and A.EtapeCourante() or nil
    Titre(ctx, "Premiers pas", courante and string.format("Étape %d / %d", courante.index, #A.ETAPES) or nil)
    SousTitre(ctx, guide
        and "Sept étapes, de l'arrivée au front. Elles se cochent au fur et à mesure que tu avances."
        or "Tout est fait : tu n'as plus besoin de la liste. Voici le chemin d'une recrue, pour aider ceux qui arrivent.")

    local cel = {}
    for i, e in ipairs(A.ETAPES) do
        cel[i] = { e = e, i = i, fait = guide and A.EtapeFaite(e.id), enCours = courante == e }
    end
    local cw, PoserRangs = Grille(ctx, cel, ctx.y + S(22))
    local retrait = S(40)
    local hauteurs = {}
    for _, c in ipairs(cel) do
        local h = S(22)
        if c.e.detail then
            c.bloc = A.Riche(UI, Detail(c.e.detail), c.fait and ST_FAIT or ST_CORPS, cw - retrait, true)
            h = h + S(4) + c.bloc.h
        end
        if guide and not c.fait then c.lien, c.icone, c.action = LienEtape(ctx, c.e) end
        if c.lien then h = h + S(8) + S(36) end
        hauteurs[c.rang] = math.max(hauteurs[c.rang] or 0, h)
    end
    local hauts, bas = PoserRangs(hauteurs)

    Dessin(ctx, function(C)
        local pTitre, pEtat = UI.Font(14, 700), UI.Font(13, 600)
        for _, c in ipairs(cel) do
            local x, haut = c.x, hauts[c.rang]
            local my = haut + S(14) + S(11) -- milieu de la ligne du titre
            UI.Rect(x, haut, cw, 1, C.Line)
            local colT = C.Text
            if guide then
                local lib, colE = "À faire", C.Text3
                if c.fait then
                    UI.DrawIcon("check", x + S(12), my, 16, C.Ok, "bold")
                    lib, colE, colT = "Fait", C.Ok, C.Text3
                elseif c.enCours then
                    UI.DrawIcon("diamond", x + S(12), my, 14, C.Accent, "fill")
                    lib, colE = "En cours", C.Accent
                else
                    UI.DrawIcon("circle", x + S(12), my, 14, C.Text3)
                    colT = C.Text2
                end
                UI.TextMid(lib, pEtat, x + cw, my, colE, TEXT_ALIGN_RIGHT)
            else
                UI.TextMid(tostring(c.i), UI.Font(20, 700), x + S(12), my, C.Accent, TEXT_ALIGN_CENTER)
            end
            UI.TextMid(c.e.titre, pTitre, x + retrait, my, colT)
            if c.bloc then A.DessinerRiche(UI, c.bloc, x + retrait, haut + S(14) + S(26)) end
        end
    end)
    for _, c in ipairs(cel) do
        if c.lien then
            local b = Bouton(ctx, c.lien, "secondary", c.icone, true, c.action)
            b:SetPos(math.Round(c.x + retrait), math.Round(hauts[c.rang] + S(14 + 22) + (c.bloc and (S(4) + c.bloc.h) or 0) + S(8)))
        end
    end
    ctx.y = bas

    -- La liste à l'écran se masque et se remet d'ici (!guide est le seul chemin pour la retrouver après « Passer »).
    local by, bx, pose = ctx.y + S(20), x0, false
    if guide and A.Cfg().Liste ~= false then
        local masquee = A.Etat.masquee
        local b = Bouton(ctx, masquee and "Afficher la liste à l'écran" or "Masquer la liste à l'écran", "secondary",
            masquee and "eye" or "eye-slash", false, function() A.Action(A.ACTION.LISTE, masquee and 0 or 1) end)
        b:SetPos(bx, by)
        bx = bx + b:GetWide() + S(10)
        pose = true
    end
    if A.OuvrirAccueil then
        local b = Bouton(ctx, "Revoir l'accueil", pose and "ghost" or "secondary", "hand-waving", false, function()
            FermerPuis(ctx, function() if A.OuvrirAccueil then A.OuvrirAccueil() end end)
        end)
        b:SetPos(bx, by)
        pose = true
    end
    if pose then ctx.y = by + S(36) end
end

--[[---------------------------------------------------------------------------
    Règlement : l'essentiel, les sanctions, le texte complet
-----------------------------------------------------------------------------]]

-- Texte saisi en jeu → texte riche : « 3 avertissements : ban 24 h · 6 : … » valeur après « : » en gras, « · »
-- atténués, une phrase par ligne, commandes en gras. Les marques de mise en forme saisies (* ~) sont retirées.
local function FormaterSanctions(t)
    t = string.gsub(string.Trim(tostring(t or "")), "[%*~]", "")
    if t == "" then return "" end
    local phrases, debut, pos = {}, 1, 1
    while true do
        local a, b = string.find(t, "%.%s+", pos)
        if not a then break end
        local suite = string.sub(t, b + 1, b + 2)
        if string.find(suite, "^%u") or string.find(suite, "^\195[\128-\158]") then
            phrases[#phrases + 1] = string.sub(t, debut, a)
            debut = b + 1
        end
        pos = b + 1
    end
    phrases[#phrases + 1] = string.sub(t, debut)
    for i, ph in ipairs(phrases) do
        if string.find(ph, " · ", 1, true) then
            local morceaux = string.Explode(" · ", ph)
            for j, m in ipairs(morceaux) do
                local avant, valeur, fin = string.match(m, "^(.+ : )(.-)(%.?)$")
                if avant and valeur ~= "" then
                    -- « 6 mois », « ban 24 h » ne se coupent pas en fin de ligne
                    morceaux[j] = avant .. "**" .. string.gsub(valeur, " ", NBSP) .. "**" .. fin
                end
            end
            ph = table.concat(morceaux, " ~~·~~ ")
        end
        phrases[i] = A.GrasCommandes(ph)
    end
    return table.concat(phrases, "\n")
end

local function SansMarques(t)
    return (string.gsub(string.gsub(tostring(t or ""), "%*%*", ""), "~~", ""))
end

local function PageReglement(ctx)
    local UI, S, W, x0, f = ctx.UI, ctx.S, ctx.W, ctx.x0, ctx.f
    local cfg = A.Cfg()
    local regles = istable(cfg.Regles) and cfg.Regles or {}
    local n = #regles
    Titre(ctx, n > 0 and string.format("L'essentiel en %d règle%s", n, n > 1 and "s" or "") or "L'essentiel du règlement")
    SousTitre(ctx, "Le règlement complet fait foi. Voici ce qu'il faut savoir dès la première minute.")

    if n > 0 then
        local cel = {}
        for i, r in ipairs(regles) do
            local ref = string.Trim(tostring(r.ref or ""))
            cel[i] = { i = i, texte = SansMarques(r.texte), ref = ref ~= "" and ("[" .. ref .. "]") or nil }
        end
        local cw, PoserRangs = Grille(ctx, cel, ctx.y + S(22))
        local retrait = S(40)
        local hauteurs = {}
        for _, c in ipairs(cel) do
            c.bloc = A.Riche(UI, c.texte, ST_REGLE, cw - retrait)
            local h = c.bloc.h + (c.ref and S(22) or 0)
            hauteurs[c.rang] = math.max(hauteurs[c.rang] or 0, h)
        end
        local hauts, bas = PoserRangs(hauteurs)
        Dessin(ctx, function(C)
            for _, c in ipairs(cel) do
                local x, ty = c.x, hauts[c.rang] + S(14)
                UI.Rect(x, hauts[c.rang], cw, 1, C.Line)
                UI.TextMid(tostring(c.i), UI.Font(20, 700), x + S(28), ty + S(11), C.Accent, TEXT_ALIGN_RIGHT)
                A.DessinerRiche(UI, c.bloc, x + retrait, ty)
                if c.ref then UI.TextMid(c.ref, UI.Font(13, 500), x + retrait, ty + c.bloc.h + S(12), C.Text3) end
            end
        end)
        ctx.y = bas
    end

    -- Bas de page : encart « Sanctions » à gauche, boutons à droite (dessous si la place manque), centrés sur la
    -- même rangée.
    local y = ctx.y + S(20)
    local url = string.Trim(tostring(cfg.ReglementURL or ""))
    if not string.find(url, "^https?://") then url = nil end
    local lu = A.EtapeFaite("regles") or f.luSession

    local bLire = url and Bouton(ctx, "Lire le règlement complet", "secondary", "arrow-square-out", true,
        function() gui.OpenURL(url) end) or nil
    local bLu
    if lu then
        bLu = Bouton(ctx, "Lu", "secondary", "check", false, function() end)
        bLu:SetEnabled(false)
    else
        bLu = Bouton(ctx, "J'ai lu l'essentiel", "primary", "check", false, function()
            A.Action(A.ACTION.REGLES_LUES, 0)
            f.luSession = true -- sans ligne au serveur (ancien joueur), il ne répondra pas
            A.Son("etape")
            f:Reconstruire()
        end)
    end
    bLu:SetWide(math.max(bLu:GetWide(), S(120)))
    local ecartB = S(10)
    local wBoutons = bLu:GetWide() + (bLire and (bLire:GetWide() + ecartB) or 0)

    local boite
    local sanctions = FormaterSanctions(A.T(tostring(cfg.Sanctions or "")))
    if sanctions ~= "" then
        local pH3 = UI.Font(14, 700)
        local wH3 = UI.TextW("Sanctions", pH3)
        local marges = S(20) + wH3 + S(20) + S(16)
        local cote = W - wBoutons - S(32) >= S(420)
        local b = A.Riche(UI, sanctions, ST_CORPS, (cote and (W - wBoutons - S(32)) or W) - marges, true)
        boite = { b = b, pH3 = pH3, wH3 = wH3, cote = cote, w = marges + b.w, h = S(28) + math.max(b.h, S(22)) }
    end

    local hB = S(36)
    local hRang, yB = hB, y
    if boite and boite.cote then
        hRang = math.max(boite.h, hB)
        yB = y + math.floor((hRang - hB) / 2)
    elseif boite then
        yB = y + boite.h + S(16)
        hRang = boite.h + S(16) + hB
    end
    if boite then
        local bx, byy = x0, boite.cote and (y + math.floor((hRang - boite.h) / 2)) or y
        Dessin(ctx, function(C)
            local r, barre = S(8), S(4)
            -- la barre rouge est le bord gauche d'un fond rouge que la surface recouvre
            UI.RoundRect(bx, byy, boite.w, boite.h, r, C.Line)
            UI.RoundRect(bx + 1, byy + 1, barre + r * 2, boite.h - 2, r - 1, C.Bad)
            UI.RoundRectEx(bx + 1 + barre, byy + 1, boite.w - 2 - barre, boite.h - 2, r - 1, C.Surface2, false, true, false, true)
            UI.TextMid("Sanctions", boite.pH3, bx + S(20), byy + boite.h / 2, C.Bad)
            A.DessinerRiche(UI, boite.b, bx + S(20) + boite.wH3 + S(20), byy + math.floor((boite.h - boite.b.h) / 2))
        end)
    end

    local xB = x0 + W - wBoutons
    if bLire then
        bLire:SetPos(xB, yB)
        xB = xB + bLire:GetWide() + ecartB
    end
    bLu:SetPos(xB, yB)
    ctx.y = y + hRang
end

--[[---------------------------------------------------------------------------
    Le front : le cycle avec les durées du serveur et le NLR du moment
-----------------------------------------------------------------------------]]

-- Réglages de lbdh_activite et NLR de ww2_nlr ; repli sur les valeurs par défaut.
local function DonneesFront()
    local d = { mini = 6, vote = 60, prepa = 15, hostilite = 60, treve = 15, apres = true, reel = false, rea = true }
    local LA = LBDH_Activite
    if LA and isfunction(LA.Cfg) then
        local ok, c = pcall(LA.Cfg)
        if ok and istable(c) then
            d.reel = true
            d.mini = math.floor(tonumber(c.MinParCamp) or d.mini)
            d.vote = math.floor(tonumber(c.DureeVote) or d.vote)
            d.prepa = math.floor(tonumber(c.DureePrepa) or d.prepa)
            d.hostilite = math.floor(tonumber(c.DureeHostilite) or d.hostilite)
            d.treve = math.floor(tonumber(c.DureeTreve) or d.treve)
            d.apres = c.TreveApresSecteur ~= false
        end
    end
    -- NLR : celui du moment pour qui a un camp, celui à pleins effectifs sinon
    local N, moi = WW2_NLR, LocalPlayer()
    if N and IsValid(moi) then
        local ok, duree
        if A.Camp(moi) and isfunction(N.DureePour) then
            ok, duree = pcall(N.DureePour, moi)
            if ok and isnumber(duree) and duree > 0 then d.nlr = "(" .. A.Chrono(duree) .. " ce soir)" end
        elseif isfunction(N.DureeEffectif) and isfunction(N.Cfg) then
            ok, duree = pcall(function() return N.DureeEffectif(N.Cfg().Reference) end)
            if ok and isnumber(duree) and duree > 0 then d.nlr = "(jusqu'à " .. A.Chrono(duree) .. ")" end
        end
    end
    -- réanimation coupée dans les réglages : personne ne relève un blessé
    local R = LBDH_REA
    d.rea = not (R and istable(R.Config) and R.Config.Actif == false)
    return d
end

local function PageFront(ctx)
    local UI, S, W, x0 = ctx.UI, ctx.S, ctx.W, ctx.x0
    local d = DonneesFront()
    Titre(ctx, "Le cycle du front")

    -- Frise : mot coloré + durée, nœud, filet fléché, une phrase. Sans préparation (réglée à 0), le vote mène
    -- droit à l'hostilité. col = nom de la couleur du thème.
    local etapes = {
        { mot = "Trêve", col = "Ok", texte = "Pas d'attaque. Chacun reste dans son secteur." },
        { mot = "Vote", col = "Accent", duree = d.vote .. " s",
          texte = string.format("Dès %d" .. NBSP .. "soldat%s par camp. {F3} puis clic, ou **!oui** / **!non**.", d.mini,
              d.mini > 1 and "s" or "") },
    }
    if d.prepa > 0 then
        etapes[#etapes + 1] = { mot = "Préparation", col = "Accent", duree = d.prepa .. " min", texte = "On s'équipe et on se regroupe." }
    end
    etapes[#etapes + 1] = { mot = "Hostilité", col = "Bad", duree = d.hostilite .. " min", texte = "Les points se prennent. Combat ouvert." }
    etapes[#etapes + 1] = { mot = "Trêve", col = "Ok", duree = d.treve > 0 and (d.treve .. " min") or nil,
        texte = "Puis nouveau vote.", fin = true }

    local n = #etapes
    local pile = W < S(760) -- écran étroit : une étape par rangée
    local cw = pile and W or W / n
    local pMot, pDuree = UI.Font(20, 700), UI.Font(14, 600)
    local wPoint = UI.TextW("·", pDuree)
    -- la durée passe sous le mot si une tête mord sur la colonne suivante
    local empile = false
    for _, e in ipairs(etapes) do
        e.wMot = UI.TextW(e.mot, pMot)
        if e.duree and e.wMot + S(8) + wPoint + S(8) + UI.TextW(e.duree, pDuree) > cw - S(16) then empile = true end
    end
    local hTete = S(28) + (empile and S(20) or 0)
    local hTextes = 0
    for _, e in ipairs(etapes) do
        e.bloc = A.Riche(UI, e.texte, ST_CORPS_EQ, cw - S(24))
        hTextes = math.max(hTextes, e.bloc.h)
    end
    local yy = ctx.y + S(26)
    for i, e in ipairs(etapes) do
        e.x = pile and x0 or (x0 + (i - 1) * cw)
        e.y = yy
        if pile then yy = yy + hTete + S(34) + e.bloc.h + S(20) end
    end
    Dessin(ctx, function(C)
        for _, e in ipairs(etapes) do
            local x, col = e.x, C[e.col] or C.Accent
            local cyMot = e.y + S(14)
            UI.TextMid(e.mot, pMot, x, cyMot, col)
            if e.duree and empile then
                UI.TextMid(e.duree, pDuree, x, cyMot + S(24), C.Text)
            elseif e.duree then
                local px = x + e.wMot + S(8)
                UI.TextMid("·", pDuree, px, cyMot + S(2), C.Text3)
                UI.TextMid(e.duree, pDuree, px + wPoint + S(8), cyMot + S(2), C.Text)
            end
            local cyN = e.y + hTete + S(16)
            UI.Dot(x + S(6), cyN, S(12), col)
            local lx, ep = x + S(20), math.max(2, S(2))
            local fy = math.Round(cyN - ep / 2)
            if e.fin then
                -- le cycle continue : pas de flèche vers le vide, le filet s'efface
                local L = (cw - S(20)) * 0.6
                UI.Rect(lx, fy, L * 0.5, ep, col)
                UI.Rect(lx + L * 0.5, fy, L * 0.3, ep, UI.Alpha(col, 140))
                UI.Rect(lx + L * 0.8, fy, L * 0.2, ep, UI.Alpha(col, 60))
            else
                UI.Rect(lx, fy, cw - S(20) - S(30), ep, col)
                UI.DrawIcon("caret-right", x + cw - S(22), cyN, 14, col, "bold")
            end
            A.DessinerRiche(UI, e.bloc, x, e.y + hTete + S(34))
        end
    end)
    ctx.y = pile and (yy - S(20)) or (yy + hTete + S(34) + hTextes)

    -- L'exception : un secteur pris relance seul l'hostilité après la trêve.
    if d.apres and d.treve > 0 then
        local y = ctx.y + S(24)
        local b = A.Riche(UI, string.format("**Un secteur pris en entier pendant l'hostilité** : %d" .. NBSP
            .. "min de trêve, puis l'hostilité reprend toute seule.", d.treve), ST_CORPS, W - S(28))
        Dessin(ctx, function(C)
            UI.DrawIcon("arrows-clockwise", x0 + S(9), y + S(11), 16, C.Accent, "bold")
            A.DessinerRiche(UI, b, x0 + S(28), y)
        end)
        ctx.y = y + b.h
    end

    -- Trois colonnes ; trop étroites, elles s'empilent et la page défile
    local ecart = S(40)
    local cw3 = (W - ecart * 2) / 3
    local pile3 = cw3 < S(260)
    if pile3 then cw3 = W end
    local y = ctx.y + S(40)
    local blesse = (d.rea and "À terre, un médecin te relève en maintenant E. " or "")
        .. "Mort, tu" .. NBSP .. "réapparais à ta base en maintenant {ESPACE}. Ensuite, NLR : pas de retour "
        .. "au front avant la fin du compteur" .. (d.nlr and (" " .. d.nlr) or "") .. "."
    local colonnes = {
        { icone = "flag", titre = "Prendre un secteur",
          texte = "La carte est découpée en secteurs de 3 points. Ton camp n'attaque un secteur que s'il tient tout "
              .. "le secteur d'avant. Restez à plusieurs dans la zone : un seul défenseur suffit à la bloquer (CONTESTÉ).",
          plus = "{M} ouvre la carte du front." },
        { icone = "first-aid-kit", titre = "Blessé, à terre, mort", texte = blesse },
        { icone = "users-three", titre = "En groupe",
          texte = "{F2} ouvre les escouades : un sous-officier en crée une et" .. NBSP .. "t'invite quand tu es près "
              .. "de lui. Ne sors jamais seul de" .. NBSP .. "la" .. NBSP .. "base" .. NBSP .. ":" .. NBSP .. "3"
              .. NBSP .. "minimum." },
    }
    local tete = S(18) + S(36) + S(12) + S(22) + S(8) -- marge, rond, écart, titre, écart
    local hCol, yPile = 0, y
    for i, c in ipairs(colonnes) do
        c.x = pile3 and x0 or (x0 + (i - 1) * (cw3 + ecart))
        c.y = pile3 and yPile or y
        c.bloc = A.Riche(UI, c.texte, ST_CORPS, cw3)
        local h = tete + c.bloc.h
        if c.plus then
            c.blocPlus = A.Riche(UI, c.plus, ST_PLUS, cw3)
            h = h + S(10) + c.blocPlus.h
        end
        hCol = math.max(hCol, h)
        yPile = yPile + h + S(28)
    end
    if pile3 then hCol = yPile - S(28) - y end
    Dessin(ctx, function(C)
        local r = S(18)
        for _, c in ipairs(colonnes) do
            local cy = c.y
            UI.Rect(c.x, cy, cw3, 1, C.Line)
            UI.RoundRect(c.x, cy + S(18), r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
            UI.DrawIcon(c.icone, c.x + r, cy + S(18) + r, 18, C.Accent)
            UI.TextMid(c.titre, UI.Font(14, 700), c.x, cy + S(18) + r * 2 + S(12) + S(11), C.Text)
            A.DessinerRiche(UI, c.bloc, c.x, cy + tete)
            if c.blocPlus then A.DessinerRiche(UI, c.blocPlus, c.x, cy + tete + c.bloc.h + S(10)) end
        end
    end)
    ctx.y = y + hCol

    -- Pied, en bas de la fenêtre si la page est courte ; seulement si les durées sont bien celles du serveur.
    if d.reel then
        local b = A.Riche(UI, "Les durées viennent des réglages du serveur : elles sont toujours à jour.", ST_NOTE, W)
        local py = math.max(ctx.y + S(24), ctx.zoneH - S(28) - b.h)
        Dessin(ctx, function() A.DessinerRiche(UI, b, x0, py) end)
        ctx.y = py + b.h - S(8)
    end
end

--[[---------------------------------------------------------------------------
    Touches : les touches du joueur (ses binds) et les commandes du chat
-----------------------------------------------------------------------------]]

local function NomBind(bind, defaut)
    local k = input.LookupBinding(bind, true)
    if not k or k == "" then return defaut end
    return A.NomCle(k)
end

-- Se coucher : touche réglée dans l'addon prone (Ctrl gauche par défaut, deux fois).
local function ToucheCouche()
    local actif = GetConVar("prone_bindkey_enabled")
    if actif and not actif:GetBool() then
        local b = NomBind("prone")
        if b then return b, false end
    end
    local cv = GetConVar("prone_bindkey_key")
    local code = cv and cv:GetInt() or KEY_LCONTROL
    local nom
    if code == KEY_LCONTROL then
        nom = "Ctrl gauche"
    elseif code == KEY_RCONTROL then
        nom = "Ctrl droit"
    elseif code and code > 0 then
        nom = A.NomCle(input.GetKeyName(code))
    end
    if not nom or nom == "" then nom = "Ctrl gauche" end
    local double = GetConVar("prone_bindkey_doubletap")
    return nom, not double or double:GetBool()
end

-- { touches, texte } ; une touche = son nom, { sep = "+" } = texte entre deux touches.
local function LignesTouches()
    local T = A.NomTouche
    local couche, double = ToucheCouche()
    return {
        { { T("F4") }, "Menu des postes" },
        { { T("F2") }, "Escouades" },
        { { T("F3") }, "Curseur (voter, construire)" },
        { { T("M") }, "Carte du front" },
        { { T("TAB") }, "Joueurs et points" },
        { { T("H") }, "Portée de la voix" },
        { { T("X") }, "Parler (maintenir)" },
        { { T("Y") }, "Chat local" },
        { { couche }, double and "Deux fois : se coucher" or "Se coucher" },
        { { NomBind("gm_showhelp", "F1") }, "Vue à la 3e personne (coupée avec une arme)" },
        { { T("E") }, "Utiliser, parler aux PNJ" },
        { { NomBind("+walk", "Alt"), { sep = "+" }, T("E") }, "S'asseoir" },
        { { NomBind("+attack2", "Clic droit") }, "Avec « Mains » : gestes" },
        { { NomBind("+reload", "R") }, "Débloquer une arme enrayée" },
        { { T("ESPACE") }, "Réapparaître (maintenir)" },
    }
end

local COMMANDES = {
    { "**!guide**", "Ce guide" },
    { "**!ticket**", "Écrire au staff : un joueur, un bug, un blocage" },
    { "**/name**", "Changer ton nom RP" },
    { "**/me**", "Décrire une action de ton personnage" },
    { "**/us** ou **/all**", "Radio écrite de ton camp : /us pour les Alliés, /all pour l'Axe" },
    { "**!nlr**", "Ton NLR du moment" },
    { "**!activite**", "État du front : phase et effectifs" },
    { "**!oui** / **!non**", "Voter pendant un vote d'actif" },
    { "**!specialites**", "Tes spécialités et leurs niveaux" },
    { "**!caisse**", "Menu des caisses" },
}

-- Rangées « gauche | texte » sous un filet chacune ; Gauche(l, x, cy, C) dessine la partie gauche, de largeur lk.
-- Renvoie la hauteur totale.
local function Rangees(ctx, x, y, cw, lignes, lk, Gauche)
    local UI, S = ctx.UI, ctx.S
    local yy = y
    for _, l in ipairs(lignes) do
        -- traduit en entier d'abord, puis commandes du chat en gras
        l.bloc = A.Riche(UI, A.GrasCommandes(A.T(l.texte)), ST_CORPS, cw - lk, true)
        l.y = yy
        l.h = math.max(S(36), math.max(l.bloc.h, l.hGauche or 0) + S(12))
        yy = yy + l.h
    end
    Dessin(ctx, function(C)
        for _, l in ipairs(lignes) do
            UI.Rect(x, l.y, cw, 1, C.Line)
            local cy = l.y + l.h / 2
            Gauche(l, x, cy, C)
            A.DessinerRiche(UI, l.bloc, x + lk, math.floor(cy - l.bloc.h / 2))
        end
    end)
    return yy - y
end

local function ColonneTouches(ctx, x, y, cw)
    local UI, S = ctx.UI, ctx.S
    local yy = y + Intitule(ctx, "keyboard", "Touches", x, y) + S(10)
    local pSep = UI.Font(14, 500)
    local m6 = S(6)
    local lignes, lk = {}, 0
    for i, src in ipairs(LignesTouches()) do
        local l = { texte = src[2], items = {} }
        local w = 0
        for j, it in ipairs(src[1]) do
            local item
            if istable(it) then
                item = { sep = it.sep, w = UI.TextW(it.sep, pSep) }
            else
                item = { nom = it, w = A.LargeurTouche(UI, it) }
            end
            l.items[j] = item
            w = w + item.w + (j > 1 and m6 or 0)
        end
        lk = math.max(lk, w)
        lignes[i] = l
    end
    lk = math.min(lk + S(24), math.floor(cw * 0.45))
    return (yy - y) + Rangees(ctx, x, yy, cw, lignes, lk, function(l, lx, cy, C)
        local cx = lx
        for j, it in ipairs(l.items) do
            if j > 1 then cx = cx + m6 end
            if it.nom then
                A.DessinerTouche(UI, it.nom, cx, cy, it.w)
            else
                UI.TextMid(it.sep, pSep, cx, cy, C.Text2)
            end
            cx = cx + it.w
        end
    end)
end

local function ColonneCommandes(ctx, x, y, cw)
    local UI, S = ctx.UI, ctx.S
    local yy = y + Intitule(ctx, "chat-text", "Commandes du chat", x, y) + S(10)
    local lignes, lk = {}, 0
    for i, src in ipairs(COMMANDES) do
        local cmd = A.Riche(UI, src[1], ST_CORPS, cw)
        lk = math.max(lk, cmd.w)
        lignes[i] = { cmd = cmd, texte = src[2] }
    end
    lk = math.min(lk + S(24), math.floor(cw * 0.45))
    for i, l in ipairs(lignes) do
        -- écran étroit : la commande la plus longue passe sur deux lignes
        if l.cmd.w > lk - S(12) then l.cmd = A.Riche(UI, COMMANDES[i][1], ST_CORPS, lk - S(12)) end
        l.hGauche = l.cmd.h
    end
    return (yy - y) + Rangees(ctx, x, yy, cw, lignes, lk, function(l, lx, cy)
        A.DessinerRiche(UI, l.cmd, lx, math.floor(cy - l.cmd.h / 2))
    end)
end

local function PageTouches(ctx)
    local S, W, x0 = ctx.S, ctx.W, ctx.x0
    Titre(ctx, "Touches et commandes")
    SousTitre(ctx, "Ce sont tes touches à toi : si tu en as changé une dans les options, c'est elle qui s'affiche ici.")
    local y = ctx.y + S(22)
    if W >= S(760) then
        local ecart = S(48)
        local cw = (W - ecart) / 2
        local h1 = ColonneTouches(ctx, x0, y, cw)
        local h2 = ColonneCommandes(ctx, x0 + cw + ecart, y, cw)
        ctx.y = y + math.max(h1, h2)
    else
        local h1 = ColonneTouches(ctx, x0, y, W)
        local h2 = ColonneCommandes(ctx, x0, y + h1 + S(28), W)
        ctx.y = y + h1 + S(28) + h2
    end
end

--[[---------------------------------------------------------------------------
    Aide : le ticket, le Discord, la collection, les problèmes fréquents
-----------------------------------------------------------------------------]]

local PROBLEMES = {
    "**Carrés roses ou ERROR** : installe toute la collection Workshop, puis relance le jeu.",
    "**Timed out à la première connexion** : reconnecte-toi sans fermer le jeu, ça passe au 2e essai.",
    "**Le chat HRP (//) est coupé** ; « @ » ne va pas au staff : passe par **!ticket**.",
}

local function UrlValide(u)
    u = string.Trim(tostring(u or ""))
    return string.find(u, "^https?://") and u or nil
end

local function PageAide(ctx)
    local UI, S, W, x0 = ctx.UI, ctx.S, ctx.W, ctx.x0
    local cfg = A.Cfg()
    Titre(ctx, "Besoin d'aide")
    local y0 = ctx.y + S(22)
    local deux = W >= S(820)
    local ecart = S(64)
    local cwG = deux and math.floor((W - ecart) * 0.45) or W
    local xD = deux and (x0 + cwG + ecart) or x0
    local cwD = deux and (W - cwG - ecart) or W

    -- à gauche : le ticket, puis les liens
    local lead = A.Riche(UI, "Un problème avec un joueur, bloqué dans le décor, un bug ? Tape **!ticket** (ou **///**) : "
        .. "le staff reçoit ton ticket.", ST_GRAND, cwG)
    Dessin(ctx, function() A.DessinerRiche(UI, lead, x0, y0) end)
    local yG = y0 + lead.h
    local discord, collection = UrlValide(cfg.DiscordURL), UrlValide(cfg.CollectionURL)
    if discord or collection then
        local by, bx = yG + S(20), x0
        if discord then
            local b = Bouton(ctx, "Discord", "primary", "discord-logo", false, function() gui.OpenURL(discord) end)
            b:SetPos(bx, by)
            bx = bx + b:GetWide() + S(10)
        end
        if collection then
            local b = Bouton(ctx, "Collection Workshop", "secondary", "steam-logo", false, function() gui.OpenURL(collection) end)
            b:SetPos(bx, by)
        end
        yG = by + S(36)
    end

    -- à droite (ou dessous) : les problèmes fréquents
    local yD = deux and y0 or (yG + S(32))
    local yy = yD + Intitule(ctx, "warning-circle", "Problèmes fréquents", xD, yD) + S(10)
    local rangs = {}
    for i, t in ipairs(PROBLEMES) do
        local b = A.Riche(UI, t, ST_CORPS, cwD)
        rangs[i] = { b = b, y = yy }
        yy = yy + S(12) + b.h + S(12)
    end
    Dessin(ctx, function(C)
        for _, r in ipairs(rangs) do
            UI.Rect(xD, r.y, cwD, 1, C.Line)
            A.DessinerRiche(UI, r.b, xD, r.y + S(12))
        end
    end)
    ctx.y = math.max(yG, yy)
end

local CONSTRUCTEURS = {
    [A.PAGES.PREMIERS_PAS] = PagePremiersPas,
    [A.PAGES.REGLEMENT] = PageReglement,
    [A.PAGES.FRONT] = PageFront,
    [A.PAGES.TOUCHES] = PageTouches,
    [A.PAGES.AIDE] = PageAide,
}

-- Tout ce qui, dans une page, vient du serveur ou du joueur : si ça change, la page se rebâtit (vérifié
-- toutes les 2 s).
local function Signature(f)
    local page, cfg = f.page, A.Cfg()
    if page == A.PAGES.PREMIERS_PAS then
        local e = A.Etat
        return table.concat({ tostring(A.Guide()), e.etapes or 0, tostring(e.masquee), tostring(cfg.Liste),
            tostring(A.OuvrirAccueil ~= nil), A.NomTouche("F4"), A.NomTouche("E") }, "|")
    elseif page == A.PAGES.REGLEMENT then
        local t = { tostring(A.EtapeFaite("regles") or f.luSession == true), tostring(cfg.Sanctions), tostring(cfg.ReglementURL) }
        for _, r in ipairs(istable(cfg.Regles) and cfg.Regles or {}) do
            t[#t + 1] = tostring(r.texte) .. tostring(r.ref)
        end
        return table.concat(t, "|")
    elseif page == A.PAGES.FRONT then
        local d = DonneesFront()
        return table.concat({ d.mini, d.vote, d.prepa, d.hostilite, d.treve, tostring(d.apres), tostring(d.reel),
            d.nlr or "", tostring(d.rea), A.NomTouche("F3"), A.NomTouche("M"), A.NomTouche("F2"),
            A.NomTouche("ESPACE") }, "|")
    elseif page == A.PAGES.TOUCHES then
        local t = {}
        for _, l in ipairs(LignesTouches()) do
            for _, it in ipairs(l[1]) do t[#t + 1] = istable(it) and it.sep or it end
            t[#t + 1] = l[2]
        end
        return table.concat(t, "|")
    end
    return tostring(cfg.DiscordURL) .. "|" .. tostring(cfg.CollectionURL)
end

--[[---------------------------------------------------------------------------
    Fenêtre
-----------------------------------------------------------------------------]]

local function PageValide(page)
    page = tonumber(page)
    for _, o in ipairs(A.PAGES_ORDRE) do
        if o.id == page then return page end
    end
    return A.Guide() and A.PAGES.PREMIERS_PAS or A.PAGES.FRONT
end

-- (Re)bâtit la page courante : dessins figés, boutons, hauteur de défilement.
local function Construire(f)
    local pg, zone = f.pg, f.zone
    if not (IsValid(pg) and IsValid(zone)) then return end
    -- Remove ne prend effet qu'en fin d'image : caché d'abord, rien ne se superpose
    for _, enfant in ipairs(pg:GetChildren()) do
        enfant:SetVisible(false)
        enfant:Remove()
    end
    pg.blocs = {}
    local UI = f.UI
    local S = UI.S
    local marge = S(40)
    local ctx = {
        f = f, pg = pg, UI = UI, S = S,
        W = zone:GetWide() - marge * 2, x0 = marge, y = S(28), zoneH = zone:GetTall(),
    }
    local ok, err = pcall(CONSTRUCTEURS[f.page], ctx)
    if not ok then Signaler(err) end
    pg:SetTall(math.max(zone:GetTall(), math.ceil(ctx.y + S(28))))
    zone:InvalidateLayout()
    local okSig, sig = pcall(Signature, f)
    f.sig = okSig and sig or nil
end

local function Creer(UI, page, silencieux)
    local S = UI.S
    local W = math.min(S(1240), ScrW() - S(48))
    local H = math.min(S(900), ScrH() - S(48))
    local bx, by = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    local pad, hb = S(24), S(72)

    -- plein écran : le voile couvre le jeu, la boîte est centrée dedans
    local f = vgui.Create("EditablePanel")
    A.GuidePanneau = f
    f.UI = UI
    f:SetPos(0, 0)
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    if not silencieux then
        f:SetAlpha(0)
        f:AlphaTo(255, 0.2, 0)
    end
    f.verif = RealTime() + 2

    -- sec = true : tout de suite (on ouvre autre chose juste après), sinon fondu.
    function f:Fermer(sec, sansSon)
        if self.fermeture then return end
        self.fermeture = true
        if not sansSon then UI.Sound("close") end
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        if sec then
            self:Remove()
            return
        end
        self:AlphaTo(0, 0.15, 0, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    -- Onglets : boutons de la lib ; celui de la page en cours prend la teinte d'accent.
    local onglets = {}
    local function TeinterOnglets()
        local C = UI.Colors
        for _, b in ipairs(onglets) do
            if b.id == f.page then
                b:SetColors(UI.Mix(C.Surface1, C.Accent, 0.16), UI.Mix(C.Surface1, C.Accent, 0.24), C.Accent)
            else
                b:SetColors(UI.Alpha(C.Surface2, 0), C.Surface2, C.Text2)
            end
        end
    end

    function f:Aller(page)
        page = PageValide(page)
        local premiere = not IsValid(self.pg)
        self.page = page
        TeinterOnglets()
        if IsValid(self.pg) then
            self.pg:SetVisible(false)
            self.pg:Remove()
        end
        local zone = self.zone
        zone:GetVBar():SetScroll(0)
        local pg = vgui.Create("Panel", zone)
        pg:Dock(TOP)
        pg:SetTall(zone:GetTall())
        pg.Paint = function(p)
            local blocs = p.blocs
            if not blocs then return end
            local C = UI.Colors
            for i = 1, #blocs do
                local ok, err = pcall(blocs[i], C)
                if not ok then Signaler(err) end
            end
        end
        self.pg = pg
        Construire(self)
        if not premiere then
            pg:SetAlpha(0)
            pg:AlphaTo(255, 0.18, 0)
        end
    end

    function f:Reconstruire()
        Construire(self)
    end

    -- Marque à gauche (icône dans un rond, titre, aide), onglets centrés, croix à droite. Si la place manque,
    -- l'aide saute, puis le titre : les onglets ne passent jamais sous la marque.
    local r = S(18)
    local marque = { x = bx + pad, cy = by + hb / 2 }
    local titre, aide = "Guide du soldat", "Tout ce qu'il faut savoir pour débuter"
    local wTitre = math.max(UI.TextW(titre, UI.Font(20, 700)), UI.TextW(aide, UI.Font(13, 500)))
    local wSeul = UI.TextW(titre, UI.Font(20, 700))

    local croix = vgui.Create("LimuleUIIconButton", f)
    croix:SetIcon("x", 16)
    croix:SetPos(bx + W - pad - croix:GetWide(), by + math.floor((hb - croix:GetTall()) / 2))
    croix.DoClick = function() f:Fermer() end

    local ecart, somme = S(6), 0
    for i, o in ipairs(A.PAGES_ORDRE) do
        local b = vgui.Create("LimuleUIButton", f)
        b:SetLabel(A.T(o.titre))
        b:SetTall(S(34))
        b.id = o.id
        b.noClickSound = true
        b.DoClick = function()
            if f.page == o.id or f.fermeture then return end
            UI.Sound("tab")
            f:Aller(o.id)
        end
        onglets[i] = b
        somme = somme + b:GetWide() + (i > 1 and ecart or 0)
    end
    local limite = bx + W - pad - croix:GetWide() - S(16)
    local base = marque.x + r * 2
    local x
    for _, mode in ipairs({ "complete", "titre", "icone" }) do
        marque.mode = mode
        local fin = base + (mode == "complete" and (S(12) + wTitre) or (mode == "titre" and (S(12) + wSeul) or 0)) + S(24)
        x = math.max(bx + math.floor((W - somme) / 2), fin)
        if x + somme <= limite then break end
    end
    for _, b in ipairs(onglets) do
        b:SetPos(x, by + math.floor((hb - b:GetTall()) / 2))
        x = x + b:GetWide() + ecart
    end

    f.Paint = function(_, w, h)
        local C = UI.Colors
        -- voile : la couleur du thème, à l'opacité des autres menus LBDH (celle de la lib est plus dense)
        surface.SetDrawColor(UI.Alpha(C.Veil, 110))
        surface.DrawRect(0, 0, w, h)

        UI.RoundRect(bx, by, W, H, S(12), C.Line)
        UI.RoundRect(bx + 1, by + 1, W - 2, H - 2, S(12) - 1, C.Surface1)
        UI.Rect(bx + 1, by + hb, W - 2, 1, C.Line)

        UI.RoundRect(marque.x, marque.cy - r, r * 2, r * 2, r, UI.Mix(C.Surface1, C.Accent, 0.16))
        UI.DrawIcon("book-open", marque.x + r, marque.cy, 18, C.Accent)
        local tx = marque.x + r * 2 + S(12)
        if marque.mode == "complete" then
            UI.TextMid(titre, UI.Font(20, 700), tx, marque.cy - S(10), C.Text)
            UI.TextMid(aide, UI.Font(13, 500), tx, marque.cy + S(11), C.Text2)
        elseif marque.mode == "titre" then
            UI.TextMid(titre, UI.Font(20, 700), tx, marque.cy, C.Text)
        end
    end
    -- un clic sur le voile ne fait rien : la fenêtre se ferme par sa croix ou par Échap

    local zone = vgui.Create("LimuleUIScroll", f)
    zone:SetPos(bx + 1, by + hb + 1)
    zone:SetSize(W - 2, H - hb - 2)
    f.zone = zone

    f.Think = function(self)
        if self.fermeture then return end
        if RealTime() >= (self.verif or 0) then
            self.verif = RealTime() + 2
            local ok, sig = pcall(Signature, self)
            if ok and sig ~= self.sig then Construire(self) end
        end
    end

    -- La touche du menu des postes ferme le guide et ouvre le F4.
    f.OnKeyCodePressed = function(self, code)
        local nom = input.LookupBinding("gm_showspare2", true)
        local touche = nom and input.GetKeyCode and input.GetKeyCode(nom)
        if touche and touche > 0 and code == touche and LBDH and LBDH.F4 and LBDH.F4.Open then
            self:Fermer(true)
            timer.Simple(0.05, OuvrirF4)
        end
    end

    -- Échap ferme le guide au lieu d'ouvrir le menu du jeu. Retenu aussi pendant le fondu de sortie.
    hook.Add("OnPauseMenuShow", "LBDH_Accueil_Guide", function()
        if not IsValid(f) then return end
        f:Fermer()
        return false
    end)

    -- Une fenêtre rouverte pendant le fondu de l'ancienne a déjà reposé le crochet : il lui reste.
    f.OnRemove = function(self)
        if A.GuidePanneau ~= self then return end
        hook.Remove("OnPauseMenuShow", "LBDH_Accueil_Guide")
        A.GuidePanneau = nil
    end

    f:Aller(page)
    if not silencieux then UI.Sound("open") end
    return f
end

--[[---------------------------------------------------------------------------
    Fonctions publiques, crochets, commande console
-----------------------------------------------------------------------------]]

function A.GuideOuvert()
    local f = A.GuidePanneau
    return IsValid(f) and not f.fermeture
end

function A.FermerGuide()
    local f = A.GuidePanneau
    if IsValid(f) then f:Fermer() end
end

-- page = A.PAGES ; nil ou inconnue : Premiers pas pour qui suit le guide, Le front sinon.
function A.OuvrirGuide(page)
    page = PageValide(page)
    local f = A.GuidePanneau
    if IsValid(f) and not f.fermeture then
        if f.page ~= page then f:Aller(page) end
        return
    end
    local UI = A.UIv3()
    if not UI then
        A.SansLib("Le guide demande LimuleLib v3. En attendant : !ticket pour écrire au staff.")
        return
    end
    if IsValid(f) then f:Remove() end
    -- jamais deux menus plein écran l'un sur l'autre
    if LBDH and LBDH.F4 and LBDH.F4.IsOpen and LBDH.F4.IsOpen() and LBDH.F4.Close then LBDH.F4.Close() end
    Creer(UI, page)
end

-- L'état du joueur change (étape cochée, liste masquée) : la page suit.
hook.Add("LBDH_Accueil_Etat", "LBDH_Accueil_Guide", function()
    local f = A.GuidePanneau
    if IsValid(f) and not f.fermeture then f:Reconstruire() end
end)

-- Écran, échelle de l'interface, thème ou langue changés : tout a été mesuré pour l'ancien réglage, la fenêtre
-- est refaite sur la même page, sans fondu ni son.
local function Refaire()
    local f = A.GuidePanneau
    if not (IsValid(f) and not f.fermeture) or f.aRefaire then return end
    f.aRefaire = true
    timer.Simple(0, function()
        if not (IsValid(f) and not f.fermeture) then return end
        local page, lu = f.page, f.luSession
        f:Fermer(true, true)
        local UI = A.UIv3()
        if not UI then return end
        Creer(UI, page, true).luSession = lu
    end)
end
hook.Add("OnScreenSizeChanged", "LBDH_Accueil_Guide", Refaire)
hook.Add("Limule.UI.ScaleChanged", "LBDH_Accueil_Guide", Refaire)
hook.Add("Limule.UI.ThemeChanged", "LBDH_Accueil_Guide", Refaire)
hook.Add("LBDH_LangueChangee", "LBDH_Accueil_Guide", Refaire)

local NOMS_PAGES = {
    pas = A.PAGES.PREMIERS_PAS, premiers = A.PAGES.PREMIERS_PAS,
    regles = A.PAGES.REGLEMENT, reglement = A.PAGES.REGLEMENT, ["règlement"] = A.PAGES.REGLEMENT,
    front = A.PAGES.FRONT, touches = A.PAGES.TOUCHES, aide = A.PAGES.AIDE,
}

-- Sans argument, la même commande ouvre puis ferme (utile sur une touche).
concommand.Add("lbdh_guide", function(_, _, args)
    local mot = string.lower(string.Trim(args and args[1] or ""))
    if mot == "" and A.GuideOuvert() then
        A.FermerGuide()
        return
    end
    A.OuvrirGuide(NOMS_PAGES[mot] or tonumber(mot))
end, nil, "Ouvre le guide du soldat : lbdh_guide [regles | front | touches | aide].")

