-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/cl_accueil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  L'ACCUEIL DES NOUVEAUX : le client.
--
--  L'etat recu du serveur, l'attente d'un ecran libre, les polices et les
--  petites briques de dessin communes aux ecrans du parcours.
--
--  L'ENCHAINEMENT A L'ARRIVEE. Le parcours ne touche ni au journal, ni au
--  planning, ni a l'avertissement d'epilepsie, ni a la question « comment
--  nous as-tu connus » : il attend que l'ecran soit libre (aucun de ces
--  ecrans, pas de curseur) depuis quelques secondes, puis commence.
--
--  ARK_UI se charge APRES cet addon : on ne le lit qu'au dessin, jamais en
--  haut de fichier.
-- ============================================================================

if not CLIENT then return end

local A = ARK_ACCUEIL
local PHASE, ACT = A.PHASE, A.ACT

A.C = A.C or { phase = PHASE.FINI, faites = 0, requis = 0, lieux = {}, guides = {} }
local C = A.C

-- ── Echelle, couleurs, polices ──────────────────────────────────────────────

local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
A.S = S

-- Charte : l'or agit, le cyan glace (a plat) informe, le jaune est le cercle
-- des nouveaux.
A.COL = {
    OR      = Color(232, 168, 72),
    GLACE   = Color(143, 208, 255),
    GLACE_T = Color(191, 229, 255),
    TEXTE   = Color(232, 238, 246),
    MUET    = Color(146, 160, 181),
    JAUNE   = Color(242, 207, 91),
    NOIR    = Color(0, 0, 0),
    BLANC   = Color(255, 255, 255),
    ENCRE   = Color(26, 18, 6),
    VERRE   = Color(13, 17, 25),
    FILET   = Color(255, 255, 255, 23),
}
local COL = A.COL

-- Les tailles sont celles des maquettes (px web a 1080p). Une taille de police
-- GMod est la hauteur de la CELLULE Windows (ascendante + descendante), pas le
-- corps : Poppins 26 s'y affiche comme un texte web de 15 px. Le facteur de la
-- famille (OS/2 usWinAscent + usWinDescent / unitsPerEm) rend la taille juste.
local CELLULE = { ["Poppins"] = 1.762, ["Chakra Petch"] = 1.814, ["Chinese Rocks Rg"] = 1.2 }

local POLICES = {
    ARK_Accueil_Village  = { "Chinese Rocks Rg", 118, 500 },
    ARK_Accueil_Sur      = { "Poppins", 13, 700 },
    ARK_Accueil_Bienv    = { "Poppins", 26, 400 },
    ARK_Accueil_BienvB   = { "Poppins", 26, 700 },
    ARK_Accueil_Touche   = { "Chakra Petch", 16, 600 },
    ARK_Accueil_ToucheG  = { "Chakra Petch", 20, 600 },
    ARK_Accueil_Grand    = { "Poppins", 20, 600 },
    ARK_Accueil_GrandL   = { "Poppins", 20, 400 },
    ARK_Accueil_Nom      = { "Poppins", 18, 400 },
    ARK_Accueil_NomB     = { "Poppins", 18, 700 },
    ARK_Accueil_Titre    = { "Poppins", 17, 600 },
    ARK_Accueil_TitreL   = { "Poppins", 17, 400 },
    ARK_Accueil_Lieu     = { "Poppins", 16, 600 },
    ARK_Accueil_Corps    = { "Poppins", 15, 500 },
    ARK_Accueil_Texte    = { "Poppins", 14, 500 },
    ARK_Accueil_TexteB   = { "Poppins", 14, 700 },
    -- les lignes du suivi du formateur : Medium 17 (haut de la charte) et ses deux
    -- copies floues (4e valeur = blursize) pour l'ombre douce de A.TexteDoux : une
    -- serree qui borde la lettre, une plus large qui l'adoucit (flou 2 seul : trop
    -- leger sur un pave clair, banc 26/12)
    ARK_Accueil_Ligne    = { "Poppins", 17, 500 },
    ARK_Accueil_LigneFlou = { "Poppins", 17, 500, 1 },
    ARK_Accueil_LigneHalo = { "Poppins", 17, 500, 3 },
    ARK_Accueil_Petit    = { "Poppins", 13, 500 },
    ARK_Accueil_Chiffre  = { "Chakra Petch", 15, 600 },
    ARK_Accueil_Gros     = { "Chakra Petch", 30, 600 },
    ARK_Accueil_Bulle    = { "Poppins", 24, 600 },
}

local function Polices()
    for nom, d in pairs(POLICES) do
        surface.CreateFont(nom, { font = d[1], size = S(d[2] * (CELLULE[d[1]] or 1)), weight = d[3],
            blursize = d[4] and S(d[4]) or nil, antialias = true, extended = true })
    end
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_Accueil_Polices", Polices)

-- ── Briques de dessin (aucune allocation) ───────────────────────────────────

local ombre = Color(0, 0, 0, 200)
local scratch = Color(0, 0, 0)

--- Texte avec une ombre douce (lisible sur le jeu, sans bloc derriere).
function A.Texte(txt, police, x, y, col, ax, ay, alpha)
    alpha = alpha or 255
    ombre.a = 200 * alpha / 255
    draw.SimpleText(txt, police, x, y + 1, ombre, ax, ay)
    draw.SimpleText(txt, police, x + 1, y + 2, ombre, ax, ay)
    scratch.r, scratch.g, scratch.b, scratch.a = col.r, col.g, col.b, (col.a or 255) * alpha / 255
    return draw.SimpleText(txt, police, x, y, scratch, ax, ay)
end

local ombreDoux = Color(0, 0, 0, 255)

--- Une ligne du suivi : Poppins Medium, ombre douce et serree tout autour des
--- lettres (une passe floue large, deux serrees, 1 px d'ecart au plus ; deux
--- passes seules restaient trop pales sur un pave clair, banc 26/12), aucun
--- fond. Une ombre dure decalee dedoublait le trait sur un pave clair (26/12).
--- `alpha` palit le texte ; l'ombre ne descend qu'a 85 % pour une demi-teinte,
--- sinon la ligne disparait sur le pave.
function A.TexteDoux(txt, x, y, col, ax, alpha)
    alpha = alpha or 255
    ombreDoux.a = 255 * (0.7 + 0.3 * alpha / 255)
    draw.SimpleText(txt, "ARK_Accueil_LigneHalo", x, y + 1, ombreDoux, ax, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, "ARK_Accueil_LigneFlou", x, y, ombreDoux, ax, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, "ARK_Accueil_LigneFlou", x, y + 1, ombreDoux, ax, TEXT_ALIGN_CENTER)
    scratch.r, scratch.g, scratch.b, scratch.a = col.r, col.g, col.b, (col.a or 255) * alpha / 255
    return draw.SimpleText(txt, "ARK_Accueil_Ligne", x, y, scratch, ax, TEXT_ALIGN_CENTER)
end

--- Largeur d'une touche dessinee par A.Touche.
function A.LargeurTouche(txt, h, police)
    surface.SetFont(police or "ARK_Accueil_Touche")
    return math.max(h * 1.13, surface.GetTextSize(txt) + S(18))
end

--- Une touche de clavier (cadre, liseré bas plus epais). Rend sa largeur.
function A.Touche(txt, x, y, h, police, alpha)
    local UI = ARK_UI
    police = police or "ARK_Accueil_Touche"
    alpha = alpha or 255
    local w = A.LargeurTouche(txt, h, police)
    if UI then
        UI.Draw(S(6), x, y, w, h, UI.C(COL.BLANC, 20 * alpha / 255))
        UI.Out(S(6), x, y, w, h, UI.C(COL.BLANC, 72 * alpha / 255), 1)
        UI.Draw(0, x + S(4), y + h - S(2), w - S(8), S(2), UI.C(COL.BLANC, 72 * alpha / 255))
    end
    A.Texte(txt, police, x + w / 2, y + h / 2 - 1, COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, alpha)
    return w
end

--- « Prenom » leger + « NOM » gras. Rend la largeur totale.
function A.Nom(prenom, nom, polL, polG, x, y, col, ax, alpha)
    surface.SetFont(polL)
    local w1 = surface.GetTextSize(prenom .. " ")
    surface.SetFont(polG)
    local w2 = surface.GetTextSize(nom)
    local total = w1 + w2
    local x0 = x
    if ax == TEXT_ALIGN_RIGHT then x0 = x - total elseif ax == TEXT_ALIGN_CENTER then x0 = x - total / 2 end
    A.Texte(prenom, polL, x0, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
    A.Texte(nom, polG, x0 + w1, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, alpha)
    return total
end

--- « Prenom NOM » -> prenom, NOM (le serveur ecrit le nom de famille en capitales).
function A.Couper(nomComplet)
    local p, n = string.match(tostring(nomComplet or ""), "^(%S+)%s+(.+)$")
    if p then return p, n end
    return tostring(nomComplet or ""), ""
end

--- Un texte coupe a `maxW` px (« … » au bout). A faire hors du dessin.
function A.Clip(txt, police, maxW)
    txt = tostring(txt or "")
    surface.SetFont(police)
    if surface.GetTextSize(txt) <= maxW then return txt end
    local s = txt
    while #s > 1 do
        s = string.sub(s, 1, ((utf8 and utf8.offset(s, -1)) or #s) - 1)
        if surface.GetTextSize(s .. "…") <= maxW then return s .. "…" end
    end
    return "…"
end

-- ── Le coin bas droit ───────────────────────────────────────────────────────
--  Le suivi du nouveau et celui du formateur, au meme endroit et dans le meme
--  style (Slayn, 26/12 : « C'est noté en bas à droite de l'écran […] quelque
--  chose en propre, qui prend pas trop de place »). Le bas du coin est a la
--  mission en cours et aux effets actifs (cl_hud_mission.lua, cl_buff_hud.lua :
--  196 px du bas) : le suivi se pose juste au-dessus, la ou la voix commencait
--  (cl_voice.lua, 214 px), et la voix monte au-dessus de lui.
--  Slayn, 26/12 18:27, sur la version avec voile : « C'est trop visible le
--  blur […] il y a trop d'infos à l'écran […] Ça doit être beaucoup plus
--  simple ». Plus aucun fond : du texte seul, son ombre fine (A.Texte), une
--  ligne par eleve ou une seule ligne pour le nouveau.

local BAS_COIN, MARGE_COIN = 214, 32
A.LARGE_COIN = 300                   -- px a 1080p : la largeur la plus grande d'une ligne
A.PAS_COIN = 22                      -- px a 1080p : une ligne d'un suivi

--- Le bord droit et le bas du coin.
function A.Coin() return ScrW() - S(MARGE_COIN), ScrH() - S(BAS_COIN) end

--- Le haut du bloc pose dans le coin : la voix (cl_voice.lua) s'empile dessus.
--- Valable pour l'image en cours et la suivante, puis oublie.
function A.PoserPile(haut)
    ARK_HUD_PILE_DROITE, ARK_HUD_PILE_IMAGE = haut, FrameNumber()
end

--- La touche liee a une action (ark_keybindings), en capitales.
function A.ToucheDe(id, defaut)
    local k = Ark_GetKeyForAction and Ark_GetKeyForAction(id)
    if not k or k == "" then return defaut end
    return string.upper(tostring(k))
end

-- ── L'ecran libre ───────────────────────────────────────────────────────────

local ECRANS = {
    "ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
    "ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu", "ARK_PlanningCadre",
}

function A.EcranLibre()
    if _G.ARK_CINEMA_ACTIVE then return false end
    if _G.ARK_JournalOccupe and _G.ARK_JournalOccupe() then return false end
    if _G.ARK_PlanningOccupe and _G.ARK_PlanningOccupe() then return false end
    for i = 1, #ECRANS do
        if IsValid(_G[ECRANS[i]]) then return false end
    end
    if ArkCreator and IsValid(ArkCreator._frame) then return false end
    if _G.ARK_SurgeonInWorld then return false end
    if ARK_MENU and ARK_MENU.IsAnyOpen and ARK_MENU:IsAnyOpen() then return false end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return false end
    if gui.IsGameUIVisible() or vgui.CursorVisible() then return false end
    local lp = LocalPlayer()
    return IsValid(lp) and lp:Alive()
end

local CALME = 3                      -- s d'ecran libre avant de commencer
local NOM_ATTENTE = "ARK_Accueil_Attente"
local suite, libreDepuis = nil, nil

--- Lance `fn` des que l'ecran est libre depuis CALME secondes (une seule attente).
function A.QuandLibre(fn)
    suite, libreDepuis = fn, nil
    timer.Create(NOM_ATTENTE, 0.5, 0, function()
        if not suite then timer.Remove(NOM_ATTENTE) return end
        if not A.EcranLibre() then libreDepuis = nil return end
        libreDepuis = libreDepuis or CurTime()
        if CurTime() - libreDepuis < CALME then return end
        local f = suite
        suite = nil
        timer.Remove(NOM_ATTENTE)
        f()
    end)
end

function A.AnnulerAttente()
    suite = nil
    timer.Remove(NOM_ATTENTE)
end

-- ── Envoi au serveur ────────────────────────────────────────────────────────

function A.Action(act, val, bits)
    net.Start(A.NET.ACTION)
    net.WriteUInt(act, A.BITS_ACT)
    if val then net.WriteUInt(val, bits) end
    net.SendToServer()
end

-- ── L'etat ──────────────────────────────────────────────────────────────────

local function ToutArreter()
    A.AnnulerAttente()
    if A.ArreterArrivee then A.ArreterArrivee() end
    if A.ArreterMenus then A.ArreterMenus() end
    if A.ArreterSuivi then A.ArreterSuivi() end
    if A.FermerMerci then A.FermerMerci() end
end

local enCours = nil                  -- phase deja lancee chez nous

local function Appliquer()
    local ph = C.phase
    if ph == PHASE.ARRIVEE then
        if enCours ~= PHASE.ARRIVEE then
            enCours = PHASE.ARRIVEE
            -- la phase a pu changer pendant l'attente (!tuto passer, autre perso)
            A.QuandLibre(function()
                if C.phase == PHASE.ARRIVEE and A.LancerArrivee then A.LancerArrivee() end
            end)
        end
    elseif ph == PHASE.MENUS then
        if enCours ~= PHASE.MENUS then
            enCours = PHASE.MENUS
            A.QuandLibre(function()
                if C.phase == PHASE.MENUS and A.LancerMenus then A.LancerMenus(true) end
            end)
        end
    elseif ph == PHASE.DECOUVERTE then
        if enCours ~= PHASE.DECOUVERTE then A.AnnulerAttente() end
        enCours = PHASE.DECOUVERTE
        if A.ActiverSuivi then A.ActiverSuivi() end
    elseif ph == PHASE.FIN then
        enCours = PHASE.FIN
        if A.ArreterSuivi then A.ArreterSuivi() end
        -- le panneau du merci arrive par son propre message (A.NET.FIN)
    else
        enCours = nil
        ToutArreter()
    end
end

-- La liste libre (25/12) : ce qui est coche, les lieux de son village, la
-- position de chaque lieu (par id d'etape), le guide a ses cotes.
net.Receive(A.NET.ETAT, function()
    C.phase = net.ReadUInt(A.BITS_PHASE)
    if C.phase == PHASE.FINI then
        C.lieux, C.vue, C.progres = {}, nil, nil
        Appliquer()
        return
    end
    C.faites = net.ReadUInt(16)
    C.requis = net.ReadUInt(16)
    C.faction = net.ReadString()
    C.prenom = net.ReadString()
    C.nom = net.ReadString()
    C.ancien = net.ReadBool()
    -- le parcours (A.NET.PARCOURS) arrive avant : ses etapes, dans le meme ordre
    local lieux = {}
    for i = 1, net.ReadUInt(A.BITS_ETAPE) do
        local pos = net.ReadBool() and net.ReadVector() or nil
        local et = A.ETAPES[i]
        if pos and et then lieux[et.id] = pos end
    end
    C.lieux = lieux
    if net.ReadBool() then
        C.vue = { pos = net.ReadVector(), cap = net.ReadUInt(9) }
    else
        C.vue = nil
    end
    local n = net.ReadUInt(3)
    C.guides = {}
    for i = 1, n do C.guides[i] = net.ReadString() end
    if net.ReadBool() then
        C.progres = { secondes = net.ReadUInt(16), vus = net.ReadUInt(4), ensemble = net.ReadBool(), recu = CurTime() }
    else
        C.progres = nil
    end
    -- la fin attend un formateur encore sous ses seuils : les minutes, 0 = rien
    C.attente = net.ReadUInt(4)
    C.maj = CurTime()
    if A.SuiviChange then A.SuiviChange() end
    Appliquer()
end)

-- Le parcours modifie par le staff (/reperes) : il arrive avant l'etat, et a
-- tous les joueurs quand il change (le guide lit le lieu de l'etape).
net.Receive(A.NET.PARCOURS, function()
    local n = net.ReadUInt(A.BITS_ETAPE)
    local liste = {}
    for i = 1, n do
        liste[i] = { id = net.ReadUInt(A.BITS_ID), lieu = net.ReadString(), titre = net.ReadString(),
                     consigne = net.ReadString() }
    end
    A.AppliquerParcours(liste)
    if C.phase == PHASE.DECOUVERTE and A.SuiviChange then A.SuiviChange() end
    if A.ParcoursRecu then A.ParcoursRecu() end
end)

-- `!tuto`
net.Receive(A.NET.TUTO, function()
    local c = net.ReadUInt(A.BITS_TUTO)
    if c == A.TUTO.SUIVI then
        if C.phase == PHASE.DECOUVERTE then
            C.suiviCache = not C.suiviCache
            if A.SuiviChange then A.SuiviChange() end
        elseif A.LancerMenus then
            -- en phase MENUS, c'est le parcours qui reprend (sinon il resterait bloque)
            A.LancerMenus(C.phase == PHASE.MENUS)
        end
    elseif c == A.TUTO.MENUS then
        if A.LancerMenus then A.LancerMenus(C.phase == PHASE.MENUS) end
    elseif c == A.TUTO.PASSER then
        local UI = ARK_UI
        if not UI or C.phase >= PHASE.FIN then return end
        UI.Confirm({
            title = "Passer le parcours",
            text = "Tu ne verras plus les étapes de l'accueil, et la récompense est perdue.",
            confirm = "PASSER", danger = true,
            onConfirm = function() A.Action(ACT.PASSER, A.PASSER.TOUT, 2) end,
        })
    end
end)

hook.Add("ShutDown", "ARK_Accueil_Arret", ToutArreter)

