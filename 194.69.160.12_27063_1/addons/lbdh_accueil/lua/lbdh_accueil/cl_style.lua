-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_style.lua
--[[ LBDH Accueil — outils communs des écrans du guide. CLIENT.

     Refait le 10/11 : tous les écrans de l'addon sont dessinés avec LimuleLib v3 (Limule.UI). Ce fichier ne garde
     que ce que la lib n'a pas et que plusieurs écrans partagent, bâti sur ses primitives :
       - A.UIv3()            la lib et ses composants sont-ils là ? (sinon chaque écran se replie sans erreur) ;
       - A.T(texte)          version anglaise (lbdh_langue) d'un texte qu'on coupe ou qu'on assemble soi-même ;
       - A.Son(nom)          sons de l'interface, joués par UI.Sound ;
       - A.NomTouche(jeton)  la vraie touche du joueur pour {F4}, {E}… et A.DessinerTouche, sa pastille ;
       - A.Riche / A.DessinerRiche   paragraphe avec **gras**, ~~atténué~~ et touches {F4}, coupé à la largeur ;
       - A.TexteOmbre        texte posé sur le jeu (sans fond), avec son ombre portée.
     Avant : polices Windows créées à la main et dessinées en double, palette de l'ancienne lib (v2), maillages
     anticrénelés de lbdh_capture, dégradés par matériau, flou d'écran. Tout cela est retiré.

     Couleurs : lues dans UI.Colors au moment de dessiner (l'or de lbdh_limule3 arrive après le chargement). Un style
     de paragraphe donne donc le NOM d'une couleur du thème ("Text2"), ou une couleur fixe pour un texte posé sur
     le jeu. Tailles en UI.S, polices en UI.Font aux tailles sûres (13, 14, 20, 24). ]]

local A = LBDH_Accueil

-- Rechargement à chaud : les crochets de l'ancien style (polices et palette maison) n'ont plus lieu d'être.
hook.Remove("OnScreenSizeChanged", "LBDH_Accueil_Polices")
hook.Remove("InitPostEntity", "LBDH_Accueil_Couleurs")

--[[---------------------------------------------------------------------------
    LimuleLib v3
-----------------------------------------------------------------------------]]

local COMPOSANTS = { "LimuleUIButton", "LimuleUIIconButton", "LimuleUIScroll" }

-- Appelée à chaque image par les affichages en jeu : une fois la lib trouvée, la réponse est gardée.
local uiTrouvee
function A.UIv3()
    if uiTrouvee then return uiTrouvee end
    local L = Limule
    if not L or not L.Booted or L.BootError then return nil end
    local UI = L.UI
    if not (UI and UI.Colors and UI.Colors.Accent and UI.Colors.Veil and UI.RoundRect and UI.Rect and UI.Dot
        and UI.Font and UI.DrawIcon and UI.S and UI.Text and UI.TextMid and UI.TextMidFit and UI.TextW and UI.Wrap
        and UI.Mix
        and UI.Alpha and UI.Anim and UI.Sound) then
        return nil
    end
    for _, nom in ipairs(COMPOSANTS) do
        if not vgui.GetControlTable(nom) then return nil end
    end
    uiTrouvee = UI
    return UI
end

-- Version anglaise : elle traduit un texte au moment où il est dessiné, donc en entier. Un texte que l'on coupe en
-- lignes ou que l'on assemble (paragraphe, libellé d'un bouton de la lib) est traduit ici, avant.
function A.T(texte)
    local L = LBDH_Langue
    if L and L.T then return L.T(texte) end
    return texte
end

-- HUD coupé par le joueur (cl_drawhud 0) : les affichages en jeu de l'addon ne dessinent rien. Le moteur n'appelle
-- déjà plus HUDPaint dans ce cas ; la question est reposée ici pour que la règle ne dépende pas de lui.
local cvHUD
function A.HudCoupe()
    cvHUD = cvHUD or GetConVar("cl_drawhud")
    return cvHUD ~= nil and not cvHUD:GetBool()
end

-- Sans la lib : une ligne dans le chat (les fenêtres ne s'ouvrent pas, les affichages en jeu se taisent).
function A.SansLib(texte)
    chat.AddText(Color(210, 160, 50), "[Guide] ", color_white, texte)
end

--[[---------------------------------------------------------------------------
    Sons : ceux de la lib (réglage du joueur dans ses préférences) ; sans elle, ceux du jeu.
    Les boutons de la lib jouent leur clic tout seuls.
-----------------------------------------------------------------------------]]

local SONS = { clic = "click", ouvrir = "open", fermer = "close", etape = "success", conseil = "notif_info", fini = "success" }
local SONS_REPLI = {
    clic = "ui/buttonclick.wav", ouvrir = "ui/buttonclick.wav", fermer = "ui/buttonclickrelease.wav",
    etape = "buttons/button9.wav", conseil = "ui/buttonrollover.wav", fini = "buttons/button9.wav",
}

function A.Son(nom)
    local UI = A.UIv3()
    if UI and SONS[nom] then
        UI.Sound(SONS[nom])
    elseif SONS_REPLI[nom] then
        surface.PlaySound(SONS_REPLI[nom])
    end
end

--[[---------------------------------------------------------------------------
    Touches du joueur
-----------------------------------------------------------------------------]]

-- Jeton → commande liée + touche par défaut. F2 et H sont lues en dur par leurs addons (ww2_squads, talk-modes) :
-- pas de bind à chercher.
A.JETONS = {
    F4 = { bind = "gm_showspare2", defaut = "F4" },
    F3 = { bind = "gm_showspare1", defaut = "F3" },
    F2 = { defaut = "F2" },
    E = { bind = "+use", defaut = "E" },
    M = { defaut = "M" },
    ESPACE = { bind = "+jump", defaut = "SPACE" },
    TAB = { bind = "+showscores", defaut = "TAB" },
    H = { defaut = "H" },
    X = { bind = "+voicerecord", defaut = "X" },
    Y = { bind = "messagemode", defaut = "Y" },
    C = { bind = "+menu_context", defaut = "C" },
}

-- Noms des touches tels qu'on les lit sur un clavier français, en casse normale. Les autres gardent le nom du
-- moteur en capitales : c'est le nom gravé sur la touche (F4, E, KP_5), pas un libellé.
local NOMS_CLES = {
    MOUSE1 = "Clic gauche", MOUSE2 = "Clic droit", MOUSE3 = "Clic molette", MOUSE4 = "Souris 4", MOUSE5 = "Souris 5",
    SPACE = "Espace", TAB = "Tab", SHIFT = "Maj", RSHIFT = "Maj droite", CTRL = "Ctrl", RCTRL = "Ctrl droit",
    ALT = "Alt", RALT = "Alt Gr", ENTER = "Entrée", BACKSPACE = "Retour arrière", CAPSLOCK = "Verr. maj",
    INS = "Inser", DEL = "Suppr",
}

function A.NomCle(nom)
    nom = string.upper(tostring(nom or ""))
    return NOMS_CLES[nom] or nom
end

function A.NomTouche(jeton)
    local j = A.JETONS[jeton]
    if not j then return jeton end
    if j.bind then
        local k = input.LookupBinding(j.bind, true)
        if k and k ~= "" then return A.NomCle(k) end
    end
    return A.NomCle(j.defaut)
end

-- Pastille d'une touche : fond de la couleur d'accent, nom en gras. Haute de S(20), centrée sur cy.
function A.LargeurTouche(UI, nom)
    return math.max(UI.S(22), UI.TextW(nom, UI.Font(13, 700)) + UI.S(12))
end

function A.DessinerTouche(UI, nom, x, cy, w)
    local S, C = UI.S, UI.Colors
    local h = S(20)
    UI.RoundRect(x, math.Round(cy - h / 2), w, h, S(5), C.Accent)
    UI.TextMid(nom, UI.Font(13, 700), x + w / 2, cy, C.OnAccent, TEXT_ALIGN_CENTER)
end

--[[---------------------------------------------------------------------------
    Texte posé sur le jeu : centré à l'œil sur cy, ombre portée (pas de fond). Renvoie sa largeur.
-----------------------------------------------------------------------------]]

function A.TexteOmbre(UI, txt, police, x, cy, col, ax)
    local d = math.max(1, UI.S(1))
    UI.TextMid(txt, police, x + d, cy + d, UI.Alpha(color_black, 190 * (col.a or 255) / 255), ax)
    return UI.TextMid(txt, police, x, cy, col, ax)
end

--[[---------------------------------------------------------------------------
    Paragraphe riche : **gras**, ~~atténué~~, {F4} en touche, \n = saut de ligne. Une commande du chat en gras
    (**!guide**, **/name**) est écrite en chasse fixe (UI.Font mono), dans la couleur du gras.

    st = { taille = 14, graisse = 500, interligne = 22 (px du repère 1080p),
           col = "Text2", fort = "Text", attenue = "Text3"   (nom dans UI.Colors, ou couleur fixe),
           equilibre = true (lignes de longueurs voisines) }
    A.Riche(UI, texte, st, largeur)        -> bloc { lignes, h, w } ; le texte est traduit en entier d'abord
    A.Riche(UI, texte, st, largeur, true)  -> texte déjà traduit (assemblé par l'appelant)
    A.DessinerRiche(UI, bloc, x, y, ombre) -> dessine ; ombre = texte posé sur le jeu
    Coupé une fois (à la mise en page), dessiné tel quel ensuite : les mots voisins de même style sont réunis.
-----------------------------------------------------------------------------]]

local NBSP = "\194\160"
local LIEN = "\1" -- espace insécable, le temps de couper le texte en mots
A.NBSP = NBSP

-- La ponctuation double et les guillemets ne commencent jamais une ligne.
local function Lier(texte)
    texte = string.gsub(texte, NBSP, LIEN)
    texte = string.gsub(texte, " ([:;!%?])([ \n])", LIEN .. "%1%2")
    texte = string.gsub(texte, " ([:;!%?])$", LIEN .. "%1")
    texte = string.gsub(texte, "\194\171 ", "\194\171" .. LIEN)
    texte = string.gsub(texte, " \194\187", LIEN .. "\194\187")
    return texte
end

-- Mots = listes de morceaux { t, s } (texte, style) ou { touche } ; { saut = true }.
local function Analyser(texte)
    texte = Lier(texte)
    local mots, mot, buf = {}, {}, {}
    local style
    local function Pousser()
        if #buf > 0 then
            -- dessiné avec une espace ordinaire : le mot, lui, reste entier
            mot[#mot + 1] = { t = (string.gsub(table.concat(buf), LIEN, " ")), s = style }
            buf = {}
        end
    end
    local function FinMot()
        Pousser()
        if #mot > 0 then
            mots[#mots + 1] = mot
            mot = {}
        end
    end
    local i, n = 1, #texte
    while i <= n do
        local c = string.sub(texte, i, i)
        local d = string.sub(texte, i, i + 1)
        if c == " " then
            FinMot()
            i = i + 1
        elseif c == "\n" then
            FinMot()
            mots[#mots + 1] = { saut = true }
            i = i + 1
        elseif d == "**" then
            Pousser()
            style = style ~= "fort" and "fort" or nil
            i = i + 2
        elseif d == "~~" then
            Pousser()
            style = style ~= "attenue" and "attenue" or nil
            i = i + 2
        else
            local a, b, jeton
            if c == "{" then a, b, jeton = string.find(texte, "^{(%u[%u%d]*)}", i) end
            if a then
                Pousser()
                mot[#mot + 1] = { touche = jeton }
                i = b + 1
            else
                buf[#buf + 1] = c
                i = i + 1
            end
        end
    end
    FinMot()
    return mots
end

local function Couper(mots, esp, largeur)
    local lignes, ligne, lw = {}, {}, 0
    local function Fermer()
        lignes[#lignes + 1] = ligne
        ligne, lw = {}, 0
    end
    for _, m in ipairs(mots) do
        if m.saut then
            Fermer()
        else
            if #ligne > 0 and lw + esp + m.w > largeur then Fermer() end
            if #ligne > 0 then lw = lw + esp end
            ligne[#ligne + 1] = m
            lw = lw + m.w
        end
    end
    if #ligne > 0 then Fermer() end
    return lignes
end

-- Lignes équilibrées : la plus petite largeur qui garde le même nombre de lignes.
local function Equilibrer(mots, esp, largeur)
    local lignes = Couper(mots, esp, largeur)
    if #lignes < 2 then return lignes end
    local bas, haut = 0, largeur
    for _ = 1, 10 do
        local milieu = (bas + haut) / 2
        if #Couper(mots, esp, milieu) <= #lignes then haut = milieu else bas = milieu end
    end
    return Couper(mots, esp, haut)
end

function A.Riche(UI, texte, st, largeur, dejaTraduit)
    texte = tostring(texte or "")
    if not dejaTraduit then texte = A.T(texte) end
    local S = UI.S
    local taille = st.taille or 14
    local polices = { fort = UI.Font(taille, 700), code = UI.Font(13, 500, { mono = true }) }
    local fN = UI.Font(taille, st.graisse or 500)
    local esp = UI.TextW("a a", fN) - UI.TextW("aa", fN)
    local m1 = math.max(1, S(1)) -- marge de chaque côté d'une touche

    local mots = Analyser(texte)
    for _, m in ipairs(mots) do
        if not m.saut then
            local w = 0
            for _, pc in ipairs(m) do
                if pc.touche then
                    pc.nom = A.NomTouche(pc.touche)
                    pc.w = A.LargeurTouche(UI, pc.nom)
                    w = w + pc.w + m1 * 2
                else
                    -- une commande du chat en gras passe en chasse fixe : en gras, le « ! » se lit comme un « l »
                    if pc.s == "fort" and string.find(pc.t, "^[!/][%w_/]*$") then pc.s = "code" end
                    pc.w = UI.TextW(pc.t, polices[pc.s] or fN)
                    w = w + pc.w
                end
            end
            m.w = w
        end
    end

    local lignes = {}
    local wmax = 0
    for i, ligne in ipairs(st.equilibre and Equilibrer(mots, esp, largeur) or Couper(mots, esp, largeur)) do
        -- morceaux à dessiner : texte de même style réuni, touches à part
        local traits, x, cur = {}, 0, nil
        local function Vider()
            if not cur then return end
            cur.w = UI.TextW(cur.t, polices[cur.s] or fN)
            cur.x = x
            x = x + cur.w
            traits[#traits + 1] = cur
            cur = nil
        end
        for j, m in ipairs(ligne) do
            for k, pc in ipairs(m) do
                local espace = j > 1 and k == 1
                if pc.touche then
                    Vider()
                    if espace then x = x + esp end
                    traits[#traits + 1] = { touche = pc.nom, x = x + m1, w = pc.w }
                    x = x + pc.w + m1 * 2
                elseif cur and cur.s == pc.s then
                    cur.t = cur.t .. (espace and " " or "") .. pc.t
                else
                    Vider()
                    if espace then x = x + esp end
                    cur = { t = pc.t, s = pc.s }
                end
            end
        end
        Vider()
        lignes[i] = { traits = traits, w = x }
        wmax = math.max(wmax, x)
    end

    local lh = S(st.interligne or math.Round(taille * 1.55))
    return { lignes = lignes, st = st, fN = fN, polices = polices, lh = lh, h = #lignes * lh, w = wmax }
end

local function Couleur(C, c, defaut)
    if isstring(c) then return C[c] or C[defaut] end
    return c or C[defaut]
end

function A.DessinerRiche(UI, bloc, x, y, ombre)
    local C, st = UI.Colors, bloc.st
    local col = Couleur(C, st.col, "Text2")
    local fort = Couleur(C, st.fort or st.col, "Text")
    local attenue = Couleur(C, st.attenue, "Text3")
    for i, ligne in ipairs(bloc.lignes) do
        local cy = y + (i - 1) * bloc.lh + bloc.lh / 2
        for _, t in ipairs(ligne.traits) do
            if t.touche then
                A.DessinerTouche(UI, t.touche, x + t.x, cy, t.w)
            else
                local c = (t.s == "fort" or t.s == "code") and fort or (t.s == "attenue" and attenue or col)
                local police = bloc.polices[t.s] or bloc.fN
                if ombre then
                    A.TexteOmbre(UI, t.t, police, x + t.x, cy, c)
                else
                    UI.TextMid(t.t, police, x + t.x, cy, c)
                end
            end
        end
    end
end

-- Commandes du chat en gras (« !ticket », « /name ») dans un texte.
function A.GrasCommandes(t)
    t = string.gsub(t, "^([!/][%w_]+)", "**%1**")
    t = string.gsub(t, "([%s%(])([!/][%w_]+)", "%1**%2**")
    return t
end

