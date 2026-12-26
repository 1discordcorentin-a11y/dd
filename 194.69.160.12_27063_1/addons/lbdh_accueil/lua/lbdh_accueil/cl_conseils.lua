-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_conseils.lua
--[[ LBDH Accueil — conseils au bon moment. CLIENT.

     Une phrase, une seule fois, quand la situation arrive : première mort (NLR), première mise à terre, premier
     vote de l'actif, première hostilité, première zone de capture pendant la trêve. Un seul à la fois (file
     d'attente), à la place de la liste (x 40, y 300 en 1080p), 12 s à l'écran puis fondu. Le compte des 12 s
     s'arrête quand un menu le cache.

     Refait le 10/11 avec les primitives de LimuleLib v3 seulement : surtitre en UI.TextMid avec UI.Font aux tailles
     sûres (13, 14, 20), titre et phrases en paragraphes A.Riche (cl_style.lua : gras, touche du joueur en
     pastille), filet en UI.RoundRect, tailles en UI.S, couleur du ton lue dans UI.Colors au dessin.
     Avant : polices Windows en double, surtitre en capitales espacées, voile en maillage.
     Le style validé ne change pas : sans boîte, un filet de la couleur du ton à gauche, le texte posé sur le jeu
     avec son ombre portée. Le voile en dégradé est retiré, comme pour la liste.

     Les déclencheurs lisent l'état des autres addons sans rien y changer (ww2_nlr, lbdh_reanimation,
     lbdh_activite, lbdh_capture) : addon absent = pas de conseil, jamais d'erreur. Vérification 4 fois par seconde.

     Dessin APRÈS les autres HUD (HOOK_MONITOR_LOW, rien n'est renvoyé) : le conseil « à terre » reste lisible
     par-dessus le voile de sang. Rien avec cl_drawhud 0. Sans la lib v3 : le titre sur une ligne, police du jeu. ]]

local A = LBDH_Accueil

-- État gardé au rechargement à chaud.
local K = A.ConseilsEtat or {}
A.ConseilsEtat = K
K.file = K.file or {}     -- { id, ctx } en attente
K.avant = K.avant or {}   -- déclencheur → vrai à la vérification précédente
if K.nlrVu == nil then
    -- un NLR déjà en cours au chargement n'est pas une nouvelle mort
    K.nlrVu = Mojito and Mojito.HUD and Mojito.HUD.displayTime or false
end
A.ConseilEnCours = K.courant ~= nil

local Round, Clamp, max = math.Round, math.Clamp, math.max
local NBSP = "\194\160"   -- espace insécable : « moment : », « 35 s », « 3:05 ce soir »

-- Texte posé sur le jeu, pas sur une surface du thème : blancs et gris fixes.
local BLANC = Color(255, 255, 255)
local GRIS_NOTE = Color(170, 170, 170)
local NOTE = "Ce conseil ne s'affiche qu'une fois."

local ST_TITRE = { taille = 20, graisse = 700, interligne = 28, col = BLANC, equilibre = true }
local ST_TEXTE = { taille = 14, graisse = 500, interligne = 24, col = Color(222, 222, 222), fort = BLANC }

local DUREE = 12          -- secondes à l'écran
local ENTREE, SORTIE = 0.25, 0.6

local function Doux(t) return t * t * (3 - 2 * t) end

--[[---------------------------------------------------------------------------
    Textes, avec les vraies valeurs du serveur
-----------------------------------------------------------------------------]]

-- « 35 s », « une minute », « 1 min 30 s », « 2 minutes »
local function Duree(sec)
    sec = max(0, Round(tonumber(sec) or 0))
    if sec < 60 then return sec .. NBSP .. "s" end
    local m, s = math.floor(sec / 60), sec % 60
    if s == 0 then return m == 1 and "une minute" or (m .. NBSP .. "minutes") end
    return m .. NBSP .. "min" .. NBSP .. s .. NBSP .. "s"
end

-- « 3:05 ce soir » : le soir seulement, sinon « en ce moment ».
local function Moment()
    local h = tonumber(os.date("%H")) or 20
    if h >= 18 or h < 6 then return "ce" .. NBSP .. "soir" end
    return "en" .. NBSP .. "ce" .. NBSP .. "moment"
end

-- Le NLR suit l'effectif du camp du mort, ou la moyenne des deux camps.
local function Selon(ply)
    local cfg = WW2_NLR and WW2_NLR.Cfg and WW2_NLR.Cfg()
    if (cfg and cfg.Mode ~= "Par camp") or not A.Camp(ply) then
        return "selon le nombre de joueurs en ligne."
    end
    return "selon le nombre de joueurs de ton camp."
end

-- ton : "rouge", "or", "vert" ; sur : surtitre ; lignes : phrases en morceaux { s = texte, gras = true } /
-- { touche = "F3" } (la version anglaise connaît chaque morceau tel qu'il est écrit ici).
local function Contenu(id, ctx, ply)
    if id == "mort" then
        return {
            ton = "rouge", sur = "Première mort · NLR",
            titre = "Ne retourne pas au front avant la fin du compteur.",
            lignes = {
                { { s = "Le compteur NLR est en haut à droite" .. NBSP .. ": " },
                  { s = A.Chrono(ctx.duree), gras = true }, { s = NBSP .. Moment() .. "," } },
                { { s = Selon(ply) } },
                { { s = "Ton personnage oublie ce qu'il a vu avant sa mort." } },
            },
        }
    elseif id == "terre" then
        local cfg = LBDH_REA and LBDH_REA.Config
        local soin = Duree(cfg and tonumber(cfg.DureeReanimation) or 35)
        local sol = Duree(cfg and tonumber(cfg.DureeAuSol) or 60)
        return {
            ton = "rouge", sur = "Tu es à terre",
            titre = "Un médecin peut te relever.",
            lignes = {
                { { s = "Il maintient E pendant " .. soin .. "." } },
                { { s = "Sans soin, tu succombes au bout " .. (string.sub(sol, 1, 4) == "une " and "d'" or "de ") .. sol .. "." } },
            },
        }
    elseif id == "vote" then
        return {
            ton = "or", sur = "Vote de l'actif",
            titre = "Lance-t-on le combat" .. NBSP .. "?",
            lignes = {
                { { s = "Appuie sur " }, { touche = "F3" }, { s = " puis clique Oui ou Non," } },
                { { s = "ou tape !oui" .. NBSP .. "/" .. NBSP .. "!non." } },
            },
        }
    elseif id == "hostilite" then
        return {
            ton = "rouge", sur = "Hostilité",
            titre = "Les points se prennent maintenant.",
            lignes = {
                { { s = "Restez à plusieurs dans la zone." } },
                { { s = "Ne sors jamais seul de la base" .. NBSP .. ": 3" .. NBSP .. "minimum." } },
            },
        }
    end
    return {
        ton = "vert", sur = "Trêve · drapeau figé",
        titre = "Pas d'attaque pendant la trêve.",
        lignes = {
            { { s = "Reste dans ton secteur." } },
            { { s = "Si tu croises l'ennemi, tu tires pour te replier." } },
        },
    }
end

-- Ton du conseil -> couleur du thème (surtitre et filet).
local TONS = { rouge = "Bad", ["or"] = "Accent", vert = "Ok" }

--[[---------------------------------------------------------------------------
    Déclencheurs
-----------------------------------------------------------------------------]]

local function Phase()
    local c = LBDH_Activite and LBDH_Activite.Client
    return istable(c) and c.recu and c.phase or nil
end

local function VoteOuvert()
    local v = LBDH_Activite and LBDH_Activite.Vote
    return istable(v) and v.ouvert == true
end

local function AuSol(ply)
    return LBDH_REA ~= nil and isfunction(LBDH_REA.EstAuSol) and LBDH_REA.EstAuSol(ply) == true
end

-- Situation vraie maintenant : le conseil part quand elle DEVIENT vraie.
local TESTS = {
    { id = "terre", f = AuSol },
    { id = "vote", f = function(ply) return A.Camp(ply) ~= nil and VoteOuvert() end },
    { id = "hostilite", f = function(ply) return A.Camp(ply) ~= nil and Phase() == "hostilite" end },
    { id = "treve_zone", f = function(ply)
        return A.Camp(ply) ~= nil and Phase() == "treve" and LBDH_Capture ~= nil and LBDH_Capture.ZoneCourante ~= nil
    end },
}

-- Le conseil a-t-il encore un sens ? Sinon il s'efface (ou quitte la file
-- sans être compté : il reviendra la prochaine fois).
local PERTINENT = {
    mort = function()
        local H = Mojito and Mojito.HUD
        return H ~= nil and isnumber(H.displayTime) and H.displayTime > CurTime()
    end,
    terre = AuSol,
    vote = VoteOuvert,
    hostilite = function() return Phase() == "hostilite" end,
    treve_zone = function() return Phase() == "treve" end,
}

local function Pertinent(id, ply)
    local f = PERTINENT[id]
    if not f then return false end
    local ok, vrai = pcall(f, ply)
    return ok and vrai == true
end

-- Première mort : ww2_nlr pose Mojito.HUD.displayTime (fin) et totalDuration
-- à la réception de NLR_Message. Le conseil part à la réapparition qui suit,
-- si le compteur tourne encore.
local function Reapparition(ply)
    local H = Mojito and Mojito.HUD
    local fin = H and H.displayTime
    if isnumber(fin) and fin ~= K.nlrVu then
        K.nlrVu = fin
        if fin > CurTime() then K.nlr = { fin = fin, duree = H.totalDuration } end
    end
    local n = K.nlr
    if not n then return nil end
    if n.fin <= CurTime() then
        K.nlr = nil
        return nil
    end
    if not ply:Alive() then
        n.mort = true
        return nil
    end
    if not n.mort then return nil end
    K.nlr = nil
    return n
end

local function EnAttente(id)
    if K.courant and K.courant.id == id then return true end
    for _, f in ipairs(K.file) do
        if f.id == id then return true end
    end
    return false
end

local function Ajouter(id, ctx)
    if A.ConseilVu(id) or EnAttente(id) then return end
    K.file[#K.file + 1] = { id = id, ctx = ctx or {} }
end

local function PeutMontrer(ply)
    if not ply:Alive() or A.EcranOccupe() then return false end
    if A.AccueilOuvert and A.AccueilOuvert() then return false end
    return true
end

local function Montrer(f, ply)
    local ok, contenu = pcall(Contenu, f.id, f.ctx, ply)
    if not ok then return end
    K.courant = {
        id = f.id, contenu = contenu, alpha = 0, vu = 0,
        -- le tout premier conseil prévient qu'il ne reviendra pas
        note = (A.Etat.conseils or 0) == 0,
    }
    A.ConseilEnCours = true
    A.MarquerConseil(f.id)
    A.Son("conseil")
end

local function Terminer()
    K.courant = nil
    A.ConseilEnCours = false
end

local function Verifier()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- Pas A.Guide() : les conseils continuent après la fin de la liste. La
    -- première mort, le premier vote, la première hostilité arrivent souvent
    -- après la formation (1re mort d'un nouveau : 40 min en médiane).
    local e = A.Etat
    local actif = A.Actif() and e.recu and e.nouveau and A.Cfg().Conseils ~= false

    -- un conseil qui ne correspond plus à rien s'efface (pas l'aperçu)
    local c = K.courant
    if c and not c.apercu and not c.sortie and (not actif or not Pertinent(c.id, ply)) then c.sortie = true end

    local mort = Reapparition(ply)
    if mort and actif then
        local duree = tonumber(mort.duree) or (mort.fin - CurTime())
        Ajouter("mort", { duree = duree })
    end

    for _, t in ipairs(TESTS) do
        local ok, vrai = pcall(t.f, ply)
        vrai = ok and vrai == true
        if vrai and not K.avant[t.id] and actif then Ajouter(t.id) end
        K.avant[t.id] = vrai
    end

    -- au suivant : ce qui n'a plus de sens quitte la file, sans être compté
    if K.courant or not actif then return end
    while K.file[1] do
        local f = K.file[1]
        if A.ConseilVu(f.id) or not Pertinent(f.id, ply) then
            table.remove(K.file, 1)
        elseif PeutMontrer(ply) then
            table.remove(K.file, 1)
            Montrer(f, ply)
            return
        else
            return
        end
    end
end

local prochain = 0
hook.Add("Think", "LBDH_Accueil_Conseils", function()
    local now = RealTime()
    if now < prochain then return end
    prochain = now + 0.25
    Verifier()
end)

-- Aperçu d'un conseil pour le juger en jeu : rien n'est envoyé au serveur, rien n'est compté comme vu.
function A.ApercuConseil(id)
    if not A.CONSEIL[id] then return false end
    local ply = LocalPlayer()
    local duree = 185
    if WW2_NLR and WW2_NLR.DureePour then
        local ok, d = pcall(WW2_NLR.DureePour, ply)
        if ok and isnumber(d) and d > 0 then duree = d end
    end
    local ok, contenu = pcall(Contenu, id, { duree = duree }, ply)
    if not ok then return false end
    K.courant = { id = id, contenu = contenu, alpha = 0, vu = 0, note = true, apercu = true }
    A.ConseilEnCours = true
    A.Son("conseil")
    return true
end

--   lbdh_accueil_apercu accueil
--   lbdh_accueil_apercu liste [étapes faites, 0-6]
--   lbdh_accueil_apercu conseil mort|terre|vote|hostilite|treve_zone
concommand.Add("lbdh_accueil_apercu", function(_, _, args)
    local quoi = args[1]
    if quoi == "accueil" and A.OuvrirAccueil then
        A.OuvrirAccueil()
    elseif quoi == "liste" and A.ApercuListe then
        A.ApercuListe(tonumber(args[2]) or 1)
    elseif not (quoi == "conseil" and A.ApercuConseil(args[2] or "")) then
        print("lbdh_accueil_apercu accueil | liste [0-6] | conseil mort|terre|vote|hostilite|treve_zone")
    end
end)

--[[---------------------------------------------------------------------------
    Dessin : surtitre 13 px dans la couleur du ton, titre 20 px (lignes équilibrées), phrases 14 px,
    filet de la couleur du ton à gauche.
-----------------------------------------------------------------------------]]

-- Chaque morceau est traduit tel qu'il est écrit, puis la phrase devient un paragraphe riche.
local function Phrase(morceaux)
    local t = {}
    for _, m in ipairs(morceaux) do
        if m.touche then
            t[#t + 1] = "{" .. m.touche .. "}"
        elseif m.gras then
            t[#t + 1] = "**" .. A.T(m.s) .. "**"
        else
            t[#t + 1] = A.T(m.s)
        end
    end
    return table.concat(t)
end

-- Mise en page, refaite si l'écran, l'échelle de l'interface ou la langue changent.
local function Mise(UI, c)
    local S = UI.S
    local anglais = LBDH_Langue and LBDH_Langue.Anglais and LBDH_Langue.Anglais()
    local cle = ScrW() .. "x" .. ScrH() .. ":" .. S(1000) .. ":" .. tostring(anglais)
    local m = c.mise
    if m and m.cle == cle then return m end
    m = { cle = cle, lignes = {} }
    local largeur = S(500)
    local y = S(300)
    m.haut = y
    m.cySur = y + S(10)
    y = y + S(24)
    m.titre = A.Riche(UI, c.contenu.titre, ST_TITRE, largeur)
    m.yTitre = y
    y = y + m.titre.h + S(6)
    for _, source in ipairs(c.contenu.lignes) do
        local bloc = A.Riche(UI, Phrase(source), ST_TEXTE, largeur, true)
        m.lignes[#m.lignes + 1] = { bloc = bloc, y = y }
        y = y + bloc.h
    end
    m.bas = y + S(2)
    if c.note then m.cyNote = y + S(20) end
    c.mise = m
    return m
end

local function Dessiner(UI, c, a)
    local S, C = UI.S, UI.Colors
    local m = Mise(UI, c)
    local ton = C[TONS[c.contenu.ton] or "Bad"] or C.Bad

    local base = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(base * a)

    -- filet de la couleur du ton, du haut du surtitre au bas du texte, avec son ombre
    local fw = max(2, S(2))
    local d = max(1, S(1))
    UI.RoundRect(S(40) + d, m.haut + d, fw, m.bas - m.haut, fw, UI.Alpha(color_black, 150))
    UI.RoundRect(S(40), m.haut, fw, m.bas - m.haut, fw, ton)

    local x = S(60)
    A.TexteOmbre(UI, c.contenu.sur, UI.Font(13, 700), x, m.cySur, ton)
    A.DessinerRiche(UI, m.titre, x, m.yTitre, true)
    for _, l in ipairs(m.lignes) do
        A.DessinerRiche(UI, l.bloc, x, l.y, true)
    end
    if m.cyNote then A.TexteOmbre(UI, NOTE, UI.Font(13, 500), x, m.cyNote, GRIS_NOTE) end

    surface.SetAlphaMultiplier(base)
end

-- Sans LimuleLib v3 : le titre du conseil sur une ligne, police du jeu.
local function DessinerSansLib(c, a)
    draw.SimpleTextOutlined(A.T(c.contenu.titre), "Trebuchet24", 40, ScrH() * 300 / 1080,
        Color(255, 255, 255, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 255 * a))
end

local erreurVue = false

hook.Add("HUDPaint", "LBDH_Accueil_Conseils", function()
    local c = K.courant
    if not c or A.HudCoupe() then return end
    local ply = LocalPlayer()
    local montrer = IsValid(ply) and PeutMontrer(ply)
    local dt = RealFrameTime()
    if c.sortie then
        c.alpha = c.alpha - dt / SORTIE
        if c.alpha <= 0 then
            Terminer()
            return
        end
    else
        if montrer and c.alpha >= 0.5 then c.vu = c.vu + dt end
        c.alpha = math.Approach(c.alpha, montrer and 1 or 0, dt / ENTREE)
        if c.vu >= DUREE then c.sortie = true end
    end
    if not (montrer and c.alpha > 0.004) then return end

    local a = Doux(Clamp(c.alpha, 0, 1))
    local UI = A.UIv3()
    if not UI then
        DessinerSansLib(c, a)
        return
    end
    -- une erreur de dessin ne doit pas laisser l'écran atténué jusqu'à la fin de l'image
    local base = surface.GetAlphaMultiplier()
    local ok, err = pcall(Dessiner, UI, c, a)
    if not ok then
        surface.SetAlphaMultiplier(base)
        if not erreurVue then
            erreurVue = true
            ErrorNoHalt("[LBDH Accueil] conseil : " .. tostring(err) .. "\n")
        end
    end
end, HOOK_MONITOR_LOW)

