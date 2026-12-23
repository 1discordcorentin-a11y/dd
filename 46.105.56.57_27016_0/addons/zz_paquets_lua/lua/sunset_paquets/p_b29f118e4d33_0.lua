-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_b29f118e4d33.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/vgui/cl_gtamenu.lua",[=[
--[[---------------------------------------------------------------------------
    Sunset:GTAMenu : menu au clavier façon RageUI (F6 des joueurs, F7 du staff)

    Look « version A » (refonte du 12/12/2026) :
      - plus de bannière : une barre de titre fine avec le soleil Sunset,
        le chemin de la page (« Menu › Options ») et le compteur de lignes ;
      - lignes sombres, la ligne choisie en blanc ;
      - sous la liste : une phrase d'aide sur la ligne choisie, puis le rappel
        des touches.

    API historique (gardée telle quelle pour le menu staff) :
      AddContentPanel, ClearContentPanel, SetPanelTitle, SetHeaderTitle,
      SetPreviousOnglet, CustomRemove, ActiveOpenAnim, ActiveCloseAnim.

    Nouveau :
      AddRow{...}        ligne typée : "button", "toggle", "slider", "choice", "info"
      AddSeparator(s)    titre de groupe (non sélectionnable)
      AddBlock(h, fc)    bloc dessiné à la main (fiche du joueur, chiffres)
      SetPath{...}       chemin affiché dans la barre de titre
      SetChip(s, col)    pastille à droite du titre (ex. « STAFF »)
      SetCloseKey(s)     touche qui ferme le menu, rappelée en bas (« F6 »)
      Flash(s, bOk)      message de 3 s à la place de la phrase d'aide
      OpenPage / Back    pages empilées : Effacer revient à la page d'avant,
                         sur la ligne d'où on venait
      vFrame.fcSide      panneau à droite du menu pour toute la page
      tRow.fcSide        panneau à droite tant que cette ligne est choisie
      vFrame.fcPageThink appelé à chaque image tant que la page est affichée
      GetState/SetState  garder la page et la ligne pour rouvrir au même endroit
---------------------------------------------------------------------------]]

local PANEL = {}

-- Palette (mêmes teintes que le kit SunsetUI)
local C = {
    Bar      = Color(10, 13, 28, 250),
    Row      = Color(10, 13, 28, 225),
    Block    = Color(15, 19, 38, 245),
    Sel      = Color(255, 255, 255),
    Txt      = Color(238, 240, 255),
    TxtSel   = Color(10, 13, 28),
    Muted    = Color(154, 160, 195),
    MutedSel = Color(75, 81, 112),
    Line     = Color(255, 255, 255, 30),
    Acc1     = Color(255, 177, 85),
    Acc2     = Color(255, 122, 72),
    Acc3     = Color(255, 77, 109),
    Green    = Color(46, 230, 168),
    Red      = Color(255, 93, 108),
    Gold     = Color(255, 194, 75),
    Blue     = Color(143, 155, 255),
    KeyLine  = Color(255, 255, 255, 75),
    Off      = Color(255, 255, 255, 46),
    OffSel   = Color(10, 13, 28, 40),
    Knob     = Color(154, 160, 195),
    White    = Color(255, 255, 255),
}
Sunset.GTAColors = C

-- Polices : peu de tailles, partagées avec le reste des menus Sunset
local tFonts = {}
local function F(sWeight, iSize)
    local k = sWeight .. iSize
    local s = tFonts[k]
    if not s then
        s = Sunset:CreateFont(sWeight, iSize) or "DermaDefault"
        tFonts[k] = s
    end
    return s
end
hook.Add("Sunset:Library:OnScreenSizeChanged", "Sunset:GTAMenu:Polices", function() tFonts = {} end)

local function Upper(s)
    if SunsetUI and SunsetUI.Upper then return SunsetUI.Upper(s) end
    return string.upper(s)
end

local function Mix(f, a, b, out)
    out.r = a.r + (b.r - a.r) * f
    out.g = a.g + (b.g - a.g) * f
    out.b = a.b + (b.b - a.b) * f
    out.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * f
    return out
end

-- Petits dessins ----------------------------------------------------------------
local tTri = { {}, {}, {} }
local function Triangle(cx, cy, iSize, sDir, col)
    local s = iSize / 2
    local a, b, c = tTri[1], tTri[2], tTri[3]
    if sDir == "r" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx - s * 0.6, cy - s, cx + s * 0.7, cy, cx - s * 0.6, cy + s
    elseif sDir == "l" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx + s * 0.6, cy + s, cx - s * 0.7, cy, cx + s * 0.6, cy - s
    elseif sDir == "u" then
        a.x, a.y, b.x, b.y, c.x, c.y = cx - s, cy + s * 0.6, cx, cy - s * 0.7, cx + s, cy + s * 0.6
    else
        a.x, a.y, b.x, b.y, c.x, c.y = cx + s, cy - s * 0.6, cx, cy + s * 0.7, cx - s, cy - s * 0.6
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(tTri)
end

local function Toggle(xRight, cy, bOn, fSel, cOn)
    local w, h = Sunset:RX(34), Sunset:RY(18)
    local x, y = xRight - w, math.floor(cy - h / 2)
    local cBg = bOn and (cOn or C.Acc2) or (fSel > 0.5 and C.OffSel or C.Off)
    draw.RoundedBox(h / 2, x, y, w, h, cBg)
    local k = h - Sunset:RY(4)
    local kx = bOn and (x + w - k - Sunset:RY(2)) or (x + Sunset:RY(2))
    draw.RoundedBox(k / 2, kx, y + Sunset:RY(2), k, k, bOn and C.White or C.Knob)
    return w
end

-- Pastille arrondie, alignée à droite sur xRight ; renvoie sa largeur
local function Pill(sText, xRight, cy, cBg, cFg, sFont)
    sFont = sFont or F("Bold", 13)
    surface.SetFont(sFont)
    local tw, th = surface.GetTextSize(sText)
    local pw, ph = tw + Sunset:RX(16), th + Sunset:RY(4)
    draw.RoundedBox(ph / 2, xRight - pw, math.floor(cy - ph / 2), pw, ph, cBg)
    draw.SimpleText(sText, sFont, xRight - pw / 2, cy, cFg, 1, 1)
    return pw
end
Sunset.GTAPill = Pill

-- ---------------------------------------------------------------------------
-- Logo du serveur (barre de titre). Même image que le F4 (SF4.Config.LogoImgur),
-- chargée par SunsetUI.WebMaterial (fichier gardé dans data/sunset_ui/).
-- Le PNG est carré avec de grandes marges : on ne dessine que la partie visible.
-- Autre image : dessinée en « cover » dans un cadre 3,5 x 1.
-- ---------------------------------------------------------------------------
local LOGO_DEFAUT = "https://i.imgur.com/o0W9WLl.png"
local tLogoCrop = {
    ["https://i.imgur.com/o0W9WLl.png"] = { 156 / 1900, 748 / 1900, 1734 / 1900, 1201 / 1900 },
}

-- Dessine le logo (hauteur iH, centré sur cy) et renvoie sa largeur, ou nil
-- s'il n'est pas (encore) chargé
local function DrawLogo(x, cy, iH)
    local sUrl = (SF4 and SF4.Config and SF4.Config.LogoImgur) or LOGO_DEFAUT
    if not (SunsetUI and SunsetUI.WebMaterial) then return end
    local m = SunsetUI.WebMaterial(sUrl)
    if not m then return end

    local t = tLogoCrop[sUrl]
    if t and m:Width() > 0 and m:Height() > 0 then
        local iW = iH * ((t[3] - t[1]) * m:Width()) / ((t[4] - t[2]) * m:Height())
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(x, cy - iH / 2, iW, iH, t[1], t[2], t[3], t[4])
        return iW
    elseif SunsetUI.DrawMaterialCover then
        SunsetUI.DrawMaterialCover(m, x, cy - iH / 2, iH * 3.5, iH)
        return iH * 3.5
    end
end

-- ---------------------------------------------------------------------------
-- Photo Steam ronde (12/12/2026), à la place des initiales.
-- À appeler pendant le Paint d'un panneau : un AvatarImage (panneau natif de
-- GMod, pas de DHTML) enfant de ce panneau est peint à la main à travers un
-- masque rond (stencil). Dans un bloc (AddBlock) ou dans le panneau de droite
-- (fcSide), pas besoin de donner le panneau : il est connu.
-- Renvoie false sans rien dessiner si le joueur n'est pas valide.
-- ---------------------------------------------------------------------------
local tCircles = {}
local function CirclePoly(cx, cy, r)
    local sKey = cx .. ":" .. cy .. ":" .. r
    local t = tCircles[sKey]
    if t then return t end
    t = {}
    for i = 0, 31 do
        local a = math.rad(i / 32 * -360)
        t[#t + 1] = { x = cx + math.sin(a) * r, y = cy + math.cos(a) * r }
    end
    tCircles[sKey] = t
    return t
end

function Sunset.GTAAvatar(pPlayer, x, y, iSize, pnl)
    pnl = pnl or Sunset.vGTAPaintPanel
    if not IsValid(pnl) or not IsValid(pPlayer) then return false end
    x, y, iSize = math.Round(x), math.Round(y), math.Round(iSize)
    if iSize < 4 then return false end

    local av = pnl.vSunsetAvatar
    if not IsValid(av) then
        av = vgui.Create("AvatarImage", pnl)
        av:SetPaintedManually(true)
        av:SetMouseInputEnabled(false)
        pnl.vSunsetAvatar = av
    end
    local iRes = iSize > 64 and 184 or 64
    if av.pSunset ~= pPlayer or av.iSunsetRes ~= iRes then
        av:SetPlayer(pPlayer, iRes)
        av.pSunset, av.iSunsetRes = pPlayer, iRes
    end
    if av.iSunsetX ~= x or av.iSunsetY ~= y or av.iSunsetS ~= iSize then
        av:SetPos(x, y)
        av:SetSize(iSize, iSize)
        av.iSunsetX, av.iSunsetY, av.iSunsetS = x, y, iSize
    end

    -- Masque : un disque dans le stencil, puis la photo seulement dedans
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(CirclePoly(x + iSize / 2, y + iSize / 2, iSize / 2))
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    av:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
    return true
end

-- Touche du clavier dessinée (« Entrée », « F6 », flèches)
local function KeyCap(x, cy, sKey)
    local h = Sunset:RY(22)
    local y = math.floor(cy - h / 2)
    local w
    if sKey == "r" then
        w = Sunset:RX(22)
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        Triangle(x + w / 2, cy, Sunset:RY(8), "r", C.Txt)
    elseif sKey == "ud" or sKey == "lr" then
        w = Sunset:RX(30)
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        local t = Sunset:RY(8)
        if sKey == "ud" then
            Triangle(x + w * 0.32, cy, t, "u", C.Txt)
            Triangle(x + w * 0.68, cy, t, "d", C.Txt)
        else
            Triangle(x + w * 0.3, cy, t, "l", C.Txt)
            Triangle(x + w * 0.7, cy, t, "r", C.Txt)
        end
    else
        surface.SetFont(F("Bold", 13))
        local tw = surface.GetTextSize(sKey)
        w = math.max(Sunset:RX(22), tw + Sunset:RX(10))
        surface.SetDrawColor(C.KeyLine)
        surface.DrawOutlinedRect(x, y, w, h, 1)
        draw.SimpleText(sKey, F("Bold", 13), x + w / 2, cy, C.Txt, 1, 1)
    end
    return w
end

-- Coupe un texte en lignes pour une largeur donnée (résultat gardé en cache)
local tWrapCache, iWrapCount = {}, 0
local function Wrap(sText, sFont, iWidth)
    local k = sFont .. "|" .. iWidth .. "|" .. sText
    local t = tWrapCache[k]
    if t then return t end
    if iWrapCount > 200 then tWrapCache, iWrapCount = {}, 0 end
    surface.SetFont(sFont)
    t = {}
    local sLine = ""
    for sWord in string.gmatch(sText, "%S+") do
        local sTry = (sLine == "") and sWord or (sLine .. " " .. sWord)
        if surface.GetTextSize(sTry) > iWidth and sLine ~= "" then
            t[#t + 1] = sLine
            sLine = sWord
        else
            sLine = sTry
        end
    end
    if sLine ~= "" then t[#t + 1] = sLine end
    tWrapCache[k] = t
    iWrapCount = iWrapCount + 1
    return t
end

-- Début du dernier caractère (UTF-8). utf8.offset de GMod plante quand le
-- texte finit par un accent (« initial position is a continuation byte »).
local function LastCharStart(s)
    local i = #s
    while i > 1 do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then break end
        i = i - 1
    end
    return i
end

local function Resolve(v, ...)
    if isfunction(v) then return v(...) end
    return v
end

-- ---------------------------------------------------------------------------
-- Création
-- ---------------------------------------------------------------------------
function PANEL:Init()

    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end
    Sunset.vGTAMenu = self

    self.bAnimClose = false
    self.iTallPanel = Sunset:RY(40)
    self.sHeaderTitle = "Sunset EasyRP"

    self.sPanelTitle = "Menu principal"
    self.tPath = { "Menu principal" }
    self.iSelected = 1
    self.iSelectedOnglet = 0

    self.tContentsPanel = {}
    self.tStack = {}
    self.cTmp = Color(0, 0, 0)

    self.vHeader = self:Add("DPanel")
    self.vHeader:SetText("")
    self.vHeader.Paint = function(pnl, w, h) self:PaintHeader(w, h) end

    self.vScroll = vgui.Create("DScrollPanel", self)
    self.vScroll:GetVBar():SetWide(0)
    self.vScroll.Paint = nil

end

-- ---------------------------------------------------------------------------
-- Lignes : API historique
-- ---------------------------------------------------------------------------
function PANEL:AddContentPanel(sPanelName, bIsCategory, fcContentPanel, fcCustomPaintPanel, fcActionPanel, fcHoveredPanel)

    sPanelName = sPanelName or "Example"
    bIsCategory = bIsCategory or false

    -- Ligne par défaut : le texte, et un chevron si elle ouvre quelque chose
    fcCustomPaintPanel = fcCustomPaintPanel or function(vContentPanel, w, h, cCustomColor)
        draw.SimpleText(sPanelName, F("Medium", 18), Sunset:RX(14), h / 2 - Sunset:RY(1), cCustomColor, 0, 1)
        if not bIsCategory then
            Triangle(w - Sunset:RX(18), h / 2, Sunset:RY(9), "r", (vContentPanel.iAlpha or 0) > 127 and C.Acc2 or C.Muted)
        end
    end

    fcActionPanel = fcActionPanel or function(vContentPanel, vFrame) end
    fcHoveredPanel = fcHoveredPanel or function(vContentPanel, vFrame) end

    local iContentId = #self.tContentsPanel + 1
    local vPanel = self.vScroll:Add("DPanel")
    vPanel:Dock(TOP)
    vPanel:DockMargin(0, 0, 0, 0)
    vPanel:SetTall(Sunset:RY(38))
    vPanel:SetText("")
    vPanel.iContentId = iContentId
    vPanel.bIsCategory = bIsCategory
    vPanel.sPanelName = sPanelName
    vPanel.fcActionPanel = fcActionPanel
    vPanel.Paint = function(pnl, w, h)

        local bActive = (self.iSelected == pnl.iContentId) or pnl:IsHovered()
        local iFrameTime = FrameTime() * 14

        pnl.iLerp = Lerp(iFrameTime, pnl.iLerp or 255, (bActive and not pnl.bIsCategory) and 0 or 255)
        pnl.iAlpha = Lerp(iFrameTime, pnl.iAlpha or 0, (bActive and not pnl.bIsCategory) and 255 or 0)

        -- Les lignes typées (AddRow) dessinent elles-mêmes leur sélection
        if not pnl.tRow then
            local cCustomColor = Color(pnl.iLerp, pnl.iLerp, pnl.iLerp)
            if pnl.iAlpha > 1 then
                draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(color_white, pnl.iAlpha))
            end
            if isfunction(fcCustomPaintPanel) then
                fcCustomPaintPanel(pnl, w, h, cCustomColor)
            end
        elseif isfunction(fcCustomPaintPanel) then
            fcCustomPaintPanel(pnl, w, h)
        end

    end
    vPanel.Think = function(pnl)
        if (self.iSelected == pnl.iContentId or pnl:IsHovered()) and isfunction(fcHoveredPanel) then
            fcHoveredPanel(pnl, self)
        end
    end

    if isfunction(fcContentPanel) then
        fcContentPanel(vPanel)
    end

    self.tContentsPanel[iContentId] = vPanel

    return vPanel

end

function PANEL:ClearContentPanel()

    self.iSelected = 1
    self.tFlash = nil

    self.vScroll:Clear()
    self.tContentsPanel = {}
    self.bNoSelectable = nil

    -- Réglages propres à la page : la page suivante les redonne si besoin
    self.fcSide = nil
    self.fcPageThink = nil

end

function PANEL:SetHeaderTitle(sText)
    self.sHeaderTitle = sText
end

function PANEL:SetPanelTitle(sText)
    self.sPanelTitle = sText
    self.tPath = { sText }
end

function PANEL:SetPath(tPath)
    self.tPath = tPath
    self.sPanelTitle = tPath[#tPath]
end

function PANEL:SetChip(sText, cColor)
    self.sChip = sText
    self.cChip = cColor or C.Red
end

function PANEL:SetCloseKey(sKey)
    self.sCloseKey = sKey
end

-- Phrase d'aide fixe (quand la ligne choisie n'en a pas)
function PANEL:SetDescription(sText)
    self.sDescription = sText
end

function PANEL:Flash(sText, bOk)
    self.tFlash = { sText = sText, bOk = bOk ~= false, fEnd = CurTime() + 3 }
end

-- ---------------------------------------------------------------------------
-- Lignes typées
-- ---------------------------------------------------------------------------
local function IsDisabled(t, vRow)
    return t.fcDisabled and t.fcDisabled(vRow) or false
end

--[[ t = {
        sType     = "button" | "toggle" | "slider" | "choice" | "info"
        sLabel    = texte, sSub = petite ligne dessous (texte ou fonction)
        sIcon     = icône du kit SunsetUI (rien n'est dessiné si elle manque)
        cIcon, cColor = couleurs de l'icône et du texte
        sHint     = petit texte gris à droite, sPill / cPill / cPillTxt = pastille
        bChevron  = la ligne ouvre une page
        sDesc     = phrase d'aide (texte ou fonction)
        fcGet / fcSet          interrupteur, curseur, choix
        iMin, iMax, iStep, fcFormat   curseur
        tChoices  = { { "Libellé", valeur }, ... }   choix
        fcValue, cValue        info : valeur à droite
        fcAction(vRow, vFrame) bouton (et Entrée sur un choix / interrupteur)
        bConfirm  = demande un 2e appui sur Entrée
        fcDisabled = fonction : ligne grisée et sans action
        cOn       = couleur de l'interrupteur allumé (orange par défaut)
        fcRight(vRow, vFrame)  action de la flèche droite (sRightLabel dans le rappel)
        fcPaint(vRow, w, h, bSel, f)  dessin libre de la ligne (fond déjà fait)
        key       = identifiant : la ligne reste choisie quand la page se recharge
        fcSide(w, h, vRow, vFrame)    panneau à droite, renvoie sa hauteur
        iTall     = hauteur de la ligne
     } ]]
function PANEL:AddRow(t)

    t = t or {}
    t.sType = t.sType or "button"

    local vRow = self:AddContentPanel(isstring(t.sLabel) and t.sLabel or "", false, nil,
        function(pnl, w, h) self:PaintRow(pnl, w, h) end,
        function(pnl) self:RowEnter(pnl) end)

    vRow.tRow = t
    if t.iTall then
        vRow:SetTall(t.iTall)
    elseif t.sSub then
        vRow:SetTall(Sunset:RY(46))
    end
    if t.sType == "toggle" or t.sType == "slider" or t.sType == "choice" then
        vRow.fcLeftRight = function(pnl, _, iDir) self:RowLeftRight(pnl, iDir) end
    elseif t.fcRight then
        vRow.fcLeftRight = function(pnl, _, iDir)
            if iDir > 0 and not IsDisabled(t, pnl) then t.fcRight(pnl, self) end
        end
    end

    return vRow

end

function PANEL:AddSeparator(sLabel)
    local vSep = self:AddContentPanel(sLabel or "", true, nil, function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Row)
        local sText = Upper(pnl.sPanelName)
        local sFont = F("Bold", 13)
        surface.SetFont(sFont)
        local tw = (sText ~= "") and surface.GetTextSize(sText) or 0
        local cx, cy = w / 2, math.floor(h / 2)
        local iPad = Sunset:RX(14)
        local iGap = (tw > 0) and (tw / 2 + Sunset:RX(10)) or 0
        surface.SetDrawColor(C.Line)
        surface.DrawRect(iPad, cy, cx - iGap - iPad, 1)
        surface.DrawRect(cx + iGap, cy, w - iPad - cx - iGap, 1)
        if tw > 0 then draw.SimpleText(sText, sFont, cx, cy, C.Muted, 1, 1) end
    end)
    vSep.tSep = true
    vSep:SetTall(Sunset:RY(28))
    return vSep
end

function PANEL:AddBlock(iTall, fcPaint)
    local vBlock = self:AddContentPanel(" ", true, nil, function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, C.Block)
        if fcPaint then
            Sunset.vGTAPaintPanel = pnl
            fcPaint(pnl, w, h)
            Sunset.vGTAPaintPanel = nil
        end
    end)
    vBlock:SetTall(iTall)
    return vBlock
end

function PANEL:RowEnter(vRow)

    local t = vRow.tRow
    if not t or IsDisabled(t, vRow) then return end

    if t.bConfirm and t.sType == "button" then
        if not vRow.fConfirmUntil or vRow.fConfirmUntil < CurTime() then
            vRow.fConfirmUntil = CurTime() + 4
            self:Flash(Resolve(t.sConfirm, vRow) or "Appuie encore sur Entrée pour confirmer.", false)
            surface.PlaySound("buttons/lightswitch2.wav")
            return
        end
        vRow.fConfirmUntil = nil
    end

    if t.sType == "toggle" then
        t.fcSet(not t.fcGet(), vRow, self)
        surface.PlaySound("buttons/lightswitch2.wav")
        return
    elseif t.sType == "choice" then
        if t.fcAction then return t.fcAction(vRow, self) end
        return self:RowLeftRight(vRow, 1)
    end

    if t.fcAction then
        t.fcAction(vRow, self)
    end

end

function PANEL:RowLeftRight(vRow, iDir)

    local t = vRow.tRow
    if not t or IsDisabled(t, vRow) then return end

    if t.sType == "toggle" then
        local bWant = iDir > 0
        if t.fcGet() ~= bWant then
            t.fcSet(bWant, vRow, self)
            surface.PlaySound("buttons/lightswitch2.wav")
        end
    elseif t.sType == "slider" then
        local iMin, iMax, iStep = t.iMin or 0, t.iMax or 100, t.iStep or 10
        local fCur = tonumber(t.fcGet()) or iMin
        local fNew = math.Clamp(math.Round((fCur + iDir * iStep) / iStep) * iStep, iMin, iMax)
        if fNew ~= fCur then
            t.fcSet(fNew, vRow, self)
            surface.PlaySound("buttons/button15.wav")
        end
    elseif t.sType == "choice" then
        local tC = t.tChoices or {}
        if #tC == 0 then return end
        local cur, iIdx = t.fcGet(), 1
        for i, c in ipairs(tC) do
            if c[2] == cur then iIdx = i break end
        end
        iIdx = ((iIdx - 1 + iDir) % #tC) + 1
        t.fcSet(tC[iIdx][2], vRow, self)
        surface.PlaySound("buttons/button15.wav")
    end

end

function PANEL:PaintRow(vRow, w, h)

    local t = vRow.tRow
    local f = (vRow.iAlpha or 0) / 255
    local bSel = f > 0.5
    local bOff = IsDisabled(t, vRow)

    if f > 0.004 then
        draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(C.Sel, vRow.iAlpha))
    end

    if t.fcPaint then return t.fcPaint(vRow, w, h, bSel, f) end

    local cy = h / 2
    local x = Sunset:RX(14)
    local xRight = w - Sunset:RX(14)

    -- Icône (seulement si le PNG existe chez le joueur)
    local sIcon = Resolve(t.sIcon, vRow)
    if sIcon and SunsetUI and SunsetUI.IconMat and SunsetUI.IconMat(sIcon) then
        local iSize = Sunset:RY(17)
        local cIcon = bSel and C.Acc2 or (t.cIcon or C.Muted)
        SunsetUI.DrawIconC(sIcon, x + iSize / 2, cy, iSize, cIcon)
        x = x + iSize + Sunset:RX(10)
    end

    -- Partie droite, de droite à gauche
    local cMuted = bSel and C.MutedSel or C.Muted
    local sType = t.sType

    if sType == "toggle" then
        xRight = xRight - Toggle(xRight, cy, t.fcGet() and true or false, f, Resolve(t.cOn, vRow)) - Sunset:RX(10)
    elseif sType == "slider" then
        local iMin, iMax = t.iMin or 0, t.iMax or 100
        local fVal = tonumber(t.fcGet()) or iMin
        local sVal = t.fcFormat and t.fcFormat(fVal) or (math.Round(fVal) .. " %")
        local iArrow = Sunset:RY(9)
        if bSel then
            Triangle(xRight - iArrow / 2, cy, iArrow, "r", C.Acc2)
            xRight = xRight - iArrow - Sunset:RX(6)
        end
        draw.SimpleText(sVal, F("Bold", 15), xRight, cy, bSel and C.TxtSel or C.Txt, 2, 1)
        xRight = xRight - Sunset:RX(46)
        local tw, th = Sunset:RX(96), Sunset:RY(6)
        local ty = math.floor(cy - th / 2)
        draw.RoundedBox(th / 2, xRight - tw, ty, tw, th, bSel and C.OffSel or C.Off)
        local fFill = math.Clamp((fVal - iMin) / math.max(iMax - iMin, 1), 0, 1)
        if fFill > 0 then
            draw.RoundedBox(th / 2, xRight - tw, ty, math.max(th, tw * fFill), th, C.Acc2)
        end
        xRight = xRight - tw - Sunset:RX(8)
        if bSel then
            Triangle(xRight - iArrow / 2, cy, iArrow, "l", C.Acc2)
            xRight = xRight - iArrow - Sunset:RX(6)
        end
        xRight = xRight - Sunset:RX(4)
    elseif sType == "choice" then
        local cur, sVal = t.fcGet(), "?"
        for _, c in ipairs(t.tChoices or {}) do
            if c[2] == cur then sVal = c[1] break end
        end
        local iArrow = Sunset:RY(9)
        local cArrow = bSel and C.Acc2 or C.Muted
        Triangle(xRight - iArrow / 2, cy, iArrow, "r", cArrow)
        xRight = xRight - iArrow - Sunset:RX(8)
        surface.SetFont(F("Bold", 15))
        local tw = surface.GetTextSize(sVal)
        draw.SimpleText(sVal, F("Bold", 15), xRight, cy, bSel and C.TxtSel or C.Txt, 2, 1)
        xRight = xRight - tw - Sunset:RX(8)
        Triangle(xRight - iArrow / 2, cy, iArrow, "l", cArrow)
        xRight = xRight - iArrow - Sunset:RX(10)
    elseif sType == "info" then
        local sVal = tostring(Resolve(t.fcValue, vRow) or "")
        surface.SetFont(F("Bold", 16))
        local tw = surface.GetTextSize(sVal)
        draw.SimpleText(sVal, F("Bold", 16), xRight, cy, bSel and C.TxtSel or (t.cValue or C.Txt), 2, 1)
        xRight = xRight - tw - Sunset:RX(12)
    elseif t.bChevron then
        Triangle(xRight - Sunset:RY(4), cy, Sunset:RY(9), "r", bSel and C.Acc2 or C.Muted)
        xRight = xRight - Sunset:RX(18)
    end

    -- Pastille
    local sPill = Resolve(t.sPill, vRow)
    if sPill and sPill ~= "" then
        local cBg = Resolve(t.cPill, vRow) or Color(255, 177, 85, 46)
        local cFg = Resolve(t.cPillTxt, vRow) or C.Acc1
        xRight = xRight - Pill(sPill, xRight, cy, cBg, cFg) - Sunset:RX(8)
    end

    -- Plusieurs pastilles : { { texte, fond, texte }, ... } de gauche à droite
    local tPills = t.fcPills and t.fcPills(vRow)
    if tPills then
        for i = #tPills, 1, -1 do
            local p = tPills[i]
            xRight = xRight - Pill(p[1], xRight, cy, p[2], p[3]) - Sunset:RX(6)
        end
        xRight = xRight - Sunset:RX(2)
    end

    -- Petit texte gris
    local sHint = Resolve(t.sHint, vRow)
    if sHint and sHint ~= "" then
        surface.SetFont(F("Medium", 14))
        local tw = surface.GetTextSize(sHint)
        draw.SimpleText(sHint, F("Medium", 14), xRight, cy, cMuted, 2, 1)
        xRight = xRight - tw - Sunset:RX(10)
    end

    -- Libellé (coupé proprement s'il déborde sur la droite)
    local sLabel = Resolve(t.sLabel, vRow) or ""
    local cLabel
    if bOff then
        cLabel = cMuted
    elseif bSel then
        cLabel = C.TxtSel
    else
        cLabel = Mix(f, Resolve(t.cColor, vRow) or C.Txt, C.TxtSel, self.cTmp)
    end

    local sSub = Resolve(t.sSub, vRow)
    local sFont = F("Medium", 18)
    surface.SetFont(sFont)
    local iMax = xRight - x
    if surface.GetTextSize(sLabel) > iMax then
        while sLabel ~= "" and surface.GetTextSize(sLabel .. "...") > iMax do
            sLabel = string.sub(sLabel, 1, LastCharStart(sLabel) - 1)
        end
        sLabel = sLabel .. "..."
    end

    if sSub and sSub ~= "" then
        draw.SimpleText(sLabel, sFont, x, cy - Sunset:RY(9), cLabel, 0, 1)
        draw.SimpleText(sSub, F("Medium", 14), x, cy + Sunset:RY(10), cMuted, 0, 1)
    else
        draw.SimpleText(sLabel, sFont, x, cy - Sunset:RY(1), cLabel, 0, 1)
    end

end

-- ---------------------------------------------------------------------------
-- Sélection
-- ---------------------------------------------------------------------------
local function Selectable(v)
    return IsValid(v) and not v.bIsCategory
end

function PANEL:MoveSelection(iDir)

    local n = #self.tContentsPanel
    if n == 0 then return end

    local i = self.iSelected
    for _ = 1, n do
        i = i + iDir
        if i > n then i = 1 elseif i < 1 then i = n end
        if Selectable(self.tContentsPanel[i]) then
            self.iSelected = i
            self:ScrollToSelected()
            return true
        end
    end

    return false

end

function PANEL:SetSelected(i)
    local n = #self.tContentsPanel
    if n == 0 then return end
    self.iSelected = math.Clamp(i or 1, 1, n)
    if not Selectable(self.tContentsPanel[self.iSelected]) then
        self:MoveSelection(1)
    end
    self:ScrollToSelected()
end

function PANEL:ScrollToSelected()
    timer.Simple(0, function()
        if not IsValid(self) or not IsValid(self.vScroll) then return end
        local v = self.tContentsPanel[self.iSelected]
        if IsValid(v) then self.vScroll:ScrollToChild(v) end
    end)
end

function PANEL:GetSelectedRow()
    return self.tContentsPanel[self.iSelected]
end

function PANEL:GetSelectedKey()
    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow then return v.tRow.key end
end

-- Choisit la ligne qui porte cette clé, sinon la ligne n° iFallback
function PANEL:SelectByKey(key, iFallback)
    if key ~= nil then
        for i, v in ipairs(self.tContentsPanel) do
            if IsValid(v) and v.tRow and v.tRow.key == key then
                return self:SetSelected(i)
            end
        end
    end
    self:SetSelected(iFallback or 1)
end

-- ---------------------------------------------------------------------------
-- Pages empilées
-- ---------------------------------------------------------------------------
function PANEL:OpenPage(sId, fcBuild, iSelect)

    if self.tCurPage then
        table.insert(self.tStack, { tPage = self.tCurPage, iSelected = self.iSelected, key = self:GetSelectedKey() })
    end

    self.tCurPage = { sId = sId, fcBuild = fcBuild }
    self:ClearContentPanel()
    fcBuild(self)
    self:SetSelected(iSelect or 1)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0

end

-- Remplace la page en cours (première page, ou rafraîchissement)
function PANEL:SetPage(sId, fcBuild, iSelect)
    self.tCurPage = { sId = sId, fcBuild = fcBuild }
    self:ClearContentPanel()
    fcBuild(self)
    self:SetSelected(iSelect or 1)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- Reconstruit la page en gardant la ligne choisie (ex. liste de joueurs) :
-- même clé si la ligne en a une, sinon même position
function PANEL:RefreshPage()
    if not self.tCurPage then return end
    local i, key = self.iSelected, self:GetSelectedKey()
    local tFlash = self.tFlash
    self:ClearContentPanel()
    self.tCurPage.fcBuild(self)
    self:SelectByKey(key, i)
    self.tFlash = tFlash
end

function PANEL:Back()
    local t = table.remove(self.tStack)
    if not t then return self:CustomRemove() end
    self.tCurPage = t.tPage
    self:ClearContentPanel()
    t.tPage.fcBuild(self)
    self:SelectByKey(t.key, t.iSelected)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- Page en cours, pages d'avant et ligne choisie (pour rouvrir au même endroit)
function PANEL:GetState()
    if not self.tCurPage then return end
    local tStack = {}
    for i, s in ipairs(self.tStack) do tStack[i] = s end
    return { tStack = tStack, tPage = self.tCurPage, iSelected = self.iSelected, key = self:GetSelectedKey() }
end

function PANEL:SetState(t)
    self.tStack = {}
    for i, s in ipairs(t.tStack or {}) do self.tStack[i] = s end
    self.tCurPage = t.tPage
    self:ClearContentPanel()
    t.tPage.fcBuild(self)
    self:SelectByKey(t.key, t.iSelected)
    self.iSelectedOnglet = (#self.tStack > 0) and 1 or 0
end

-- ---------------------------------------------------------------------------
-- Dessin du cadre
-- ---------------------------------------------------------------------------
function PANEL:PaintHeader(w, h)

    draw.RoundedBox(0, 0, 0, w, h, C.Bar)

    local x = Sunset:RX(14)
    local cy = h / 2

    -- Logo du serveur, puis un petit trait avant le titre
    local iLogoW = DrawLogo(x, cy, Sunset:RY(24))
    if iLogoW then
        x = x + iLogoW + Sunset:RX(10)
        surface.SetDrawColor(C.Line)
        surface.DrawRect(x, cy - Sunset:RY(8), 1, Sunset:RY(16))
        x = x + Sunset:RX(10)
    else
        -- Logo pas encore chargé : le petit soleil Sunset (disque coupé par l'horizon)
        local r = Sunset:RY(8)
        local sx, sy = x + r, cy + Sunset:RY(1)
        draw.RoundedBox(r, sx - r, sy - r, r * 2, r * 2, C.Acc2)
        surface.SetDrawColor(C.Bar)
        surface.DrawRect(sx - r - 1, sy + r * 0.15, r * 2 + 2, math.max(1, r * 0.22))
        surface.DrawRect(sx - r - 1, sy + r * 0.55, r * 2 + 2, math.max(1, r * 0.25))
        surface.DrawRect(sx - r - 1, sy + r * 0.95, r * 2 + 2, r)
        x = x + r * 2 + Sunset:RX(10)
    end

    -- Partie droite : compteur puis pastille
    local xRight = w - Sunset:RX(14)
    local iSel, iTotal = 0, 0
    for i, v in ipairs(self.tContentsPanel) do
        if Selectable(v) then
            iTotal = iTotal + 1
            if i == self.iSelected then iSel = iTotal end
        end
    end
    local sCount = ("%i / %i"):format(iSel, iTotal)
    surface.SetFont(F("Bold", 14))
    local cw = surface.GetTextSize(sCount)
    draw.SimpleText(sCount, F("Bold", 14), xRight, cy, C.Muted, 2, 1)
    xRight = xRight - cw - Sunset:RX(10)

    if self.sChip then
        xRight = xRight - Pill(Upper(self.sChip), xRight, cy, self.cChip or C.Red, C.TxtSel, F("Bold", 13)) - Sunset:RX(10)
    end

    -- Chemin : « MENU › OPTIONS », la dernière partie en orange
    local tPath = self.tPath or { self.sPanelTitle or "" }
    local sFont = F("Bold", 15)
    surface.SetFont(sFont)
    local iSepW = Sunset:RX(16)
    local iFirst = 1
    local function width(i0)
        local tot = 0
        for i = i0, #tPath do
            tot = tot + surface.GetTextSize(Upper(tPath[i])) + (i > i0 and iSepW or 0)
        end
        return tot
    end
    while iFirst < #tPath and width(iFirst) > (xRight - x) do iFirst = iFirst + 1 end

    for i = iFirst, #tPath do
        local s = Upper(tPath[i])
        local bLast = (i == #tPath)
        local tw = surface.GetTextSize(s)
        draw.SimpleText(s, sFont, x, cy, bLast and C.Acc1 or C.Muted, 0, 1)
        x = x + tw
        if not bLast then
            Triangle(x + iSepW / 2, cy, Sunset:RY(7), "r", C.Muted)
            x = x + iSepW
        end
    end

    if isfunction(self.CustomHeaderPaint) then
        self:CustomHeaderPaint(w, h)
    end

end

function PANEL:GetDescription()

    local tFlash = self.tFlash
    if tFlash then
        if tFlash.fEnd > CurTime() then return tFlash.sText, tFlash.bOk end
        self.tFlash = nil
    end

    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow and v.tRow.sDesc then
        local s = Resolve(v.tRow.sDesc, v)
        if s and s ~= "" then return s, false end
    end

    if self.sDescription and self.sDescription ~= "" then
        return self.sDescription, false
    end

end

function PANEL:GetKeys()

    local t = { { "ud", "Naviguer" } }
    local v = self.tContentsPanel[self.iSelected]
    local tRow = IsValid(v) and v.tRow
    local bRight = tRow and tRow.fcRight and tRow.sType == "button"

    if IsValid(v) and v.fcLeftRight and not bRight then
        t[#t + 1] = { "lr", (tRow and tRow.sLRLabel) or ((tRow and tRow.sType == "slider") and "Régler" or "Changer") }
    end

    local bAction = IsValid(v) and (not tRow or tRow.fcAction or tRow.sType == "toggle" or tRow.sType == "choice")
    if bAction and not (tRow and tRow.fcDisabled and tRow.fcDisabled(v)) then
        t[#t + 1] = { "Entrée", (tRow and Resolve(tRow.sEnterLabel, v)) or "Valider" }
    end

    if bRight then
        t[#t + 1] = { "r", Resolve(tRow.sRightLabel, v) or "Plus" }
    end

    if self.iSelectedOnglet ~= 0 then
        t[#t + 1] = { "Effacer", "Retour" }
    end
    if self.sCloseKey then
        t[#t + 1] = { self.sCloseKey, "Fermer" }
    end

    return t

end

-- Mise en page : barre de titre, liste, phrase d'aide, touches
-- Panneau à droite : celui de la ligne choisie, sinon celui de la page
function PANEL:GetSidePainter()
    local v = self.tContentsPanel[self.iSelected]
    if IsValid(v) and v.tRow and v.tRow.fcSide then return v.tRow.fcSide, v end
    return self.fcSide
end

function PANEL:ThinkSide()

    local fcSide = self:GetSidePainter()
    local vSide = self.vSide

    if not fcSide then
        if IsValid(vSide) and vSide:IsVisible() then vSide:SetVisible(false) end
        return
    end

    if not IsValid(vSide) then
        vSide = vgui.Create("DPanel")
        vSide:SetMouseInputEnabled(false)
        vSide:SetKeyboardInputEnabled(false)
        vSide:SetTall(Sunset:RY(200))
        vSide.Paint = function(pnl, w, h)
            if not IsValid(self) then return end
            local fc, vRow = self:GetSidePainter()
            if not fc then return end
            draw.RoundedBox(0, 0, 0, w, h, C.Block)
            Sunset.vGTAPaintPanel = pnl
            pnl.iWant = fc(w, h, vRow, self)
            Sunset.vGTAPaintPanel = nil
        end
        self.vSide = vSide
    end

    if vSide.iWant and vSide.iWant > 0 and vSide:GetTall() ~= vSide.iWant then
        vSide:SetTall(vSide.iWant)
    end
    vSide:SetPos(self:GetX() + self:GetWide() + Sunset:RX(14), self:GetY() + Sunset:RY(40))
    if vSide:GetWide() ~= Sunset:RX(340) then vSide:SetWide(Sunset:RX(340)) end
    if vSide:GetAlpha() ~= self:GetAlpha() then vSide:SetAlpha(self:GetAlpha()) end
    if not vSide:IsVisible() then vSide:SetVisible(true) end

end

function PANEL:OnRemove()
    if IsValid(self.vSide) then self.vSide:Remove() end
    if isfunction(self.fcOnRemove) then self.fcOnRemove(self) end
end

function PANEL:Think()

    if self.fcPageThink then
        self.fcPageThink(self)
        if not IsValid(self) then return end
    end

    local v = self.tContentsPanel[self.iSelected]
    if #self.tContentsPanel > 0 and not Selectable(v) and not self.bNoSelectable then
        -- Aucune ligne choisissable : on ne recherche plus à chaque image
        self.bNoSelectable = not self:MoveSelection(1)
    end

    self:ThinkSide()

    local iHeader = Sunset:RY(40)
    local iGap = Sunset:RY(8)
    local iKeys = Sunset:RY(34)
    local w = self:GetWide()

    -- Hauteur de la liste : tout, ou ce qui tient à l'écran
    local iRows = 0
    for _, p in ipairs(self.tContentsPanel) do
        if IsValid(p) then iRows = iRows + p:GetTall() end
    end
    local iMaxList = math.max(Sunset:RY(152), math.min(Sunset:RY(570), ScrH() - self:GetY() - iHeader - Sunset:RY(190)))
    local iList = math.min(iRows, iMaxList)
    self.bMore = iRows > iList
    local iMore = self.bMore and Sunset:RY(24) or 0

    -- Phrase d'aide
    local sDesc, bOk = self:GetDescription()
    local iDesc = 0
    if sDesc then
        local tLines = Wrap(sDesc, F("Medium", 15), w - Sunset:RX(28))
        self.tDescLines = tLines
        iDesc = iGap + Sunset:RY(20) + #tLines * Sunset:RY(19)
    else
        self.tDescLines = nil
    end
    self.bDescOk = bOk

    self.vHeader:SetPos(0, 0)
    self.vHeader:SetSize(w, iHeader)

    if self.vScroll:GetTall() ~= iList or self.vScroll:GetWide() ~= w then
        self.vScroll:SetPos(0, iHeader)
        self.vScroll:SetSize(w, iList)
    end

    self.iListBottom = iHeader + iList
    self.iMoreH = iMore
    self.iDescH = iDesc

    local iTall = iHeader + iList + iMore + iDesc + iGap + iKeys
    if self:GetTall() ~= iTall then self:SetTall(iTall) end
    self.iTallPanel = iTall

end

function PANEL:Paint(w, h)

    -- Fond de la liste
    local iTop = Sunset:RY(40)
    local iBottom = self.iListBottom or iTop
    if iBottom > iTop then
        draw.RoundedBox(0, 0, iTop, w, iBottom - iTop, C.Row)
    end

    local y = iBottom

    -- « ▼ 4 de plus » quand la liste dépasse
    if self.bMore and (self.iMoreH or 0) > 0 then
        local iHidden = 0
        local iScroll = self.vScroll:GetVBar():GetScroll()
        local iVisibleBottom = iScroll + self.vScroll:GetTall()
        for _, p in ipairs(self.tContentsPanel) do
            if IsValid(p) and not p.bIsCategory and p:GetY() + p:GetTall() / 2 > iVisibleBottom then
                iHidden = iHidden + 1
            end
        end
        draw.RoundedBox(0, 0, y, w, self.iMoreH, C.Bar)
        local cy = y + self.iMoreH / 2
        if iHidden > 0 then
            local sText = iHidden .. " de plus"
            surface.SetFont(F("Medium", 14))
            local tw = surface.GetTextSize(sText)
            Triangle(w / 2 - tw / 2 - Sunset:RX(8), cy, Sunset:RY(7), "d", C.Muted)
            draw.SimpleText(sText, F("Medium", 14), w / 2 + Sunset:RX(4), cy, C.Muted, 1, 1)
        else
            Triangle(w / 2, cy, Sunset:RY(7), "u", C.Muted)
        end
        y = y + self.iMoreH
    end

    -- Phrase d'aide
    if self.tDescLines and (self.iDescH or 0) > 0 then
        y = y + Sunset:RY(8)
        local iH = self.iDescH - Sunset:RY(8)
        draw.RoundedBox(0, 0, y, w, iH, C.Bar)
        surface.SetDrawColor(self.bDescOk and C.Green or C.Acc2)
        surface.DrawRect(0, y, w, math.max(2, Sunset:RY(2)))
        local ly = y + Sunset:RY(11)
        for _, sLine in ipairs(self.tDescLines) do
            draw.SimpleText(sLine, F("Medium", 15), Sunset:RX(14), ly, self.bDescOk and Color(217, 251, 239) or Color(201, 205, 230), 0, 0)
            ly = ly + Sunset:RY(19)
        end
        y = y + iH
    end

    -- Rappel des touches
    y = y + Sunset:RY(8)
    local iKeys = h - y
    if iKeys > 0 then
        draw.RoundedBox(0, 0, y, w, iKeys, C.Row)
        local x = Sunset:RX(10)
        local cy = y + iKeys / 2
        for _, k in ipairs(self:GetKeys()) do
            local kw = KeyCap(x, cy, k[1])
            x = x + kw + Sunset:RX(6)
            surface.SetFont(F("Medium", 14))
            local tw = surface.GetTextSize(k[2])
            if x + tw > w - Sunset:RX(6) then break end
            draw.SimpleText(k[2], F("Medium", 14), x, cy, C.Txt, 0, 1)
            x = x + tw + Sunset:RX(12)
        end
    end

    if isfunction(self.CustomPaint) then
        self:CustomPaint(w, h)
    end

end

-- ---------------------------------------------------------------------------
-- Ouverture / fermeture
-- ---------------------------------------------------------------------------
function PANEL:CustomRemove()

    if not self.bAnimClose then
        return self:Remove()
    end

    if self.bClosing then return end
    self.bClosing = true
    self:AlphaTo(0, 0.25, 0, function() if IsValid(self) then self:Remove() end end)

end

PANEL.CustomClose = PANEL.CustomRemove

function PANEL:ActiveOpenAnim(bActive, iDuration)
    if bActive then
        self:SetAlpha(0)
        self:AlphaTo(255, iDuration or 0.3, 0)
    end
end

function PANEL:ActiveCloseAnim(bActive)
    self.bAnimClose = bActive
end

function PANEL:SetPreviousOnglet(fcAction)
    self.fcPreviousOnglet = fcAction
end

function PANEL:CustomPaint(w, h) end
function PANEL:CustomHeaderPaint(w, h) end

vgui.Register("Sunset:GTAMenu", PANEL, "EditablePanel")


-- ===========================================================================
-- Fenêtre de saisie au style des menus (12/12/2026), pour « Ouvrir un ticket ».
--   Sunset:GTAPrompt({
--       sTitle       = "Ouvrir un ticket",      -- barre de titre (avec le logo)
--       sQuestion    = "...",                   -- ligne blanche au-dessus de la case
--       sHelp        = "...",                   -- ligne grise sous la question
--       sPlaceholder = "...",                   -- texte gris dans la case vide
--       sInfo        = "...",                   -- cadre du bas (comme la description des menus)
--       sEmpty       = "...",                   -- message si on valide une case vide
--       iMaxLen      = 100,                     -- caractères au plus
--       fcDone       = function(sText) end,     -- Entrée : la fenêtre se ferme puis fcDone
--   })
-- On écrit directement (la case a le clavier), Entrée valide, Échap ferme.
-- Elle prend la place du menu F6 / F7 ouvert (même endroit à l'écran).
-- ===========================================================================
local function Utf8Len(s)
    local n = 0
    for i = 1, #s do
        local b = string.byte(s, i)
        if b < 0x80 or b >= 0xC0 then n = n + 1 end
    end
    return n
end

-- Garde au plus iMax caractères (sans couper un caractère accentué)
local function Utf8Cut(s, iMax)
    local n, i = 0, 1
    while i <= #s do
        local b = string.byte(s, i)
        n = n + 1
        if n > iMax then return string.sub(s, 1, i - 1), true end
        i = i + ((b >= 0xF0 and 4) or (b >= 0xE0 and 3) or (b >= 0xC0 and 2) or 1)
    end
    return s, false
end

function Sunset:GTAPrompt(t)

    if IsValid(Sunset.vGTAPrompt) then Sunset.vGTAPrompt:Remove() end
    if IsValid(Sunset.vGTAMenu) then Sunset.vGTAMenu:Remove() end

    local iMax = t.iMaxLen or 100
    local W = Sunset:RX(460)
    local pad = Sunset:RX(16)
    local iHeadH = Sunset:RY(40)
    local iBodyH = Sunset:RY(142)
    local iGap = Sunset:RY(8)
    local iInfoH = Sunset:RY(60)
    local iKeysH = Sunset:RY(36)
    local iBoxY = iHeadH + Sunset:RY(58)
    local iBoxH = Sunset:RY(44)

    local v = vgui.Create("EditablePanel")
    v:SetSize(W, iHeadH + iBodyH + iGap + iInfoH + iGap + iKeysH)
    v:SetPos(Sunset:RX(50), Sunset:RY(50))
    v:MakePopup()
    v:SetAlpha(0)
    v:AlphaTo(255, 0.2, 0)
    Sunset.vGTAPrompt = v

    -- Échap : fermée par le kit SunsetUI (sinon, dès que le menu du jeu s'ouvre)
    function v:Close()
        if self.bClosing then return end
        self.bClosing = true
        self:AlphaTo(0, 0.2, 0, function() if IsValid(self) then self:Remove() end end)
    end
    if SunsetUI and SunsetUI.PushMenu then SunsetUI.PushMenu(v) end
    function v:OnRemove()
        if SunsetUI and SunsetUI.PopMenu then SunsetUI.PopMenu(self) end
    end
    function v:Think()
        if gui.IsGameUIVisible() and not self.bClosing then self:Remove() end
    end

    local e = vgui.Create("DTextEntry", v)

    v.Paint = function(pnl, w, h)

        -- Barre de titre : logo, trait, titre
        draw.RoundedBox(0, 0, 0, w, iHeadH, C.Bar)
        local x = Sunset:RX(14)
        local cy = iHeadH / 2
        local iLogoW = DrawLogo(x, cy, Sunset:RY(24))
        if iLogoW then
            x = x + iLogoW + Sunset:RX(10)
            surface.SetDrawColor(C.Line)
            surface.DrawRect(x, cy - Sunset:RY(8), 1, Sunset:RY(16))
            x = x + Sunset:RX(10)
        end
        draw.SimpleText(Upper(t.sTitle or ""), F("Bold", 15), x, cy, C.Acc1, 0, 1)

        -- Question, aide, case de texte, compteur
        local y = iHeadH
        draw.RoundedBox(0, 0, y, w, iBodyH, C.Block)
        draw.SimpleText(t.sQuestion or "", F("Medium", 18), pad, y + Sunset:RY(20), C.Txt, 0, 1)
        draw.SimpleText(t.sHelp or "", F("Medium", 14), pad, y + Sunset:RY(42), C.Muted, 0, 1)

        local bFocus = IsValid(e) and e:HasFocus()
        draw.RoundedBox(4, pad, iBoxY, w - pad * 2, iBoxH, C.Row)
        surface.SetDrawColor(bFocus and C.Acc2 or C.Line)
        surface.DrawOutlinedRect(pad, iBoxY, w - pad * 2, iBoxH, 1)

        local n = IsValid(e) and Utf8Len(e:GetText() or "") or 0
        local cCount = (n >= iMax and C.Red) or (n >= iMax - 10 and C.Acc1) or C.Muted
        draw.SimpleText(("%i / %i"):format(n, iMax), F("Medium", 14), w - pad, iBoxY + iBoxH + Sunset:RY(14), cCount, 2, 1)

        -- Cadre d'info, en rouge après une erreur
        y = y + iBodyH + iGap
        local bErr = pnl.sErr ~= nil
        draw.RoundedBox(0, 0, y, w, iInfoH, C.Bar)
        surface.SetDrawColor(bErr and C.Red or C.Acc2)
        surface.DrawRect(0, y, w, math.max(2, Sunset:RY(2)))
        local ly = y + Sunset:RY(11)
        for i, sLine in ipairs(Wrap(pnl.sErr or t.sInfo or "", F("Medium", 15), w - Sunset:RX(28))) do
            if i > 2 then break end
            draw.SimpleText(sLine, F("Medium", 15), Sunset:RX(14), ly, bErr and Color(255, 190, 196) or Color(201, 205, 230), 0, 0)
            ly = ly + Sunset:RY(19)
        end

        -- Touches
        y = y + iInfoH + iGap
        draw.RoundedBox(0, 0, y, w, h - y, C.Row)
        local kx = Sunset:RX(10)
        local kcy = y + (h - y) / 2
        for _, k in ipairs({ { "Entrée", "Envoyer" }, { "Échap", "Annuler" } }) do
            kx = kx + KeyCap(kx, kcy, k[1]) + Sunset:RX(6)
            surface.SetFont(F("Medium", 14))
            draw.SimpleText(k[2], F("Medium", 14), kx, kcy, C.Txt, 0, 1)
            kx = kx + surface.GetTextSize(k[2]) + Sunset:RX(12)
        end

    end

    -- La case : on écrit directement dedans
    e:SetPos(pad + Sunset:RX(10), iBoxY + 2)
    e:SetSize(W - pad * 2 - Sunset:RX(20), iBoxH - 4)
    e:SetFont(F("Medium", 18))
    e:SetUpdateOnType(true)
    e:SetDrawLanguageID(false)
    e.Paint = function(pnl, w, h)
        pnl:DrawTextEntryText(C.Txt, C.Acc2, C.Txt)
        if pnl:GetText() == "" then
            draw.SimpleText(t.sPlaceholder or "", pnl:GetFont(), 3, h / 2, C.Muted, 0, 1)
        end
    end
    -- Plus de place : la touche est refusée (true = bloquée)
    e.AllowInput = function(pnl, sChar)
        return Utf8Len(pnl:GetText() or "") >= iMax
    end
    -- Un collage trop long est coupé
    e.OnValueChange = function(pnl, s)
        local sCut, bCut = Utf8Cut(s or "", iMax)
        if bCut then
            pnl:SetText(sCut)
            pnl:SetCaretPos(Utf8Len(sCut))
        end
        v.sErr = nil
    end
    e.OnEnter = function(pnl)
        if v.bClosing then return end
        local sText = string.Trim(pnl:GetText() or "")
        if sText == "" then
            v.sErr = t.sEmpty or "Écris d'abord ton message."
            surface.PlaySound("buttons/button10.wav")
            pnl:RequestFocus()
            return
        end
        surface.PlaySound("buttons/lightswitch2.wav")
        v:Close()
        if t.fcDone then t.fcDone(sText) end
    end
    e:RequestFocus()

    return v

end
]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/vgui/cl_horizontalscroll.lua",[=[
local PANEL = {}

function PANEL:Init()
    
end

-- Hide left and right buttons
function PANEL:HideButtons()
    self.btnLeft.Paint = function() end
    self.btnRight.Paint = function() end
end

-- Set scroll position
function PANEL:SetScrollPosition(x, force)

    if not isnumber(x) then return end

    self.scrollPosTarget = x 
    if force then 
        self:SetScroll(x)
    end

end

-- Set scroll position to the middle
function PANEL:SetScrollToMiddle()

    local iPanelsCount = #self.Panels
    local iPanelWidth = self:GetWide() / iPanelsCount

    local iMiddleIndex = math.floor(iPanelsCount / 2)
    local iMiddlePosX = iMiddleIndex * iPanelWidth
    
    self:SetScrollPosition(iMiddlePosX, true)

end

function PANEL:Think()

    if isnumber(self.scrollPosTarget) then
        self:SetScroll(Lerp(FrameTime()*3, self.OffsetX, self.scrollPosTarget))
    end
    
end

function PANEL:OnMouseWheeled(delta)
    self:SetScrollPosition((self.OffsetX + delta * -200))
end

derma.DefineControl("Sunset:HorizontalScroller", "An horizontal scroll panel used for Sunset G", PANEL, "DHorizontalScroller")]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/client/vgui/cl_sui_panels.lua",[=[
--[[---------------------------------------------------------------------------
    Sunset UI - panneaux VGUI du kit (cf. client/cl_sui.lua)

    Construction type d'un menu :

        local vMenu, vWin = SunsetUI.CreateMenu({ w = 72, h = 46, iToggleKey = KEY_F4 })
        local vBtn = vWin:Add("SUI.Button")
        vBtn:SetLabel("Valider") vBtn:SetIcon("check") vBtn:SetStyle("accent")
        function vBtn:DoClick() ... end

    Panneaux :
        SUI.Menu      popup plein écran assombri (Échap / clic dehors / touche = fermer)
        SUI.Window    fenêtre arrondie dégradée (opaque)
        SUI.Button    styles : accent | ghost | danger | success | flat | icon | close
        SUI.SideTab   onglet de barre latérale (icône, texte, compteur, état actif)
        SUI.Chip      pastille de filtre (texte + compteur)
        SUI.Entry     champ de texte (placeholder, icône, longueur max, multi-ligne)
        SUI.Scroll    DScrollPanel avec barre fine
        SUI.Grid      grille à colonnes fixes (hauteur auto)
        SUI.Section   bloc repliable (en-tête cliquable + contenu : :GetBody())
        SUI.Card      carte avec en-tête optionnel (icône, titre, pastille)
        SUI.Image     image distante / Material, mode contain ou cover
    Fonctions :
        SunsetUI.CreateMenu(t)                 -> vMenu, vWindow
        SunsetUI.Modal(vParent, w, h, t)       -> vCard, vOverlay   (popup interne)
        SunsetUI.Toast(vParent, sText, fDur)
        SunsetUI.Avatar(vParent, iSize, sID64, sName)
        SunsetUI.DrawEmpty(x, y, w, h, sIcon, sTitle, sSub, bOk)
        SunsetUI.EmptyPanel(vParent, sIcon, sTitle, sSub, bOk)
        SunsetUI.Label(vParent, sText, sWeight, fRem, cColor, bWrap)
        SunsetUI.Container(vParent)            panel vide sans fond
---------------------------------------------------------------------------]]

local SUI = SunsetUI
local C = SUI.Col

-- Couleurs dérivées (pré-mélangées sur la fenêtre)
local cDangerBg   = Color(59, 32, 54)
local cDangerBgH  = Color(82, 38, 60)
local cDangerLine = Color(124, 52, 72)
local cGreenBg    = Color(22, 62, 64)
local cGreenBgH   = Color(26, 84, 78)
local cGreenLine  = Color(34, 120, 104)
local cToastBg    = Color(18, 22, 46, 248)

-- Champ de saisie actif ? (une touche de fermeture ne doit pas couper la frappe)
local function IsTyping()
    local v = vgui.GetKeyboardFocus()
    return IsValid(v) and v:GetClassName() == "TextEntry"
end
SUI.IsTyping = IsTyping

-- =========================================================================
-- SUI.Menu
-- =========================================================================
local MENU = {}

function MENU:Init()
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self.bCloseOnDim = true
    self.bCloseOnEscape = true
    self.cDim = C.Dim
    self:SetAlpha(0)
    self:AlphaTo(255, 0.15)
    SUI.PushMenu(self)
end

function MENU:Paint(w, h)
    surface.SetDrawColor(self.cDim)
    surface.DrawRect(0, 0, w, h)
end

function MENU:OnMousePressed(iCode)
    if iCode == MOUSE_LEFT and self.bCloseOnDim then self:Close() end
end

-- Touche qui referme le menu (ex : KEY_F4). État brut du clavier : marche
-- quel que soit le panel qui a le focus. On attend d'abord que la touche qui
-- a ouvert le menu soit relâchée.
function MENU:SetToggleKey(iKey)
    self.iToggleKey = iKey
    self.bKeyArmed = false
end

function MENU:Think()
    if self.iToggleKey and not self.bClosing then
        if input.IsKeyDown(self.iToggleKey) then
            if self.bKeyArmed and not IsTyping() then
                self.bKeyArmed = false
                self:Close()
            end
        else
            self.bKeyArmed = true
        end
    end
    if self.OnThink then self:OnThink() end
end

function MENU:Close()
    if self.bClosing then return end
    if self.CanClose and self:CanClose() == false then return end
    self.bClosing = true
    SUI.PopMenu(self)
    if self.OnClose then self:OnClose() end
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    self:AlphaTo(0, 0.12, 0, function()
        if IsValid(self) then self:Remove() end
    end)
end

function MENU:OnRemove()
    SUI.PopMenu(self)
    if self.OnRemoved then self:OnRemoved() end
end

vgui.Register("SUI.Menu", MENU, "EditablePanel")

-- =========================================================================
-- SUI.Window
-- =========================================================================
local WINDOW = {}

function WINDOW:Init()
    self.iRadius = SUI.R(1.2)
end

function WINDOW:Paint(w, h)
    SUI.DrawWindow(self.iRadius, 0, 0, w, h)
end

vgui.Register("SUI.Window", WINDOW, "EditablePanel")

--[[
    t = {
        w, h          taille de la fenêtre en rem (défaut 72 x 46)
        iToggleKey    touche qui referme (ex: KEY_F4)
        bKeyboard     false = pas de clavier (le joueur garde ses touches)
        bCloseOnDim   false = clic sur le fond ne ferme pas
        bCloseOnEscape false = Échap ne ferme pas (menu verrouillé)
        cDim          couleur du fond assombri
        bNoWindow     true = pas de fenêtre centrée (vWindow = nil)
    }
]]
function SUI.CreateMenu(t)
    t = t or {}
    local vMenu = vgui.Create("SUI.Menu")
    vMenu:MakePopup()
    vMenu:SetKeyboardInputEnabled(t.bKeyboard ~= false)
    if t.bCloseOnDim == false then vMenu.bCloseOnDim = false end
    if t.bCloseOnEscape == false then vMenu.bCloseOnEscape = false end
    if t.cDim then vMenu.cDim = t.cDim end
    if t.iToggleKey then vMenu:SetToggleKey(t.iToggleKey) end

    if t.bNoWindow then
        if t.bNotice ~= false then SUI.Notice32(vMenu) end
        return vMenu
    end

    local vWin = vMenu:Add("SUI.Window")
    vWin:SetSize(math.min(SUI.R(t.w or 72), ScrW() - SUI.R(1)), math.min(SUI.R(t.h or 46), ScrH() - SUI.R(1)))
    vWin:Center()
    vMenu.vWindow = vWin
    if t.bNotice ~= false then SUI.Notice32(vWin) end
    return vMenu, vWin
end

-- =========================================================================
-- Avertissement "menu 32 bits" : petit bandeau collé sous le panel cible
-- (ou en bas de l'écran si le panel prend tout l'écran). Ne prend ni souris
-- ni clavier, suit la position et le fondu du menu, disparaît avec lui.
--   SunsetUI.Notice32(vAnchor)   à appeler une fois après la création
-- =========================================================================
local cNoticeBg   = Color(36, 27, 14, 235)
local cNoticeLine = Color(120, 86, 34)
local cNoticeTxt  = Color(255, 214, 150)
local sNoticeA    = "Menu simplifié : ton jeu est lancé en 32 bits."
local sNoticeB    = "Lance Garry's Mod en 64 bits pour avoir le menu officiel."

-- Opacité réelle (le fondu se fait souvent sur un parent)
local function ChainAlpha(v)
    local a = 255
    while IsValid(v) do
        a = a * v:GetAlpha() / 255
        v = v:GetParent()
    end
    return a
end

-- Visible seulement si toute la chaîne de parents l'est
local function ChainVisible(v)
    while IsValid(v) do
        if not v:IsVisible() then return false end
        v = v:GetParent()
    end
    return true
end

function SUI.Notice32(vAnchor)
    if not IsValid(vAnchor) or IsValid(vAnchor.vSUINotice) then return end

    local v = vgui.Create("DPanel")
    v:SetMouseInputEnabled(false)
    v:SetKeyboardInputEnabled(false)
    v:SetDrawOnTop(true)
    vAnchor.vSUINotice = v

    function v:Think()
        if not IsValid(vAnchor) then self:Remove() return end
        local bShow = ChainVisible(vAnchor)
        if self:IsVisible() ~= bShow then self:SetVisible(bShow) end
        if not bShow then return end

        local sFA, sFB = SUI.Font("Bold", 0.72), SUI.Font("Medium", 0.72)
        local wa = SUI.TextSize(sNoticeA, sFA)
        local wb = SUI.TextSize(sNoticeB, sFB)
        local iIco = SUI.R(1)
        local w = SUI.R(0.9) + iIco + SUI.R(0.55) + wa + SUI.R(0.4) + wb + SUI.R(0.9)
        local h = draw.GetFontHeight(sFA) + SUI.R(0.75)
        local iGap = SUI.R(0.6)

        local ax, ay = vAnchor:LocalToScreen(0, 0)
        local aw, ah = vAnchor:GetSize()
        local x = math.Round(ax + (aw - w) / 2)
        local y
        if ay + ah + iGap + h <= ScrH() - SUI.R(0.3) then
            y = ay + ah + iGap                          -- sous la fenêtre
        elseif ay - iGap - h >= SUI.R(0.3) then
            y = ay - iGap - h                           -- au-dessus
        else
            y = ScrH() - h - SUI.R(1.2)                 -- plein écran : en bas
        end
        x = math.Clamp(x, SUI.R(0.3), ScrW() - w - SUI.R(0.3))
        if self.x ~= x or self.y ~= y or self:GetWide() ~= w or self:GetTall() ~= h then
            self:SetPos(x, y)
            self:SetSize(w, h)
        end
        self:SetAlpha(ChainAlpha(vAnchor))
    end

    function v:Paint(w, h)
        SUI.BoxStroke(math.floor(h / 2), 0, 0, w, h, cNoticeBg, cNoticeLine)
        local sFA, sFB = SUI.Font("Bold", 0.72), SUI.Font("Medium", 0.72)
        local iIco = SUI.R(1)
        local x = SUI.R(0.9)
        SUI.DrawIcon("alert", x, (h - iIco) / 2, iIco, SUI.Col.Gold)
        x = x + iIco + SUI.R(0.55)
        x = x + draw.SimpleText(sNoticeA, sFA, x, h / 2, cNoticeTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + SUI.R(0.4)
        draw.SimpleText(sNoticeB, sFB, x, h / 2, SUI.Col.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    v:Think()
    return v
end

-- =========================================================================
-- SUI.Button
-- =========================================================================
local BUTTON = {}

function BUTTON:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.sStyle = "accent"
    self.sWeight = "Bold"
    self.fRem = 0.9
    self.fHover = 0
    self.iAlign = TEXT_ALIGN_CENTER
    self.cTmpBg = Color(0, 0, 0)
    self.cTmpLine = Color(0, 0, 0)
    self.cTmpTxt = Color(0, 0, 0)
end

function BUTTON:SetLabel(s) self.sLabel = tostring(s or "") end
function BUTTON:GetLabel() return self.sLabel end
function BUTTON:SetIcon(s) self.sIcon = s end
function BUTTON:SetStyle(s) self.sStyle = s end
function BUTTON:SetFontSize(fRem) self.fRem = fRem end
function BUTTON:SetWeight(s) self.sWeight = s end
function BUTTON:SetRadius(i) self.iRadius = i end
function BUTTON:SetAlign(i) self.iAlign = i end          -- TEXT_ALIGN_LEFT / CENTER
function BUTTON:SetHoverSound(b) self.bHoverSound = b end
function BUTTON:SetClickSound(b) self.bNoClickSound = (b == false) end

-- Largeur idéale (texte + icône + marges)
function BUTTON:GetContentWide()
    local sFont = SUI.Font(self.sWeight, self.fRem)
    local tw, th = SUI.TextSize(self.sLabel, sFont)
    local iw = self.sIcon and math.Round(th * 1.05) or 0
    local gap = (self.sIcon and self.sLabel ~= "") and SUI.R(0.5) or 0
    return tw + iw + gap + SUI.R(1.1) * 2
end

function BUTTON:SizeToLabel()
    self:SetWide(self:GetContentWide())
end

function BUTTON:OnCursorEntered()
    if self.bHoverSound and self:IsEnabled() then SUI.Sound("hover") end
end

function BUTTON:OnDepressed()
    if self:IsEnabled() and not self.bNoClickSound then SUI.Sound("click") end
end

function BUTTON:Paint(w, h)
    local bOn = self:IsEnabled()
    self.fHover = SUI.Approach(self.fHover, (bOn and self:IsHovered()) and 1 or 0, 14)
    local f = self.fHover
    local r = self.iRadius or SUI.R(0.7)
    local s = self.sStyle
    local cTxt = C.White

    if s == "accent" then
        SUI.Accent(r, 0, 0, w, h, nil, bOn and 255 or 110)
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.White, 30 * f)) end
        cTxt = bOn and C.White or SUI.Alpha(C.White, 150)
    elseif s == "ghost" or s == "icon" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.Card2O, C.HoverO, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, C.Stroke2O, self.cTmpLine))
        cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
    elseif s == "close" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, C.Card2O, cDangerBg, self.cTmpBg), SUI.LerpColor(f, C.StrokeO, cDangerLine, self.cTmpLine))
        cTxt = SUI.LerpColor(f, C.Muted, C.Red, self.cTmpTxt)
    elseif s == "danger" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cDangerBg, cDangerBgH, self.cTmpBg), cDangerLine)
        cTxt = C.Red
    elseif s == "success" then
        SUI.BoxStroke(r, 0, 0, w, h, SUI.LerpColor(f, cGreenBg, cGreenBgH, self.cTmpBg), cGreenLine)
        cTxt = C.Green
    elseif s == "flat" then
        if f > 0 then draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * f)) end
        cTxt = SUI.LerpColor(f, C.Muted, C.Txt, self.cTmpTxt)
    end

    if not bOn and s ~= "accent" then cTxt = SUI.Alpha(cTxt, 110) end
    if self.cTextOverride then cTxt = self.cTextOverride end

    -- Contenu : icône + texte
    local sFont = SUI.Font(self.sWeight, self.fRem)
    local tw, th = 0, draw.GetFontHeight(sFont)
    if self.sLabel ~= "" then tw = SUI.TextSize(self.sLabel, sFont) end
    local iIco = self.sIcon and math.Round(th * 1.05) or 0
    if (s == "icon" or s == "close") and self.sLabel == "" then iIco = math.Round(math.min(w, h) * 0.45) end
    local gap = (self.sIcon and self.sLabel ~= "") and SUI.R(0.5) or 0
    local iTotal = iIco + gap + tw

    local x = (self.iAlign == TEXT_ALIGN_LEFT) and SUI.R(1) or math.Round((w - iTotal) / 2)
    if self.sIcon then
        SUI.DrawIcon(self.sIcon, x, math.Round((h - iIco) / 2), iIco, cTxt)
        x = x + iIco + gap
    end
    if self.sLabel ~= "" then
        local iMax = w - x - SUI.R(0.6)
        draw.SimpleText(SUI.Ellipsis(self.sLabel, sFont, iMax), sFont, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    return true
end

vgui.Register("SUI.Button", BUTTON, "DButton")

-- =========================================================================
-- SUI.SideTab : onglet de barre latérale
-- =========================================================================
local SIDETAB = {}

function SIDETAB:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.fHover = 0
    self.bActive = false
    self.fRem = 0.92
    self.cTmp = Color(0, 0, 0)
end

function SIDETAB:SetLabel(s) self.sLabel = tostring(s or "") end
function SIDETAB:SetIcon(s) self.sIcon = s end
-- Icônes distantes (imgur de la config) : off = repos, on = survol/actif
function SIDETAB:SetIconURLs(sOff, sOn)
    if isstring(sOff) and sOff ~= "" then
        SUI.WebMaterial(sOff, function(m) if IsValid(self) then self.mOff = m end end)
        SUI.WebMaterial(sOn or sOff, function(m) if IsValid(self) then self.mOn = m end end)
    end
end
function SIDETAB:SetActive(b) self.bActive = b == true end
function SIDETAB:SetCount(n) self.iCount = (tonumber(n) or 0) > 0 and tonumber(n) or nil end
function SIDETAB:SetFontSize(f) self.fRem = f end
function SIDETAB:SetTrailingIcon(s) self.sTrail = s end

function SIDETAB:OnDepressed()
    if not self.bActive then SUI.Sound("click") end
end

function SIDETAB:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local r = SUI.R(0.7)
    local bOn = self.bActive

    if bOn then
        SUI.Accent(r, 0, 0, w, h)
    elseif self.fHover > 0 then
        draw.RoundedBox(r, 0, 0, w, h, SUI.Alpha(C.Card2O, 255 * self.fHover))
    end

    local cTxt = bOn and C.White or SUI.LerpColor(self.fHover, C.Muted, C.Txt, self.cTmp)
    local sFont = SUI.Font("Bold", self.fRem)
    local iIco = SUI.R(1.15)
    local x = SUI.R(0.9)

    local m = (bOn or self.fHover > 0.5) and (self.mOn or self.mOff) or self.mOff
    if m then
        SUI.DrawMaterialContain(m, x, (h - iIco) / 2, iIco, iIco)
    elseif self.sIcon then
        SUI.DrawIcon(self.sIcon, x, (h - iIco) / 2, iIco, cTxt)
    end
    x = x + iIco + SUI.R(0.8)

    local iRight = w - SUI.R(0.9)
    if self.iCount then
        local sCnt = tostring(self.iCount)
        local sF = SUI.Font("Bold", 0.65)
        local cw, ch = SUI.TextSize(sCnt, sF)
        local bw, bh = cw + SUI.R(0.9), ch + SUI.R(0.24)
        draw.RoundedBox(SUI.R(0.5), iRight - bw, (h - bh) / 2, bw, bh, bOn and SUI.Alpha(C.Black, 64) or C.Red)
        draw.SimpleText(sCnt, sF, iRight - bw / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        iRight = iRight - bw - SUI.R(0.5)
    elseif self.sTrail then
        local iT = SUI.R(0.8)
        SUI.DrawIcon(self.sTrail, iRight - iT, (h - iT) / 2, iT, SUI.Alpha(cTxt, 90))
        iRight = iRight - iT - SUI.R(0.5)
    end

    draw.SimpleText(SUI.Ellipsis(self.sLabel, sFont, iRight - x), sFont, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return true
end

vgui.Register("SUI.SideTab", SIDETAB, "DButton")

-- =========================================================================
-- SUI.Chip : pastille de filtre
-- =========================================================================
local CHIP = {}

function CHIP:Init()
    self:SetText("")
    self:SetCursor("hand")
    self.sLabel = ""
    self.fHover = 0
    self.bActive = false
    self.cTmp = Color(0, 0, 0)
    self.cTmp2 = Color(0, 0, 0)
end

function CHIP:SetData(sLabel, iCount)
    self.sLabel = tostring(sLabel or "")
    self.sCount = iCount and tostring(iCount) or nil
    self:SetSize(self:GetContentWide(), SUI.R(1.9))
end
function CHIP:SetActive(b) self.bActive = b == true end
function CHIP:SetIcon(s) self.sIcon = s self:SetWide(self:GetContentWide()) end

function CHIP:GetContentWide()
    local tw = SUI.TextSize(self.sLabel, SUI.Font("Bold", 0.8))
    local cw = self.sCount and (SUI.TextSize(self.sCount, SUI.Font("Bold", 0.68)) + SUI.R(0.4)) or 0
    local iw = self.sIcon and SUI.R(1.3) or 0
    return tw + cw + iw + SUI.R(0.95) * 2
end

function CHIP:OnDepressed()
    SUI.Sound("click")
end

function CHIP:Paint(w, h)
    self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
    local r = math.floor(h / 2)
    local cTxt
    if self.bActive then
        SUI.Accent(r, 0, 0, w, h)
        cTxt = C.White
    else
        SUI.BoxStroke(r, 0, 0, w, h, C.CardO, SUI.LerpColor(self.fHover, C.StrokeO, C.Stroke2O, self.cTmp))
        cTxt = SUI.LerpColor(self.fHover, C.Muted, C.Txt, self.cTmp2)
    end

    local x = SUI.R(0.95)
    if self.sIcon then
        local iI = SUI.R(0.9)
        SUI.DrawIcon(self.sIcon, x, (h - iI) / 2, iI, cTxt)
        x = x + SUI.R(1.3)
    end
    local sF = SUI.Font("Bold", 0.8)
    local tw = draw.SimpleText(self.sLabel, sF, x, h / 2, cTxt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if self.sCount then
        draw.SimpleText(self.sCount, SUI.Font("Bold", 0.68), x + tw + SUI.R(0.4), h / 2, SUI.Alpha(cTxt, 165), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return true
end

vgui.Register("SUI.Chip", CHIP, "DButton")

-- =========================================================================
-- SUI.Entry : champ de texte
-- =========================================================================
local ENTRY = {}

function ENTRY:Init()
    self.fRem = 0.85
    self.iPadX = SUI.R(0.8)
    self:DockPadding(self.iPadX, 0, self.iPadX, 0)

    local e = self:Add("DTextEntry")
    e:Dock(FILL)
    e:SetDrawLanguageID(false)
    e:SetPaintBackground(false)
    e:SetFont(SUI.Font("SemiBold", self.fRem))
    e:SetTextColor(C.Txt)
    e:SetCursorColor(C.Acc1)
    e:SetHighlightColor(SUI.Alpha(C.Acc2, 110))
    e:SetUpdateOnType(true)
    self.vEntry = e

    local vSelf = self
    function e:Paint(w, h)
        if self:GetText() == "" and vSelf.sPlaceholder then
            -- même astuce que le skin Derma : texte d'exemple dessiné à la place
            self:SetText(vSelf.sPlaceholder)
            self:DrawTextEntryText(C.Muted2, C.Muted2, C.Acc1)
            self:SetText("")
        else
            self:DrawTextEntryText(C.Txt, SUI.Alpha(C.Acc2, 110), C.Acc1)
        end
    end

    -- true = caractère refusé
    function e:AllowInput(sChar)
        if vSelf.iMaxLen and (utf8.len(self:GetText() or "") or 0) >= vSelf.iMaxLen then
            -- texte sélectionné : la frappe le remplace, on laisse passer
            local iStart, iEnd = self:GetSelectedTextRange()
            if not iStart or iStart == iEnd then return true end
        end
        if vSelf.fnFilter and not vSelf.fnFilter(sChar) then return true end
        return false
    end

    function e:OnValueChange(sValue)
        -- collage trop long : on coupe à la longueur max
        if vSelf.iMaxLen and (utf8.len(sValue) or 0) > vSelf.iMaxLen then
            local iByte = utf8.offset(sValue, vSelf.iMaxLen + 1)
            if iByte then
                sValue = sValue:sub(1, iByte - 1)
                self:SetText(sValue)
                self:SetCaretPos(utf8.len(sValue) or 0)
            end
        end
        if vSelf.OnChange then vSelf:OnChange(sValue) end
    end

    function e:OnEnter(sValue)
        if vSelf.OnEnter then vSelf:OnEnter(sValue) end
    end
end

function ENTRY:SetPlaceholder(s) self.sPlaceholder = s end
function ENTRY:SetIcon(s)
    self.sIcon = s
    self:DockPadding(self.iPadX + (s and SUI.R(1.5) or 0), 0, self.iPadX, 0)
end
function ENTRY:SetMaxLength(i) self.iMaxLen = i end
-- fnFilter(sChar) -> false pour refuser le caractère (ex: chiffres seulement)
function ENTRY:SetFilter(fn) self.fnFilter = fn end
function ENTRY:SetFontSize(f) self.fRem = f self.vEntry:SetFont(SUI.Font("SemiBold", f)) end
function ENTRY:SetValue(s) self.vEntry:SetText(tostring(s or "")) end
function ENTRY:GetValue() return self.vEntry:GetValue() or "" end
function ENTRY:RequestFocus() self.vEntry:RequestFocus() end
function ENTRY:HasFocus() return self.vEntry:HasFocus() end
function ENTRY:SetNumeric(b) self.vEntry:SetNumeric(b) end

function ENTRY:SetMultiline(b)
    self.vEntry:SetMultiline(b)
    self:DockPadding(self.iPadX, SUI.R(0.55), self.iPadX, SUI.R(0.55))
end

-- Clic sur le cadre = focus du champ
function ENTRY:OnMousePressed()
    self.vEntry:RequestFocus()
end

function ENTRY:Paint(w, h)
    local bFocus = self.vEntry:HasFocus()
    local cLine = self.cError or (bFocus and C.Acc2 or C.StrokeO)
    SUI.BoxStroke(SUI.R(0.65), 0, 0, w, h, C.CardO, cLine)
    if self.sIcon then
        local iI = SUI.R(0.95)
        SUI.DrawIcon(self.sIcon, self.iPadX, (h - iI) / 2, iI, C.Muted)
    end
end

-- Liseré rouge (validation) ; nil pour enlever
function ENTRY:SetError(b) self.cError = b and C.Red or nil end

vgui.Register("SUI.Entry", ENTRY, "DPanel")

-- =========================================================================
-- SUI.Scroll : défilement avec barre fine
-- =========================================================================
local SCROLL = {}

function SCROLL:Init()
    local vBar = self:GetVBar()
    vBar:SetWide(SUI.R(0.45))
    vBar:SetHideButtons(true)
    vBar:DockMargin(SUI.R(0.3), 0, 0, 0)
    function vBar:Paint() end
    function vBar.btnGrip:Paint(w, h)
        draw.RoundedBox(math.floor(w / 2), 0, 0, w, h, (self:IsHovered() or self.Depressed) and C.ScrollH or C.Scroll)
    end
end

-- Ajoute un enfant docké en haut (avec marge basse optionnelle, en px)
function SCROLL:AddRow(sClass, iTall, iMarginBottom)
    local v = self:Add(sClass or "DPanel")
    v:Dock(TOP)
    if iTall then v:SetTall(iTall) end
    if iMarginBottom then v:DockMargin(0, 0, 0, iMarginBottom) end
    return v
end

vgui.Register("SUI.Scroll", SCROLL, "DScrollPanel")

-- =========================================================================
-- SUI.Grid : grille à colonnes fixes, la hauteur suit le contenu
-- =========================================================================
local GRID = {}

function GRID:Init()
    self.iCols = 2
    self.iGap = SUI.R(0.7)
    self.iItemH = SUI.R(4)
    self.bSquare = false
    self:SetPaintBackground(false)
end

function GRID:SetColumns(i) self.iCols = math.max(1, i) self:InvalidateLayout() end
function GRID:SetGap(i) self.iGap = i self:InvalidateLayout() end
function GRID:SetItemHeight(i) self.iItemH = i self.bSquare = false self:InvalidateLayout() end
function GRID:SetSquare(b) self.bSquare = b self:InvalidateLayout() end
function GRID:Paint() end

function GRID:PerformLayout(w, h)
    local iCols, iGap = self.iCols, self.iGap
    local iW = math.floor((w - iGap * (iCols - 1)) / iCols)
    local iH = self.bSquare and iW or self.iItemH
    local tChildren = self:GetChildren()
    local n = 0
    for _, v in ipairs(tChildren) do
        if v:IsVisible() then
            local iCol, iRow = n % iCols, math.floor(n / iCols)
            v:SetPos(iCol * (iW + iGap), iRow * (iH + iGap))
            v:SetSize(iW, iH)
            n = n + 1
        end
    end
    local iRows = math.ceil(n / iCols)
    local iWant = iRows > 0 and (iRows * iH + (iRows - 1) * iGap) or 0
    if h ~= iWant then self:SetTall(iWant) end
end

vgui.Register("SUI.Grid", GRID, "DPanel")

-- =========================================================================
-- SUI.Section : bloc repliable (en-tête + contenu)
-- =========================================================================
local SECTION = {}

function SECTION:Init()
    self.bOpen = true
    self.fChev = 0
    self.iPad = SUI.R(0.9)
    self:SetPaintBackground(false)

    local vHead = self:Add("DButton")
    vHead:Dock(TOP)
    vHead:SetTall(SUI.R(3))
    vHead:SetText("")
    vHead:SetCursor("hand")
    vHead.fHover = 0
    local vSelf = self
    function vHead:Paint(w, h)
        self.fHover = SUI.Approach(self.fHover, self:IsHovered() and 1 or 0, 14)
        if self.fHover > 0 then
            draw.RoundedBoxEx(SUI.R(1), 0, 0, w, h, SUI.Alpha(C.White, 6 * self.fHover), true, true, not vSelf.bOpen, not vSelf.bOpen)
        end
        local x = SUI.R(1.1)
        if vSelf.sCount then
            local sF = SUI.Font("Bold", 0.72)
            local cw, ch = SUI.TextSize(vSelf.sCount, sF)
            local bw, bh = cw + SUI.R(1.1), ch + SUI.R(0.36)
            draw.RoundedBox(SUI.R(0.45), x, (h - bh) / 2, bw, bh, C.Card2O)
            draw.SimpleText(vSelf.sCount, sF, x + bw / 2, h / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + bw + SUI.R(0.7)
        end
        if vSelf.sIcon then
            local iI = SUI.R(1)
            SUI.DrawIcon(vSelf.sIcon, x, (h - iI) / 2, iI, C.Acc2)
            x = x + iI + SUI.R(0.6)
        end
        draw.SimpleText(vSelf.sTitle or "", SUI.Font("Bold", 0.95), x, h / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local iC = SUI.R(1)
        SUI.DrawIcon(vSelf.bOpen and "chev" or "chevr", w - SUI.R(1.1) - iC, (h - iC) / 2, iC, C.Muted)
        return true
    end
    function vHead:DoClick()
        SUI.Sound("click")
        vSelf:SetOpen(not vSelf.bOpen)
    end
    self.vHead = vHead

    local vBody = self:Add("DPanel")
    vBody:Dock(TOP)
    vBody:DockPadding(self.iPad, SUI.R(0.2), self.iPad, self.iPad)
    vBody:SetPaintBackground(false)
    function vBody:Paint() end
    function vBody:PerformLayout()
        -- SUNSET PERF 22/12/2026 : contenu et hauteur inchangés = rien à refaire (les deux changements de taille
        -- plus bas redemandaient une mise en page à chaque image)
        local _, iContenu = self:ChildrenSize()
        if self.iContenu == iContenu and self.iHauteur == self:GetTall() then return end
        self:SizeToChildren(false, true)
        local _, _, _, iB = self:GetDockPadding()
        self:SetTall(self:GetTall() + iB)
        self.iContenu, self.iHauteur = iContenu, self:GetTall()
    end
    -- le contenu change de hauteur tout seul (la grille) : on suit
    function vBody:Think()
        local _, iContenu = self:ChildrenSize()
        if iContenu ~= self.iContenu then self:InvalidateLayout() end
    end
    self.vBody = vBody
end

function SECTION:SetTitle(s, sCount, sIcon)
    self.sTitle = s
    self.sCount = sCount and tostring(sCount) or nil
    self.sIcon = sIcon
end

function SECTION:GetBody() return self.vBody end

function SECTION:SetOpen(b)
    self.bOpen = b
    self.vBody:SetVisible(b)
    self:InvalidateLayout(true)
    if IsValid(self:GetParent()) then self:GetParent():InvalidateLayout() end
end

function SECTION:PerformLayout()
    local iH = self.vHead:GetTall()
    if self.bOpen then iH = iH + self.vBody:GetTall() end
    if self:GetTall() ~= iH then self:SetTall(iH) end
end

function SECTION:Paint(w, h)
    SUI.BoxStroke(SUI.R(1), 0, 0, w, h, C.CardO, C.StrokeO)
end

vgui.Register("SUI.Section", SECTION, "DPanel")

-- =========================================================================
-- SUI.Card : carte avec en-tête optionnel
-- =========================================================================
local CARD = {}

function CARD:Init()
    self:SetPaintBackground(false)
    self.iRadius = SUI.R(1)
end

-- En-tête (icône, titre, pastille à droite). Le contenu commence dessous.
function CARD:SetHeader(sIcon, sTitle, sChip)
    self.sIcon, self.sTitle, self.sChip = sIcon, sTitle, sChip and tostring(sChip) or nil
    self.iHeadH = SUI.R(2.9)
    local l, _, r, b = self:GetDockPadding()
    self:DockPadding(l, self.iHeadH + SUI.R(0.6), r, b)
end

function CARD:Paint(w, h)
    SUI.BoxStroke(self.iRadius, 0, 0, w, h, self.cBg or C.CardO, self.cLine or C.StrokeO)
    if not self.iHeadH then return end

    local iH = self.iHeadH
    surface.SetDrawColor(C.StrokeO)
    surface.DrawRect(1, iH, w - 2, 1)

    local x = SUI.R(1)
    if self.sIcon then
        local iI = SUI.R(1)
        SUI.DrawIcon(self.sIcon, x, (iH - iI) / 2, iI, C.Acc2)
        x = x + iI + SUI.R(0.6)
    end
    draw.SimpleText(self.sTitle or "", SUI.Font("Bold", 0.92), x, iH / 2, C.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if self.sChip then
        local sF = SUI.Font("Bold", 0.68)
        local cw, ch = SUI.TextSize(self.sChip, sF)
        local bw, bh = cw + SUI.R(1.1), ch + SUI.R(0.36)
        draw.RoundedBox(SUI.R(0.5), w - SUI.R(1) - bw, (iH - bh) / 2, bw, bh, C.Card2O)
        draw.SimpleText(self.sChip, sF, w - SUI.R(1) - bw / 2, iH / 2, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("SUI.Card", CARD, "DPanel")

-- =========================================================================
-- SUI.Image : image distante (http, asset://) ou Material
-- =========================================================================
local IMAGE = {}

function IMAGE:Init()
    self:SetMouseInputEnabled(false)
    self.sMode = "contain"
end

function IMAGE:SetURL(sUrl, sMode)
    self.sMode = sMode or self.sMode
    self.mMat = nil
    self.mMat = SUI.WebMaterial(sUrl, function(m)
        if IsValid(self) then self.mMat = m end
    end)
end

function IMAGE:SetMaterial(m, sMode)
    self.sMode = sMode or self.sMode
    self.mMat = m
end

function IMAGE:HasImage() return self.mMat ~= nil end

function IMAGE:Paint(w, h)
    if self.mMat then
        if self.sMode == "cover" then
            SUI.DrawMaterialCover(self.mMat, 0, 0, w, h, self.cTint)
        else
            SUI.DrawMaterialContain(self.mMat, 0, 0, w, h, self.cTint)
        end
    elseif self.PaintFallback then
        self:PaintFallback(w, h)
    end
    return true
end

vgui.Register("SUI.Image", IMAGE, "DPanel")

-- =========================================================================
-- Popup interne (au-dessus de la fenêtre, fond assombri, carte centrée)
--   t.bLocked = true : le clic à côté ne ferme pas
--   vOverlay:Close() pour fermer ; vOverlay.OnClose(self) appelé à la fermeture
-- =========================================================================
function SUI.Modal(vParent, iW, iH, t)
    t = t or {}
    local vOv = vParent:Add("DPanel")
    vOv:SetPos(0, 0)
    vOv:SetSize(vParent:GetWide(), vParent:GetTall())
    vOv:SetAlpha(0)
    vOv:AlphaTo(255, 0.15)
    vOv:MoveToFront()

    local iR = vParent.iRadius or SUI.R(1.2)
    function vOv:Paint(w, h)
        draw.RoundedBox(iR, 0, 0, w, h, C.ModalDim)
    end
    function vOv:OnMousePressed(iCode)
        if iCode == MOUSE_LEFT and not t.bLocked then
            SUI.Sound("click")
            self:Close()
        end
    end
    function vOv:Close()
        if self.bClosing then return end
        self.bClosing = true
        if self.OnClose then self:OnClose() end
        self:SetMouseInputEnabled(false)
        self:AlphaTo(0, 0.12, 0, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    local vCard = vOv:Add("DPanel")
    vCard:SetSize(math.min(iW, vOv:GetWide() - SUI.R(1)), math.min(iH, vOv:GetTall() - SUI.R(1)))
    vCard:Center()
    vCard.iRadius = SUI.R(1.1)
    function vCard:Paint(w, h)
        draw.RoundedBox(self.iRadius, 0, 0, w, h, C.Stroke2O)
        SUI.GradientV(self.iRadius - 1, 1, 1, w - 2, h - 2, C.Modal, C.ModalB)
    end
    function vCard:OnMousePressed() end -- le clic sur la carte ne ferme pas

    vOv.vCard = vCard
    return vCard, vOv
end

-- =========================================================================
-- Toast (message bref en bas du panel parent)
-- =========================================================================
function SUI.Toast(vParent, sText, fDuration, cAccent)
    if not IsValid(vParent) then return end
    if IsValid(vParent.vSUIToast) then vParent.vSUIToast:Remove() end

    local sFont = SUI.Font("Bold", 0.85)
    local tw, th = SUI.TextSize(sText, sFont)
    local v = vParent:Add("DPanel")
    v:SetSize(tw + SUI.R(1.3) * 2, th + SUI.R(1.4))
    v:SetPos((vParent:GetWide() - v:GetWide()) / 2, vParent:GetTall() - v:GetTall() - SUI.R(1.2))
    v:SetMouseInputEnabled(false)
    v:SetAlpha(0)
    v:AlphaTo(255, 0.15)
    v:AlphaTo(0, 0.2, fDuration or 1.6, function()
        if IsValid(v) then v:Remove() end
    end)
    function v:Paint(w, h)
        SUI.BoxStroke(SUI.R(0.7), 0, 0, w, h, cToastBg, cAccent or C.Stroke2O)
        draw.SimpleText(sText, sFont, w / 2, h / 2, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    v:MoveToFront()
    vParent.vSUIToast = v
    return v
end

-- =========================================================================
-- Avatar rond : Steam si SteamID64 connu, sinon initiales sur couleur
-- =========================================================================
function SUI.Avatar(vParent, iSize, sID64, sName)
    local v = vParent:Add("DPanel")
    v:SetSize(iSize, iSize)
    v:SetMouseInputEnabled(false)

    local cBg = SUI.HashColor(sName)
    local sIni = SUI.Initials(sName)
    function v:Paint(w, h)
        SUI.Disc(w / 2, h / 2, w / 2, cBg)
        draw.SimpleText(sIni, SUI.Font("Bold", 0.78), w / 2, h / 2, C.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if isstring(sID64) and #sID64 == 17 and tonumber(sID64) then
        local vImg = v:Add("Sunset:CercleAvatar")
        vImg:Dock(FILL)
        vImg:SetMouseInputEnabled(false)
        vImg:SetSteamID(sID64, iSize > 64 and 184 or 64)
    elseif IsEntity(sID64) and IsValid(sID64) and sID64:IsPlayer() then
        local vImg = v:Add("Sunset:CercleAvatar")
        vImg:Dock(FILL)
        vImg:SetMouseInputEnabled(false)
        vImg:SetPlayer(sID64, iSize > 64 and 184 or 64)
    end

    return v
end

-- =========================================================================
-- État vide : pastille ronde + icône, titre, sous-titre (centrés)
-- =========================================================================
function SUI.DrawEmpty(x, y, w, h, sIcon, sTitle, sSub, bOk)
    local iD = SUI.R(4.5)
    local sFT, sFS = SUI.Font("Bold", 1.05), SUI.Font("Medium", 0.84)
    local iTotal = iD + SUI.R(1) + draw.GetFontHeight(sFT) + SUI.R(0.3) + draw.GetFontHeight(sFS)
    local cy = y + (h - iTotal) / 2

    SUI.Disc(x + w / 2, cy + iD / 2, iD / 2, C.Card2O)
    local iI = SUI.R(2)
    SUI.DrawIcon(sIcon or "search", x + (w - iI) / 2, cy + (iD - iI) / 2, iI, bOk and C.Green or C.Acc2)
    cy = cy + iD + SUI.R(1)
    draw.SimpleText(sTitle or "", sFT, x + w / 2, cy, C.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    cy = cy + draw.GetFontHeight(sFT) + SUI.R(0.3)
    draw.SimpleText(sSub or "", sFS, x + w / 2, cy, C.Muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- Panel d'état vide prêt à docker
function SUI.EmptyPanel(vParent, sIcon, sTitle, sSub, bOk)
    local v = vParent:Add("DPanel")
    v:SetMouseInputEnabled(false)
    function v:Paint(w, h)
        SUI.DrawEmpty(0, 0, w, h, sIcon, sTitle, sSub, bOk)
    end
    return v
end

-- =========================================================================
-- Petits helpers de mise en page
-- =========================================================================

-- DLabel stylé
function SUI.Label(vParent, sText, sWeight, fRem, cColor, bWrap)
    local v = vParent:Add("DLabel")
    v:SetFont(SUI.Font(sWeight or "Medium", fRem or 0.85))
    v:SetTextColor(cColor or C.Txt)
    v:SetText(sText or "")
    v:SetMouseInputEnabled(false)
    if bWrap then
        v:SetWrap(true)
        v:SetAutoStretchVertical(true)
    else
        v:SizeToContents()
    end
    return v
end

-- Panel vide sans fond (conteneur)
function SUI.Container(vParent)
    local v = vParent:Add("DPanel")
    v:SetPaintBackground(false)
    function v:Paint() end
    return v
end
]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/libraries/client/cl_bshadow.lua",[=[
--Global table
if BSHADOWS == nil then
    BSHADOWS = {}
    
    --The original drawing layer
    BSHADOWS.RenderTarget = GetRenderTarget("bshadows_original", Sunset.ScrW, Sunset.ScrH)
    
    --The shadow layer
    BSHADOWS.RenderTarget2 = GetRenderTarget("bshadows_shadow",  Sunset.ScrW, Sunset.ScrH)
    
    --The matarial to draw the render targets on
    BSHADOWS.ShadowMaterial = CreateMaterial("bshadows","UnlitGeneric",{
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["alpha"] = 1
    })
    
    --When we copy the rendertarget it retains color, using this allows up to force any drawing to be black
    --Then we can blur it to create the shadow effect
    BSHADOWS.ShadowMaterialGrayscale = CreateMaterial("bshadows_grayscale","UnlitGeneric",{
        ["$translucent"] = 1,
        ["$vertexalpha"] = 1,
        ["$alpha"] = 1,
        ["$color"] = "0 0 0",
        ["$color2"] = "0 0 0"
    })
    
    --Call this to begin drawing a shadow
    BSHADOWS.BeginShadow = function()

        --Set the render target so all draw calls draw onto the render target instead of the screen
        render.PushRenderTarget(BSHADOWS.RenderTarget)
    
        --Clear is so that theres no color or alpha
        render.OverrideAlphaWriteEnable(true, true)
        render.Clear(0,0,0,0)
        render.OverrideAlphaWriteEnable(false, false)
    
        --Start Cam2D as where drawing on a flat surface 
        cam.Start2D()
    
        --Now leave the rest to the user to draw onto the surface
    end
    
    --This will draw the shadow, and mirror any other draw calls the happened during drawing the shadow
    BSHADOWS.EndShadow = function(intensity, spread, blur, opacity, direction, distance, _shadowOnly)

        --Set default opcaity
        opacity = opacity or 255
        direction = direction or 0
        distance = distance or 0
        _shadowOnly = _shadowOnly or false
    
        --Copy this render target to the other
        render.CopyRenderTargetToTexture(BSHADOWS.RenderTarget2)
    
        --Blur the second render target
        if blur > 0 then
            render.OverrideAlphaWriteEnable(true, true)
            render.BlurRenderTarget(BSHADOWS.RenderTarget2, spread, spread, blur)
            render.OverrideAlphaWriteEnable(false, false) 
        end
    
        --First remove the render target that the user drew
        render.PopRenderTarget()
    
        --Now update the material to what was drawn
        BSHADOWS.ShadowMaterial:SetTexture('$basetexture', BSHADOWS.RenderTarget)
    
        --Now update the material to the shadow render target
        BSHADOWS.ShadowMaterialGrayscale:SetTexture('$basetexture', BSHADOWS.RenderTarget2)
    
        --Work out shadow offsets
        local xOffset = math.sin(math.rad(direction)) * distance 
        local yOffset = math.cos(math.rad(direction)) * distance
    
        --Now draw the shadow
        BSHADOWS.ShadowMaterialGrayscale:SetFloat("$alpha", opacity/255) --set the alpha of the shadow
        render.SetMaterial(BSHADOWS.ShadowMaterialGrayscale)
        for i = 1 , math.ceil(intensity) do
            render.DrawScreenQuadEx(xOffset, yOffset, Sunset.ScrW, Sunset.ScrH)
        end
    
        if not _shadowOnly then
            --Now draw the original
            BSHADOWS.ShadowMaterial:SetTexture('$basetexture', BSHADOWS.RenderTarget)
            render.SetMaterial(BSHADOWS.ShadowMaterial)
            render.DrawScreenQuad()
        end
    
        cam.End2D()
    end
    
    --This will draw a shadow based on the texture you passed it.
    BSHADOWS.DrawShadowTexture = function(texture, intensity, spread, blur, opacity, direction, distance, shadowOnly)

        --Set default opcaity
        opacity = opacity or 255
        direction = direction or 0
        distance = distance or 0
        shadowOnly = shadowOnly or false
    
        --Copy the texture we wish to create a shadow for to the shadow render target
        render.CopyTexture(texture, BSHADOWS.RenderTarget2)
    
        --Blur the second render target
        if blur > 0 then
            render.PushRenderTarget(BSHADOWS.RenderTarget2)
            render.OverrideAlphaWriteEnable(true, true)
            render.BlurRenderTarget(BSHADOWS.RenderTarget2, spread, spread, blur)
            render.OverrideAlphaWriteEnable(false, false) 
            render.PopRenderTarget()
        end
    
        --Now update the material to the shadow render target
        BSHADOWS.ShadowMaterialGrayscale:SetTexture('$basetexture', BSHADOWS.RenderTarget2)
    
        --Work out shadow offsets
        local xOffset = math.sin(math.rad(direction)) * distance 
        local yOffset = math.cos(math.rad(direction)) * distance
    
        --Now draw the shadow 
        BSHADOWS.ShadowMaterialGrayscale:SetFloat("$alpha", opacity/255) --Set the alpha
        render.SetMaterial(BSHADOWS.ShadowMaterialGrayscale)
        for i = 1 , math.ceil(intensity) do
            render.DrawScreenQuadEx(xOffset, yOffset, Sunset.ScrW, Sunset.ScrH)
        end
        if not shadowOnly then
            --Now draw the original
            BSHADOWS.ShadowMaterial:SetTexture('$basetexture', texture)
            render.SetMaterial(BSHADOWS.ShadowMaterial)
            render.DrawScreenQuad()
        end
    end
end]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/libraries/client/cl_shadow.lua",[=[
shadow = shadow or {}
SHADOW = SHADOW or {}

-- Initialize shadow
function shadow.Initialize()

	local tShadows = {}
	local iScrW, iScrH = Sunset.ScrW, Sunset.ScrH
	local sResStr = iScrW..iScrH

	tShadows.oRT1 = GetRenderTarget("sunset_shadow_original_"..sResStr, iScrW, iScrH)
	tShadows.oRT2 = GetRenderTarget("sunset_shadow_shadow_"..sResStr, iScrW, iScrH)

	tShadows.mShadowMaterialOriginal = CreateMaterial("sunset_shadows_original", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
		["$alpha"] = 1
	})

	tShadows.mShadowMaterialGray = CreateMaterial("sunset_shadows_grayscale", "UnlitGeneric", {
		["$translucent"] = 1,
		["$vertexalpha"] = 1,
		["$alpha"] = 1,
		["$color"] = "0 0 0",
		["$color2"] = "0 0 0"
	})

	function tShadows:IsEnabled()
		return (SF5Menu and not SF5Menu.GlobalVars.bFPSActive or true)
	end

	function tShadows:BeginShadow()

		if not self:IsEnabled() then return end

		render.PushRenderTarget(self.oRT1)
		render.OverrideAlphaWriteEnable(true, true)
		render.Clear(0,0,0,0)
		render.OverrideAlphaWriteEnable(false, false)
		cam.Start2D()

	end

	function tShadows:EndShadow(iItensity, iBlurOffset, iBlur, iOpacity, iDirection, iDistance, bShadowOnly)

		if not self:IsEnabled() then return end

		iOpacity = iOpacity or 255
		iDirection = iDirection or 0
		iDistance = iDistance or 0
		bShadowOnly = bShadowOnly or false

		render.CopyRenderTargetToTexture(self.oRT2)

		if iBlur > 0 then
			render.OverrideAlphaWriteEnable(true, true)
			render.BlurRenderTarget(self.oRT2, iBlurOffset, iBlurOffset, iBlur)
			render.OverrideAlphaWriteEnable(false, false) 
		end

		render.PopRenderTarget()

		self.mShadowMaterialOriginal:SetTexture("$basetexture", self.oRT1)
		self.mShadowMaterialGray:SetTexture("$basetexture", self.oRT2)

		local iOffX = math.sin(math.rad(iDirection)) * iDistance 
		local iOffY = math.cos(math.rad(iDirection)) * iDistance

		self.mShadowMaterialGray:SetFloat("$alpha", iOpacity / 255)

		render.SetMaterial(self.mShadowMaterialGray)
		for i = 1 , math.ceil(iItensity) do
			render.DrawScreenQuadEx(iOffX, iOffY, iScrW, iScrH)
		end

		if not bShadowOnly then
			self.mShadowMaterialOriginal:SetTexture("$basetexture", self.oRT1)

			render.SetMaterial(self.mShadowMaterialOriginal)
			render.DrawScreenQuad()
		end

		cam.End2D()

	end

	function tShadows:DrawShadowTexture(texture, iItensity, iBlurOffset, iBlur, iOpacity, iDirection, iDistance, bShadowOnly)

		if not self:IsEnabled() then return end

		iOpacity = iOpacity or 255
		iDirection = iDirection or 0
		iDistance = iDistance or 0
		bShadowOnly = bShadowOnly or false

		render.CopyTexture(texture, self.oRT2)

		if iBlur > 0 then
			render.PushRenderTarget(self.oRT2)
			render.OverrideAlphaWriteEnable(true, true)
			render.BlurRenderTarget(self.oRT2, iBlurOffset, iBlurOffset, iBlur)
			render.OverrideAlphaWriteEnable(false, false) 
			render.PopRenderTarget()
		end

		self.mShadowMaterialGray:SetTexture("$basetexture", self.oRT2)

		local iOffX = math.sin(math.rad(iDirection)) * iDistance 
		local iOffY = math.cos(math.rad(iDirection)) * iDistance

		self.mShadowMaterialGray:SetFloat("$alpha", iOpacity / 255)

		render.SetMaterial(self.mShadowMaterialGray)
		for i = 1 , math.ceil(iItensity) do
			render.DrawScreenQuadEx(iOffX, iOffY, iScrW, iScrH)
		end

		if not bShadowOnly then
			self.mShadowMaterialOriginal:SetTexture("$basetexture", texture)
			render.SetMaterial(self.mShadowMaterialOriginal)
			render.DrawScreenQuad()
		end

	end

	SHADOW = tShadows
	
end
hook.Add("OnScreenSizeChanged", "Sunset:Shadow:ReloadShadows", shadow.Initialize)
hook.Add("HUDPaintReady", "Sunset:Shadow:HUDPaintReady", shadow.Initialize)
shadow.Initialize()]=])
A("addons/opti_lib_sunsetlibrary/lua/","sunset_library/libraries/client/cl_w3d_vgui.lua",[=[
-- This library has been created by Wasied on may2022
-- You are allowed to use it anywhere but you must credit the author (Wasied)
-- I do not provide any support to this library. You can still try opening an issue on GitHub to get help.
-- Have fun, Wasied.

w3d = {}
w3d.tCache = w3d.tCache or { tButtons = {} }

--[[-------------------------------------------------]]--
--[[                   LOCAL CACHE                   ]]--
--[[     As we need to optimize the best we can,     ]]--
--[[   I'm trying to CPU-optimize everything I can   ]]--
--[[-------------------------------------------------]]--

local tVGUIList = {}
local pLocal

--[[-----------------]]--
--[[ LOCAL FUNCTIONS ]]--
--[[-----------------]]--

-- Clear buttons from the cache when they are not existing anymore
local function ClearButtonsCache()

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        if SysTime() - RealFrameTime() > tInfos.iLastTime then
            w3d.tCache.tButtons[sId] = nil
        end
    end

end

--[[------------------]]--
--[[ PUBLIC FUNCTIONS ]]--
--[[------------------]]--

-- Start 3D2D context
function w3d.Start3D2D(vecTarget, angTarget, iScale, iUseDistance)

    if not IsValid(pLocal) then
        pLocal = LocalPlayer()
    end

    cam.Start3D2D(vecTarget, angTarget, iScale)

    local tTrace = pLocal:GetEyeTrace()
    local vecHitPos = util.IntersectRayWithPlane(tTrace.StartPos, tTrace.Normal, vecTarget, angTarget:Up())

    if iUseDistance and tTrace.StartPos:DistToSqr(vecTarget) > iUseDistance then
    
        w3d.tCache.iMouseX = nil
        w3d.tCache.iMouseY = nil
    
    elseif vecHitPos then
        
        local vecDelta = vecTarget - vecHitPos

        w3d.tCache.iMouseX = vecDelta:Dot(-angTarget:Forward()) / iScale
        w3d.tCache.iMouseY = vecDelta:Dot(-angTarget:Right()) / iScale
    
    end

    return true

end

-- End 3D2D context
function w3d.End3D2D()

    cam.End3D2D()
    return true

end

-- Get the mouse position relative to the screen
function w3d.GetMousePos()
    return w3d.tCache.iMouseX or 0, w3d.tCache.iMouseY or 0
end

-- Check if the mouse is hovering something on the screen
function w3d.IsHovered(x, y, w, h)

    local iMouseX, iMouseY = w3d.GetMousePos()

    if iMouseX and iMouseY then
        return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
    end

end

-- Create a new vgui element
function w3d.Create(sType, sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    if not isfunction(tVGUIList[sType]) then return false, "Invalid vgui type (#1)" end
    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end

    tVGUIList[sType](sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

end

-- Remove a vgui element
function w3d.Remove(sId)

    if not isstring(sId) then return false, "Invalid unique identifier (#2)" end
    w3d.tCache.tButtons[sId] = nil 

end

-- Recreate the table of the buttons
function w3d.ReworkButtonsTable()

    local tButtons = {}

    for sId, tInfos in pairs(w3d.tCache.tButtons or {}) do
        tInfos.sId = sId
        table.insert(tButtons, tInfos)
    end

    return tButtons

end

--[[-----------]]--
--[[ OUR HOOKS ]]--
--[[-----------]]--

-- Called when the player press the primary attack button
hook.Add("KeyPress", "w3d:KeyPress", function(pPlayer, iKey)

    if not IsFirstTimePredicted() then return end
    if not IsValid(pPlayer) or not pPlayer:IsPlayer() then return end
    if iKey ~= IN_USE then return end

    ClearButtonsCache()

    for i, tInfos in ipairs(w3d.ReworkButtonsTable() or {}) do

        if tInfos.bHovered and not tInfos.bNoButton and tInfos.iCooldown <= os.time() then
            tInfos.iCooldown = os.time() + 2
            tInfos.fcCallback(tInfos.sId)
            hook.Run("w3d:ButtonPressed", tInfos.sId)
        end

    end

end)

--[[----------------------------------------------------]]--
--[[             CUSTOM 3D2D VGUI ELEMENTS              ]]--
--[[  In order to make the usage easy, I created some   ]]--
--[[  predefined elements that you can easily create.   ]]--
--[[----------------------------------------------------]]--

-- Button creation callback
local function CreateButton(sId, x, y, w, h, fcCallback, fcPaint, bNoButton)

    local bHovered = w3d.IsHovered(x, y, w, h)
    bNoButton = bNoButton or false

    -- Paint the button (custom or by default)
    if isfunction(fcPaint) then
        fcPaint(x, y, w, h, bHovered)
    else
        
        surface.SetDrawColor(bHovered and Color(87, 75, 144, 220) or Color(48, 57, 82, 200))
        surface.DrawRect(x, y, w, h)

        draw.SimpleText("Wasied", "Trebuchet24", x + w / 2, y + h / 2, color_white, 1, 1)

    end

    -- Make a default callback just to show it works
    if not isfunction(fcCallback) then
        fcCallback = function()
            chat.AddText(Color(0, 110, 255), "Such a great developer! This is the default callback function")
        end
    end

    -- Register the button in order to make it clickable
    -- SUNSET PERF 22/12/2026 : garde la table du bouton au lieu d'en créer une par image
    local tButton = w3d.tCache.tButtons[sId]
    if tButton then
        tButton.x, tButton.y, tButton.w, tButton.h = x, y, w, h
        tButton.bHovered = bHovered
        tButton.fcCallback = fcCallback
        tButton.iLastTime = SysTime()
        tButton.iCooldown = os.time()
        tButton.bNoButton = bNoButton
        return
    end

    w3d.tCache.tButtons[sId] = { x = x, y = y, w = w, h = h, bHovered = bHovered, fcCallback = fcCallback, iLastTime = SysTime(), iCooldown = os.time(), bNoButton = bNoButton }

end
tVGUIList["DButton"] = CreateButton]=])

