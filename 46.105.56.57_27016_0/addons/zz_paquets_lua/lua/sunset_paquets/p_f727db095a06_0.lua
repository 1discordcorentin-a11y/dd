-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_f727db095a06.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_playerload/lua/","sunset_playerload/client/cl_interfaces_lua.lua",[=[
--[[
    Sunset PlayerLoad - Interface Lua (clients 32 bits)

    Même écran que la version DHTML (cl_interfaces.lua) : accueil, écran de
    chargement et pop-up "jeu en 32 bits", dessinés en VGUI avec le kit
    SunsetUI (opti_lib_sunsetlibrary). Choisi par CreateMenuPanel quand
    SunsetUI.UseLua() : client 32 bits, ou "sunset_ui_lua 1" pour tester
    depuis un client 64 bits. En 32 bits, le navigateur Chromium du DHTML
    plein écran ne trouve plus assez de mémoire et fait crasher le jeu.

    - Le cadre plein écran reste SPL.MainMenu, opaque, fond peint dessus : le
      hook RenderScene (cl_network) et le fondu AlphaTo marchent comme avant.
    - Les appels Lua -> JS deviennent des méthodes du cadre :
      vFrame:SPLProgress / SPLData / SPLDone / SPLShowLoading / SPLClose.
    - Les actions (Rejoindre, liens utiles, AFK auto) appellent le même code
      Lua que le pont JS : SPL:BeginLoading, SPL.Config.Buttons[i].fcFunction.
    - Données : le même payload que le HTML (BuildPayload de cl_interfaces).

    sh_spl_loader inclut ce fichier AVANT la librairie Sunset : SunsetUI est
    lu à l'ouverture du menu (InitKit), jamais au chargement du fichier.
]]

SPL = SPL or {}

-- Kit SunsetUI (renseigné par InitKit à l'ouverture)
local SUI, C, R
local mGradL, mGradR, mGradU, mGradD

local function InitKit()
    SUI = SunsetUI
    C = SUI.Col
    R = SUI.R
    -- Sens des VTF : L opaque à gauche, R à droite, U en haut, D en bas
    mGradL, mGradR = SUI.Mat.GradL, SUI.Mat.GradR
    mGradU, mGradD = SUI.Mat.GradU, SUI.Mat.GradD
end

-- Version Lua de l'écran ? (client 32 bits ou "sunset_ui_lua 1")
function SPL:UseLuaMenu()
    return istable(SunsetUI) and isfunction(SunsetUI.UseLua) and SunsetUI.UseLua() == true
end

-- ============================================
-- COULEURS (créées une seule fois)
-- ============================================

-- Fond (#bg du CSS)
local cBgTop     = Color(14, 18, 40)          -- #0e1228
local cBgMid     = Color(10, 13, 28)          -- #0a0d1c
local cBgBot     = Color(8, 9, 15)            -- #08090f
local cHazeTop   = Color(26, 33, 66)          -- #1a2142 (voile du haut)
local cHazeBot   = Color(18, 15, 34)          -- #120f22 (voile du bas)
local cOrb1      = Color(255, 122, 72)        -- halo orange (#orb1)
local cOrb2      = Color(120, 80, 255)        -- halo violet (#orb2)
local cVignette  = Color(0, 0, 0, 55)

-- Accueil / chargement
local cGlowAcc   = Color(255, 99, 79)         -- teinte des ombres du dégradé
local cWhite18   = Color(255, 255, 255, 46)   -- pastille de l'icône "play"
local cWhite85   = Color(255, 255, 255, 217)  -- flèche du bouton
local cSheen     = Color(255, 255, 255, 102)  -- reflet de la barre (.4)
local cTrack     = Color(255, 255, 255, 15)   -- fond de la barre (.06)
local cChipBg    = Color(255, 194, 75, 18)    -- pastille AFK (.07)
local cChipLine  = Color(255, 194, 75, 64)    -- (.25)
local cWarnIco   = Color(255, 194, 75, 204)   -- icône d'avertissement (.8)
local cGreenBg   = Color(46, 230, 168, 26)    -- pastille "terminé" (.1)
local cGreenLine = Color(46, 230, 168, 115)   -- (.45)
local cDiscordL  = Color(88, 101, 242, 166)   -- lien Discord survolé
local cDiscordT  = Color(182, 189, 255)
local cDiscordS  = Color(88, 101, 242)
local cAmberL    = Color(255, 194, 75, 140)   -- lien Boutique survolé

-- Pop-up 32 bits (liserés pré-mélangés sur la carte)
local cOverlay   = Color(4, 6, 14, 184)
local cM32Top    = Color(21, 26, 51)          -- #151a33
local cM32Bot    = Color(13, 17, 34)          -- #0d1122
local cM32Line   = Color(91, 76, 58)          -- rgba(255,194,75,.3)
local cIcoBg     = Color(49, 46, 54)          -- rgba(255,194,75,.12)
local cIcoLine   = Color(119, 97, 61)         -- rgba(255,194,75,.42)
local cTagBg     = Color(49, 34, 58)          -- rgba(255,93,108,.12)
local cTagLine   = Color(115, 53, 74)         -- rgba(255,93,108,.4)

-- Reproduction de la fenêtre de lancement Steam
local cStwBg     = Color(34, 37, 44)          -- #22252c
local cStwLine   = Color(52, 54, 61)          -- rgba(255,255,255,.08)
local cStwList   = Color(26, 29, 35)          -- #1a1d23
local cStwSel    = Color(28, 39, 53)          -- rgba(42,127,212,.1) sur la liste
local cStwTxt    = Color(199, 208, 221)       -- #c7d0dd
local cStwX      = Color(107, 114, 128)       -- #6b7280
local cStwLbl    = Color(123, 145, 168)       -- #7b91a8
local cStwBlue   = Color(26, 159, 255)        -- #1a9fff
local cStwBtn    = Color(61, 68, 80)          -- #3d4450
local cStwPlay   = Color(42, 127, 212)        -- #2a7fd4

-- ============================================
-- POLICES (peu de combinaisons : partagées avec le reste du kit)
-- ============================================

local tFontDefs = {
    label = { "Bold", 0.95 },      -- sur-titre, liens utiles, bouton OK, titre Steam
    join  = { "Bold", 1.15 },      -- bouton principal
    caps  = { "Bold", 0.7 },       -- "LIENS UTILES", étiquette "32 BITS"
    tiny  = { "Bold", 0.62 },      -- libellé de la fenêtre Steam
    small = { "Bold", 0.8 },       -- compteur i / n, numéros, boutons Steam
    time  = { "Bold", 0.84 },      -- temps restant avant l'AFK
    info  = { "SemiBold", 0.84 },  -- pastille AFK, avertissement bas de page
    step  = { "SemiBold", 0.92 },  -- étapes du pop-up 32 bits
    title = { "Bold", 1.5 },       -- titre d'étape, pourcentage, titre du pop-up
    body  = { "Medium", 0.9 },     -- description d'étape, texte du pop-up
    mono  = { "Medium", 0.78 },    -- nom du modèle, note, texte Steam
    logo  = { "Bold", 4.2 },       -- nom du serveur si le logo manque (accueil)
    logoS = { "Bold", 2 },         -- idem, écran de chargement
}
local tFontCache = {}

local function F(sKey)
    local sFont = tFontCache[sKey]
    if sFont then return sFont end
    local t = tFontDefs[sKey]
    sFont = SUI.Font(t[1], t[2])
    tFontCache[sKey] = sFont
    return sFont
end

hook.Add("OnScreenSizeChanged", "SPL:LuaFonts", function()
    tFontCache = {}
end)

-- ============================================
-- TEXTES ET PETITS HELPERS
-- ============================================

-- Étapes du chargement (identiques au JS)
local STAGES = {
    [1] = { "Chargement des modèles", "Préparation des modèles pour votre expérience de jeu..." },
    [2] = { "Synchronisation des données", "Synchronisation de vos données avec le serveur..." },
    [3] = { "Chargement terminé !", "Téléportation en ville..." },
}

-- Sons de l'interface (mêmes clés que gmod.PlaySound côté JS)
local function Snd(sKey)
    SPL:PlaySound(sKey == "hover" and "ButtonHover" or "ButtonClick")
end

-- Icône d'un lien utile d'après son nom (btnIcon côté JS)
local function BtnIcon(sName)
    sName = string.lower(sName or "")
    if sName:find("disc", 1, true) then return "msg" end
    if sName:find("work", 1, true) then return "tool" end
    if sName:find("bout", 1, true) or sName:find("shop", 1, true) then return "cart" end
    return "external"
end

-- Un caractère UTF-8
local CHARPAT = "[\1-\127\194-\244][\128-\191]*"

local function EaseOut(t)
    t = math.Clamp(t, 0, 1)
    local u = 1 - t
    return 1 - u * u * u
end

-- Retour élastique (cubic-bezier à dépassement du CSS)
local function EaseBack(t, s)
    t = math.Clamp(t, 0, 1)
    local u = t - 1
    return 1 + (s + 1) * u * u * u + s * u * u
end

local function EaseSine(t)
    return (1 - math.cos(math.pi * t)) / 2
end

-- 0 -> 1 -> 0 (animations CSS "alternate")
local function PingPong(f)
    f = f % 2
    return f > 1 and 2 - f or f
end

-- Entrée en cascade des blocs de l'accueil (.hero>* : rise .6s)
local function Rise(fT, fDelay)
    return EaseOut((fT - fDelay) / 0.6)
end

-- Pas de ligne de SUI.DrawLines (même calcul)
local function LineStep(sFont, fLineH)
    local _, iH = SUI.TextSize("Ag", sFont)
    return math.Round(iH * fLineH)
end

-- Couleur du dégradé d'accent à la position f (0 = gauche, 1 = droite)
local function AccentAt(f, out)
    if f <= 0.45 then return SUI.LerpColor(f / 0.45, C.Acc1, C.Acc2, out) end
    return SUI.LerpColor((f - 0.45) / 0.55, C.Acc2, C.Acc3, out)
end

-- Texte espacé (letter-spacing du CSS) et/ou coloré lettre par lettre
-- (texte en dégradé) : la mise en page est calculée une fois, le dessin ne
-- fait que parcourir les tables.
local function BuildSpaced(sText, sFont, iSpacing, bGrad)
    surface.SetFont(sFont)
    local t = { sFont = sFont, tChars = {}, tX = {}, iW = 0, iH = draw.GetFontHeight(sFont) }
    local tW = {}
    local x = 0
    for sChar in string.gmatch(tostring(sText or ""), CHARPAT) do
        local iCW = surface.GetTextSize(sChar)
        local n = #t.tChars + 1
        t.tChars[n], t.tX[n], tW[n] = sChar, x, iCW
        x = x + iCW + iSpacing
    end
    t.iW = math.max(0, x - iSpacing)

    if bGrad and t.iW > 0 then
        t.tCols = {}
        for i = 1, #t.tChars do
            local c = AccentAt(math.Clamp((t.tX[i] + tW[i] / 2) / t.iW, 0, 1), Color(0, 0, 0))
            c.r, c.g, c.b = math.Round(c.r), math.Round(c.g), math.Round(c.b)
            t.tCols[i] = c
        end
    end
    return t
end

local function DrawSpaced(t, x, y, cColor, iAlignX, iAlignY)
    if iAlignX == TEXT_ALIGN_CENTER then x = x - t.iW / 2
    elseif iAlignX == TEXT_ALIGN_RIGHT then x = x - t.iW end
    if iAlignY == TEXT_ALIGN_CENTER then y = y - t.iH / 2
    elseif iAlignY == TEXT_ALIGN_BOTTOM then y = y - t.iH end
    x, y = math.Round(x), math.Round(y)

    surface.SetFont(t.sFont)
    local tCols = t.tCols
    if not tCols then surface.SetTextColor(cColor) end
    for i = 1, #t.tChars do
        if tCols then surface.SetTextColor(tCols[i]) end
        surface.SetTextPos(x + t.tX[i], y)
        surface.DrawText(t.tChars[i])
    end
end

-- Dégradé d'accent sur un rectangle (sans arrondi : pas de stencil)
local function AccentRect(x, y, w, h)
    if w <= 0 or h <= 0 then return end
    surface.SetDrawColor(C.Acc2)
    surface.DrawRect(x, y, w, h)
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(C.Acc1)
    surface.DrawTexturedRect(x, y, w, h)
    surface.SetMaterial(mGradR)
    surface.SetDrawColor(C.Acc3)
    surface.DrawTexturedRect(x, y, w, h)
end

-- Halo doux (box-shadow) : boîtes arrondies empilées. fAlpha (0-255) est
-- l'opacité au bord de l'élément, qui décroît sur iLayers * iStep pixels.
local function Glow(r, x, y, w, h, c, fAlpha, iLayers, iStep, iOffY)
    do return end -- halos/lueurs retires (empilement de boites = bandes visibles en jeu)
    if fAlpha < 1 then return end
    local a = fAlpha / iLayers
    iOffY = iOffY or 0
    for i = iLayers, 1, -1 do
        local e = i * iStep
        draw.RoundedBox(r + e, x - e, y - e + iOffY, w + e * 2, h + e * 2, SUI.Alpha(c, a))
    end
end

-- ============================================
-- BARRE DE PROGRESSION (masque arrondi + reflet)
-- Paramètres en variables du module : pas de closure créée à chaque image.
-- ============================================

local tFill = { r = 0, x = 0, y = 0, w = 0, h = 0, fSheen = 0 }

local function FillMask()
    draw.RoundedBox(tFill.r, tFill.x, tFill.y, tFill.w, tFill.h, color_white)
end

local function FillRender()
    local b = tFill
    AccentRect(b.x, b.y, b.w, b.h)

    -- .sheen : bande claire (30% -> 50% -> 70%) qui traverse le remplissage
    local iHalf = math.max(1, math.Round(b.w * 0.2))
    local cx = math.Round(b.x + b.w * (-0.5 + 2 * b.fSheen))
    surface.SetDrawColor(cSheen)
    surface.SetMaterial(mGradR)
    surface.DrawTexturedRect(cx - iHalf, b.y, iHalf, b.h)
    surface.SetMaterial(mGradL)
    surface.DrawTexturedRect(cx, b.y, iHalf, b.h)
end

-- ============================================
-- FOND ANIMÉ
-- Un radial-gradient du CSS = UN polygone en éventail (surface.DrawPoly
-- dessine un triangle fan depuis le 1er sommet) : centre en u = 0 (opaque),
-- bord en u = 1 (transparent), texturé avec vgui/gradient-l. L'interpolation
-- des UV dans chaque triangle donne un fondu radial linéaire et lisse : pas
-- d'anneaux visibles, une seule passe de remplissage, aucun render target.
-- ============================================

local SEG = 48
local tSin, tCos = {}, {}
for i = 0, SEG do
    -- même sens de parcours que Sunset:DrawDisc (sens horaire à l'écran)
    local a = math.rad(-i * 360 / SEG)
    tSin[i + 1] = math.sin(a)
    tCos[i + 1] = math.cos(a)
end

-- u un peu en retrait des bords : évite que le filtrage bilinéaire ne
-- mélange les deux extrémités de la texture (liseré opaque sur le bord)
local U_IN, U_OUT = 0.01, 0.99

-- cColor + iAlpha = couleur au centre ; fRX, fRY = rayon où elle s'annule
local function NewRadial(cColor, iAlpha, fRX, fRY)
    local g = { fRX = fRX, fRY = fRY, c = Color(cColor.r, cColor.g, cColor.b, iAlpha) }
    g.tPoly = { { x = 0, y = 0, u = U_IN, v = 0.5 } }
    for i = 1, SEG + 1 do
        g.tPoly[i + 1] = { x = 0, y = 0, u = U_OUT, v = 0.5 }
    end
    return g
end

-- Sommets recalculés seulement quand le centre bouge (pas d'allocation)
local function DrawRadial(g, cx, cy)
    cx, cy = math.Round(cx), math.Round(cy)
    if g.iX ~= cx or g.iY ~= cy then
        local t = g.tPoly
        t[1].x, t[1].y = cx, cy
        for i = 1, SEG + 1 do
            local p = t[i + 1]
            p.x = cx + tSin[i] * g.fRX
            p.y = cy + tCos[i] * g.fRY
        end
        g.iX, g.iY = cx, cy
    end
    surface.SetMaterial(mGradL)
    surface.SetDrawColor(g.c)
    surface.DrawPoly(g.tPoly)
end

-- ============================================
-- FENÊTRE STEAM DESSINÉE (pop-up 32 bits)
-- ============================================

local function DrawSteam(x, y, S)
    local w, p = S.w, S.p
    SUI.Shadow(R(0.6), x, y, w, S.h, R(0.6))
    SUI.BoxStroke(R(0.6), x, y, w, S.h, cStwBg, cStwLine)

    -- Titre + croix
    local yy = y + p
    draw.SimpleText("Garry's Mod", F("label"), x + p, yy + S.iTitleH / 2, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    local iX = R(0.8)
    SUI.DrawIcon("x", x + w - p - iX, math.Round(yy + (S.iTitleH - iX) / 2), iX, cStwX)
    yy = yy + S.iTitleH + R(0.9)

    DrawSpaced(S.tLbl, x + p, yy, cStwLbl, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    yy = yy + S.tLbl.iH + R(0.5)

    -- Liste des options de lancement
    local lx, lw = x + p, w - p * 2
    draw.RoundedBox(R(0.35), lx, yy, lw, S.iListH, cStwList)
    local ox, ow = lx + R(0.5), lw - R(1)
    local oy = yy + R(0.5)
    local iRad = R(0.85)
    local iRadR = math.floor(iRad / 2)

    -- "Jouer à Garry's Mod"
    local cy = oy + S.iOptH / 2
    draw.RoundedBox(iRadR, ox + R(0.6), math.Round(cy - iRad / 2), iRad, iRad, C.White)
    draw.SimpleText("Jouer à Garry's Mod", F("mono"), ox + R(0.6) + iRad + R(0.6), cy, cStwTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- "Play Garry's Mod (64-bit)" : sélectionnée, cerclée d'ambre
    oy = oy + S.iOptH
    cy = oy + S.iOptH / 2
    local r = R(0.3)
    draw.RoundedBox(r + 1, ox - 1, oy - 1, ow + 2, S.iOptH + 2, C.Gold)
    draw.RoundedBox(math.max(r - 1, 0), ox + 1, oy + 1, ow - 2, S.iOptH - 2, cStwSel)
    local rx = ox + R(0.6)
    draw.RoundedBox(iRadR, rx, math.Round(cy - iRad / 2), iRad, iRad, C.White)
    local iIn = iRad - R(0.18) * 2
    draw.RoundedBox(math.floor(iIn / 2), rx + R(0.18), math.Round(cy - iIn / 2), iIn, iIn, cStwBlue)
    draw.SimpleText("Play Garry's Mod (64-bit)", F("small"), rx + iRad + R(0.6), cy, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    yy = yy + S.iListH + R(0.8)

    -- Case "Toujours utiliser cette option" (cochée, cerclée d'ambre)
    local iBox = R(0.95)
    local rb = R(0.2)
    cy = yy + S.iChkH / 2
    local bx, by = x + p, math.Round(cy - iBox / 2)
    draw.RoundedBox(rb + 4, bx - 4, by - 4, iBox + 8, iBox + 8, C.Gold)
    draw.RoundedBox(rb + 2, bx - 2, by - 2, iBox + 4, iBox + 4, cStwBg)
    draw.RoundedBox(rb, bx, by, iBox, iBox, cStwBlue)
    SUI.DrawIconC("check", bx + iBox / 2, by + iBox / 2, R(0.65), C.White)
    draw.SimpleText("Toujours utiliser cette option", F("mono"), bx + iBox + R(0.6), cy, cStwTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    yy = yy + S.iChkH + R(1.1)

    -- Boutons "Jouer" (cerclé d'ambre) / "Annuler"
    local rr = R(0.25)
    local fx = math.Round(x + (w - S.iFootW) / 2)
    draw.RoundedBox(rr + 4, fx - 4, yy - 4, S.iPlayW + 8, S.iBtnH + 8, C.Gold)
    draw.RoundedBox(rr + 2, fx - 2, yy - 2, S.iPlayW + 4, S.iBtnH + 4, cStwBg)
    draw.RoundedBox(rr, fx, yy, S.iPlayW, S.iBtnH, cStwPlay)
    draw.SimpleText("Jouer", F("small"), fx + S.iPlayW / 2, yy + S.iBtnH / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    fx = fx + S.iPlayW + R(0.6)
    draw.RoundedBox(rr, fx, yy, S.iCancelW, S.iBtnH, cStwBtn)
    draw.SimpleText("Annuler", F("small"), fx + S.iCancelW / 2, yy + S.iBtnH / 2, cStwTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ============================================
-- CONSTRUCTION DE L'ÉCRAN
-- vFrame : le cadre plein écran créé par CreateMenuPanel (SPL.MainMenu)
-- tData  : le payload du HTML (BuildPayload)
-- ============================================

function SPL:BuildLuaMenu(vFrame, tData)

    InitKit()
    tData = istable(tData) and tData or {}
    -- Avertissement "menu 32 bits" (kit SunsetUI)
    if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(vFrame) end

    local W, H = vFrame:GetWide(), vFrame:GetTall()
    local fNow0 = RealTime()
    local iLift = 3 -- marge haute des boutons (translateY(-2px) au survol)
    local cTmpIco = Color(0, 0, 0)

    local tButtons = istable(tData.buttons) and tData.buttons or {}
    local tAfk = (istable(tData.afk) and (tonumber(tData.afk.delay) or 0) > 0) and tData.afk or nil

    -- État de l'écran ("state" côté JS)
    local st = {
        sView = (tData.view == "loading") and "load" or "home",
        bStarted = false,
        bClosing = false,
        iStage = 0,
        fStageT = fNow0,
        fTarget = 0,
        fShown = 0,
        fDataT0 = 0,
        fDataDur = 0,
        sCnt = "",
        sModel = "",
        fHome = 0,
        fLoad = 0,
        fOn1 = 0, fDone1 = 0, fOn2 = 0, fDone2 = 0, fLine = 0,
        fHeroT0 = fNow0,
        bNoLogo = not isstring(tData.logo) or tData.logo == "",
        fLogoWait = fNow0 + 2.5,
    }

    -- Logo : en cache dans data/sunset_ui dès la 2e connexion. S'il n'arrive
    -- pas (lien mort, pas un PNG/JPG), le nom du serveur s'affiche à la place.
    if not st.bNoLogo then
        st.mLogo = SUI.WebMaterial(tData.logo, function(m) st.mLogo = m end)
    end

    local function DrawLogo(cx, y, iMaxW, iH, bSmall)
        if st.mLogo then
            SUI.DrawMaterialContain(st.mLogo, cx - iMaxW / 2, y, iMaxW, iH)
            return
        end
        if not st.bNoLogo and RealTime() < st.fLogoWait then return end

        -- polices du repli créées seulement si le logo manque
        local t = bSmall and st.tLogoS or st.tLogoL
        if not t then
            if bSmall then
                t = BuildSpaced(tData.server or "", F("logoS"), R(0.12), true)
                st.tLogoS = t
            else
                t = BuildSpaced(tData.server or "", F("logo"), R(0.252), true)
                st.tLogoL = t
            end
        end
        DrawSpaced(t, cx, y + iH / 2, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- ------------------------------------------------------------------
    -- Fond (calculé pour la taille de l'écran)
    -- ------------------------------------------------------------------
    local tBg = {
        iSplit = math.Round(H * 0.6),
        -- radial-gradient(ellipse at 50% -20% / 50% 120%) : voiles fixes
        gHazeTop = NewRadial(cHazeTop, 255, W * 0.389, H * 0.933),
        gHazeBot = NewRadial(cHazeBot, 255, W * 0.424, H * 1.018),
        -- #orb1 / #orb2 : .16 / .15 au centre, transparents à 68 % du rayon
        gOrb1 = NewRadial(cOrb1, 41, R(25), R(25)),
        gOrb2 = NewRadial(cOrb2, 38, R(26.9), R(26.9)),
        iOrb1X = R(10), iOrb1Y = R(8),
        iOrb2X = W - R(10), iOrb2Y = H - R(8),
        iDriftX = R(4), iDriftY = R(3),
        iVigW = math.Round(W * 0.25), iVigH = math.Round(H * 0.3),
        iGridCX = math.Round(W / 2), iGridCY = math.Round(H * 0.45),
        tGridV = {}, tGridH = {},
        tParts = {},
        iPartRise = R(7),
    }

    -- Grille : masque radial du CSS (plein jusqu'à 15 %, nul à 75 %)
    local function GridMask(d) return math.Clamp((0.75 - d) / 0.6, 0, 1) end
    local iGrid = math.max(R(3.2), 8)
    for x = 0, W, iGrid do
        local a = math.Round(8 * GridMask(math.abs(x - tBg.iGridCX) / (W * 0.707)))
        if a > 0 then tBg.tGridV[#tBg.tGridV + 1] = { x = x, c = SUI.Alpha(C.White, a) } end
    end
    for y = 0, H, iGrid do
        local a = math.Round(8 * GridMask(math.abs(y - tBg.iGridCY) / (H * 0.778)))
        if a > 0 then tBg.tGridH[#tBg.tGridH + 1] = { y = y, c = SUI.Alpha(C.White, a) } end
    end

    -- Particules (mêmes formules que le JS, moins nombreuses)
    for i = 0, 15 do
        local iS = math.max(2, R(0.12 + (i % 4) * 0.05))
        tBg.tParts[i + 1] = {
            x = math.Round(((i * 37 + 13) % 100) / 100 * W),
            y = math.Round((18 + (i * 53) % 72) / 100 * H),
            iS = iS,
            iHalo = iS + R(0.5),
            fDur = 7 + (i % 7) * 1.7,
            fDelay = i * 1.3,
        }
    end

    -- Avertissement bas de page
    local tWarn
    if isstring(tData.warning) and tData.warning ~= "" then
        local iI = R(0.95)
        local iTW, iTH = SUI.TextSize(tData.warning, F("info"))
        tWarn = { sText = tData.warning, iI = iI, iTW = iTW, iH = math.max(iI, iTH) }
        tWarn.iTotal = iI + R(0.55) + iTW
    end

    local function PaintFrame(_, w, h)
        local fNow = RealTime()

        -- Dégradé vertical de base (opaque : le monde n'est pas rendu derrière)
        surface.SetDrawColor(cBgMid)
        surface.DrawRect(0, 0, w, h)
        surface.SetMaterial(mGradU)
        surface.SetDrawColor(cBgTop)
        surface.DrawTexturedRect(0, 0, w, tBg.iSplit)
        surface.SetMaterial(mGradD)
        surface.SetDrawColor(cBgBot)
        surface.DrawTexturedRect(0, tBg.iSplit, w, h - tBg.iSplit)

        -- Voiles haut / bas
        DrawRadial(tBg.gHazeTop, w / 2, -0.2 * h)
        DrawRadial(tBg.gHazeBot, w / 2, 1.2 * h)

        -- Halos qui dérivent (16 s / 19 s, aller-retour)
        local e1 = EaseSine(PingPong(fNow / 16))
        local e2 = EaseSine(PingPong(fNow / 19))
        DrawRadial(tBg.gOrb1, tBg.iOrb1X + e1 * tBg.iDriftX, tBg.iOrb1Y + e1 * tBg.iDriftY)
        DrawRadial(tBg.gOrb2, tBg.iOrb2X - e2 * tBg.iDriftX, tBg.iOrb2Y - e2 * tBg.iDriftY)

        -- Grille (chaque trait s'efface vers les bords)
        local iCX, iCY = tBg.iGridCX, tBg.iGridCY
        local tV, tH = tBg.tGridV, tBg.tGridH
        surface.SetMaterial(mGradD)
        for i = 1, #tV do
            surface.SetDrawColor(tV[i].c)
            surface.DrawTexturedRect(tV[i].x, 0, 1, iCY)
        end
        surface.SetMaterial(mGradU)
        for i = 1, #tV do
            surface.SetDrawColor(tV[i].c)
            surface.DrawTexturedRect(tV[i].x, iCY, 1, h - iCY)
        end
        surface.SetMaterial(mGradR)
        for i = 1, #tH do
            surface.SetDrawColor(tH[i].c)
            surface.DrawTexturedRect(0, tH[i].y, iCX, 1)
        end
        surface.SetMaterial(mGradL)
        for i = 1, #tH do
            surface.SetDrawColor(tH[i].c)
            surface.DrawTexturedRect(iCX, tH[i].y, w - iCX, 1)
        end

        -- Particules qui montent (floaty)
        local tParts = tBg.tParts
        for i = 1, #tParts do
            local p = tParts[i]
            local f = ((fNow + p.fDelay) % p.fDur) / p.fDur
            local fOp
            if f < 0.25 then
                fOp = f / 0.25 * 0.6
            elseif f < 0.6 then
                fOp = 0.6 - (f - 0.25) / 0.35 * 0.25
            else
                fOp = 0.35 * (1 - (f - 0.6) / 0.4)
            end
            local y = math.Round(p.y - tBg.iPartRise * f)
            draw.RoundedBox(math.floor(p.iHalo / 2), p.x - math.floor(p.iHalo / 2), y - math.floor(p.iHalo / 2), p.iHalo, p.iHalo, SUI.Alpha(C.White, 26 * fOp))
            draw.RoundedBox(math.floor(p.iS / 2), p.x - math.floor(p.iS / 2), y - math.floor(p.iS / 2), p.iS, p.iS, SUI.Alpha(C.White, 102 * fOp))
        end

        -- Vignette
        surface.SetDrawColor(cVignette)
        surface.SetMaterial(mGradL)
        surface.DrawTexturedRect(0, 0, tBg.iVigW, h)
        surface.SetMaterial(mGradR)
        surface.DrawTexturedRect(w - tBg.iVigW, 0, tBg.iVigW, h)
        surface.SetMaterial(mGradU)
        surface.DrawTexturedRect(0, 0, w, tBg.iVigH)
        surface.SetMaterial(mGradD)
        surface.DrawTexturedRect(0, h - tBg.iVigH, w, tBg.iVigH)

        -- Avertissement (#warn, sur les deux vues)
        if tWarn then
            local y = h - R(1.7) - tWarn.iH
            local x = math.Round((w - tWarn.iTotal) / 2)
            SUI.DrawIcon("alert", x, math.Round(y + (tWarn.iH - tWarn.iI) / 2), tWarn.iI, cWarnIco)
            draw.SimpleText(tWarn.sText, F("info"), x + tWarn.iI + R(0.55), y + tWarn.iH / 2, C.Muted2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- ------------------------------------------------------------------
    -- Vues
    -- ------------------------------------------------------------------
    local vHome = vgui.Create("DPanel", vFrame)
    vHome:SetPos(0, 0)
    vHome:SetSize(W, H)
    vHome:SetAlpha(0)

    local vLoad = vgui.Create("DPanel", vFrame)
    vLoad:SetPos(0, 0)
    vLoad:SetSize(W, H)
    vLoad:SetAlpha(0)
    vLoad:SetMouseInputEnabled(false)

    -- ==================================================================
    -- ACCUEIL
    -- ==================================================================
    local L = { iRise = R(1.1) }
    L.tEye = BuildSpaced(SUI.Upper(tData.welcome or ""), F("label"), R(0.414))
    if L.tEye.iW == 0 then L.tEye.iH = 0 end
    L.iLogoH, L.iLogoW = R(7.5), R(32)
    L.sJoin = tostring(tData.joinLabel or "Rejoindre")
    L.iJoinTW = SUI.TextSize(L.sJoin, F("join"))
    L.iJoinW = R(1.4) + R(2.2) + R(0.9) + L.iJoinTW + R(0.9) + R(1) + R(2.4)
    L.iJoinH = R(1.05) * 2 + R(2.2)
    L.tOr = BuildSpaced(SUI.Upper("Liens utiles"), F("caps"), R(0.154))
    L.iSbH = R(0.78) * 2 + draw.GetFontHeight(F("label")) + 2

    -- Pastille AFK : "texte avant %s" <MM:SS> "texte après"
    if tAfk then
        local sText = tostring(tAfk.text or "%s")
        local iPos = string.find(sText, "%s", 1, true)
        L.sAfkA = iPos and sText:sub(1, iPos - 1) or sText
        L.sAfkB = iPos and (sText:sub(iPos + 2):gsub("%%s", "")) or ""
        L.iAfkAW = SUI.TextSize(L.sAfkA, F("info"))
        L.iAfkBW = L.sAfkB ~= "" and SUI.TextSize(L.sAfkB, F("info")) or 0
        -- largeur fixe pour MM:SS (chiffres tabulaires en CSS) : pas de tremblement
        local iDigit = 0
        for i = 0, 9 do iDigit = math.max(iDigit, (SUI.TextSize(tostring(i), F("time")))) end
        L.iSlot = iDigit * 4 + SUI.TextSize(":", F("time"))
        L.iAfkI = R(0.95)
        L.iChipH = R(0.6) * 2 + math.max(L.iAfkI, draw.GetFontHeight(F("info"))) + 2
        L.iChipW = 2 + R(1.15) * 2 + L.iAfkI + R(0.6) + L.iAfkAW + R(0.25) + L.iSlot + R(0.25) + L.iAfkBW

        st.fAfkEnd = fNow0 + tonumber(tAfk.delay)
        st.iAfkLeft = -1
        st.sAfkTime = "--:--"
    end

    -- Colonne centrée (flex column du .hero)
    local iTotal = L.tEye.iH + R(1.2) + L.iLogoH + R(2.4) + L.iJoinH
    if #tButtons > 0 then iTotal = iTotal + R(1.9) + L.tOr.iH + R(1) + L.iSbH end
    if tAfk then iTotal = iTotal + R(2) + L.iChipH end

    local y = math.Round((H - iTotal) / 2)
    L.yEye = y
    y = y + L.tEye.iH + R(1.2)
    L.yLogo = y
    y = y + L.iLogoH + R(2.4)
    L.yJoin = y
    y = y + L.iJoinH
    if #tButtons > 0 then
        y = y + R(1.9)
        L.yOr = y
        y = y + L.tOr.iH + R(1)
        L.ySb = y
        y = y + L.iSbH
    end
    if tAfk then
        y = y + R(2)
        L.yChip = y
    end

    -- Bouton principal "Rejoindre la ville"
    local vJoin = vgui.Create("DButton", vHome)
    vJoin:SetText("")
    vJoin:SetSize(L.iJoinW, L.iJoinH + iLift)
    vJoin.iX, vJoin.iY = math.Round((W - L.iJoinW) / 2), L.yJoin - iLift
    vJoin:SetPos(vJoin.iX, vJoin.iY + L.iRise)
    vJoin:SetAlpha(0)
    vJoin.fHover = 0

    function vJoin:OnCursorEntered() Snd("hover") end

    function vJoin:DoClick()
        Snd("click")
        vFrame:StartLoading(false)
    end

    function vJoin:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 12)
        local f = self.fHover
        local oy = iLift - math.Round(2 * f)
        local bh = h - iLift
        local r = R(1)

        SUI.Accent(r, 0, oy, w, bh)
        if f > 0 then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.White, 26 * f)) end
        if self:IsDown() then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.Black, 22)) end

        local cy = oy + bh / 2
        local x = R(1.4)
        local iBox = R(2.2)
        draw.RoundedBox(R(0.65), x, math.Round(cy - iBox / 2), iBox, iBox, cWhite18)
        SUI.DrawIconC("play", x + iBox / 2, cy, R(1), C.White)
        x = x + iBox + R(0.9)
        draw.SimpleText(L.sJoin, F("join"), x, cy, C.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + L.iJoinTW + R(0.9) + math.Round(R(0.3) * f)
        SUI.DrawIcon("chevr", x, math.Round(cy - R(0.5)), R(1), cWhite85)
        return true
    end

    -- Liens utiles (Discord, Workshop, Boutique...)
    local tSbStyles = {
        discord  = { cLine = cDiscordL, cTxt = cDiscordT, cShadow = cDiscordS, iShadow = 64 },
        boutique = { cLine = cAmberL, cTxt = C.Gold, cShadow = C.Gold, iShadow = 46 },
        default  = { cLine = C.Stroke2, cTxt = C.Txt },
    }

    local tSbPanels = {}
    if #tButtons > 0 then
        local iGap = R(0.8)
        local tRow, iRowW = {}, -iGap
        for i, tBtn in ipairs(tButtons) do
            local sName = tostring(tBtn.name or "")
            local iTW = SUI.TextSize(sName, F("label"))
            local iW = 2 + R(1.2) * 2 + R(1.05) + R(0.65) + iTW + R(0.65) + R(0.8)
            tRow[i] = { tBtn = tBtn, sName = sName, iTW = iTW, iW = iW }
            iRowW = iRowW + iW + iGap
        end

        local x = math.Round((W - iRowW) / 2)
        for i, t in ipairs(tRow) do
            local vSb = vgui.Create("DButton", vHome)
            vSb:SetText("")
            vSb:SetSize(t.iW, L.iSbH + iLift)
            vSb.iX, vSb.iY = x, L.ySb - iLift
            vSb:SetPos(vSb.iX, vSb.iY + L.iRise)
            vSb:SetAlpha(0)
            vSb.fHover = 0
            vSb.sLabel = t.sName
            vSb.iTextW = t.iTW
            vSb.sIcon = BtnIcon(t.sName)
            vSb.iIdx = t.tBtn.idx
            vSb.tStyle = tSbStyles[string.lower(tostring(t.tBtn.type or "default"))] or tSbStyles.default
            vSb.cTmpBg = Color(0, 0, 0)
            vSb.cTmpLine = Color(0, 0, 0)
            vSb.cTmpTxt = Color(0, 0, 0)
            vSb.cTmpExt = Color(0, 0, 0)

            function vSb:OnCursorEntered() Snd("hover") end

            -- Même code que le pont JS gmod.Action(idx)
            function vSb:DoClick()
                Snd("click")
                local tBtn = SPL.Config.Buttons[math.floor(tonumber(self.iIdx) or 0)]
                if tBtn and not tBtn.bIsJoinButton and isfunction(tBtn.fcFunction) then
                    tBtn.fcFunction()
                end
            end

            function vSb:Paint(w, h)
                self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 12)
                local f = self.fHover
                local tStyle = self.tStyle
                local oy = iLift - math.Round(2 * f)
                local bh = h - iLift
                local r = R(0.8)

                draw.RoundedBox(r, 0, oy, w, bh, SUI.LerpColor(f, C.Card, C.Card2, self.cTmpBg))
                SUI.Outline(r, 0, oy, w, bh, SUI.LerpColor(f, C.Stroke, tStyle.cLine, self.cTmpLine))

                local cTxt = SUI.LerpColor(f, C.Muted, tStyle.cTxt, self.cTmpTxt)
                local cy = oy + bh / 2
                local x = 1 + R(1.2)
                local iI = R(1.05)
                SUI.DrawIcon(self.sIcon, x, math.Round(cy - iI / 2), iI, cTxt)
                x = x + iI + R(0.65)
                draw.SimpleText(self.sLabel, F("label"), x, cy, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                x = x + self.iTextW + R(0.65)

                -- icône "lien externe" à 40 % (couleur tampon : cTxt change à chaque image)
                local cE = self.cTmpExt
                cE.r, cE.g, cE.b, cE.a = cTxt.r, cTxt.g, cTxt.b, 102
                local iE = R(0.8)
                SUI.DrawIcon("external", x, math.Round(cy - iE / 2), iE, cE)
                return true
            end

            tSbPanels[#tSbPanels + 1] = vSb
            x = x + t.iW + iGap
        end
    end

    -- Entrée en cascade des boutons (les textes sont décalés dans Paint)
    function vHome:Think()
        if self.bRiseDone then return end
        local t = RealTime() - st.fHeroT0
        local e = Rise(t, 0.28)
        vJoin:SetPos(vJoin.iX, vJoin.iY + math.Round((1 - e) * L.iRise))
        vJoin:SetAlpha(255 * e)
        e = Rise(t, 0.46)
        for i = 1, #tSbPanels do
            local v = tSbPanels[i]
            v:SetPos(v.iX, v.iY + math.Round((1 - e) * L.iRise))
            v:SetAlpha(255 * e)
        end
        if t > 1.2 then self.bRiseDone = true end
    end

    function vHome:Paint(w, h)
        local fNow = RealTime()
        local t = fNow - st.fHeroT0
        local fBase = surface.GetAlphaMultiplier()
        local cx = w / 2

        -- "BIENVENUE SUR"
        local e = Rise(t, 0.08)
        if e > 0 and L.tEye.iW > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            DrawSpaced(L.tEye, cx, L.yEye + (1 - e) * L.iRise, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        -- Logo (ou nom du serveur)
        e = Rise(t, 0.16)
        if e > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            DrawLogo(cx, L.yLogo + (1 - e) * L.iRise, L.iLogoW, L.iLogoH, false)
        end

        -- Ombre + halo "respirant" (2,6 s) du bouton principal, sous le bouton
        e = Rise(t, 0.28)
        if e > 0 then
            surface.SetAlphaMultiplier(fBase * e)
            local jx, jy = vJoin:GetPos()
            local jw, jh = vJoin:GetSize()
            local oy = jy + iLift - math.Round(2 * vJoin.fHover)
            jh = jh - iLift
            local r = R(1)
            Glow(r, jx, oy, jw, jh, cGlowAcc, 40, 4, R(0.5), R(0.9))
            local b = EaseSine(PingPong(fNow / 1.3))
            local fSc = 0.97 + 0.07 * b
            local gw, gh = jw * fSc + 6, jh * fSc + 6
            Glow(r + 3, jx + (jw - gw) / 2, oy + (jh - gh) / 2, gw, gh, cGlowAcc, 255 * (0.3 + 0.35 * b) * 0.22, 4, R(0.28), 0)
        end

        if L.yOr then
            -- "LIENS UTILES" entre deux traits
            e = Rise(t, 0.38)
            if e > 0 then
                surface.SetAlphaMultiplier(fBase * e)
                local yy = math.Round(L.yOr + (1 - e) * L.iRise)
                local iLineW = R(6)
                local iHalf = math.Round(L.tOr.iW / 2)
                local yLine = yy + math.Round(L.tOr.iH / 2)
                surface.SetDrawColor(C.Stroke2)
                surface.SetMaterial(mGradR)
                surface.DrawTexturedRect(cx - iHalf - R(1) - iLineW, yLine, iLineW, 1)
                surface.SetMaterial(mGradL)
                surface.DrawTexturedRect(cx + iHalf + R(1), yLine, iLineW, 1)
                DrawSpaced(L.tOr, cx, yy, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end

            -- Ombre colorée des liens Discord / Boutique au survol
            e = Rise(t, 0.46)
            for i = 1, #tSbPanels do
                local v = tSbPanels[i]
                if v.tStyle.cShadow and v.fHover > 0.01 then
                    surface.SetAlphaMultiplier(fBase * e)
                    local vx, vy = v:GetPos()
                    local vw, vh = v:GetSize()
                    Glow(R(0.8), vx, vy + iLift - math.Round(2 * v.fHover), vw, vh - iLift, v.tStyle.cShadow, v.tStyle.iShadow * v.fHover, 3, R(0.4), R(0.4))
                end
            end
        end

        -- Pastille du compte à rebours AFK
        if tAfk then
            e = Rise(t, 0.56)
            if e > 0 then
                surface.SetAlphaMultiplier(fBase * e)
                local x = math.Round(cx - L.iChipW / 2)
                local yy = math.Round(L.yChip + (1 - e) * L.iRise)
                local r = math.floor(L.iChipH / 2)
                draw.RoundedBox(r, x, yy, L.iChipW, L.iChipH, cChipBg)
                SUI.Outline(r, x, yy, L.iChipW, L.iChipH, cChipLine)
                local cy = yy + L.iChipH / 2
                x = x + 1 + R(1.15)
                SUI.DrawIcon("clock", x, math.Round(cy - L.iAfkI / 2), L.iAfkI, C.Gold)
                x = x + L.iAfkI + R(0.6)
                draw.SimpleText(L.sAfkA, F("info"), x, cy, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                x = x + L.iAfkAW + R(0.25)
                draw.SimpleText(st.sAfkTime, F("time"), x + L.iSlot / 2, cy, C.Gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if L.sAfkB ~= "" then
                    draw.SimpleText(L.sAfkB, F("info"), x + L.iSlot + R(0.25), cy, C.Gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end

        surface.SetAlphaMultiplier(fBase)
    end

    -- ==================================================================
    -- CHARGEMENT
    -- ==================================================================
    local LL = {
        iBoxW = math.min(R(40), math.floor(W * 0.88)),
        iLogoH = R(4.2),
        iLogoW = R(18),
        iTitleH = draw.GetFontHeight(F("title")),
        iDescH = draw.GetFontHeight(F("body")),
        iBarH = R(1.05),
        iDot = R(2.5),
        iDone = R(5),
        tPct = {},
    }
    LL.iBase = LL.iLogoH + R(2.2) + LL.iTitleH + R(0.45) + LL.iDescH + R(2.1) + LL.iTitleH + R(0.55) + LL.iBarH + R(0.8) + R(1.8)
    -- "i / n" aligné sur la ligne de base du pourcentage
    LL.iCntDrop = math.Round((LL.iTitleH - draw.GetFontHeight(F("small"))) * 0.22)
    -- "0%" à "100%" en dégradé, mis en page une fois
    for i = 0, 100 do
        LL.tPct[i] = BuildSpaced(i .. "%", F("title"), 0, true)
    end

    -- Pastille d'étape (.stepDot : neutre / en cours / terminée)
    local function DrawDot(x, y, s, sIcon, fOn, fDone)
        local r = math.floor(s / 2)
        if fOn > 0.01 then Glow(r, x, y, s, s, cGlowAcc, 115 * fOn, 3, R(0.3), R(0.35)) end
        draw.RoundedBox(r, x, y, s, s, C.Card2)
        SUI.Outline(r, x, y, s, s, C.Stroke)
        if fOn > 0.01 then SUI.Accent(r, x, y, s, s, nil, 255 * fOn) end
        if fDone > 0.01 then
            draw.RoundedBox(r, x, y, s, s, SUI.Alpha(C.Green, 31 * fDone))
            SUI.Outline(r, x, y, s, s, SUI.Alpha(C.Green, 115 * fDone))
        end

        local iI = R(1.05)
        if fDone > 0.5 then
            SUI.DrawIconC("check", x + s / 2, y + s / 2, iI, C.Green)
        else
            SUI.DrawIconC(sIcon, x + s / 2, y + s / 2, iI, SUI.LerpColor(fOn, C.Muted2, C.White, cTmpIco))
        end
    end

    function vLoad:Paint(w, h)
        local fNow = RealTime()
        local bDone = st.iStage >= 3
        local iTotal = LL.iBase + (bDone and (LL.iDone + R(1.4)) or (LL.iDot + R(1.5)))
        local y = math.Round((h - iTotal) / 2)
        local cx = math.Round(w / 2)
        local x0 = cx - math.floor(LL.iBoxW / 2)

        DrawLogo(cx, y, LL.iLogoW, LL.iLogoH, true)
        y = y + LL.iLogoH + R(2.2)

        if bDone then
            -- Coche verte (pop .5s), remplace les étapes
            local e = EaseBack((fNow - st.fStageT) / 0.5, 1.5)
            local s = math.max(2, math.Round(LL.iDone * (0.4 + 0.6 * e)))
            local r = math.floor(s / 2)
            local dx, dy = cx - r, math.Round(y + (LL.iDone - s) / 2)
            local fBase = surface.GetAlphaMultiplier()
            surface.SetAlphaMultiplier(fBase * math.Clamp(e, 0, 1))
            Glow(r, dx, dy, s, s, C.Green, 64, 4, R(0.45), 0)
            draw.RoundedBox(r, dx, dy, s, s, cGreenBg)
            SUI.Outline(r, dx, dy, s, s, cGreenLine)
            SUI.DrawIconC("check", cx, dy + s / 2, math.Round(R(2.2) * s / LL.iDone), C.Green)
            surface.SetAlphaMultiplier(fBase)
            y = y + LL.iDone + R(1.4)
        else
            -- Modèles -> données
            local s = LL.iDot
            local iLine = R(4.5)
            local x = cx - math.floor((s * 2 + R(0.7) * 2 + iLine) / 2)
            DrawDot(x, y, s, "box", st.fOn1, st.fDone1)
            local lx, ly = x + s + R(0.7), y + math.floor(s / 2) - 1
            surface.SetDrawColor(C.Stroke)
            surface.DrawRect(lx, ly, iLine, 2)
            AccentRect(lx, ly, math.Round(iLine * st.fLine), 2)
            DrawDot(lx + iLine + R(0.7), y, s, "db", st.fOn2, st.fDone2)
            y = y + s + R(1.5)
        end

        local tStage = STAGES[st.iStage] or STAGES[1]
        draw.SimpleText(tStage[1], F("title"), cx, y, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + LL.iTitleH + R(0.45)
        draw.SimpleText(tStage[2], F("body"), cx, y, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        y = y + LL.iDescH + R(2.1)

        -- Pourcentage + compteur
        DrawSpaced(LL.tPct[math.Clamp(math.floor(st.fShown), 0, 100)], x0, y, nil, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        if st.sCnt ~= "" then
            draw.SimpleText(st.sCnt, F("small"), x0 + LL.iBoxW, y + LL.iTitleH - LL.iCntDrop, C.Muted2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
        y = y + LL.iTitleH + R(0.55)

        -- Barre lissée + reflet
        local bw, bh = LL.iBoxW, LL.iBarH
        local r = math.floor(bh / 2)
        draw.RoundedBox(r, x0, y, bw, bh, cTrack)
        SUI.Outline(r, x0, y, bw, bh, C.Stroke)
        local fw = math.Round((bw - 2) * st.fShown / 100)
        if fw >= 2 then
            tFill.x, tFill.y, tFill.w, tFill.h = x0 + 1, y + 1, fw, bh - 2
            tFill.r = math.min(math.floor((bh - 2) / 2), math.floor(fw / 2))
            tFill.fSheen = (fNow % 1.5) / 1.5
            Sunset:DrawStencilMask(FillMask, FillRender)
        end
        y = y + bh + R(0.8)

        -- Fichier en cours de préchargement
        if st.sModel ~= "" then
            local sF = F("mono")
            local sTxt = SUI.Ellipsis(st.sModel, sF, bw - R(1.4))
            local tw, th = SUI.TextSize(sTxt, sF)
            local mw, mh = tw + R(1.4), th + R(0.56)
            local mx, my = cx - math.floor(mw / 2), math.Round(y + (R(1.8) - mh) / 2)
            draw.RoundedBox(R(0.5), mx, my, mw, mh, C.Card)
            SUI.Outline(R(0.5), mx, my, mw, mh, C.Stroke)
            draw.SimpleText(sTxt, sF, cx, my + mh / 2, C.Muted2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ==================================================================
    -- POP-UP "JEU EN 32 BITS"
    -- ==================================================================
    local vM32

    local function HideM32()
        if not IsValid(vM32) or vM32.bHiding then return end
        vM32.bHiding = true
        vM32:SetMouseInputEnabled(false)
        vM32:AlphaTo(0, 0.15, 0, function()
            if IsValid(vM32) then vM32:Remove() end
        end)
    end

    local function ShowM32(d)
        local sBtn = tostring(d.btn or "J'ai compris")
        local iDelay = math.floor(tonumber(d.delay) or 0)

        -- Mise en page (calculée une fois)
        local M = {}
        local cw = math.min(R(60), math.floor(W * 0.92))
        local px = R(1.8)

        -- En-tête : icône, titre, étiquette
        M.iIco = R(2.8)
        M.tTag = BuildSpaced(SUI.Upper("32 bits"), F("caps"), R(0.082))
        M.iTagW = M.tTag.iW + R(0.7) * 2 + 2
        M.iTagH = M.tTag.iH + R(0.3) * 2 + 2
        M.tTitle = SUI.Wrap(tostring(d.title or ""), F("title"), cw - px * 2 - M.iIco - R(1) - M.iTagW - R(1))
        M.iTitleH = #M.tTitle * LineStep(F("title"), 1)
        M.yHead = R(1.5)
        M.iHeadH = math.max(M.iIco, M.iTitleH, M.iTagH)
        local yy = M.yHead + M.iHeadH

        -- Texte
        yy = yy + R(1)
        M.yTxt = yy
        local sText = tostring(d.text or "")
        M.tTxt = sText ~= "" and SUI.Wrap(sText, F("body"), cw - px * 2) or {}
        yy = yy + #M.tTxt * LineStep(F("body"), 1.3)

        -- Fenêtre Steam (colonne gauche)
        local S = { w = R(24), p = R(1) }
        S.iTitleH = draw.GetFontHeight(F("label"))
        local sLbl = SUI.Upper("Sélectionnez une option de lancement (2)")
        S.tLbl = BuildSpaced(sLbl, F("tiny"), R(0.062))
        if S.tLbl.iW > S.w - S.p * 2 then S.tLbl = BuildSpaced(sLbl, F("tiny"), 0) end
        S.iOptH = R(0.55) * 2 + draw.GetFontHeight(F("small"))
        S.iListH = R(0.5) * 2 + S.iOptH * 2
        S.iChkH = R(0.2) * 2 + math.max(R(0.95), draw.GetFontHeight(F("mono")))
        S.iBtnH = R(0.45) * 2 + draw.GetFontHeight(F("small"))
        S.iPlayW = SUI.TextSize("Jouer", F("small")) + R(1.5) * 2
        S.iCancelW = SUI.TextSize("Annuler", F("small")) + R(1.5) * 2
        S.iFootW = S.iPlayW + R(0.6) + S.iCancelW
        S.h = S.p + S.iTitleH + R(0.9) + S.tLbl.iH + R(0.5) + S.iListH + R(0.8) + S.iChkH + R(1.1) + S.iBtnH + S.p
        M.S = S

        -- Étapes numérotées + note (colonne droite)
        local iRightW = cw - px * 2 - S.w - R(1.6)
        M.xRight = px + S.w + R(1.6)
        M.iN = R(1.6)
        local iStepLH = LineStep(F("step"), 1.2)
        local iStepTW = iRightW - M.iN - R(0.75)
        M.tSteps = {}
        local yr = 0
        for i, sStep in ipairs(istable(d.steps) and d.steps or {}) do
            local tLines = SUI.Wrap(tostring(sStep), F("step"), iStepTW)
            M.tSteps[i] = { y = yr, sNum = tostring(i), tLines = tLines }
            yr = yr + math.max(M.iN + R(0.05), #tLines * iStepLH) + R(0.85)
        end
        if #M.tSteps > 0 then yr = yr - R(0.85) end

        local sNote = tostring(d.note or "")
        if sNote ~= "" then
            yr = yr + R(0.3)
            M.yNote = yr
            M.iNoteI = R(0.9)
            M.tNote = SUI.Wrap(sNote, F("mono"), iRightW - M.iNoteI - R(0.55))
            yr = yr + #M.tNote * LineStep(F("mono"), 1.2)
        end

        -- Colonnes centrées verticalement l'une par rapport à l'autre
        yy = yy + R(1.4)
        local iColsH = math.max(S.h, yr)
        M.yStw = yy + math.floor((iColsH - S.h) / 2)
        M.yRight = yy + math.floor((iColsH - yr) / 2)
        yy = yy + iColsH

        -- Pied : bouton OK
        yy = yy + R(1.5)
        M.iOkH = R(0.85) * 2 + draw.GetFontHeight(F("label"))
        M.yOk = yy
        yy = yy + M.iOkH + R(1.6)
        local ch = math.min(yy, H - R(1))

        local cNoteIco = SUI.Alpha(C.Muted2, 178)

        -- Fond assombri (bloque l'accueil derrière)
        vM32 = vgui.Create("DPanel", vFrame)
        vM32:SetPos(0, 0)
        vM32:SetSize(W, H)
        vM32:SetAlpha(0)
        vM32:AlphaTo(255, 0.28)
        vM32.fT0 = RealTime()

        local vCard = vgui.Create("DPanel", vM32)
        vCard:SetSize(cw, ch)
        local iCardX, iCardY = math.Round((W - cw) / 2), math.Round((H - ch) / 2)
        vCard:SetPos(iCardX, iCardY + R(1.2))
        vCard:SetAlpha(0)

        -- Bouton "J'ai compris", verrouillé pendant le délai
        local vOk = vgui.Create("DButton", vCard)
        vOk:SetText("")
        vOk.fHover = 0
        vOk.bWait = iDelay > 0
        vOk.iLeft = iDelay
        vOk.fEnd = RealTime() + iDelay

        local function SetOkLabel(s)
            vOk.sLabel = s
            local iW = SUI.TextSize(s, F("label")) + R(1.9) * 2
            vOk:SetSize(iW, M.iOkH + iLift)
            vOk:SetPos(cw - px - iW, M.yOk - iLift)
        end
        SetOkLabel(vOk.bWait and (sBtn .. " (" .. iDelay .. ")") or sBtn)
        vOk:SetCursor(vOk.bWait and "arrow" or "hand")

        function vOk:OnCursorEntered()
            if not self.bWait then Snd("hover") end
        end

        function vOk:DoClick()
            if self.bWait or vM32.bHiding then return end
            Snd("click")
            HideM32()
        end

        function vOk:Think()
            if not self.bWait then return end
            local iLeft = math.ceil(self.fEnd - RealTime())
            if iLeft <= 0 then
                self.bWait = false
                self:SetCursor("hand")
                SetOkLabel(sBtn)
            elseif iLeft ~= self.iLeft then
                self.iLeft = iLeft
                SetOkLabel(sBtn .. " (" .. iLeft .. ")")
            end
        end

        function vOk:Paint(w, h)
            local bOn = not self.bWait
            self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 12)
            local f = self.fHover
            local oy = iLift - math.Round(2 * f)
            local bh = h - iLift
            local r = R(0.8)
            local cTxt = C.White
            if bOn then
                SUI.Accent(r, 0, oy, w, bh)
                if f > 0 then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.White, 26 * f)) end
                if self:IsDown() then draw.RoundedBox(r, 0, oy, w, bh, SUI.Alpha(C.Black, 22)) end
            else
                draw.RoundedBox(r, 0, oy, w, bh, C.Card2O)
                cTxt = C.Muted2
            end
            draw.SimpleText(self.sLabel, F("label"), w / 2, oy + bh / 2, cTxt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return true
        end

        function vM32:Paint(w, h)
            surface.SetDrawColor(cOverlay)
            surface.DrawRect(0, 0, w, h)

            -- ombre portée + lueur ambrée de la carte (suivent son apparition)
            local x, y = vCard:GetPos()
            local fBase = surface.GetAlphaMultiplier()
            surface.SetAlphaMultiplier(fBase * vCard:GetAlpha() / 255)
            SUI.Shadow(R(1.2), x, y, cw, ch, R(1))
            Glow(R(1.2), x, y, cw, ch, C.Acc1, 18, 3, R(0.8), 0)
            surface.SetAlphaMultiplier(fBase)
        end

        -- Entrée de la carte (mIn .38s : glisse + léger rebond)
        function vM32:Think()
            if self.bPlaced then return end
            local t = (RealTime() - self.fT0) / 0.38
            local e = EaseBack(t, 1.2)
            vCard:SetPos(iCardX, iCardY + math.Round((1 - e) * R(1.2)))
            vCard:SetAlpha(255 * math.Clamp(t, 0, 1))
            if t >= 1 then self.bPlaced = true end
        end

        function vCard:Paint(w, h)
            local r = R(1.2)
            draw.RoundedBox(r, 0, 0, w, h, cM32Line)
            SUI.GradientV(r - 1, 1, 1, w - 2, h - 2, cM32Top, cM32Bot)

            -- En-tête
            local cy = M.yHead + M.iHeadH / 2
            SUI.BoxStroke(R(0.75), px, math.Round(cy - M.iIco / 2), M.iIco, M.iIco, cIcoBg, cIcoLine)
            SUI.DrawIconC("alert", px + M.iIco / 2, cy, R(1.45), C.Gold)
            SUI.DrawLines(M.tTitle, F("title"), px + M.iIco + R(1), math.Round(cy - M.iTitleH / 2), C.Txt, TEXT_ALIGN_LEFT, 1)
            local tx = w - px - M.iTagW
            SUI.BoxStroke(R(0.45), tx, math.Round(cy - M.iTagH / 2), M.iTagW, M.iTagH, cTagBg, cTagLine)
            DrawSpaced(M.tTag, tx + M.iTagW / 2, cy, C.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- Texte
            if #M.tTxt > 0 then
                SUI.DrawLines(M.tTxt, F("body"), px, M.yTxt, C.Muted, TEXT_ALIGN_LEFT, 1.3)
            end

            -- Fenêtre Steam
            DrawSteam(px, M.yStw, M.S)

            -- Étapes numérotées
            local xr = M.xRight
            local iN = M.iN
            local rN = math.floor(iN / 2)
            for i = 1, #M.tSteps do
                local tS = M.tSteps[i]
                local ys = M.yRight + tS.y
                local ny = ys + R(0.05)
                Glow(rN, xr, ny, iN, iN, cGlowAcc, 89, 2, R(0.25), R(0.2))
                SUI.Accent(rN, xr, ny, iN, iN)
                draw.SimpleText(tS.sNum, F("small"), xr + iN / 2, ny + iN / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                SUI.DrawLines(tS.tLines, F("step"), xr + iN + R(0.75), ys, C.Txt, TEXT_ALIGN_LEFT, 1.2)
            end

            -- Note
            if M.tNote then
                local yn = M.yRight + M.yNote
                SUI.DrawIcon("alert", xr, yn + R(0.12), M.iNoteI, cNoteIco)
                SUI.DrawLines(M.tNote, F("mono"), xr + M.iNoteI + R(0.55), yn, C.Muted2, TEXT_ALIGN_LEFT, 1.2)
            end

            -- Ombre du bouton OK une fois déverrouillé
            if not vOk.bWait then
                local ox, oy = vOk:GetPos()
                local ow, oh = vOk:GetSize()
                Glow(R(0.8), ox, oy + iLift - math.Round(2 * vOk.fHover), ow, oh - iLift, cGlowAcc, 70, 3, R(0.4), R(0.6))
            end
        end
    end

    -- ==================================================================
    -- ÉTAT : équivalent des fonctions JS (setStage, showView, startLoading)
    -- ==================================================================
    local function SetStage(n)
        if st.iStage == n then return end
        st.iStage = n
        st.fStageT = RealTime()
        if n == 2 then
            st.fShown, st.fTarget = 0, 0
            st.sCnt, st.sModel = "", ""
        elseif n == 3 then
            st.fTarget = 100
            st.fDataDur = 0
            st.sCnt, st.sModel = "", ""
        end
    end

    local function ShowView(sView)
        st.sView = sView
        vHome:SetMouseInputEnabled(sView == "home")
    end

    -- Vue de départ (init() côté JS)
    if st.sView == "load" then
        st.bStarted = true
        SetStage(1)
    elseif istable(tData.x86) then
        -- Avertissement 32 bits par dessus l'accueil (jamais pendant le chargement)
        ShowM32(tData.x86)
    end
    ShowView(st.sView)

    -- ==================================================================
    -- CADRE : méthodes appelées par cl_interfaces (ex-appels Lua -> JS)
    -- Branchées en dernier : si la construction échoue, le cadre est intact.
    -- ==================================================================

    -- Clic sur "Rejoindre" ou compte à rebours AFK écoulé (startLoading JS)
    function vFrame:StartLoading(bAfk)
        if st.bStarted or st.bClosing then return end
        st.bStarted = true
        HideM32()
        SetStage(1)
        ShowView("load")
        SPL:BeginLoading(bAfk and true or false)
    end

    function vFrame:SPLShowLoading()
        if st.bStarted then return end
        st.bStarted = true
        SetStage(1)
        ShowView("load")
    end

    function vFrame:SPLProgress(fPct, iCur, iTotal, sModel)
        if st.iStage ~= 1 then SetStage(1) end
        st.fTarget = math.Clamp(tonumber(fPct) or 0, 0, 100)
        iCur, iTotal = tonumber(iCur) or 0, tonumber(iTotal) or 0
        st.sCnt = iTotal > 0 and string.format("%d / %d", iCur, iTotal) or ""
        sModel = tostring(sModel or "")
        st.sModel = sModel:match("([^/]*)$") or sModel
    end

    function vFrame:SPLData(iMs)
        SetStage(2)
        st.fDataT0 = RealTime()
        local fMs = tonumber(iMs)
        if not fMs or fMs == 0 then fMs = 1000 end
        st.fDataDur = math.max(300, fMs) / 1000
    end

    function vFrame:SPLDone()
        SetStage(3)
    end

    function vFrame:SPLClose()
        st.bClosing = true
    end

    function vFrame:Think()
        local fNow = RealTime()

        -- Fondu entre les vues (.35s)
        local bHome = st.sView == "home"
        st.fHome = SUI.Approach(st.fHome, bHome and 1 or 0, 10)
        st.fLoad = SUI.Approach(st.fLoad, bHome and 0 or 1, 10)
        vHome:SetAlpha(st.fHome * 255)
        vLoad:SetAlpha(st.fLoad * 255)
        if vHome:IsVisible() ~= (st.fHome > 0) then vHome:SetVisible(st.fHome > 0) end
        if vLoad:IsVisible() ~= (st.fLoad > 0) then vLoad:SetVisible(st.fLoad > 0) end

        -- Compte à rebours AFK (à 0 : chargement + envoi en Zone AFK)
        if tAfk then
            local iLeft = math.max(0, math.ceil(st.fAfkEnd - fNow))
            if iLeft ~= st.iAfkLeft then
                st.iAfkLeft = iLeft
                st.sAfkTime = string.format("%02d:%02d", math.floor(iLeft / 60), iLeft % 60)
            end
            if iLeft <= 0 then self:StartLoading(true) end
        end

        -- Barre : les données avancent seules sur la durée annoncée
        if st.iStage == 2 and st.fDataDur > 0 then
            st.fTarget = math.min(100, (fNow - st.fDataT0) / st.fDataDur * 100)
        end
        st.fShown = st.fShown + (st.fTarget - st.fShown) * math.min(FrameTime() * 7.7, 1)
        if st.fTarget - st.fShown < 0.05 then st.fShown = st.fTarget end

        -- Pastilles d'étapes (transition .35s, trait .5s)
        local iS = st.iStage
        st.fOn1 = SUI.Approach(st.fOn1, iS == 1 and 1 or 0, 9)
        st.fDone1 = SUI.Approach(st.fDone1, iS >= 2 and 1 or 0, 9)
        st.fOn2 = SUI.Approach(st.fOn2, iS == 2 and 1 or 0, 9)
        st.fDone2 = SUI.Approach(st.fDone2, iS >= 3 and 1 or 0, 9)
        st.fLine = SUI.Approach(st.fLine, iS >= 2 and 1 or 0, 7)
    end

    vFrame.Paint = PaintFrame
    vFrame.bLuaMenu = true

    return vFrame

end
]=])
A("addons/opti_sunset_playerload/lua/","sunset_playerload/client/cl_network.lua",[=[
--[[
    Sunset PlayerLoad - Réseau Client
    Version optimisée et standalone
]]

SPL = SPL or {}

-- ============================================
-- RÉCEPTION DES MESSAGES SERVEUR
-- ============================================

net.Receive("SPL:OpenMenu", function()
    local iAction = net.ReadUInt(8)
    
    if iAction == 1 then
        -- Ouvrir le menu principal
        SPL:OpenMainMenu()
    elseif iAction == 2 then
        -- Ouvrir le menu de chargement
        SPL:OpenLoadingMenu()
    elseif iAction == 3 then
        -- Fermer le menu
        SPL:CloseMenu()
    end
end)

-- ============================================
-- BLOCAGE DES INPUTS PENDANT LE MENU SPL UNIQUEMENT
-- ============================================

hook.Add("PlayerBindPress", "SPL:BlockInputs", function(ply, bind, pressed)
    -- Bloquer uniquement si le menu SPL est ouvert ET visible
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return true
    end
end)

hook.Add("HUDShouldDraw", "SPL:HideHUD", function(sName)
    -- Cacher le HUD uniquement si le menu SPL est ouvert ET visible
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return false
    end
end)

-- ============================================
-- OPTIMISATIONS PENDANT LE MENU
-- ============================================

hook.Add("PreDrawHalos", "SPL:DisableHalos", function()
    if SPL.IsInMenu and IsValid(SPL.MainMenu) then
        return true
    end
end)

hook.Add("PostDrawEffects", "SPL:DisableEffects", function()
    if SPL.IsInMenu and IsValid(SPL.MainMenu) and SPL.Config.DisableRenderingOptimizations then
        return true
    end
end)

-- Couper TOTALEMENT le rendu du monde 3D tant que le menu plein écran (opaque) est affiché.
-- Le menu cache l'écran à 100%, donc aucune différence visuelle, mais on économise tout le
-- rendu de la map/joueurs/props/particules ET le client ne charge plus les assets du monde
-- tant qu'il n'a pas réellement rejoint => gros gain perf et bien moins de risque de crash.
--
-- On se base sur l'alpha du menu : pendant le fondu de fermeture (alpha < 255) on laisse le
-- monde se redessiner pour éviter un flash noir derrière le menu qui disparaît. Quand le menu
-- est retiré, le hook ne renvoie plus rien => rendu normal restauré automatiquement.
hook.Add("RenderScene", "SPL:SkipWorldRender", function()
    if IsValid(SPL.MainMenu) and SPL.MainMenu:GetAlpha() >= 255 then
        return true
    end
end)

-- ============================================
-- DEBUG
-- ============================================

concommand.Add("spl_debug_menu", function()
    SPL:OpenMainMenu()
end)

concommand.Add("spl_debug_loading", function()
    SPL:OpenLoadingMenu()
end)

concommand.Add("spl_debug_close", function()
    SPL:CloseMenu()
end)

-- Force l'avertissement 32 bits pour le tester depuis un client 64 bits
concommand.Add("spl_debug_32bits", function()
    SPL.Force32Bit = not SPL.Force32Bit
    MsgN("[SPL] Simulation 32 bits: " .. (SPL.Force32Bit and "ON" or "OFF"))
    SPL:OpenMainMenu()
end)
]=])
A("addons/opti_sunset_playerload/lua/","sunset_playerload/sh_config.lua",[=[
--[[
    Sunset PlayerLoad - Configuration
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.Config = SPL.Config or {}

-- ============================================
-- INFORMATIONS SERVEUR
-- ============================================

-- Nom du serveur
SPL.Config.ServerName = "EASY RP"

-- Texte de bienvenue (au dessus du nom)
SPL.Config.WelcomeText = "Bienvenue sur"

-- Logo du serveur (URL Imgur). Si l'image ne charge pas, le nom du serveur
-- est affiché à la place (texte dégradé).
SPL.Config.LogoURL = "https://i.imgur.com/iSbIve0.png"

-- ============================================
-- BOUTONS DU MENU
-- ============================================

-- L'apparence (couleurs, icônes, tailles) est gérée par le template DHTML
-- dans cl_interfaces.lua. Ici on ne configure que le contenu et les actions.
-- sType sert de classe CSS pour la teinte au survol: "Discord", "Boutique"
-- ou "Default" (neutre).

SPL.Config.Buttons = {
    {
        sName = "Rejoindre la ville",
        sType = "Join",
        bIsJoinButton = true, -- Bouton principal (lance le chargement)
    },
    {
        sName = "Discord",
        sType = "Discord",
        fcFunction = function()
            gui.OpenURL("https://discord.gg/mPabjxarMP")
        end
    },
    {
        sName = "Workshop",
        sType = "Default",
        fcFunction = function()
            gui.OpenURL("https://steamcommunity.com/sharedfiles/filedetails/?id=3350286359")
        end
    },
    {
        sName = "Boutique",
        sType = "Boutique",
        fcFunction = function()
            gui.OpenURL("https://sunsetgames.fr/boutique-easyrp/")
        end
    },
}

-- ============================================
-- SONS
-- ============================================

SPL.Config.Sounds = {
    ButtonClick = "UI/buttonclick.wav",
    ButtonHover = "UI/buttonrollover.wav",
    LoadingComplete = "buttons/button14.wav",
}

-- ============================================
-- TEXTE D'AVERTISSEMENT
-- ============================================

SPL.Config.EnableWarningText = true
SPL.Config.WarningText = "Vous pourriez rencontrer des légers lags pendant le chargement..."

-- ============================================
-- AVERTISSEMENT JEU LANCÉ EN 32 BITS
-- ============================================

-- Affiche un pop-up par dessus le menu d'accueil si le joueur a lancé GMod
-- dans la branche 32 bits (jit.arch ~= "x64"), pour lui expliquer comment
-- passer en 64 bits via Steam. Le joueur peut quand même rejoindre ensuite.
SPL.Config.Enable32BitWarning = true

SPL.Config.Warning32BitTitle = "Votre jeu est lancé en 32 bits"
SPL.Config.Warning32BitText = "La version 32 bits de Garry's Mod est limitée en mémoire : sur notre serveur, elle provoque des freezes, des textures manquantes et des crashs. Passez en 64 bits, c'est gratuit et ça prend 10 secondes."

-- Étapes affichées à droite de l'illustration (3 maximum recommandé)
SPL.Config.Warning32BitSteps = {
    "Quittez le jeu, puis lancez Garry's Mod depuis Steam",
    "Dans la fenêtre qui s'ouvre, choisissez \"Play Garry's Mod (64-bit)\"",
    "Cochez \"Toujours utiliser cette option\" puis cliquez sur \"Jouer\"",
}

SPL.Config.Warning32BitNote = "Si la fenêtre ne s'affiche pas : clic droit sur Garry's Mod > Propriétés > engrenage > Options de lancement."
SPL.Config.Warning32BitButton = "J'ai compris"

-- Délai (en secondes) avant que le bouton de fermeture devienne cliquable.
-- 0 = fermable tout de suite.
SPL.Config.Warning32BitDelay = 4

-- ============================================
-- MISE EN AFK AUTOMATIQUE
-- ============================================

-- Si le joueur reste sur le menu principal sans rejoindre, il est automatiquement
-- chargé (modèles + données) puis envoyé en Zone AFK (addon opti_sunset_afk_v2)
-- une fois ce délai écoulé.
SPL.Config.EnableAutoAFK = true

-- Délai avant la mise en AFK automatique, en secondes. 300 = 5 minutes.
SPL.Config.AutoAFKDelay = 300

-- Texte affiché sous les boutons. Le %s est remplacé par le temps restant (MM:SS).
SPL.Config.AutoAFKText = "Vous serez automatiquement envoyé en Zone AFK dans : %s"

-- ============================================
-- POSITION HORS MAP (Pendant le menu)
-- ============================================

SPL.Config.SpawnPosition = Vector(-6772.798828, 6432.914062, 9016.384766)
SPL.Config.SpawnAngle = Angle(28.267996, 89.552155, 0)

-- ============================================
-- CHARGEMENT
-- ============================================

-- Temps entre chaque modèle à charger (en secondes)
SPL.Config.TimePerModel = 0.03 -- Plus rapide = plus de lag potentiel

-- Temps entre chaque donnée à charger
SPL.Config.TimePerData = 0.05

-- ============================================
-- MODÈLES À PRÉCHARGER
-- ============================================

SPL.Config.ModelsToLoad = {
    -- DarkRP Jobs
    [1] = function()
        if not DarkRP or not RPExtraTeams then return {} end
        
        local tModels = {}
        for _, job in ipairs(RPExtraTeams) do
            if istable(job.model) then
                for _, model in ipairs(job.model) do
                    tModels[model] = true
                end
            elseif isstring(job.model) then
                tModels[job.model] = true
            end
        end
        return tModels
    end,
    
    -- SCC Characters
    [2] = function()
        if not SCC or not SCC.Config or not SCC.Config.ModelsAvailable then return {} end
        
        local tModels = {}
        for _, model in ipairs(SCC.Config.ModelsAvailable) do
            tModels[model] = true
        end
        return tModels
    end,
}

-- ============================================
-- ACTION APRÈS CHARGEMENT
-- ============================================

SPL.Config.OnLoadingComplete = function(pPlayer)
    if not IsValid(pPlayer) then return end
    
    -- Vérifier si le joueur est enregistré dans SCC
    if SCC and SCC.IsValidPlayer then
        local bRegistered = SCC:IsValidPlayer(pPlayer)
        if not bRegistered and Sunset and Sunset.SQL then
            Sunset.SQL:Query("INSERT INTO scc_chars (id64, chars) VALUES(?, ?)", pPlayer:SteamID64(), util.TableToJSON({}))
        end
    end
    
    -- IMPORTANT: Utiliser SetLocalNWVar pour que SCC reconnaisse que le menu est ouvert
    -- C'est cette variable que SCC vérifie pour autoriser les actions
    pPlayer:SetLocalNWVar("SCC:HasMenuOpen", true)
    
    -- Ouvrir le menu SCC
    if SCC and SCC.GetCharactersPlayer then
        net.Start("SCC:OpenMenu", true)
            net.WriteUInt(1, 8)
            net.WriteTable(SCC:GetCharactersPlayer(pPlayer) or {})
        net.Send(pPlayer)
    end
end

-- ============================================
-- HOOKS À DÉSACTIVER PENDANT LE CHARGEMENT
-- ============================================

SPL.Config.HooksToDisable = {
    "HUDPaint",
    "PreDrawHalos",
    "PostDrawEffects",
    "RenderScreenspaceEffects",
}

-- ============================================
-- OPTIMISATIONS
-- ============================================

SPL.Config.DisableRenderingOptimizations = true -- Désactive certains rendus pendant le menu
]=])
A("addons/opti_sunset_playerload/lua/","sunset_playerload/shared/sh_functions.lua",[=[
--[[
    Sunset PlayerLoad - Fonctions partagées
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.DatasRegistered = SPL.DatasRegistered or {}

-- ============================================
-- GESTION DES MODÈLES
-- ============================================

-- Récupérer tous les modèles à charger
function SPL:GetModelsToLoad()
    local tAllModels = {}
    
    for _, fcGetModels in ipairs(self.Config.ModelsToLoad) do
        if isfunction(fcGetModels) then
            local tModels = fcGetModels()
            if istable(tModels) then
                for sModel, _ in pairs(tModels) do
                    if not tAllModels[sModel] then
                        tAllModels[sModel] = true
                    end
                end
            end
        end
    end
    
    -- Convertir en table indexée
    local tResult = {}
    for sModel, _ in pairs(tAllModels) do
        tResult[#tResult + 1] = sModel
    end
    
    return tResult
end

-- ============================================
-- GESTION DES DONNÉES
-- ============================================

-- Enregistrer une donnée à charger
function SPL:RegisterData(sName, fcCallback)
    if not isstring(sName) or not isfunction(fcCallback) then return false end
    if self:IsDataRegistered(sName) then return false end
    
    self.DatasRegistered[#self.DatasRegistered + 1] = {
        sName = sName,
        fcCallback = fcCallback
    }
    
    return true
end

-- Vérifier si une donnée est déjà enregistrée
function SPL:IsDataRegistered(sName)
    for _, tData in ipairs(self.DatasRegistered) do
        if tData.sName == sName then return true end
    end
    return false
end

-- Récupérer toutes les données
function SPL:GetAllDatas()
    return self.DatasRegistered
end

-- ============================================
-- ENREGISTREMENT DES DONNÉES PAR DÉFAUT
-- ============================================

-- On attend un peu que les autres addons soient chargés
timer.Simple(0, function()
    
    -- SBuy : SUNSET PERF 22/12/2026 : plus appele ici. FinalizePlayerLoading fait Spawn() juste apres le menu,
    -- et les hooks PlayerSpawn / PlayerLoadout de SBuy refont tout (modele, packs, armes perma). Pendant le menu,
    -- les armes etaient creees pour rien (SPL:BlockPickup les refuse).
    
    -- SAdmin
    if SAdmin then
        SPL:RegisterData("SAdmin:Sync", function(pPlayer)
            if not IsValid(pPlayer) then return end
            -- SUNSET 22/12/2026 : la liste des reports ne part qu'au staff, comme partout ailleurs
            if SAdmin.tTickets and SAdmin.Config.AdminRanks[pPlayer:GetUserGroup()] then
                net.Start("SAdmin:SyncInfos")
                    net.WriteUInt(1, 8)
                    net.WriteTable(SAdmin.tTickets)
                net.Send(pPlayer)
            end
        end)
    end
    
    -- SAFK
    if SAFK then
        SPL:RegisterData("SAFK:Sync", function(pPlayer)
            if not IsValid(pPlayer) then return end
            if SAFK.GetAFKCoins then
                pPlayer:SetNWInt("Sunset:AFKCoins", SAFK:GetAFKCoins(pPlayer))
            end
        end)
    end
    
    -- SLeadB
    if SLeadB then
        SPL:RegisterData("SLeadB:Init", function(pPlayer)
            if not IsValid(pPlayer) then return end
            
            if SLeadB.IsPlayerRegisted and SLeadB:IsPlayerRegisted(pPlayer) then
                if SLeadB.SetInfosPlayer then SLeadB:SetInfosPlayer(pPlayer) end
                if SLeadB.UpdateLeaderboardPlayer then SLeadB:UpdateLeaderboardPlayer(pPlayer) end
            else
                if SLeadB.PlayerInit then SLeadB:PlayerInit(pPlayer) end
                if SLeadB.UpdateLeaderboardPlayer then SLeadB:UpdateLeaderboardPlayer(pPlayer) end
            end
        end)
    end
    
end)
]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/client/cl_functions.lua",[=[
SAnSys.tRegistedFonts = SAnSys.tRegistedFonts or {}
SAnSys.ScrW = SAnSys.ScrW or ScrW()
SAnSys.ScrH = SAnSys.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * SAnSys.ScrW end
RY = RY or function(y) return y / 1080 * SAnSys.ScrH end

function SAnSys:CreateFont(sFont, iSize, iWeigth, b3D2D)

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not SAnSys:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "SAnSys:Font:3D2D:%s:%i" or "SAnSys:Font:%s:%i")):format(sFont, iSize)

    if not SAnSys.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        SAnSys.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function SAnSys:Font3D2D(sFont, iSize)
    return SAnSys:Font(sFont, iSize, nil, true)
end

SAnSys.tRegisteredDics = SAnSys.tRegisteredDics or {}

-- Draw a filled circle
function SAnSys:DrawDisc(x, y, iRadius, iProgress, cColor, iOffset)

	if not isnumber(x) or not isnumber(y) then return end

	local tDisc = {}
	iOffset = iOffset or 0
	iRadius = iRadius or 25
	iProgress = iProgress or 360
	cColor = cColor or color_white

    local sId = ("%s_%s_%s_%s_%s"):format(x, y, iRadius, iProgress, iOffset)
    if not SAnSys.tRegisteredDics[sId] then

        table.insert(tDisc, { x = x, y = y })
        for i = 0, iProgress do
            local iRad = math.rad(-i + iOffset)
            table.insert(tDisc, { x = x + math.sin(iRad) * iRadius, y = y + math.cos(iRad) * iRadius })
        end
        
        local iRad = math.rad(0)
        table.insert(tDisc, { x = x, y = y })

        SAnSys.tRegisteredDics[sId] = tDisc

    end

	draw.NoTexture()
	surface.SetDrawColor(cColor)
	surface.DrawPoly(SAnSys.tRegisteredDics[sId])

end


-- Auto wrap a text
function SAnSys:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local size = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if size then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "SAnSys:OnScreenSizeChanged", function()

    SAnSys.ScrW = ScrW()
    SAnSys.ScrH = ScrH()

    SAnSys.tRegistedFonts = {}
    SAnSys.tRegisteredDics = {}

end)

-- Draw the current announcement if he is valid
-- SUNSET 13/12/2026 : style "Epure" (outils communs Sunset.Epure de la lib Sunset). Plus de
-- boite orange : un trait, le titre en couleur et le texte en blanc, sans fond, en haut au
-- centre sous la barre du HUD (Sunset.Epure.Pile range les affichages du haut de l'ecran).
local fAlphaLerp = 0
local cTitre = Color(255, 177, 85)

-- Layout cache: the expensive text wrapping / measuring only depends on the message,
-- the title and the screen size, so we compute it once and reuse it every frame.
local tCachedLines, iCachedW, iCachedTitleH, iCachedLineH = {}, 0, 0, 0
local sLastMessage, sLastTitle, iLastScrW, iLastScrH

hook.Add("HUDPaint", "SAnSys:HUDPaint", function()

    if not IsValid(LocalPlayer()) then return end

    local E = Sunset and Sunset.Epure
    if not E then return end

    fAlphaLerp = Lerp(math.min(1, FrameTime() * 5), fAlphaLerp, (SAnSys.bShowAnnouncement and 1 or 0))

    -- Nothing to show: skip all the draw work entirely.
    if fAlphaLerp < 0.01 then return end

    local sFontTitle = SAnSys:CreateFont("Bold", 24)
    local sFontDesc = SAnSys:CreateFont("Bold", 19)

    -- (Re)build the layout only when the content or the screen size actually changed,
    -- instead of re-wrapping / re-measuring the text on every single frame.
    if sLastMessage ~= SAnSys.sAnnouncementMessage or sLastTitle ~= SAnSys.sAnnouncementTitle
        or iLastScrW ~= SAnSys.ScrW or iLastScrH ~= SAnSys.ScrH then

        local sDesc = SAnSys:AutoWrapText(SAnSys.sAnnouncementMessage or "", RX(520), sFontDesc, 5)
        tCachedLines = string.Explode("\n", sDesc or "")

        iCachedW, iCachedTitleH = E.Largeur(SAnSys.sAnnouncementTitle or "", sFontTitle)
        iCachedLineH = select(2, E.Largeur("Ay", sFontDesc))
        for _, sLine in ipairs(tCachedLines) do
            iCachedW = math.max(iCachedW, (E.Largeur(sLine, sFontDesc)))
        end

        sLastMessage, sLastTitle = SAnSys.sAnnouncementMessage, SAnSys.sAnnouncementTitle
        iLastScrW, iLastScrH = SAnSys.ScrW, SAnSys.ScrH

    end

    local U = E.U
    local iTrait, iGap = math.max(3, U(3)), U(12)
    local h = iCachedTitleH + U(2) + iCachedLineH * #tCachedLines
    local x = math.Round(ScrW() / 2 - (iTrait + iGap + iCachedW) / 2)
    -- glisse depuis le haut en arrivant, remonte en partant
    local y = E.Pile("hc", "annonce", 1, h) - math.Round((1 - fAlphaLerp) * U(18))

    E.Trait(x, y, h, cTitre, fAlphaLerp)
    E.Texte(SAnSys.sAnnouncementTitle or "", sFontTitle, x + iTrait + iGap, y, cTitre, nil, TEXT_ALIGN_TOP, fAlphaLerp)

    local yy = y + iCachedTitleH + U(2)
    for _, sLine in ipairs(tCachedLines) do
        E.Texte(sLine, sFontDesc, x + iTrait + iGap, yy, E.cTexte, nil, TEXT_ALIGN_TOP, fAlphaLerp)
        yy = yy + iCachedLineH
    end

end)
]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/client/cl_network.lua",[=[
SAnSys.bShowAnnouncement = SAnSys.bShowAnnouncement or false
SAnSys.sAnnouncementMessage = SAnSys.sAnnouncementMessage or ""
SAnSys.sAnnouncementTitle = SAnSys.sAnnouncementTitle or ""

net.Receive("SAnSys:AnnoucementActions", function()

    local sMessage = net.ReadString()
    local sTitle = net.ReadString()
    local iDelay = net.ReadUInt(16)

    SAnSys.bShowAnnouncement = true
    SAnSys.sAnnouncementMessage = sMessage
    SAnSys.sAnnouncementTitle = sTitle

    if SAnSys.Config.EnableAnnouncementSound then
        sound.PlayFile(SAnSys.Config.SoundPath, "noplay", function(station) if IsValid(station) then station:Play() end end)
    end

    timer.Simple(iDelay, function()
        SAnSys.bShowAnnouncement = false
    end)

end)]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/sh_config.lua",[=[
-- The command (serverside) to send a announcement to all the players
SAnSys.Config.CommandServer = "annonce"

-- Default delay for displaying the announcement before the next one in the queue
SAnSys.Config.DelayDefault = 20

-- How many hours we need to add to the returned value (os.time) to have the correct time
SAnSys.Config.AddedHoursReturn = 1 -- Be careful, don't edit this if you don't know what are you doing :(

-- Enable / Disable the announcement sound when a new is sended
SAnSys.Config.EnableAnnouncementSound = true

-- Path of the sound we need to play when a annoucement is make
SAnSys.Config.SoundPath = "sound/mkprod/announcement.wav"

-- Automatic announcement config (depend the current hour)
SAnSys.Config.AutoAnnouncement = {

    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 30 minutes",
        sHoursDisplay = "04h30",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 15 minutes",
        sHoursDisplay = "04h45",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 10 minutes",
        sHoursDisplay = "04h50",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 5 minutes",
        sHoursDisplay = "04h55",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 3 minutes",
        sHoursDisplay = "04h57",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 2 minutes",
        sHoursDisplay = "04h58",
    },
    {
        sTitle = "Attention Reboot",
        sMessage = "Redémarrage automatique quotidien du serveur dans 1 minutes. Rester sur le serveur vous serez reconnecter automatiquement",
        sHoursDisplay = "04h59",
    },

}]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/sh_constants.lua",[=[
SAnSys.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

SAnSys.Constants["mMaterials"] = {
}

SAnSys.Constants["cColors"] = {
    
    ["background"] = Color(245, 176, 64),
    
    ["title"] = Color(10, 10, 10),
    ["text"] = Color(0, 0, 0)

}]=])
A("addons/opti_sunseteasy_announcesys/lua/","sansys/shared/sh_functions.lua",[=[
-- Get a const from the table SAnSys.Constants
function SAnSys:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not SAnSys.Constants[sCategoryName] then
        return false, error("SAnSys.Constants[sCategory] is not a valid category")
    end

    return SAnSys.Constants[sCategoryName][sValueName]

end

-- Get a Material from the table SAnSys.Constants
function SAnSys:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return SAnSys.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table SAnSys.Constants
function SAnSys:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return SAnSys.Constants["cColors"][sColorName]

end

-- Return the correct current hour of the date
function SAnSys:GetCorrectHour()

    local iOsTime = os.time()
    local sHourReturn = os.date("%H", iOsTime)

    return (tonumber(sHourReturn) + SAnSys.Config.AddedHoursReturn)

end

-- Check if the text is the same hours (and minutes) has the text
function SAnSys:CheckTimeText(sTimeText)

    sTimeText = sTimeText:Trim():lower()

    local iOsTime, bIsEqual = os.time(), false
    local sCurrentHour, sCurrentMins = SAnSys:GetCorrectHour(), os.date("%M", iOsTime)

    if sTimeText:find("h") then
        
        local tReturnArgs = string.Explode("h", sTimeText)

        if (tonumber(tReturnArgs[1]) == sCurrentHour) and (tonumber(tReturnArgs[2]) == tonumber(sCurrentMins)) then
            bIsEqual = true
        end

    end

    return bIsEqual

end]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/client/cl_functions.lua",[=[
MKBSeller.ScrW = MKBSeller.ScrW or ScrW()
MKBSeller.ScrH = MKBSeller.ScrH or ScrH()

RX = RX or function(x) return x / 1920 * MKBSeller.ScrW end
RY = RY or function(y) return y / 1080 * MKBSeller.ScrH end

function MKBSeller:Font(sFont, iSize, iWeigth, b3D2D)

	if Sunset then
		return Sunset:CreateFont(sFont, iSize, iWeigth, b3D2D)
	end

    sFont = sFont or "Medium"
    iSize = iSize or 25
    iWeigth = iWeigth or 600

    b3D2D = b3D2D or false

    if not MKBSeller:GetConst("sFonts", sFont) then return end
    local sFontName = ((b3D2D and "MKBSeller:Font:3D2D:%s:%i" or "MKBSeller:Font:%s:%i")):format(sFont, iSize)

    if not MKBSeller.tRegistedFonts[sFontName] then
        
        surface.CreateFont(sFontName, {
            font = ("Montserrat %s"):format(sFont),
            extended = false,
            size = (b3D2D and iSize or RX(iSize)),
            weight = (b3D2D and iWeigth or RY(iWeigth))
        })

        MKBSeller.tRegistedFonts[sFontName] = true

    end

    return sFontName

end

function MKBSeller:Font3D2D(sFont, iSize)
    return MKBSeller:Font(sFont, iSize, nil, true)
end

-- Auto wrap a text
function MKBSeller:AutoWrapText(sText, iSizeMax, sFont, iMaxLines)

	local tExplodeString = string.Explode(" ", sText)
	local tLines, iCurrentLine = {}, 1

	for i, s in ipairs(tExplodeString) do

		tLines[iCurrentLine] = tLines[iCurrentLine] or ""

		if iCurrentLine >= iMaxLines then
			tLines[iCurrentLine] = tLines[iCurrentLine] .. "..."
			break
		end

		surface.SetFont(sFont)
		local iTextSize = (surface.GetTextSize(tLines[iCurrentLine])>=iSizeMax)

		if iTextSize then
			
			iCurrentLine = iCurrentLine + 1
			
			tLines[iCurrentLine] = tLines[iCurrentLine] or ""
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s

		else
			tLines[iCurrentLine] = tLines[iCurrentLine] .. " " .. s
		end

	end

	local sShouldDraw = ""
	for i, s in ipairs(tLines) do
		sShouldDraw = sShouldDraw .. (i > 1 and "\n" or "") .. s
	end

	return sShouldDraw

end]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/client/cl_hooks.lua",[=[
-- Reset all the fonts when the player change his screensize
hook.Add("OnScreenSizeChanged", "MKBSeller:OnScreenSizeChanged", function()

    MKBSeller.ScrW = ScrW()
    MKBSeller.ScrH = ScrH()

    MKBSeller.tRegistedFonts = {}

end)]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/client/cl_interfaces.lua",[=[
-- Open the main menu
function MKBSeller:OpenMainMenu(bNoAnim)

    bNoAnim = bNoAnim or false
    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(600))
    vFrame:Center()
    vFrame:SetTitle("Marchand noir")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local vScrollPanel = vgui.Create("DScrollPanel", vFrame)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(5), RY(5), RX(5), RY(15))
    vScrollPanel:GetVBar():SetWide(0)

    local vIconLayout = vgui.Create("DIconLayout", vScrollPanel)
    vIconLayout:Dock(FILL)
    vIconLayout:DockMargin(RX(10), RY(10), RX(10), RY(10))
    vIconLayout:SetSpaceX(RX(10))
    vIconLayout:SetSpaceY(RY(10))

    -- Hoist everything constant out of the per-frame Paint() callbacks below:
    -- colors, fonts and scaled pixel sizes never change while the menu is open,
    -- so resolving them once avoids a string-format + several table lookups on
    -- every single frame, for every weapon panel.
    local cBlueBg2  = MKBSeller:GetColor("blue_bg2")
    local cBlueBg3  = MKBSeller:GetColor("blue_bg3")
    local cGreenBg4 = MKBSeller:GetColor("green_bg4")
    local cRedBg5   = MKBSeller:GetColor("red_bg5")

    local fTitle    = MKBSeller:Font("Bold", 18)
    local fBtnHover = MKBSeller:Font("Bold", 16)
    local fBtnIdle  = MKBSeller:Font("Medium", 16)

    local pPad15X = RX(15)
    local pPad15Y = RY(15)
    local pW30    = RX(30)
    local pH100   = RY(100)
    local pY135   = RY(135)

    for i, t in ipairs(MKBSeller.Config.WeaponsConfig) do

        local tWeaponInfos = MKBSeller:GetWeaponInfos(t.sWeaponClass) or {PrintName = "Inconnu"}

        -- The price never changes, so format the money string once instead of
        -- rebuilding it every frame inside the button's Paint().
        local sBuyText = ("Acheter (%s)"):format(DarkRP.formatMoney(t.iWeaponPrice))
        local sWeaponClass = t.sWeaponClass
        local sPrintName = tWeaponInfos.PrintName

        local vWeaponPanel = vgui.Create("DPanel", vIconLayout)
        vWeaponPanel:SetSize(RX(150), RY(205))
        function vWeaponPanel:Paint(w, h)

            draw.RoundedBox(0, 0, 0, w, h, cBlueBg2)
            draw.RoundedBox(0, pPad15X, pPad15Y, w - pW30, pH100, cBlueBg3)

            draw.SimpleText(sPrintName, fTitle, w / 2, pY135, color_white, 1, 1)

        end

        local vWeaponModel = vgui.Create("SpawnIcon", vWeaponPanel)
        vWeaponModel:SetSize(RX(130), RY(70))
        vWeaponModel:SetPos(RX(10), RY(25))
        vWeaponModel:SetModel(tWeaponInfos.WorldModel or "models/weapons/w_pist_deagle.mdl")
        vWeaponModel:SetTooltip(false)
        vWeaponModel.PaintOver = nil

        local vBuy = vgui.Create("DButton", vWeaponPanel)
        vBuy:SetSize(vWeaponPanel:GetWide() - RX(30), RY(30))
        vBuy:SetPos(RX(15), vWeaponPanel:GetTall() - RY(45))
        vBuy:SetText("")
        function vBuy:Paint(w, h)

            local pLocalPlayer = LocalPlayer()
            local bCanAfford = pLocalPlayer:canAfford(t.iWeaponPrice)

            draw.RoundedBox(0, 0, 0, w, h, (bCanAfford and cGreenBg4 or cRedBg5))
            draw.SimpleText((pLocalPlayer:HasWeapon(sWeaponClass) and "Achetée" or sBuyText), (self:IsHovered() and fBtnHover or fBtnIdle), w / 2, h / 2, color_white, 1, 1)

        end
        function vBuy:DoClick()

            if LocalPlayer():HasWeapon(sWeaponClass) then return end

            net.Start("MKBSeller:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteUInt(i, 8)
            net.SendToServer()

        end

    end


end
]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/client/cl_network.lua",[=[
-- When a player want to open the NPC menu
net.Receive("MKBSeller:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then
        MKBSeller:OpenMainMenu()
    elseif iAction == 2 then
        if IsValid(MKBSeller.vMainMenu) then MKBSeller.vMainMenu:CustomRemove() end
    end

end)]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/sh_config.lua",[=[
-- Jobs who can buy/access the NPC
MKBSeller.Config.AllowedJobs = {
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true
}

-- Model of the NPC
MKBSeller.Config.NPCModel = "models/Humans/Group01/Male_01.mdl"

-- Weapons in sell in the NPC
MKBSeller.Config.WeaponsConfig = {

    {
        sWeaponClass = "lockpick",
        iWeaponPrice = 1000
    },
    {
        sWeaponClass = "bkeypads_cracker",
        iWeaponPrice = 5000
    },
    {
        sWeaponClass = "weapon_rdo_radio",
        iWeaponPrice = 500
    },
    {
        sWeaponClass = "weapon_cuff_elastic",
        iWeaponPrice = 1500
    },
    {
        sWeaponClass = "weapon_leash_elastic",
        iWeaponPrice = 5000
    },

}]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/sh_constants.lua",[=[
MKBSeller.Constants["sFonts"] = {
    ["Light"] = true,
    ["Medium"] = true,
    ["Bold"] = true
}

MKBSeller.Constants["cColors"] = {

	["white"] = color_white,

	["blue_bg1"] = Color(27, 28, 37),
    ["blue_bg2"] = Color(19, 21, 29),
    ["blue_bg3"] = Color(11, 12, 19),
    ["blue_bg4"] = Color(23, 25, 44),

	["green_bg1"] = Color(46, 204, 113),
    ["green_bg2"] = Color(39, 174, 96),
    ["green_bg3"] = Color(76, 209, 55),
    ["green_bg4"] = Color(42, 189, 105),

    ["red_bg1"] = Color(234, 32, 39, 255),
    ["red_bg2"] = Color(232, 65, 24, 255),
    ["red_bg3"] = Color(231, 76, 60, 255),
    ["red_bg4"] = Color(235, 47, 6, 255),
    ["red_bg5"] = Color(232, 65, 24, 130),
    ["red_bg6"] = Color(155, 31, 31),
    ["red_bg7"] = Color(216, 39, 39),

}

-- Query allowed types
MKBSeller.Constants["sQueryTypes"] = {

	["string"] = true,
	["number"] = true,
	["boolean"] = true,
	["table"] = true

}]=])
A("addons/opti_sunseteasy_blackseller/lua/","mkbseller/shared/sh_functions.lua",[=[
-- Get a const from the table MKBSeller.Constants
function MKBSeller:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKBSeller.Constants[sCategoryName] then
        return false, error("MKBSeller.Constants[sCategory] is not a valid category")
    end

    return MKBSeller.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKBSeller.Utils
function MKBSeller:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKBSeller:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKBSeller.Constants
function MKBSeller:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKBSeller.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKBSeller.Constants
function MKBSeller:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKBSeller.Constants["cColors"][sColorName]

end

-- Get the infos of a weapon
function MKBSeller:GetWeaponInfos(sWeaponClass)

    if not isstring(sWeaponClass) then
        return false, error("sWeaponClass is not valid string")
    end

    -- weapons.Get() already does a direct class lookup, so iterating the whole
    -- weapons.GetList() (hundreds of entries on DarkRP) was redundant work.
    local tWeaponInfos = weapons.Get(sWeaponClass)
    if istable(tWeaponInfos) then
        return tWeaponInfos
    end

    return false

end

-- Find the nearest NPC Medic
function MKBSeller:FindNearestEntity(pPlayer, sEntityClass)

    if not sEntityClass then return end

    local iDistance = 300 ^ 2
    local eFindedNPC = nil

    for i, eEntity in ipairs(ents.FindByClass(sEntityClass)) do

        if not IsValid(eEntity) then continue end
        local iDist = pPlayer:GetPos():DistToSqr(eEntity:GetPos())

        if iDist < iDistance then
            iDistance = iDist
            eFindedNPC = eEntity
        end

    end

    return eFindedNPC

end]=])
A("addons/opti_sunseteasy_calltoaction/lua/","sunseteasy_cta/client/cl_effects.lua",[=[
--[[
    SunsetEasy Call To Action - Effets Client
    Sons, notifications, interactions
]]

local cfg = SCTA.Config.Settings
local colors = SCTA.Config.Colors

SCTA.InZone = SCTA.InZone or {}

-- ============================================
-- SUPPRIMER LES ANCIENS HOOKS
-- ============================================

hook.Remove("HUDPaint", "SCTA_ProximityHUD")

-- ============================================
-- DÉTECTION DE ZONE
-- ============================================

-- Throttle : la detection de zone (son de proximite) n'a pas besoin de
-- tourner a chaque frame. On verifie ~5 fois/seconde et on compare en
-- distance au carre (pas de racine carree). Comportement identique.
local nextZoneCheck = 0
local activationRadiusSqr = (cfg.ActivationRadius or 80) ^ 2

hook.Add("Think", "SCTA_ZoneDetection", function()
    local now = CurTime()
    if now < nextZoneCheck then return end
    nextZoneCheck = now + 0.2

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local plyPos = ply:GetPos()

    for _, product in ipairs(SCTA.Config.Products) do
        local isInZone = plyPos:DistToSqr(product.pos) <= activationRadiusSqr
        local wasInZone = SCTA.InZone[product.id] or false

        SCTA.InZone[product.id] = isInZone

        if isInZone and not wasInZone then
            SCTA.OnEnterZone(product)
        end
    end
end)

function SCTA.OnEnterZone(product)
    surface.PlaySound("ui/buttonrollover.wav")
    
    local styleInfo = SCTA.Config.Styles[product.style or 1]
    local rarity = styleInfo and styleInfo.rarity or "Commun"
    
    notification.AddLegacy(product.title .. " [" .. rarity .. "]", NOTIFY_GENERIC, 4)
end

-- ============================================
-- INTERACTION AVEC E (RAYON REDUIT)
-- ============================================

hook.Add("PlayerBindPress", "SCTA_UseInteraction", function(ply, bind, pressed)
    if not pressed then return end
    if bind ~= "+use" then return end
    
    local plyPos = ply:GetPos()
    local buyRadius = cfg.BuyRadius or 100
    
    -- Trouver le produit le plus proche dans le petit rayon
    local closestProduct = nil
    local closestDist = buyRadius
    
    for _, product in ipairs(SCTA.Config.Products) do
        local dist = plyPos:Distance(product.pos)
        
        if dist <= buyRadius and dist < closestDist then
            closestDist = dist
            closestProduct = product
        end
    end
    
    if closestProduct then
        SCTA.OpenShopPage(closestProduct)
        return true
    end
end)

function SCTA.OpenShopPage(product)
    surface.PlaySound(cfg.InteractionSound)
    gui.OpenURL(product.url)
    notification.AddLegacy("Ouverture de la boutique...", NOTIFY_GENERIC, 3)
end

-- ============================================
-- COMMANDES
-- ============================================

concommand.Add("scta_reload", function()
    hook.Remove("HUDPaint", "SCTA_ProximityHUD")
    
    for _, mdl in pairs(SCTA.Models) do
        if IsValid(mdl) then mdl:Remove() end
    end
    SCTA.Models = {}
    
    hook.Run("InitPostEntity")
    
    print("[SCTA] Recharge! " .. #SCTA.Config.Products .. " produit(s)")
    notification.AddLegacy("SCTA recharge! " .. #SCTA.Config.Products .. " produit(s)", NOTIFY_GENERIC, 2)
end)

concommand.Add("scta_teststyle", function(ply, cmd, args)
    local productIndex = tonumber(args[1]) or 1
    local styleNum = tonumber(args[2])
    
    if not styleNum or styleNum < 1 or styleNum > 10 then
        print("[SCTA] Usage: scta_teststyle <produit> <style 1-10>")
        return
    end
    
    if SCTA.Config.Products[productIndex] then
        SCTA.Config.Products[productIndex].style = styleNum
        local styleInfo = SCTA.Config.Styles[styleNum]
        print("[SCTA] Produit " .. productIndex .. " -> Style " .. styleNum .. " (" .. styleInfo.name .. ")")
        notification.AddLegacy("Style: " .. styleInfo.name .. " [" .. styleInfo.rarity .. "]", NOTIFY_GENERIC, 3)
    end
end)

concommand.Add("scta_debug", function()
    print("[SCTA] === DEBUG ===")
    print("[SCTA] Produits: " .. #SCTA.Config.Products)
    print("[SCTA] BuyRadius: " .. (cfg.BuyRadius or 100))
    print("[SCTA] InteractionRadius: " .. cfg.InteractionRadius)
    for i, product in ipairs(SCTA.Config.Products) do
        local mdl = SCTA.Models[product.id]
        local status = IsValid(mdl) and "OK" or "MANQUANT"
        print("[SCTA] " .. i .. ". " .. product.id .. " - Modele: " .. status)
    end
end)
]=])
A("addons/opti_sunseteasy_calltoaction/lua/","sunseteasy_cta/client/cl_render.lua",[=[
--[[
    SunsetEasy Call To Action - Rendu Client
    10 styles d'effets + piedestal
    OPTIMISE POUR 100 JOUEURS
]]

local cfg = SCTA.Config.Settings
local colors = SCTA.Config.Colors

SCTA.Models = SCTA.Models or {}

-- ============================================
-- POLICES (utilise les valeurs de config)
-- ============================================

local function CreateFonts()
    surface.CreateFont("SCTA_Title3D", {
        font = "Arial",
        size = cfg.TitleSize or 60,
        weight = 700,
        antialias = true,
    })

    surface.CreateFont("SCTA_Desc3D", {
        font = "Arial",
        size = cfg.DescriptionSize or 40,
        weight = 500,
        antialias = true,
    })

    surface.CreateFont("SCTA_Hint3D", {
        font = "Arial",
        size = cfg.HintSize or 36,
        weight = 600,
        antialias = true,
    })
end

CreateFonts()

-- ============================================
-- MATERIAUX (cache)
-- ============================================

local matCircle = Material("effects/select_ring")
local matGlow = Material("sprites/glow04_noz")
local matBeam = Material("effects/lamp_beam")
local matFlare = Material("sprites/light_glow02_add")
local matSoft = Material("particle/particle_glow_05_addnofog")
local matLaser = Material("trails/laser")
local matPhysBeam = Material("sprites/physbeam")
local matWhite = Material("vgui/white")

-- ============================================
-- CACHE OPTIMISATION
-- ============================================

local cachedTime = 0
local cachedPulse = {}

-- Couleurs constantes hoistees (evite une realloc par frame)
local style9BeamColors = { Color(255, 0, 0), Color(255, 255, 0), Color(0, 255, 0), Color(0, 0, 255) }
local STYLE6_RING = Color(255, 100, 0)
local STYLE6_BEAM = Color(255, 150, 50)
local STYLE8_RING = Color(100, 150, 255)
local STYLE8_BOLT = Color(150, 200, 255)
local STYLE8_BEAM = Color(100, 150, 255)

local function UpdateCache()
    cachedTime = CurTime()
    cachedPulse[2] = (math.sin(cachedTime * 2) + 1) / 2
    cachedPulse[3] = (math.sin(cachedTime * 3) + 1) / 2
    cachedPulse[4] = (math.sin(cachedTime * 4) + 1) / 2
end

-- ============================================
-- INITIALISATION DES MODÈLES
-- ============================================

local function InitializeModels()
    for _, mdl in pairs(SCTA.Models) do
        if IsValid(mdl) then mdl:Remove() end
    end
    SCTA.Models = {}
    
    for _, product in ipairs(SCTA.Config.Products) do
        if product.model and product.model ~= "" then
            local mdl = ClientsideModel(product.model)
            if IsValid(mdl) then
                mdl:SetNoDraw(true)
                mdl:SetModelScale(product.modelScale or 1)
                SCTA.Models[product.id] = mdl
            end
        end
    end
    
    CreateFonts()
end

hook.Add("InitPostEntity", "SCTA_InitModels", InitializeModels)
if LocalPlayer() and IsValid(LocalPlayer()) then
    timer.Simple(0.5, InitializeModels)
end

-- ============================================
-- FONCTIONS UTILITAIRES
-- ============================================

local function Pulse(speed)
    return cachedPulse[speed] or 0.5
end

local function HSVToColor(h, s, v, a)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    
    if h < 60 then r, g, b = c, x, 0
    elseif h < 120 then r, g, b = x, c, 0
    elseif h < 180 then r, g, b = 0, c, x
    elseif h < 240 then r, g, b = 0, x, c
    elseif h < 300 then r, g, b = x, 0, c
    else r, g, b = c, 0, x end
    
    return Color((r + m) * 255, (g + m) * 255, (b + m) * 255, a or 255)
end

-- ============================================
-- PIEDESTAL (OPTIMISE)
-- ============================================

-- Couleurs constantes du piedestal (hoistees : plus d'allocation par frame)
local PED_DEFAULT = Color(40, 40, 40, 250)
local PED_S9      = Color(30, 25, 15, 250)
local PED_S7      = Color(25, 15, 35, 250)
local PED_S5      = Color(15, 20, 35, 250)
local PED_S3      = Color(15, 30, 20, 250)

-- SUNSET PERF 22/12/2026 : points du piedestal calcules une fois par position de produit (elles sont fixes)
-- au lieu de ~200 vecteurs par image ; vecteur et couleur de travail pour les etincelles des styles 6 et 10.
local PED_SEGMENTS, PED_HAUT = 16, 2
local tPiedestaux = setmetatable({}, { __mode = "k" })
local vSprite, cSprite = Vector(), Color(255, 255, 255)

local function PointsPiedestal(pos)
    local t = tPiedestaux[pos]
    if t then return t end
    local radius = cfg.GroundCircleRadius * 0.2
    t = { centre = pos + Vector(0, 0, PED_HAUT) }
    for i = 0, PED_SEGMENTS do
        local angle = (i / PED_SEGMENTS) * math.pi * 2
        t[i] = pos + Vector(math.cos(angle) * radius, math.sin(angle) * radius, PED_HAUT)
    end
    tPiedestaux[pos] = t
    return t
end

local function DrawPedestal(pos, color, style)

    local pedestalColor = PED_DEFAULT
    if style >= 9 then
        pedestalColor = PED_S9
    elseif style >= 7 then
        pedestalColor = PED_S7
    elseif style >= 5 then
        pedestalColor = PED_S5
    elseif style >= 3 then
        pedestalColor = PED_S3
    end
    
    local t = PointsPiedestal(pos)
    local centre = t.centre

    render.SetMaterial(matWhite)
    for i = 1, PED_SEGMENTS do
        render.DrawQuad(centre, t[i - 1], t[i], centre, pedestalColor)
    end
    
    render.SetMaterial(matLaser)
    for i = 1, PED_SEGMENTS do
        render.DrawBeam(t[i - 1], t[i], 2, 0, 1, color)
    end
end

-- ============================================
-- STYLES (OPTIMISES)
-- ============================================

local function DrawStyle1(pos, color)
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), cfg.GroundCircleRadius * 1.5, cfg.GroundCircleRadius * 1.5, ColorAlpha(color, 100), 0)
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(color, 60))
end

local function DrawStyle2(pos, color)
    local radius = cfg.GroundCircleRadius
    local pulse = 0.8 + Pulse(3) * 0.4
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.5 * pulse, radius * 1.5 * pulse, ColorAlpha(color, 130), cachedTime * 10)
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 20 + pulse * 15, 0, 1, ColorAlpha(color, 90))
end

local function DrawStyle3(pos, color, colorSecondary)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.8, radius * 1.8, ColorAlpha(color, 100), cachedTime * 30)
    render.DrawQuadEasy(pos + Vector(0,0,10), Vector(0,0,1), radius * 1.3, radius * 1.3, ColorAlpha(colorSecondary, 120), -cachedTime * 45)
    
    render.SetMaterial(matBeam)
    local twist = math.sin(cachedTime * 2) * 15
    render.DrawBeam(pos + Vector(twist, 0, 10), pos + Vector(-twist, 0, cfg.FlairHeight), 20, 0, 1, ColorAlpha(color, 70))
    render.DrawBeam(pos + Vector(-twist, 0, 10), pos + Vector(twist, 0, cfg.FlairHeight), 20, 0, 1, ColorAlpha(colorSecondary, 70))
end

local function DrawStyle4(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.5, radius * 1.5, ColorAlpha(color, 80), cachedTime * 20)
    
    render.SetMaterial(matGlow)
    for i = 1, 10 do
        local t = (cachedTime * 0.5 + i * 0.1) % 1
        local height = t * cfg.FlairHeight * 0.8
        local spiralRadius = radius * 0.5 * (1 - t * 0.5)
        local angle = t * math.pi * 6 + cachedTime * 2
        
        render.DrawSprite(Vector(pos.x + math.cos(angle) * spiralRadius, pos.y + math.sin(angle) * spiralRadius, pos.z + 15 + height), 20 * (1 - t * 0.7), 20 * (1 - t * 0.7), ColorAlpha(color, 255 * (1 - t)))
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 15, 0, 1, ColorAlpha(color, 50))
end

local function DrawStyle5(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matLaser)
    for i = 1, 6 do
        local angle1 = math.rad(i * 60 + cachedTime * 20)
        local angle2 = math.rad((i + 1) * 60 + cachedTime * 20)
        local p1 = pos + Vector(math.cos(angle1) * radius, math.sin(angle1) * radius, 10)
        local p2 = pos + Vector(math.cos(angle2) * radius, math.sin(angle2) * radius, 10)
        render.DrawBeam(p1, p2, 8, 0, 1, ColorAlpha(color, 200))
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0, 0, 10), pos + Vector(0, 0, cfg.FlairHeight), 18, 0, 1, ColorAlpha(color, 80))
end

local function DrawStyle6(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.8, radius * 1.8, ColorAlpha(STYLE6_RING, 120), cachedTime * 40)

    render.SetMaterial(matSoft)
    for i = 1, 8 do
        local t = (cachedTime * 1.5 + i * 0.125) % 1
        local height = t * 150
        local wobble = math.sin(cachedTime * 8 + i * 2) * (15 - t * 10)
        local randX = math.sin(i * 1.3) * radius * 0.4
        local randY = math.cos(i * 1.7) * radius * 0.4
        
        vSprite:SetUnpacked(pos.x + randX + wobble, pos.y + randY, pos.z + 10 + height)
        cSprite.r, cSprite.g, cSprite.b, cSprite.a = 255, 100 + t * 155, 0, 200 * (1 - t)
        render.DrawSprite(vSprite, 40 * (1 - t * 0.6), 40 * (1 - t * 0.6), cSprite)
    end
    
    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 35, 0, 1, ColorAlpha(STYLE6_BEAM, 40))
end

local function DrawStyle7(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    for i = 1, 3 do
        local ringRadius = radius * (0.5 + i * 0.3)
        local dir = (i % 2 == 0) and 1 or -1
        render.DrawQuadEasy(pos + Vector(0,0, 8 + i), Vector(0,0,1), ringRadius * 2, ringRadius * 2, ColorAlpha(color, 75), cachedTime * 40 * dir)
    end
    
    render.SetMaterial(matGlow)
    for i = 1, 12 do
        local t = (cachedTime * 0.8 + i * 0.083) % 1
        local height = t * cfg.FlairHeight * 0.6
        local spiralRadius = radius * (1 - t * 0.8)
        local angle = t * math.pi * 8 + i
        
        render.DrawSprite(Vector(pos.x + math.cos(angle) * spiralRadius, pos.y + math.sin(angle) * spiralRadius, pos.z + 15 + height), 18 * (1 - t * 0.5), 18 * (1 - t * 0.5), ColorAlpha(color, 220 * (1 - t * 0.5)))
    end
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 12), 60, 60, Color(0, 0, 0, 180))
    render.DrawSprite(pos + Vector(0, 0, 14), 90, 90, ColorAlpha(color, 120))
end

local function DrawStyle8(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 1.6, radius * 1.6, ColorAlpha(STYLE8_RING, 120), cachedTime * 50)

    render.SetMaterial(matPhysBeam)
    for i = 1, 3 do
        local startAngle = cachedTime * 2 + i * 2.094
        local startPos = pos + Vector(math.cos(startAngle) * radius * 0.8, math.sin(startAngle) * radius * 0.8, 10)
        local endPos = pos + Vector(math.sin(startAngle) * 10, math.cos(startAngle) * 10, 10 + 100 + i * 30)
        render.DrawBeam(startPos, endPos, 6, 0, 1, ColorAlpha(STYLE8_BOLT, 200))
    end

    render.SetMaterial(matBeam)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(STYLE8_BEAM, 60))
end

local function DrawStyle9(pos, color)
    local radius = cfg.GroundCircleRadius
    local hue = (cachedTime * 50) % 360
    local rainbowColor = HSVToColor(hue, 1, 1)
    
    render.SetMaterial(matCircle)
    render.DrawQuadEasy(pos + Vector(0,0,8), Vector(0,0,1), radius * 2, radius * 2, ColorAlpha(rainbowColor, 120), cachedTime * 30)
    
    render.SetMaterial(matBeam)
    for i, beamColor in ipairs(style9BeamColors) do
        local angle = cachedTime * 1.5 + (i - 1) * 1.57
        local offX = math.cos(angle) * 20
        local offY = math.sin(angle) * 20
        render.DrawBeam(pos + Vector(offX, offY, 10), pos + Vector(offX * 2, offY * 2, cfg.FlairHeight), 18, 0, 1, ColorAlpha(beamColor, 90))
    end
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 15), 120, 120, ColorAlpha(rainbowColor, 80))
end

local function DrawStyle10(pos, color)
    local radius = cfg.GroundCircleRadius
    
    render.SetMaterial(matCircle)
    for i = 1, 2 do
        local ringRadius = radius * (0.6 + i * 0.4)
        render.DrawQuadEasy(pos + Vector(0,0, 7 + i), Vector(0,0,1), ringRadius * 2, ringRadius * 2, ColorAlpha(Color(100, 50, 200), 70), cachedTime * (20 + i * 15))
    end
    
    render.SetMaterial(matGlow)
    for i = 1, 15 do
        local orbitSpeed = 0.3 + (i % 5) * 0.1
        local orbitRadius = radius * (0.3 + (i % 7) * 0.15)
        local orbitHeight = 15 + (i % 10) * 20
        local angle = cachedTime * orbitSpeed + i * 0.5
        
        local twinkle = 0.7 + math.sin(cachedTime * 5 + i * 2) * 0.3
        vSprite:SetUnpacked(pos.x + math.cos(angle) * orbitRadius, pos.y + math.sin(angle) * orbitRadius, pos.z + orbitHeight)
        cSprite.r, cSprite.g, cSprite.b, cSprite.a = 255, 255, 255, 255 * twinkle
        render.DrawSprite(vSprite, (8 + (i % 4) * 4) * twinkle, (8 + (i % 4) * 4) * twinkle, cSprite)
    end
    
    render.SetMaterial(matBeam)
    local cosmicHue = (cachedTime * 30) % 360
    local cosmicColor = HSVToColor(cosmicHue, 0.7, 1)
    render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 40, 0, 1, ColorAlpha(cosmicColor, 50))
    
    render.SetMaterial(matFlare)
    render.DrawSprite(pos + Vector(0, 0, 18), 80 * (0.8 + Pulse(2) * 0.4), 80 * (0.8 + Pulse(2) * 0.4), ColorAlpha(Color(200, 100, 255), 120))
end

SCTA.StyleFunctions = {
    [1] = DrawStyle1, [2] = DrawStyle2, [3] = DrawStyle3, [4] = DrawStyle4, [5] = DrawStyle5,
    [6] = DrawStyle6, [7] = DrawStyle7, [8] = DrawStyle8, [9] = DrawStyle9, [10] = DrawStyle10,
}

-- ============================================
-- RENDU DU MODÈLE FLOTTANT
-- ============================================

local function DrawFloatingModel(product, pos)
    local mdl = SCTA.Models[product.id]
    if not IsValid(mdl) then return end
    
    local floatOffset = math.sin(cachedTime * cfg.FloatSpeed) * cfg.FloatAmplitude
    local modelPos = pos + Vector(0, 0, cfg.ModelHeight + floatOffset)
    
    mdl:SetPos(modelPos)
    mdl:SetAngles(Angle(0, cachedTime * cfg.RotationSpeed, 0))
    mdl:SetupBones()
    mdl:DrawModel()
end

-- ============================================
-- RENDU TEXTE 3D2D
-- ============================================

local function DrawText3D(product, pos, dist)
    local floatOffset = math.sin(cachedTime * cfg.FloatSpeed) * cfg.FloatAmplitude
    local textPos = pos + Vector(0, 0, cfg.ModelHeight + floatOffset + 35)
    
    -- Calcul angle
    local ang = (textPos - EyePos()):GetNormalized():Angle()
    ang = Angle(0, ang.y, 0)
    ang:RotateAroundAxis(ang:Up(), -90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    
    -- Scale configurable
    local scale = cfg.TextScale or 0.08
    
    local color = product.color or colors.TitleColor
    local buyRadius = cfg.BuyRadius or 100
    
    cam.Start3D2D(textPos, ang, scale)
        -- Titre
        surface.SetFont("SCTA_Title3D")
        local tw, th = surface.GetTextSize(product.title)
        
        surface.SetTextColor(0, 0, 0, 220)
        surface.SetTextPos(-tw / 2 + 2, -50 + 2)
        surface.DrawText(product.title)
        
        surface.SetTextColor(color.r, color.g, color.b, 255)
        surface.SetTextPos(-tw / 2, -50)
        surface.DrawText(product.title)
        
        -- Description
        surface.SetFont("SCTA_Desc3D")
        local dw, dh = surface.GetTextSize(product.description)
        
        surface.SetTextColor(0, 0, 0, 200)
        surface.SetTextPos(-dw / 2 + 2, 20 + 2)
        surface.DrawText(product.description)
        
        surface.SetTextColor(220, 220, 220, 255)
        surface.SetTextPos(-dw / 2, 20)
        surface.DrawText(product.description)
        
        -- "[E] Acheter" seulement si PROCHE (BuyRadius)
        if dist < buyRadius then
            local hint = "[E] Acheter"
            surface.SetFont("SCTA_Hint3D")
            local hw, hh = surface.GetTextSize(hint)
            
            surface.SetTextColor(0, 0, 0, 200)
            surface.SetTextPos(-hw / 2 + 2, 80 + 2)
            surface.DrawText(hint)
            
            local pulse = 180 + Pulse(4) * 75
            surface.SetTextColor(50, 255, 50, pulse)
            surface.SetTextPos(-hw / 2, 80)
            surface.DrawText(hint)
        end
    cam.End3D2D()
end

-- ============================================
-- HOOK DE RENDU PRINCIPAL
-- ============================================

hook.Add("PostDrawTranslucentRenderables", "SCTA_RenderProducts", function(depth, skybox)
    if skybox then return end
    if depth then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    UpdateCache()
    
    local plyPos = ply:GetPos()
    local renderDistSqr = cfg.RenderDistance * cfg.RenderDistance

    for _, product in ipairs(SCTA.Config.Products) do
        local pos = product.pos
        local distSqr = plyPos:DistToSqr(pos)

        -- Cull sans racine carree (la majorite des produits sont hors champ)
        if distSqr > renderDistSqr then continue end

        local dist = math.sqrt(distSqr)
        
        local color = product.color or colors.Primary
        local colorSecondary = product.colorSecondary or colors.Secondary
        local style = product.style or 1
        
        if dist < 800 then
            DrawPedestal(pos, color, style)
            local styleFunc = SCTA.StyleFunctions[style]
            if styleFunc then
                if style == 3 then
                    styleFunc(pos, color, colorSecondary)
                else
                    styleFunc(pos, color)
                end
            end
        else
            render.SetMaterial(matBeam)
            render.DrawBeam(pos + Vector(0,0,10), pos + Vector(0,0, cfg.FlairHeight), 25, 0, 1, ColorAlpha(color, 60))
        end
        
        DrawFloatingModel(product, pos)
        DrawText3D(product, pos, dist)
    end
end)
]=])
A("addons/opti_sunseteasy_calltoaction/lua/","sunseteasy_cta/sh_config.lua",[=[
--[[
    SunsetEasy Call To Action - Configuration
    Définition des points d'affichage et produits
]]

SCTA.Config = SCTA.Config or {}

-- ============================================
-- PARAMÈTRES GÉNÉRAUX
-- ============================================

SCTA.Config.Settings = {
    ActivationRadius = 80,       -- Zone notification
    InteractionRadius = 400,     -- Zone affichage "[E] Acheter"
    BuyRadius = 100,             -- Zone pour VRAIMENT acheter (appui E)
    RenderDistance = 2000,
    RotationSpeed = 45,
    ModelHeight = 45,
    FloatAmplitude = 5,
    FloatSpeed = 2,
    FlairHeight = 500,
    GroundCircleRadius = 60,
    InteractionSound = "ui/buttonclick.wav",
    
    -- Tailles des textes (polices)
    TitleSize = 60,
    DescriptionSize = 40,
    HintSize = 36,
    
    -- Scale du texte 3D
    TextScale = 0.08,
}

-- ============================================
-- STYLES D'EFFETS (1-10)
-- ============================================

SCTA.Config.Styles = {
    [1] = { name = "Basic", rarity = "Commun" },
    [2] = { name = "Pulse", rarity = "Commun" },
    [3] = { name = "Double", rarity = "Peu Commun" },
    [4] = { name = "Spiral", rarity = "Peu Commun" },
    [5] = { name = "Hexa", rarity = "Rare" },
    [6] = { name = "Flame", rarity = "Rare" },
    [7] = { name = "Portal", rarity = "Epique" },
    [8] = { name = "Electric", rarity = "Epique" },
    [9] = { name = "Rainbow", rarity = "Legendaire" },
    [10] = { name = "Cosmic", rarity = "Legendaire" },
}

-- ============================================
-- COULEURS PAR DÉFAUT
-- ============================================

SCTA.Config.Colors = {
    Primary = Color(0, 200, 255, 255),
    Secondary = Color(255, 255, 255, 255),
    TitleColor = Color(255, 215, 0, 255),
    DescColor = Color(200, 200, 200, 255),
}

-- ============================================
-- PRODUITS À AFFICHER
-- ============================================

SCTA.Config.Products = {

    {
        id = "arx160",
        pos = Vector(-7337.799805, 7564.080566, 4800.031250),
        model = "models/weapons/tfa_ins2/w_arx160.mdl",
        modelScale = 1.5,
        title = "ARX 160 !",
        description = "28 de degats",
        url = "https://sunsetgames.fr/boutique-easyrp/produit/arx-160",
        color = Color(255, 0, 0),
        colorSecondary = Color(118, 118, 118),
        style = 10,
    },

    {
        id = "sniper120",
        pos = Vector(-6931.920410, 7559.335938, 4800.031250),
        model = "models/weapons/w_ins2_warface_amp_dsr1_d_t2.mdl",
        modelScale = 1.5,
        title = "Sniper DSR1 !",
        description = "120 de degats !",
        url = "https://sunsetgames.fr/boutique-easyrp/produit/dsr1-nikke",
        color = Color(255, 0, 0),
        colorSecondary = Color(118, 118, 118),
        style = 6,
    },

}

-- ============================================
-- COMMANDE POSITION
-- ============================================

if SERVER then
    concommand.Add("scta_getpos", function(ply)
        if not IsValid(ply) then return end

        -- Outil de dev (recuperer une position pour la config) : admin only.
        -- Evite le spam console/chat serveur par des joueurs malveillants.
        if not ply:IsAdmin() then
            ply:ChatPrint("[SCTA] Tu dois etre admin.")
            return
        end

        local pos = ply:GetPos()
        local formatted = string.format("Vector(%.2f, %.2f, %.2f)", pos.x, pos.y, pos.z)
        
        ply:ChatPrint("[SCTA] Ta position : " .. formatted)
        print("[SCTA] " .. ply:Nick() .. " : " .. formatted)
    end)
end
]=])
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/client/cl_crack_tools.lua",[=[
-- Les outils de diagnostic vivent sur le serveur, mais une commande enregistree
-- uniquement la-bas renvoie "Unknown command" dans la console du jeu. On les declare
-- donc aussi ici : elles relaient simplement la demande au serveur, qui verifie le rang.

SDR = SDR or {}

local tTools = {
    ["bkeypads_crack_debug"]  = 1,
    ["bkeypads_crack_state"]  = 2,
    ["bkeypads_crack_unlock"] = 3
}

for sCommand, iTool in pairs(tTools) do
    concommand.Add(sCommand, function(_, __, tArgs)
        -- net.Start echoue si le serveur n'a pas charge sa moitie de l'addon :
        -- autant le dire, plutot que de laisser la commande sans effet
        if not net.Start("SDR:Tools") then
            print("[bKeypads] Le serveur n'a pas charge l'addon (sv_crack_tools.lua). Redemarrage necessaire ?")
            return
        end

        net.WriteUInt(iTool, 3)
        net.WriteString(tArgs[1] or "")
        net.SendToServer()

        print(("[bKeypads] %s : demande envoyee au serveur."):format(sCommand))
    end)
end
]=])
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/client/cl_hud.lua",[=[
-- Barre de timing affichee quand un policier vise une fading door avec le belier epaule

SDR = SDR or {}

local tZoneColors = {
    [SDR.ZONE_GREEN]  = Color(46, 204, 113),
    [SDR.ZONE_ORANGE] = Color(230, 126, 34),
    [SDR.ZONE_RED]    = Color(192, 57, 43)
}

local tZoneTexts = {
    [SDR.ZONE_GREEN]  = "PARFAIT",
    [SDR.ZONE_ORANGE] = "PRESQUE",
    [SDR.ZONE_RED]    = "MANQUE"
}

local tBlockedTexts = {
    [SDR.STATUS_NO_WARRANT] = "Le propriétaire doit être recherché pour enfoncer cette porte",
    [SDR.STATUS_ALREADY]    = "Cette porte est déjà enfoncée"
}

-- La porte visee est-elle une fading door a portee du belier ?
function SDR:GetAimedDoor()
    local pPlayer = LocalPlayer()
    if not IsValid(pPlayer) or not pPlayer:Alive() then return nil end

    local wWeapon = pPlayer:GetActiveWeapon()
    if not IsValid(wWeapon) or not wWeapon.IsDarkRPDoorRam then return nil end
    if wWeapon.GetIronsights and not wWeapon:GetIronsights() then return nil end

    local tTrace = pPlayer:GetEyeTrace()
    if not SDR:IsFadingDoor(tTrace.Entity) then return nil end
    if pPlayer:EyePos():DistToSqr(tTrace.HitPos) > SDR.Config.MaxDistance ^ 2 then return nil end

    -- Porte deja ouverte : il n'y a plus rien a taper
    if bKeypads.FadingDoors:IsFaded(tTrace.Entity) then return nil end

    return tTrace.Entity
end

-- Style "Epure" du serveur (13/12/2026) : pas de fond, textes contoures et trait de
-- couleur (outils Sunset.Epure de la lib). La jauge de timing reste une vraie jauge,
-- plus fine, avec un bord sombre pour rester lisible sur un decor clair.
local function Rect(x, y, w, h, c, a)
    surface.SetDrawColor(c.r, c.g, c.b, a or 255)
    surface.DrawRect(math.Round(x), math.Round(y), math.Round(w), math.Round(h))
end

local cNoir = Color(0, 0, 0)

hook.Add("HUDPaint", "SDR:Minigame", function()

    local eDoor = SDR:GetAimedDoor()
    if not eDoor then return end

    -- C'est le serveur qui dit si la porte est enfoncable (le mandat n'est pas une
    -- information client) : tant qu'il n'a pas repondu, on n'affiche rien.
    local iStatus = SDR:GetStatus(eDoor)
    if not iStatus then return end

    local E = Sunset and Sunset.Epure
    if not E then return end
    local U = E.U

    local iWidth, iHeight = U(420), math.max(8, U(12))
    local x, y = math.Round((ScrW() - iWidth) / 2), math.floor(ScrH() * .72)

    -- Porte non enfoncable : on explique pourquoi, et ce qu'il reste a faire
    if iStatus ~= SDR.STATUS_OK then
        local tData = SDR:GetStatusData(eDoor)
        local bCanRequest = iStatus == SDR.STATUS_NO_WARRANT and tData and tData.ownerID ~= nil

        local sRaison = tBlockedTexts[iStatus] or "Porte inaccessible"
        local sAide = bCanRequest and ("Mettre %s en recherche"):format(tData.ownerName or "le propriétaire") or nil
        local pTitre, pRaison, pAide = Sunset:CreateFont("Bold", 13), Sunset:CreateFont("Bold", 17), Sunset:CreateFont("Bold", 14)

        local wBloc = (E.Largeur(sRaison, pRaison))
        if sAide then wBloc = math.max(wBloc, E.LargeurTouche("CLIC GAUCHE", 12) + U(8) + (E.Largeur(sAide, pAide))) end
        local hTitre, hRaison, hAide = U(18), U(24), U(28)
        local hBloc = hTitre + hRaison + (sAide and hAide or 0)
        local bx, by = math.Round((ScrW() - wBloc - U(12)) / 2), y - U(24)

        E.Trait(bx, by + U(2), hBloc - U(4), tZoneColors[SDR.ZONE_RED])
        local tx = bx + U(12)
        E.Texte("BÉLIER", pTitre, tx, by + hTitre / 2, E.cGris)
        E.Texte(sRaison, pRaison, tx, by + hTitre + hRaison / 2, E.cTexte)

        -- Le clic gauche ne sert a rien ici : on le recycle en demande de mandat
        if sAide then
            local cy = by + hTitre + hRaison + hAide / 2
            local iCapW = E.Touche(tx, cy, "CLIC GAUCHE", 12)
            E.Texte(sAide, pAide, tx + iCapW + U(8), cy, E.cGris)
        end

        return
    end

    -- Titre, et a droite l'etat de la porte : progression deja infligee
    local yTitre = y - U(16)
    E.Texte("BÉLIER", Sunset:CreateFont("Bold", 15), x, yTitre, E.cTexte)

    local fProgress = math.Clamp(SDR:GetProgress(eDoor) / SDR.Config.ProgressNeeded, 0, 1)
    local iStateW, iStateH = U(150), math.max(3, U(4))
    E.Texte("PORTE", Sunset:CreateFont("Bold", 12), x + iWidth - iStateW - U(8), yTitre, E.cGris, TEXT_ALIGN_RIGHT)
    E.Barre(x + iWidth - iStateW, yTitre - iStateH / 2, iStateW, iStateH, fProgress, E.cOrange)

    -- Jauge : rouge de bout en bout, puis orange, puis vert au centre
    Rect(x - 1, y - 1, iWidth + 2, iHeight + 2, cNoir, 190)
    Rect(x, y, iWidth, iHeight, tZoneColors[SDR.ZONE_RED])

    local iOrangeW = iWidth * SDR.Config.OrangeSize * 2
    Rect(x + (iWidth - iOrangeW) / 2, y, iOrangeW, iHeight, tZoneColors[SDR.ZONE_ORANGE])

    local iGreenW = iWidth * SDR.Config.GreenSize * 2
    Rect(x + (iWidth - iGreenW) / 2, y, iGreenW, iHeight, tZoneColors[SDR.ZONE_GREEN])

    -- Dernier coup porte : marqueur qui s'efface
    local tShot = SDR.LastShot
    if tShot and CurTime() - tShot.time < 1.2 then
        local fAlpha = math.Clamp((1.2 - (CurTime() - tShot.time)) / 1.2, 0, 1)
        local cColor = tShot.zone and tZoneColors[tShot.zone] or color_white

        local mw = math.max(3, U(3))
        Rect(x + iWidth * tShot.pos - mw / 2 - 1, y - U(7) - 1, mw + 2, iHeight + U(14) + 2, cNoir, 170 * fAlpha)
        Rect(x + iWidth * tShot.pos - mw / 2, y - U(7), mw, iHeight + U(14), cColor, 255 * fAlpha)

        if tShot.zone then
            E.Texte(tShot.opened and "PORTE ENFONCÉE" or tZoneTexts[tShot.zone], Sunset:CreateFont("Bold", 24), ScrW() / 2, y - U(52), cColor, TEXT_ALIGN_CENTER, nil, fAlpha)
        end
    end

    -- Curseur
    local fCooldown = SDR:GetCooldown()
    local bReady = fCooldown <= 0

    local cw = math.max(4, U(5))
    local cx = x + iWidth * SDR:GetCursorPos(CurTime()) - cw / 2
    Rect(cx - 1, y - U(5) - 1, cw + 2, iHeight + U(10) + 2, cNoir, bReady and 200 or 80)
    Rect(cx, y - U(5), cw, iHeight + U(10), color_white, bReady and 255 or 90)

    -- Rechargement du coup : jauge qui se remplit sous la barre
    if not bReady then
        E.Barre(x, y + iHeight + U(8), iWidth, math.max(2, U(3)), 1 - (fCooldown / SDR.Config.HitCooldown), E.cGris)
    end

    E.Texte(bReady and "Clic gauche quand le curseur est au centre" or ("Bélier prêt dans %.1f s"):format(fCooldown), Sunset:CreateFont("Bold", 14),
        ScrW() / 2, y + iHeight + U(26), bReady and E.cTexte or E.cGris, TEXT_ALIGN_CENTER)

end)
]=])
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/client/cl_network.lua",[=[
SDR = SDR or {}

-- Etat des portes renvoye par le serveur : [porte] = { status = , time = }
SDR.Status = SDR.Status or setmetatable({}, { __mode = "k" })

-- Reponse complete du serveur sur cette porte (statut + proprietaire), nil si pas de reponse
function SDR:GetStatusData(eEntity)
    local tData = SDR.Status[eEntity]
    if not tData or CurTime() - tData.time > 5 then return nil end

    return tData
end

-- Etat connu de la porte visee. Renvoie nil tant que le serveur n'a pas repondu :
-- sans reponse, on n'affiche rien et le clic ne fait rien.
function SDR:GetStatus(eEntity)
    local tData = SDR.Status[eEntity]

    -- On redemande regulierement : un mandat peut tomber ou expirer pendant l'assaut
    if (not tData or CurTime() - tData.time > 1.5) and (SDR.NextQuery or 0) <= CurTime() then
        SDR.NextQuery = CurTime() + 1

        net.Start("SDR:Query")
            net.WriteEntity(eEntity)
        net.SendToServer()
    end

    -- Une reponse vieille de plus de 5 s n'est plus fiable
    if not tData or CurTime() - tData.time > 5 then return nil end

    return tData.status
end

-- Temps restant avant le prochain coup
function SDR:GetCooldown()
    return math.max((SDR.NextHit or 0) - CurTime(), 0)
end

-- Coup porte : on annonce au serveur l'instant exact ou le joueur a clique,
-- c'est ce qui determine la zone touchee (le serveur verifie la coherence).
function SDR:SendHit(eEntity)
    SDR.NextHit = CurTime() + SDR.Config.HitCooldown

    net.Start("SDR:Hit")
        net.WriteEntity(eEntity)
        net.WriteDouble(CurTime())
    net.SendToServer()

    -- Retour visuel immediat : on marque l'endroit ou le joueur a tape,
    -- la couleur definitive arrive avec la reponse du serveur.
    SDR.LastShot = {
        pos = SDR:GetCursorPos(CurTime()),
        time = CurTime()
    }
end

-- Le belier tape une fading door : DarkRP laisse la main au mini-jeu
hook.Add("canDoorRam", "SDR:FadingDoorMinigame", function(pPlayer, tTrace, eEntity)
    if pPlayer ~= LocalPlayer() then return end
    if not SDR:IsFadingDoor(eEntity) then return end
    if pPlayer:EyePos():DistToSqr(tTrace.HitPos) > SDR.Config.MaxDistance ^ 2 then return end

    -- Mandat manquant, porte deja enfoncee, ou coup precedent trop recent : le clic ne
    -- declenche rien (le serveur refuse de toute facon, et previent le joueur)
    local iStatus = SDR:GetStatus(eEntity)
    if iStatus ~= SDR.STATUS_OK then

        -- Faute de mandat, le clic sert a autre chose : demander ce mandat
        if iStatus == SDR.STATUS_NO_WARRANT and IsFirstTimePredicted() then
            SDR:OpenWarrantMenu(eEntity)
        end

        return false
    end
    if SDR:GetCooldown() > 0 then return false end

    if IsFirstTimePredicted() then
        SDR:SendHit(eEntity)
    end

    return true
end)

-- Etat d'une porte, calcule par le serveur
net.Receive("SDR:Query", function()
    local eEntity = net.ReadEntity()
    local iStatus = net.ReadUInt(2)
    local bOwner = net.ReadBool()

    local sOwnerName, sOwnerID
    if bOwner then
        sOwnerName = net.ReadString()
        sOwnerID = net.ReadString()
    end

    if not IsValid(eEntity) then return end

    SDR.Status[eEntity] = {
        status = iStatus,
        time = CurTime(),
        ownerName = sOwnerName,
        ownerID = sOwnerID
    }
end)

-- Resultat du coup, calcule par le serveur
net.Receive("SDR:HitResult", function()
    local iZone = net.ReadUInt(2)
    local bOpened = net.ReadBool()

    SDR.LastShot = SDR.LastShot or { pos = SDR:GetCursorPos(CurTime()) }
    SDR.LastShot.time = CurTime()
    SDR.LastShot.zone = iZone
    SDR.LastShot.opened = bOpened

    local sSound = SDR.Config.Sounds[iZone]
    if sSound then
        surface.PlaySound(sSound)
    end
end)
]=])
A("addons/opti_sunseteasy_doorram/lua/","sunset_doorram/client/cl_warrant.lua",[=[
-- Menu d'avis de recherche, ouvert au clic gauche quand la porte visee ne peut pas
-- etre enfoncee parce que son proprietaire n'est pas recherche.
-- /wanted est immediat (pas de maire a convaincre), reserve aux forces de l'ordre.

SDR = SDR or {}

-- Motif propose par defaut
local DEFAULT_REASON = "Perquisition"

-- Une commande chat ne supporte ni guillemets ni retours a la ligne
local function CleanReason(sReason)
    sReason = string.gsub(sReason or "", "[\"\r\n]", "")
    sReason = string.Trim(sReason)

    return string.sub(sReason, 1, 60)
end

-- Champ de saisie au style du serveur
local function MakeEntry(vParent, sValue, cText)
    cText = cText or color_white

    local vEntry = vParent:Add("DTextEntry")
    vEntry:SetFont(Sunset:CreateFont("Medium", 17))
    vEntry:SetValue(sValue or "")
    vEntry:SetPaintBackground(false)

    vEntry.Paint = function(pnl, w, h)
        draw.RoundedBox(Sunset:RX(6), 0, 0, w, h, Sunset:GetColor("black_bg2"))
        pnl:DrawTextEntryText(cText, Sunset:GetColor("blue_bg5"), color_white)
    end

    return vEntry
end

-- Bouton au style du serveur
local function MakeButton(vParent, sText, cColor, fcClick)
    local vButton = vParent:Add("DButton")
    vButton:SetText("")
    vButton.DoClick = fcClick

    vButton.Paint = function(pnl, w, h)
        local cBackground = pnl:IsHovered() and cColor or ColorAlpha(cColor, 170)

        draw.RoundedBox(Sunset:RX(6), 0, 0, w, h, cBackground)
        draw.SimpleText(sText, Sunset:CreateFont("Bold", 17), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    return vButton
end

function SDR:OpenWarrantMenu(eEntity)
    if IsValid(SDR.vWarrantMenu) then return end

    local tData = SDR:GetStatusData(eEntity)
    if not tData or not tData.ownerID then
        notification.AddLegacy("Propriétaire de la porte introuvable.", NOTIFY_ERROR, 4) -- DarkRP.notify n'existe que cote serveur
        return
    end

    local sFontTitle = Sunset:CreateFont("Bold", 21)
    local sFontLabel = Sunset:CreateFont("Bold", 14)
    local sFontText = Sunset:CreateFont("Medium", 16)

    local iWidth, iHeight = Sunset:RX(560), Sunset:RY(346)
    local iPad = Sunset:RX(22)

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(iWidth, iHeight)
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:ShowCloseButton(false)
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, .15, 0)

    SDR.vWarrantMenu = vFrame

    local iHeaderH = Sunset:RY(58)

    vFrame.Paint = function(pnl, w, h)
        draw.RoundedBox(Sunset:RX(10), 0, 0, w, h, ColorAlpha(Sunset:GetColor("black_bg1"), 250))
        draw.RoundedBoxEx(Sunset:RX(10), 0, 0, w, iHeaderH, Sunset:GetColor("black_bg2"), true, true, false, false)
        draw.RoundedBoxEx(Sunset:RX(10), 0, 0, Sunset:RX(4), iHeaderH, Sunset:GetColor("red_bg3"), true, false, false, false)

        draw.SimpleText("AVIS DE RECHERCHE", sFontTitle, iPad, iHeaderH / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(("Propriétaire : %s"):format(tData.ownerName or "?"), sFontText, w - iPad - Sunset:RX(34), iHeaderH / 2, Sunset:GetColor("gray_bg1"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- Fermeture (la touche Echap fait la meme chose)
    local vClose = MakeButton(vFrame, "X", Sunset:GetColor("black_bg3"), function() vFrame:Remove() end)
    vClose:SetSize(Sunset:RX(28), Sunset:RX(28))
    vClose:SetPos(iWidth - Sunset:RX(28) - Sunset:RX(12), (iHeaderH - Sunset:RX(28)) / 2)

    local y = iHeaderH + Sunset:RY(22)

    -- Motif de la demande
    local vLabelReason = vFrame:Add("DLabel")
    vLabelReason:SetPos(iPad, y)
    vLabelReason:SetFont(sFontLabel)
    vLabelReason:SetTextColor(Sunset:GetColor("gray_bg1"))
    vLabelReason:SetText("MOTIF DE LA RECHERCHE")
    vLabelReason:SizeToContents()

    y = y + Sunset:RY(22)

    local vReason = MakeEntry(vFrame, DEFAULT_REASON)
    vReason:SetPos(iPad, y)
    vReason:SetSize(iWidth - iPad * 2, Sunset:RY(38))

    y = y + Sunset:RY(56)

    -- Commande envoyee
    local vLabelCommand = vFrame:Add("DLabel")
    vLabelCommand:SetPos(iPad, y)
    vLabelCommand:SetFont(sFontLabel)
    vLabelCommand:SetTextColor(Sunset:GetColor("gray_bg1"))
    vLabelCommand:SetText("COMMANDE ENVOYÉE")
    vLabelCommand:SizeToContents()

    y = y + Sunset:RY(22)

    local vCommand = MakeEntry(vFrame, "", Sunset:GetColor("green_bg1"))
    vCommand:SetPos(iPad, y)
    vCommand:SetSize(iWidth - iPad * 2, Sunset:RY(38))

    local function RefreshCommand()
        local sReason = CleanReason(vReason:GetValue())
        if sReason == "" then sReason = DEFAULT_REASON end

        vCommand:SetValue(("/wanted %s %s"):format(tData.ownerID, sReason))
    end

    RefreshCommand()
    vReason.OnChange = RefreshCommand
    vReason.OnValueChange = RefreshCommand

    y = y + Sunset:RY(50)

    -- Rappel du fonctionnement DarkRP
    local vInfo = vFrame:Add("DLabel")
    vInfo:SetPos(iPad, y)
    vInfo:SetSize(iWidth - iPad * 2, Sunset:RY(32))
    vInfo:SetFont(Sunset:CreateFont("Medium", 14))
    vInfo:SetTextColor(Sunset:GetColor("gray_bg1"))
    vInfo:SetWrap(true)
    vInfo:SetText("Le joueur est mis en recherche immédiatement. Réservé aux forces de l'ordre ; le motif est obligatoire.")

    y = y + Sunset:RY(40)

    -- Boutons
    local iButtonW = (iWidth - iPad * 2 - Sunset:RX(10)) / 2

    local vCopy = MakeButton(vFrame, "Copier la commande", Sunset:GetColor("black_bg3"), function()
        SetClipboardText(vCommand:GetValue())
        notification.AddLegacy("Commande copiée dans le presse-papier.", NOTIFY_GENERIC, 4)
    end)
    vCopy:SetPos(iPad, y)
    vCopy:SetSize(iButtonW, Sunset:RY(40))

    local vSend = MakeButton(vFrame, "Mettre en recherche", Sunset:GetColor("green_bg2"), function()
        local sCommand = string.Trim(vCommand:GetValue() or "")
        if sCommand == "" then return end

        RunConsoleCommand("say", sCommand)
        vFrame:Remove()
    end)
    vSend:SetPos(iPad + iButtonW + Sunset:RX(10), y)
    vSend:SetSize(iButtonW, Sunset:RY(40))

    -- Entree valide la demande, Echap ferme
    vReason.OnEnter = function() vSend:DoClick() end
    vCommand.OnEnter = function() vSend:DoClick() end

    vFrame.OnKeyCodePressed = function(pnl, iKey)
        if iKey == KEY_ESCAPE then pnl:Remove() end
    end

    vReason:RequestFocus()
    vReason:SetCaretPos(#vReason:GetValue())
end
]=])

