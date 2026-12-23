-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a6253edfd8ba.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/client/cl_design.lua",[=[
-- Thème + primitives de dessin du giveaway.
-- Centralise les couleurs (style global "f4menu" : navy profond + dégradé orange→corail)
-- et quelques helpers réutilisés par le HUD (cl_hooks) et le popup (cl_interfaces).
-- Chargé en premier dans client/ (ordre alphabétique). Tout est utilisé au runtime,
-- donc l'ordre de chargement n'a pas d'incidence sur la disponibilité de SGW.Theme.

SGW = SGW or {}
SGW.Theme = SGW.Theme or {}

local T = SGW.Theme

-- ---------------------------------------------------------------------------
-- Palette (tokens repris du f4menu)
-- ---------------------------------------------------------------------------
T.Bg         = Color(20, 24, 48)            -- fond carte (navy)
T.Stroke     = Color(255, 255, 255, 22)     -- liseré subtil
T.Track      = Color(255, 255, 255, 20)     -- piste de la barre de temps

T.AccLeft    = Color(255, 177, 85)          -- orange  (bord gauche du dégradé)
T.AccMid     = Color(255, 122, 72)          -- corail  (couleur de base)
T.AccRight   = Color(255, 77, 109)          -- rose    (bord droit du dégradé)

T.GoldLeft   = Color(255, 217, 100)
T.GoldMid    = Color(255, 177, 59)
T.GoldRight  = Color(255, 138, 43)
T.GoldDark   = Color(58, 35, 0)             -- texte sur dégradé doré (titre)
T.GoldDark2  = Color(107, 61, 0)            -- texte sur dégradé doré (sous-titre)

T.Green      = Color(46, 230, 168)
T.GreenSoft  = Color(46, 230, 168, 36)      -- fond pastille "Inscrit"
T.GreenTxt   = Color(122, 240, 200)

T.Txt        = Color(238, 240, 255)
T.Muted      = Color(154, 160, 195)
T.Gold       = Color(255, 213, 138)
T.GoldChip   = Color(255, 194, 75, 30)      -- fond du chip de récompense

-- Matériaux de dégradé natifs GMod (tintés par surface.SetDrawColor)
T.GradR = Material("vgui/gradient-r")       -- opaque à gauche → transparent à droite
T.GradL = Material("vgui/gradient-l")       -- opaque à droite → transparent à gauche

-- ---------------------------------------------------------------------------
-- Dégradé horizontal arrondi.
-- Base = cMid, puis tinte cLeft (vers la gauche) et cRight (vers la droite).
-- Le résultat est clippé sur un RoundedBoxEx via le stencil de la lib (chemin
-- éprouvé en prod, cf. Sunset:DrawDisc). corners = {tl, tr, bl, br}.
-- ---------------------------------------------------------------------------
function T.Gradient(iRad, x, y, w, h, cMid, cLeft, cRight, corners)

    if w <= 0 or h <= 0 then return end
    corners = corners or { true, true, true, true }
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)

    Sunset:DrawStencilMask(function()
        draw.RoundedBoxEx(iRad, x, y, w, h, color_white, corners[1], corners[2], corners[3], corners[4])
    end, function()

        surface.SetDrawColor(cMid)
        surface.DrawRect(x, y, w, h)

        if cLeft then
            surface.SetMaterial(T.GradR)
            surface.SetDrawColor(cLeft)
            surface.DrawTexturedRect(x, y, w, h)
        end

        if cRight then
            surface.SetMaterial(T.GradL)
            surface.SetDrawColor(cRight)
            surface.DrawTexturedRect(x, y, w, h)
        end

    end)

end

-- Raccourcis dégradé accent (orange→corail→rose) et doré
function T.Accent(iRad, x, y, w, h, corners)
    T.Gradient(iRad, x, y, w, h, T.AccMid, T.AccLeft, T.AccRight, corners)
end

function T.GoldGradient(iRad, x, y, w, h, corners)
    T.Gradient(iRad, x, y, w, h, T.GoldMid, T.GoldLeft, T.GoldRight, corners)
end

-- ---------------------------------------------------------------------------
-- Ombre douce bon marché (pas de render target) : quelques boîtes noires
-- décalées et de plus en plus larges. À utiliser en espace écran (HUDPaint),
-- pas dans un Paint de panel (les coords négatives y seraient clippées).
-- ---------------------------------------------------------------------------
function T.Shadow(iRad, x, y, w, h)
    for i = 1, 4 do
        local e = i * Sunset:RX(3)
        draw.RoundedBox(iRad + i, x - e, y - e + Sunset:RY(2), w + e * 2, h + e * 2, Color(0, 0, 0, 16))
    end
end

-- ---------------------------------------------------------------------------
-- Carte de base : ombre + liseré + fond navy arrondi.
-- ---------------------------------------------------------------------------
function T.Card(iRad, x, y, w, h, bShadow)
    if bShadow then T.Shadow(iRad, x, y, w, h) end
    draw.RoundedBox(iRad, x - 1, y - 1, w + 2, h + 2, T.Stroke)
    draw.RoundedBox(iRad, x, y, w, h, T.Bg)
end
]=])
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/client/cl_hooks.lua",[=[
-- Cache des polices / couleurs / positions du HUD.
-- Construit une seule fois (puis reconstruit uniquement au changement de résolution)
-- au lieu d'être recalculé à chaque frame dans HUDPaint.
local cache

local function SGWBuildHUDCache()

    cache = {
        fBarLabel = Sunset:CreateFont("Bold", 15),
        fBarTime  = Sunset:CreateFont("Bold", 15),
        fWin      = Sunset:CreateFont("Bold", 26),
        fWinSub   = Sunset:CreateFont("Bold", 17),
    }

    -- Barre fine (état inscrit), sous le HUD infos citoyen
    cache.x       = Sunset:RX(SGW.Config.HUDPosX)
    cache.y       = Sunset:RY(SGW.Config.HUDPosY)
    cache.w       = Sunset:RX(SGW.Config.HUDWidth)
    cache.labelY  = cache.y + Sunset:RY(2)
    cache.barY    = cache.y + Sunset:RY(20)
    cache.barH    = Sunset:RY(3)
    cache.timeRX  = cache.x + cache.w

    -- Bannière gagnant (position configurable, centrée en haut par défaut)
    cache.winX = Sunset:RX(SGW.Config.WinnerPosX)
    cache.winY = Sunset:RY(SGW.Config.WinnerPosY)
    cache.winH = Sunset:RY(54)

    -- Config utilisée pour ce cache : permet de le reconstruire dès que tu
    -- changes une position (sinon la barre garderait l'ancienne tant que la
    -- résolution ne change pas, contrairement au popup qui lit la config en direct).
    cache.cfgX,  cache.cfgY,  cache.cfgW  = SGW.Config.HUDPosX, SGW.Config.HUDPosY, SGW.Config.HUDWidth
    cache.cfgWX, cache.cfgWY              = SGW.Config.WinnerPosX, SGW.Config.WinnerPosY

end

-- Le cache est invalide s'il n'existe pas ou si une position de config a changé
local function SGWCacheStale()
    return not cache
        or cache.cfgX  ~= SGW.Config.HUDPosX or cache.cfgY ~= SGW.Config.HUDPosY or cache.cfgW ~= SGW.Config.HUDWidth
        or cache.cfgWX ~= SGW.Config.WinnerPosX or cache.cfgWY ~= SGW.Config.WinnerPosY
end

-- Invalide le cache : il sera reconstruit à la frame suivante
hook.Add("OnScreenSizeChanged", "SGW:RebuildHUDCache", function()
    cache = nil
end)

-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset).
-- Annonce du gagnant, visible par tous : plus de bannière dorée, deux lignes dorées sans
-- fond, en haut au centre sous la barre du HUD (Sunset.Epure.Pile range les affichages du
-- haut de l'écran ; WinnerPosX règle toujours le centre, WinnerPosY ne sert plus).
local function SGWDrawWinnerBanner(sName)

    local E = Sunset.Epure

    local sTitle = ("%s a gagné le giveaway !"):format(sName)
    local sSub   = ("%i suncoins remportés"):format(SGW.Config.WinAmountSCoins)

    local iTitleW, iTitleH = E.Largeur(sTitle, cache.fWin)
    local _, iSubH = E.Largeur(sSub, cache.fWinSub)
    local h = iTitleH + iSubH
    local y = E.Pile("hc", "giveaway", 2, h)

    -- deux petits traits dorés qui pulsent de chaque côté du titre
    local iT, iL = math.max(3, E.U(3)), E.U(26)
    local fPouls = 0.5 + 0.5 * math.abs(math.sin(CurTime() * 2))
    for _, x in ipairs({ cache.winX - iTitleW / 2 - E.U(14) - iL, cache.winX + iTitleW / 2 + E.U(14) }) do
        surface.SetDrawColor(0, 0, 0, 150)
        surface.DrawRect(math.Round(x), math.Round(y + iTitleH / 2 - iT / 2), iL, iT)
        surface.SetDrawColor(255, 213, 138, 255 * fPouls)
        surface.DrawRect(math.Round(x), math.Round(y + iTitleH / 2 - iT / 2), iL, iT)
    end

    E.Texte(sTitle, cache.fWin, cache.winX, y, E.cOr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    E.Texte(sSub, cache.fWinSub, cache.winX, y + iTitleH, E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

end

-- Fonction de dessin du HUD (enregistrée/retirée à la demande, voir cl_network)
local cBarre = Color(255, 138, 80)

function SGW.HUDPaint()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not (Sunset and Sunset.Epure) then return end
    if SGWCacheStale() then SGWBuildHUDCache() end

    -- Annonce du gagnant : visible par tout le monde (avant le filtre participant)
    if IsValid(ply.eWinner) then
        SGWDrawWinnerBanner(ply.eWinner:Nick())
    end

    -- Barre fine discrète : uniquement pour les joueurs inscrits au giveaway en cours
    if not ply:GetGiveStatus() then return end

    local E = Sunset.Epure
    local x, y, w = cache.x, cache.y, cache.w

    local iPlayers   = GetGlobalInt("SGW:GiveawayPlayers") or 0
    local iRemaining = math.max(0, (GetGlobalInt("SGW:GiveawayEnd") or 0) - CurTime())
    local fFrac      = math.Clamp(iRemaining / math.max(1, SGW.Config.GiveawayDuration), 0, 1)

    -- Libellé : "GIVEAWAY · N participant(s)" à gauche, temps restant à droite
    local sLeft = ("GIVEAWAY  ·  %i participant%s"):format(iPlayers, iPlayers > 1 and "s" or "")
    E.Texte(sLeft, cache.fBarLabel, x, cache.labelY, E.cTexte)
    E.Texte(os.date("%M:%S", iRemaining), cache.fBarTime, cache.timeRX, cache.labelY, E.cOr, TEXT_ALIGN_RIGHT)

    -- Barre très fine
    E.Barre(x, cache.barY, w, math.max(3, math.Round(cache.barH)), fFrac, cBarre)

end

function SGW.RegisterHUD()
    hook.Add("HUDPaint", "SGW:HUDPaint", SGW.HUDPaint)
end

function SGW.UnregisterHUD()
    hook.Remove("HUDPaint", "SGW:HUDPaint")
end
]=])
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/client/cl_interfaces.lua",[=[
-- Popup d'invitation au giveaway.
-- Carte navy arrondie (haut et bas identiques), titre centré "GIVEAWAY BOUTIQUE",
-- récompense + action "Participer". Ancré en haut à droite (même emplacement que la
-- barre HUD), avec slide-in + fondu. En DarkRP il n'y a pas de curseur souris en jeu : la
-- participation se fait au clavier (SGW.Config.JoinKey, via PlayerButtonDown),
-- comme l'addon calltoaction. Le popup se ferme seul après SGW.Config.PopupTimeout.
function SGW:OpenGiveawayMenu()

    if IsValid(self.vGW) then
        self.vGW:Remove()
    end

    local T = SGW.Theme

    -- Polices mises en cache à l'ouverture (évite le lookup à chaque frame)
    local fHeader = Sunset:CreateFont("Bold", 22)
    local fReward = Sunset:CreateFont("Medium", 17)
    local fBtn    = Sunset:CreateFont("Bold", 16)
    local fKey    = Sunset:CreateFont("Bold", 14)
    local fFoot   = Sunset:CreateFont("Medium", 13)

    local sKey = string.upper(input.GetKeyName(SGW.Config.JoinKey) or "?")

    local w  = Sunset:RX(SGW.Config.HUDWidth)
    local h  = Sunset:RY(170)
    local tx = Sunset:RX(SGW.Config.HUDPosX)
    local ty = Sunset:RY(SGW.Config.HUDPosY)
    local iSlide = Sunset:RX(40) -- décalage de départ du slide-in (depuis la droite)
    local rad = Sunset:RY(14)

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(w, h)
    vFrame:SetPos(tx + iSlide, ty)
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:ShowCloseButton(false)
    vFrame:SetAlpha(0)

    vFrame.Anim    = 0           -- progression d'animation 0→1
    vFrame.Closing = false
    vFrame.Born    = SysTime()   -- pour la barre d'auto-fermeture

    self.vGW = vFrame

    -- Lance la fermeture animée (slide-out + fondu) puis Remove
    function vFrame:StartClose()
        self.Closing = true
    end

    function vFrame:Think()

        local dt = FrameTime()

        if self.Closing then
            self.Anim = math.max(0, self.Anim - dt / 0.18)
            if self.Anim <= 0 then self:Remove() return end
        else
            self.Anim = math.min(1, self.Anim + dt / 0.30)
        end

        local e = 1 - (1 - self.Anim) * (1 - self.Anim) -- easeOutQuad
        self:SetPos(tx + iSlide * (1 - e), ty)
        self:SetAlpha(255 * self.Anim)

    end

    function vFrame:Paint(pw, ph)

        local pad = Sunset:RX(16)

        -- Carte navy arrondie (haut et bas identiques, plus de bandeau orange)
        draw.RoundedBox(rad, 0, 0, pw, ph, T.Stroke)
        draw.RoundedBox(rad, 1, 1, pw - 2, ph - 2, T.Bg)

        -- Titre centré "GIVEAWAY BOUTIQUE" (deux tons : accent + blanc)
        surface.SetFont(fHeader)
        local w1 = surface.GetTextSize("GIVEAWAY ")
        local w2 = surface.GetTextSize("BOUTIQUE")
        local sx = pw / 2 - (w1 + w2) / 2
        draw.SimpleText("GIVEAWAY ", fHeader, sx, Sunset:RY(28), T.AccLeft, 0, 1)
        draw.SimpleText("BOUTIQUE", fHeader, sx + w1, Sunset:RY(28), T.Txt, 0, 1)

        -- Récompense
        draw.SimpleText(("%i suncoins à gagner"):format(SGW.Config.WinAmountSCoins), fReward, pad, Sunset:RY(62), T.Gold, 0, 1)

        -- Pavé d'action : "[ TOUCHE ]  Participer" (dégradé accent)
        local jY = Sunset:RY(82)
        local jH = Sunset:RY(42)
        local jW = pw - pad * 2
        T.Accent(Sunset:RY(10), pad, jY, jW, jH)

        surface.SetFont(fKey)
        local iKeyTextW = surface.GetTextSize(sKey)
        local kW = math.max(Sunset:RX(32), iKeyTextW + Sunset:RX(18))
        local kH = Sunset:RY(26)

        surface.SetFont(fBtn)
        local iLblW = surface.GetTextSize("Participer")

        local iGap   = Sunset:RX(12)
        local iTotal = kW + iGap + iLblW
        local jx     = pad + (jW - iTotal) / 2
        local jcy    = jY + jH / 2

        -- Keycap
        draw.RoundedBox(Sunset:RY(6), jx, jcy - kH / 2, kW, kH, Color(0, 0, 0, 70))
        draw.SimpleText(sKey, fKey, jx + kW / 2, jcy, color_white, 1, 1)
        -- Label
        draw.SimpleText("Participer", fBtn, jx + kW + iGap, jcy, color_white, 0, 1)

        -- Pied : compte à rebours d'auto-fermeture
        local fLeft = math.Clamp(1 - (SysTime() - self.Born) / SGW.Config.PopupTimeout, 0, 1)
        local iLeft = math.ceil(fLeft * SGW.Config.PopupTimeout)

        draw.SimpleText(("Se ferme dans %is"):format(iLeft), fFoot, pad, jY + jH + Sunset:RY(15), T.Muted, 0, 1)

        local barY = jY + jH + Sunset:RY(27)
        local barH = Sunset:RY(4)
        draw.RoundedBox(barH / 2, pad, barY, jW, barH, T.Track)
        T.Accent(barH / 2, pad, barY, math.max(barH, jW * fLeft), barH)

    end

    -- Participation au clavier (pas de curseur en jeu) : écoute la touche
    -- pendant toute la durée du popup, puis se désabonne à sa fermeture.
    local sHookId = "SGW:PopupJoinKey"
    hook.Add("PlayerButtonDown", sHookId, function(_, iButton)

        if not IsValid(vFrame) or vFrame.Closing then return end
        if iButton ~= SGW.Config.JoinKey then return end

        net.Start("SGW:GiveawayJoin", true)
        net.SendToServer()

        surface.PlaySound("garrysmod/ui_click.wav")
        vFrame:StartClose()

    end)

    vFrame.OnRemove = function()
        hook.Remove("PlayerButtonDown", sHookId)
    end

    -- Fermeture automatique si le joueur ne décide pas
    timer.Simple(SGW.Config.PopupTimeout, function()
        if IsValid(vFrame) and not vFrame.Closing then
            vFrame:StartClose()
        end
    end)

end
]=])
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/client/cl_network.lua",[=[
-- When a giveaway started
net.Receive("SGW:StartGiveaway", function()
    if not IsValid(LocalPlayer()) then return end
    SGW.RegisterHUD()
    SGW:OpenGiveawayMenu()
end)

-- When a giveaway ended
net.Receive("SGW:EndingGiveaway", function()

    if not IsValid(LocalPlayer()) then return end

    if IsValid(SGW.vGW) then
        SGW.vGW:Remove()
    end

    local pWinner = net.ReadEntity()
    if not IsValid(pWinner) then return end

    SGW.RegisterHUD()
    LocalPlayer().eWinner = pWinner

    timer.Simple(SGW.Config.WinnerDisplayTime, function()
        local ply = LocalPlayer()
        if IsValid(ply) then ply.eWinner = nil end
        SGW.UnregisterHUD()
    end)

end)
]=])
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/sh_config.lua",[=[
SGW = SGW or {}
SGW.Config = SGW.Config or {}

-- Hours when a giveaway can be started
SGW.Config.EnableHours = {
    ["12:30"] = true,
    ["13:30"] = true,
    ["14:30"] = true,
    ["15:30"] = true,
    ["16:30"] = true,
    ["17:30"] = true,
    ["18:30"] = true,
    ["19:30"] = true,
    ["20:30"] = true,
    ["21:30"] = true,
    ["22:30"] = true,
    ["23:30"] = true,
    ["00:30"] = true,
    ["01:30"] = true,
    ["02:30"] = true
}

-- Amount of suncoins to be win
SGW.Config.WinAmountSCoins = 50

-- Duration of a giveaway
SGW.Config.GiveawayDuration = 15 * 60

-- ==========================================================================
-- PLACEMENT DES HUD
-- Coordonnées en référence 1080p (1920x1080), mises à l'échelle automatiquement
-- par RX/RY sur toutes les résolutions. Modifie librement ces valeurs.
-- ==========================================================================

-- Popup d'invitation + barre fine "inscrit" (même emplacement : ils ne
-- s'affichent jamais en même temps). Calé à droite, juste sous le HUD infos
-- citoyen (opti_sunset_hud occupe x≈1580→1880, y≈50→200).
--   HUDPosX  : bord gauche (baisse pour aller vers la gauche)
--   HUDPosY  : hauteur (augmente pour descendre, si tu ajoutes des lignes au HUD citoyen)
--   HUDWidth : largeur
SGW.Config.HUDPosX  = 1580
SGW.Config.HUDPosY  = 210
SGW.Config.HUDWidth = 300

-- Bannière "X a gagné le giveaway" (centrée en haut par défaut).
--   WinnerPosX = 960 = centre horizontal de l'écran
--   WinnerPosY = hauteur de la bannière
SGW.Config.WinnerPosX = 960
SGW.Config.WinnerPosY = 55

-- Durée d'affichage de la bannière du gagnant (secondes).
SGW.Config.WinnerDisplayTime = 10

-- Délai avant fermeture automatique du popup d'invitation (secondes).
SGW.Config.PopupTimeout = 20

-- Touche pour participer depuis le popup (enum KEY_*). Pas de curseur souris en
-- jeu en DarkRP, donc la participation se fait au clavier (comme calltoaction).
-- Le nom est affiché automatiquement via input.GetKeyName. Change-la si elle
-- entre en conflit avec un bind de ton serveur (ex: KEY_E pour rester sur "+use").
SGW.Config.JoinKey = KEY_F2]=])
A("addons/opti_sunset_giveaway/lua/","sunset_giveaway/shared/sh_functions.lua",[=[
-- Check if the player is already in the table
function SGW:CheckPlayerInTable(tTable, pPlayer)

    if not istable(tTable) then return end
    if not IsValid(pPlayer) then return end

    for i, p in ipairs(tTable) do
        
        if not IsValid(p) then
            return table.remove(tTable, i)
        end

        if p == pPlayer then
            return true
        end

    end

    return false

end

local PLAYER = FindMetaTable("Player")

function PLAYER:GetGiveStatus()
    return self:GetLocalNWVar("SGW:StatusGiveaway", false)
end]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_design.lua",[=[
-- =====================================================================
--  Thème + panneau d'infos du HUD (refonte style global "f4menu")
--  Palette navy + dégradé orange→corail, 100 % Lua (pas de DHTML).
--  Chargé en premier dans client/ (ordre alphabétique) -> SHUD.Theme et
--  SHUD:DrawInfosHUD sont dispo pour cl_hooks (HUDPaint).
-- =====================================================================

SHUD = SHUD or {}
SHUD.Theme = SHUD.Theme or {}

local T = SHUD.Theme

-- ---------------------------------------------------------------------------
-- Palette (tokens repris du f4menu / giveaway)
-- ---------------------------------------------------------------------------
T.Bg       = Color(20, 24, 48)            -- fond carte (navy)
T.BarBg    = Color(14, 16, 26, 235)       -- fond de la barre supérieure (quasi noir, translucide)
T.Header   = Color(28, 33, 64)            -- bandeau du logo (navy un peu plus clair)
T.Row      = Color(255, 255, 255, 14)     -- fond des lignes d'info
T.Stroke   = Color(255, 255, 255, 22)     -- liseré subtil
T.Track    = Color(255, 255, 255, 20)     -- fond de chip neutre

T.AccLeft  = Color(255, 177, 85)          -- orange (bord gauche du dégradé)
T.AccMid   = Color(255, 122, 72)          -- corail (couleur de base)
T.AccRight = Color(255, 77, 109)          -- rose   (bord droit du dégradé)

T.Txt      = Color(238, 240, 255)         -- texte principal
T.Muted    = Color(154, 160, 195)         -- libellés discrets
T.Green    = Color(46, 230, 168)          -- argent (positif)

-- Matériaux de dégradé natifs GMod (tintés par surface.SetDrawColor)
-- Sens vérifié dans les VTF du jeu : gradient-l est opaque à GAUCHE.
T.GradL = Material("vgui/gradient-l")     -- opaque à gauche → transparent à droite
T.GradR = Material("vgui/gradient-r")     -- opaque à droite → transparent à gauche

-- ---------------------------------------------------------------------------
-- Dégradé horizontal arrondi (clippé via le stencil de la lib).
-- corners = {tl, tr, bl, br}. Base cMid, tinte cLeft/cRight aux bords.
-- ---------------------------------------------------------------------------
function T.Gradient(iRad, x, y, w, h, cMid, cLeft, cRight, corners)

    if w <= 0 or h <= 0 then return end
    corners = corners or { true, true, true, true }
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)

    -- Kit SunsetUI : même dégradé, coins vraiment arrondis (masque polygone)
    if SunsetUI and SunsetUI.Gradient then
        SunsetUI.Gradient(iRad, x, y, w, h, cMid, cLeft, cRight, corners)
        return
    end

    Sunset:DrawStencilMask(function()
        draw.RoundedBoxEx(iRad, x, y, w, h, color_white, corners[1], corners[2], corners[3], corners[4])
    end, function()

        surface.SetDrawColor(cMid)
        surface.DrawRect(x, y, w, h)

        if cLeft then
            surface.SetMaterial(T.GradL)
            surface.SetDrawColor(cLeft)
            surface.DrawTexturedRect(x, y, w, h)
        end

        if cRight then
            surface.SetMaterial(T.GradR)
            surface.SetDrawColor(cRight)
            surface.DrawTexturedRect(x, y, w, h)
        end

    end)

end

-- Dégradé accent (orange → corail → rose)
function T.Accent(iRad, x, y, w, h, corners)
    T.Gradient(iRad, x, y, w, h, T.AccMid, T.AccLeft, T.AccRight, corners)
end

-- Ombre douce bon marché (espace écran uniquement -> HUDPaint, pas un Paint de panel)
function T.Shadow(iRad, x, y, w, h)
    for i = 1, 4 do
        local e = i * Sunset:RX(3)
        draw.RoundedBox(iRad + i, x - e, y - e + Sunset:RY(2), w + e * 2, h + e * 2, Color(0, 0, 0, 16))
    end
end

-- Carte de base : ombre + liseré + fond navy arrondi.
function T.Card(iRad, x, y, w, h, bShadow)
    if bShadow then T.Shadow(iRad, x, y, w, h) end
    draw.RoundedBox(iRad, x - 1, y - 1, w + 2, h + 2, T.Stroke)
    draw.RoundedBox(iRad, x, y, w, h, T.Bg)
end

-- Tronque proprement un texte trop long (par nombre de caractères).
local function trunc(s, iMax)
    s = tostring(s or "")
    if #s > iMax then return s:sub(1, iMax) .. "..." end
    return s
end

-- ---------------------------------------------------------------------------
-- Petites icônes vectorielles (disques + boîtes + losange), centrées sur
-- (ix, iy), hauteur s, couleur c. Pas de dépendance à une police d'icônes.
-- ---------------------------------------------------------------------------
local function icoUser(ix, iy, s, c)
    Sunset:DrawDisc(ix, iy - s * 0.18, s * 0.23, nil, c)
    draw.RoundedBoxEx(s * 0.2, ix - s * 0.34, iy + s * 0.04, s * 0.68, s * 0.36, c, true, true, false, false)
end

local function icoJob(ix, iy, s, c)
    local bw, bh = s * 0.80, s * 0.52
    draw.RoundedBox(s * 0.10, ix - bw / 2, iy - bh * 0.18, bw, bh, c)
    local hw, hh = s * 0.32, s * 0.16
    draw.RoundedBoxEx(s * 0.06, ix - hw / 2, iy - bh * 0.18 - hh * 0.7, hw, hh, c, true, true, false, false)
end

local function icoGrade(ix, iy, s, c)
    local r = s * 0.44
    draw.NoTexture()
    surface.SetDrawColor(c)
    surface.DrawPoly({
        { x = ix,     y = iy - r },
        { x = ix + r, y = iy     },
        { x = ix,     y = iy + r },
        { x = ix - r, y = iy     },
    })
end

local function icoMoney(ix, iy, s, c)
    Sunset:DrawDisc(ix, iy, s * 0.44, nil, c)
end

local ICONS = { user = icoUser, job = icoJob, grade = icoGrade, money = icoMoney }

-- ---------------------------------------------------------------------------
-- Annonces : état + réseau. Le fond de la barre s'agrandit vers le bas pour
-- révéler ce texte (animation lerpée, cf. DrawInfosHUD). Voir server/sv_announce.lua.
-- ---------------------------------------------------------------------------
SHUD.Announce  = SHUD.Announce or nil           -- { kind = "...", text = "...", endT = CurTime()+durée }
SHUD.fAnnOpen  = SHUD.fAnnOpen or 0             -- état d'ouverture animé (0 = fermé, 1 = ouvert)

net.Receive("SHUD:Announce", function()
    local sKind = net.ReadString()
    local sText = net.ReadString()
    local fDur  = net.ReadFloat()

    if sKind == "off" then
        -- Fermeture en douceur : on laisse l'animation se replier.
        if SHUD.Announce then SHUD.Announce.endT = 0 end
        return
    end

    SHUD.Announce = {
        kind = (sKind ~= "" and sKind) or "text",
        text = sText,
        endT = CurTime() + (fDur > 0 and fDur or 10),
    }
end)

-- Découpe un texte en lignes tenant dans iMaxW (gère aussi les \n explicites).
local function wrapText(sText, sFont, iMaxW)
    surface.SetFont(sFont)
    local tLines = {}
    for _, sPara in ipairs(string.Explode("\n", tostring(sText or ""))) do
        local sCur = ""
        for _, sWord in ipairs(string.Explode(" ", sPara)) do
            local sTry = (sCur == "") and sWord or (sCur .. " " .. sWord)
            if surface.GetTextSize(sTry) > iMaxW and sCur ~= "" then
                tLines[#tLines + 1] = sCur
                sCur = sWord
            else
                sCur = sTry
            end
        end
        tLines[#tLines + 1] = sCur
    end
    return tLines
end

-- ---------------------------------------------------------------------------
-- Types d'annonce. Chaque type expose :
--   measure(ann, ctx) -> hauteur_totale, data   (ctx = { w, padIn, fScale })
--   draw(ann, x, yTop, ctx, data)               (dessine le contenu, révélé par clip)
-- Le contenu est codé en Lua (les accents s'affichent bien, contrairement au
-- texte tapé dans la console du panel).
-- ---------------------------------------------------------------------------
local AnnKinds = {}

-- Annonce texte simple (wrap auto) : SHUD_BroadcastAnnounce("text", "...").
AnnKinds.text = {
    measure = function(ann, ctx)
        local fAnn   = Sunset:CreateFont("Medium", math.Round(16 * ctx.fScale))
        local padV   = Sunset:RY(10 * ctx.fScale)
        local gap    = Sunset:RY(2 * ctx.fScale)
        local tLines = wrapText(ann.text or "", fAnn, ctx.w - ctx.padIn * 2)
        surface.SetFont(fAnn)
        local _, lh = surface.GetTextSize("Ag")
        local fullH = padV * 2 + #tLines * lh + math.max(0, #tLines - 1) * gap
        return fullH, { font = fAnn, padV = padV, gap = gap, lines = tLines, lh = lh }
    end,
    draw = function(ann, x, yTop, ctx, d)
        local ty = yTop + d.padV
        for _, sLine in ipairs(d.lines) do
            draw.SimpleText(sLine, d.font, x + ctx.w / 2, ty, T.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            ty = ty + d.lh + d.gap
        end
    end,
}

-- Annonce "boutique" (call to action) : texte seul, centré et compact.
--   Ligne 1 : titre
--   Ligne 2 : lien (accent) + "ou appuie sur" + touche F1 (keycap clair, bien visible)
-- Contenu configurable via SHUD.Config.BoutiqueAnnounce.
AnnKinds.boutique = {
    measure = function(ann, ctx)
        local cfg = SHUD.Config.BoutiqueAnnounce or {}
        local s   = ctx.fScale

        local fTitle = Sunset:CreateFont("Bold", math.Round(18 * s))
        local fUrl   = Sunset:CreateFont("Bold", math.Round(14 * s))

        surface.SetFont(fTitle); local _, hT = surface.GetTextSize("Ag")
        surface.SetFont(fUrl);   local _, hU = surface.GetTextSize("Ag")

        local padV  = Sunset:RY(9 * s)
        local gap1  = Sunset:RY(4 * s)
        local keyPV = Sunset:RY(3 * s)          -- padding vertical du keycap
        local keyH  = hU + keyPV * 2
        local lineH = math.max(hU, keyH)        -- hauteur de la ligne lien/touche
        local contentH = hT + gap1 + lineH

        return padV * 2 + contentH, {
            fTitle = fTitle, fUrl = fUrl,
            hT = hT, hU = hU, lineH = lineH, keyH = keyH,
            padV = padV, gap1 = gap1,
            keyRad = Sunset:RY(4 * s), keyPadX = Sunset:RX(8 * s),
            -- Compense l'espace de jambage (le texte sans jambage flotte vers le haut)
            keyTextNudge = hU * 0.08,
        }
    end,
    draw = function(ann, x, yTop, ctx, d)
        local cfg = SHUD.Config.BoutiqueAnnounce or {}
        local cx  = x + ctx.w / 2
        local y   = yTop + d.padV

        -- Titre (centré)
        draw.SimpleText(cfg.title or "DÉCOUVRE NOTRE BOUTIQUE", d.fTitle, cx, y, T.Txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- Ligne lien + "ou appuie sur" + keycap F1, centrée sur cx
        local sUrl  = cfg.url or "sunsetgames.fr/boutique-easyrp"
        local sConn = "  ou appuie sur  "
        local sKey  = cfg.key or "F1"

        surface.SetFont(d.fUrl)
        local wUrl  = surface.GetTextSize(sUrl)
        local wConn = surface.GetTextSize(sConn)
        local wKey  = surface.GetTextSize(sKey) + d.keyPadX * 2
        local lineW = wUrl + wConn + wKey

        local lx   = cx - lineW / 2
        local midY = y + d.hT + d.gap1 + d.lineH / 2

        -- Lien (accent) + connecteur (discret)
        draw.SimpleText(sUrl,  d.fUrl, lx,         midY, T.AccLeft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sConn, d.fUrl, lx + wUrl,  midY, T.Muted,   TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- Keycap F1 : fond clair + texte navy -> contraste fort, bien lisible.
        -- Texte décalé de keyTextNudge vers le bas pour le centrer visuellement.
        local keyX = lx + wUrl + wConn
        local keyY = midY - d.keyH / 2
        draw.RoundedBox(d.keyRad, keyX, keyY, wKey, d.keyH, T.Txt)
        draw.SimpleText(sKey, d.fUrl, keyX + wKey / 2, midY + d.keyTextNudge, T.Bg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end,
}

-- ---------------------------------------------------------------------------
-- Barre d'infos supérieure centrée (style "pill") : population, nom RP, métier,
-- grade, argent — segments icône+texte séparés par des traits. + logo dans le
-- coin haut-droite. 100 % Lua.
-- ---------------------------------------------------------------------------
local tAnnCtx = {}

-- SUNSET PERF 29/10/2026 : SHUD:HUDPaint = 0,265 ms par image a la capture du 28/10. Mise en page de la
-- barre (6 RX/RY + 1 CreateFont par image) gardee tant que resolution et reglages ne changent pas ;
-- cle des segments comparee valeur par valeur (avant : chaine de ~60 caracteres concatenee puis
-- hachee a chaque image) ; mesure de l'annonce refaite seulement quand elle ou la barre changent.
local tBarLayout = {}
local tAnnMeasure = {}

function SHUD:DrawInfosHUD(ply)

    if not IsValid(ply) then return end

    local sw = Sunset.ScrW

    -- =========================== Barre supérieure ===========================
    -- Échelle globale de la barre (hauteur, texte, icônes, marges). La largeur
    -- totale et le centrage sont recalculés plus bas -> tout grossit ensemble.
    local fScale  = SHUD.Config.InfosHUDScale or 1
    local tLay    = tBarLayout
    if tLay.sw ~= sw or tLay.sh ~= Sunset.ScrH or tLay.fScale ~= fScale or tLay.iPosY ~= SHUD.Config.InfosHUDPosY then
        tLay.sw, tLay.sh, tLay.fScale, tLay.iPosY = sw, Sunset.ScrH, fScale, SHUD.Config.InfosHUDPosY
        tLay.barY    = Sunset:RY(SHUD.Config.InfosHUDPosY)
        tLay.barH    = Sunset:RY(34 * fScale)
        tLay.padIn   = Sunset:RX(15 * fScale)
        tLay.iconS   = Sunset:RY(15 * fScale)
        tLay.iconGap = Sunset:RX(7 * fScale)
        tLay.fSeg    = Sunset:CreateFont("Bold", math.Round(15 * fScale))
    end
    local barY    = tLay.barY
    local barH    = tLay.barH
    local rad     = barH / 2
    local padIn   = tLay.padIn                    -- marge gauche/droite dans un segment
    local iconS   = tLay.iconS
    local iconGap = tLay.iconGap
    local fSeg    = tLay.fSeg

    local sGroup  = ply:GetUserGroup()
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026) : la puce montre le grade du staff, sinon le VIP
    local sVIP = SunsetVIP and SunsetVIP.Grade(ply)
    if sVIP and not SHUD.Config.RanksAdmin[sGroup] then sGroup = sVIP end

    -- [OPTIM] Les 5 segments (textes tronques, argent formate, largeurs
    -- mesurees via GetTextSize) etaient reconstruits A CHAQUE frame alors que
    -- leurs valeurs ne changent que rarement. Cache invalide seulement quand
    -- une des sources change (compteur joueurs, pseudo, metier, argent, grade).
    local iMoney = ply:getDarkRPVar("money", 0)
    local sJob   = ply:getDarkRPVar("job") or "Sans métier"
    local iCount = player.GetCount()
    local sNick  = ply:Nick()
    local tKey   = SHUD._segK

    if not tKey or tKey.iCount ~= iCount or tKey.sNick ~= sNick or tKey.sJob ~= sJob
        or tKey.iMoney ~= iMoney or tKey.sGroup ~= sGroup or tKey.fScale ~= fScale then
        SHUD._segK = { iCount = iCount, sNick = sNick, sJob = sJob, iMoney = iMoney, sGroup = sGroup, fScale = fScale }

        local bAccent = SHUD.Config.RanksAdmin[sGroup] or SHUD.Config.RanksVIPs[sGroup]
        local sGrade  = SHUD.Config.GradeLabels[sGroup] or SHUD.Config.GradeDefaultLabel

        -- ico = nil -> segment sans icône (juste le texte). Grade et Argent n'en ont pas.
        local segs = {
            { ico = "user", text = tostring(iCount),                 col = T.Txt },
            { ico = "user", text = trunc(sNick, 18),                 col = T.Txt },
            { ico = "job",  text = trunc(sJob, 22),                  col = T.Txt },
            {               text = sGrade,                           col = bAccent and T.AccLeft or T.Txt },
            {               text = Sunset:FormatMoney(iMoney),       col = T.Green },
        }

        -- Largeur de chaque segment (icône optionnelle + texte) puis largeur totale
        surface.SetFont(fSeg)
        local total = 0
        for _, seg in ipairs(segs) do
            seg.tw   = surface.GetTextSize(seg.text)
            seg.hasI = (seg.ico and ICONS[seg.ico]) and true or false
            seg.w    = padIn + (seg.hasI and (iconS + iconGap) or 0) + seg.tw + padIn
            total    = total + seg.w
        end

        SHUD._segCache, SHUD._segTotal = segs, total
    end

    local segs, total = SHUD._segCache, SHUD._segTotal
    local bx = math.floor((sw - total) / 2)

    -- ============== Annonce : le fond glisse / s'agrandit vers le bas ==============
    -- La rangée d'infos ne bouge pas. Seul le fond grandit pour révéler le contenu.
    -- SHUD.fAnnOpen anime l'ouverture (1) et la fermeture (0) en douceur.
    local annH, annDef, annData = 0
    local annTop  = barY + barH
    -- SUNSET PERF 28/10/2026 : table reutilisee (une table neuve a chaque image avant)
    local annCtx  = tAnnCtx
    annCtx.w, annCtx.padIn, annCtx.fScale = total, padIn, fScale

    local bAnnActive = SHUD.Announce and CurTime() < (SHUD.Announce.endT or 0)
    -- Vitesse d'ouverture/fermeture du fond (plus petit = plus doux/lent).
    SHUD.fAnnOpen = Lerp(FrameTime() * 4, SHUD.fAnnOpen or 0, bAnnActive and 1 or 0)

    if SHUD.fAnnOpen > 0.005 and SHUD.Announce then
        annDef = AnnKinds[SHUD.Announce.kind or "text"] or AnnKinds.text
        local fullH
        local tM = tAnnMeasure
        if tM.ann ~= SHUD.Announce or tM.def ~= annDef or tM.text ~= SHUD.Announce.text or tM.w ~= total
            or tM.padIn ~= padIn or tM.fScale ~= fScale or tM.sw ~= sw or tM.sh ~= Sunset.ScrH then
            tM.fullH, tM.data = annDef.measure(SHUD.Announce, annCtx)
            tM.ann, tM.def, tM.text, tM.w, tM.padIn, tM.fScale, tM.sw, tM.sh = SHUD.Announce, annDef, SHUD.Announce.text, total, padIn, fScale, sw, Sunset.ScrH
        end
        fullH, annData = tM.fullH, tM.data
        annH = fullH * SHUD.fAnnOpen
    elseif not bAnnActive then
        SHUD.Announce = nil -- fermée + repliée : on nettoie
    end

    local boxH = barH + annH
    -- Bas de la barre, annonce comprise : le texte du staffmod se place dessous
    SHUD.iInfosBottom, SHUD.fInfosBottomT = barY + boxH, RealTime()

    -- Fond pill translucide + fin liseré (hauteur = barre + zone d'annonce animée)
    draw.RoundedBox(rad, bx - 1, barY - 1, total + 2, boxH + 2, T.Stroke)
    draw.RoundedBox(rad, bx, barY, total, boxH, T.BarBg)

    -- Segments + séparateurs verticaux
    local segX = bx
    for i, seg in ipairs(segs) do
        local iy = barY + barH / 2
        local textX = segX + padIn

        if seg.hasI then
            ICONS[seg.ico](segX + padIn + iconS / 2, iy, iconS, seg.col)
            textX = textX + iconS + iconGap
        end

        draw.SimpleText(seg.text, fSeg, textX, iy, seg.col, 0, 1)

        if i < #segs then
            surface.SetDrawColor(T.Stroke)
            surface.DrawRect(segX + seg.w, barY + barH * 0.25, 1, barH * 0.5)
        end

        segX = segX + seg.w
    end

    -- ===================== Contenu de l'annonce (révélé par clip) =====================
    -- Clip = scissor sur la zone animée -> le contenu est dévoilé au fil de l'ouverture.
    if annH > 1 and annDef then
        render.SetScissorRect(bx, math.floor(annTop), bx + total, math.floor(annTop + annH), true)

            -- Liseré accent qui sépare la rangée d'infos de l'annonce
            surface.SetDrawColor(T.AccMid)
            surface.DrawRect(bx + padIn, annTop, total - padIn * 2, math.max(1, Sunset:RY(2 * fScale)))

            annDef.draw(SHUD.Announce, bx, annTop, annCtx, annData)

        render.SetScissorRect(0, 0, 0, 0, false)
    end

    -- Logo coin haut-droite
    SHUD:DrawLogoHUD()

end

-- ---------------------------------------------------------------------------
-- Logo du serveur, coin haut-droite. Renvoie le bas du logo à l'écran (nil tant
-- que l'image n'est pas arrivée). Séparé de la barre d'infos le 12/12/2026 :
-- les styles du HUD sans barre en haut le dessinent aussi.
-- ---------------------------------------------------------------------------
function SHUD:DrawLogoHUD()

    local sw = Sunset.ScrW
    local mLogo = SHUD:GetMaterial(SHUD.Config.LogoImgur)
    if mLogo then
        local iw, ih = mLogo:Width(), mLogo:Height()
        local ratio  = (iw > 0 and ih > 0) and (iw / ih) or 3

        -- Le PNG du logo a du vide transparent en haut/bas. On recadre en UV
        -- (LogoCropTop / LogoCropBottom) pour coller le logo en haut sans le
        -- déformer : largeur inchangée, on ne dessine que la bande utile.
        local cropT = SHUD.Config.LogoCropTop or 0
        local cropB = SHUD.Config.LogoCropBottom or 0
        local vis   = 1 - cropT - cropB
        if vis <= 0.05 then cropT, cropB, vis = 0, 0, 1 end

        local lh = Sunset:RY(SHUD.Config.LogoHeight or 50)   -- hauteur de la boîte logo
        local lw = lh * ratio                                -- largeur (pas de crop horizontal)
        local dh = lh * vis                                  -- hauteur réellement dessinée
        local margin = Sunset:RX(26)
        local topY   = Sunset:RY(SHUD.Config.LogoTopY or 6)

        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mLogo)
        surface.DrawTexturedRectUV(sw - margin - lw, topY, lw, dh, 0, cropT, 1, 1 - cropB)
        return topY + dh
    end

end

-- ---------------------------------------------------------------------------
-- Avis de recherche (style GTA) : etoiles + motif + compte a rebours.
-- Affiche au joueur recherche, juste sous la barre d'infos.
-- Les etoiles se vident avec le temps restant : 5 au debut, 1 a la fin.
-- ---------------------------------------------------------------------------

T.Wanted     = Color(255, 196, 61)        -- or des etoiles
T.WantedDim  = Color(255, 255, 255, 38)   -- etoile eteinte
T.WantedRed  = Color(255, 77, 92)         -- accent du bandeau
T.WantedEdge = Color(10, 12, 20, 230)     -- contour des etoiles

local STARS = 5

-- Etoile a 5 branches.
-- Piege : une etoile est une figure CONCAVE, et surface.DrawPoly la dessine en eventail
-- de triangles depuis son PREMIER point -> les branches se recouvrent et la forme est
-- deformee. On met donc le centre en premier : chaque triangle (centre, pointe, creux)
-- reste alors a l'interieur de l'etoile, et le dernier point ferme la boucle.
-- Les positions ne bougent pas d'une frame a l'autre : les polygones sont gardes en cache.
local tStarCache = {}

local function starPoly(cx, cy, iRadius)
    local sKey = ("%i:%i:%i"):format(math.Round(cx), math.Round(cy), math.Round(iRadius))
    local tPoly = tStarCache[sKey]

    if not tPoly then
        tPoly = { { x = cx, y = cy } }

        for i = 0, 10 do
            local fAngle = math.rad(-90 + i * 36)
            local fR = (i % 2 == 0) and iRadius or iRadius * .4 -- creux entre les branches

            tPoly[#tPoly + 1] = { x = cx + math.cos(fAngle) * fR, y = cy + math.sin(fAngle) * fR }
        end

        tStarCache[sKey] = tPoly
    end

    return tPoly
end

-- SUNSET PERF 28/10/2026 : = ColorAlpha(c, a) dans une couleur reutilisee (memes valeurs, Color()
-- plafonne a 255) : jusqu'a 15 Color neuves par joueur recherche et par image avant.
local colContour, colEtoile, colVoile = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function alpha(col, c, a)
    col.r, col.g, col.b, col.a = math.min(tonumber(c.r), 255), math.min(tonumber(c.g), 255), math.min(tonumber(c.b), 255), math.min(tonumber(a), 255)
    return col
end

local function drawStar(cx, cy, iRadius, cColor, iAlpha)
    draw.NoTexture()

    -- Contour sombre : detache l'etoile du fond et durcit les pointes
    surface.SetDrawColor(alpha(colContour, T.WantedEdge, T.WantedEdge.a * ((iAlpha or 255) / 255)))
    surface.DrawPoly(starPoly(cx, cy, iRadius * 1.18))

    surface.SetDrawColor(cColor)
    surface.DrawPoly(starPoly(cx, cy, iRadius))
end

-- Largeurs de texte : elles ne changent que si le motif change
local tWantedCache = {}

local function wantedLayout(sReason, sFontTitle, sFontReason)
    if tWantedCache.reason == sReason and tWantedCache.w then return tWantedCache end

    surface.SetFont(sFontTitle)
    local iTitleW = surface.GetTextSize(SHUD.Config.WantedHUDTitle)

    surface.SetFont(sFontReason)
    local iReasonW = surface.GetTextSize(sReason)

    tWantedCache = { reason = sReason, titleW = iTitleW, reasonW = iReasonW, w = math.max(iTitleW, iReasonW) }

    return tWantedCache
end

-- Niveau de recherche d'un joueur, partage par le bandeau et l'affichage 3D2D :
-- nombre d'etoiles allumees (0 = pas recherche) et temps restant (nil = sans limite).
function SHUD:GetWantedStars(ply)

    if not IsValid(ply) or not ply:getDarkRPVar("wanted") then return 0 end

    local fEnd = ply:GetNWFloat("SHUD_WantedEnd", 0)
    local fLeft = fEnd > 0 and math.max(fEnd - CurTime(), 0) or nil

    -- Les etoiles se vident avec le temps restant, et il en reste toujours une
    local fFrac = 1
    if fLeft and SHUD.Config.WantedHUDDuration > 0 then
        fFrac = math.Clamp(fLeft / SHUD.Config.WantedHUDDuration, 0, 1)
    end

    return math.max(fFrac * STARS, 1), fLeft
end

-- Rangee d'etoiles centree sur (cx, cy). fStars peut etre fractionnaire : la derniere
-- etoile clignote pendant qu'elle s'eteint.
function SHUD:DrawWantedStars(cx, cy, iRadius, iGap, fStars, iAlpha)

    iAlpha = iAlpha or 255
    if iAlpha <= 0 then return end

    local fPulse = .5 + math.abs(math.sin(CurTime() * 1.6)) * .5
    local iTotalW = STARS * (iRadius * 2) + (STARS - 1) * iGap
    local x = cx - iTotalW / 2 + iRadius

    for i = 1, STARS do
        local cColor

        if i <= math.floor(fStars) then
            cColor = alpha(colEtoile, T.Wanted, iAlpha)
        elseif i == math.ceil(fStars) then
            cColor = alpha(colEtoile, T.Wanted, iAlpha * fPulse)
        else
            cColor = alpha(colEtoile, T.WantedDim, T.WantedDim.a * (iAlpha / 255))
        end

        drawStar(x, cy, iRadius, cColor, iAlpha)
        x = x + iRadius * 2 + iGap
    end

end

local WANTED_H = 52 -- hauteur du bandeau (base 1080p, avant WantedHUDScale)

-- Bas du bandeau a l'ecran, en pixels (0 s'il n'est pas affiche). Le telephone
-- (sunseteasy_iphone) s'en sert pour poser ses notifications en dessous : elles
-- tombaient au meme endroit et le bandeau les cachait.
function SHUD:GetWantedHUDBottom(ply)

    if not SHUD.Config.EnableWantedHUD or SHUD:GetWantedStars(ply) <= 0 then return 0 end

    local fScale = SHUD.Config.WantedHUDScale or 1
    return Sunset:RY(SHUD.Config.WantedHUDPosY) + Sunset:RY(WANTED_H * fScale)

end

-- SUNSET PERF 29/10/2026 : polices et mise en page du bandeau (3 CreateFont + 10 RX/RY par image pour
-- un joueur recherche) gardees tant que resolution et reglages ne changent pas.
local tWantedLay = {}

function SHUD:DrawWantedHUD(ply)

    local fStars, fLeft = SHUD:GetWantedStars(ply)
    if fStars <= 0 then return end

    local fScale = SHUD.Config.WantedHUDScale or 1

    local W = tWantedLay
    if W.sw ~= Sunset.ScrW or W.sh ~= Sunset.ScrH or W.fScale ~= fScale or W.iPosY ~= SHUD.Config.WantedHUDPosY then
        W.sw, W.sh, W.fScale, W.iPosY = Sunset.ScrW, Sunset.ScrH, fScale, SHUD.Config.WantedHUDPosY

        W.sFontTitle  = Sunset:CreateFont("Bold", math.Round(17 * fScale))
        W.sFontReason = Sunset:CreateFont("Medium", math.Round(14 * fScale))
        W.sFontTime   = Sunset:CreateFont("Bold", math.Round(22 * fScale))

        W.iStarR   = Sunset:RY(9 * fScale)
        W.iStarGap = Sunset:RX(5 * fScale)
        W.iStarsW  = STARS * (W.iStarR * 2) + (STARS - 1) * W.iStarGap

        W.iPad = Sunset:RX(16 * fScale)
        W.iGap = Sunset:RX(14 * fScale)
        W.iH   = Sunset:RY(WANTED_H * fScale)
        W.iRad = Sunset:RX(8)
        W.y    = Sunset:RY(SHUD.Config.WantedHUDPosY)
        W.iTitleY  = Sunset:RY(12 * fScale)
        W.iReasonY = Sunset:RY(31 * fScale)
    end

    local sFontTitle, sFontReason, sFontTime = W.sFontTitle, W.sFontReason, W.sFontTime

    local sTime = fLeft and ("%i:%02i"):format(math.floor(fLeft / 60), math.floor(fLeft % 60)) or "--:--"
    local sReason = ply:getDarkRPVar("wantedReason") or SHUD.Config.WantedHUDNoReason

    -- ============================== Mise en page ==============================
    local iStarR   = W.iStarR
    local iStarGap = W.iStarGap
    local iStarsW  = W.iStarsW

    local tText = wantedLayout(sReason, sFontTitle, sFontReason)

    surface.SetFont(sFontTime)
    local iTimeW = surface.GetTextSize(sTime)

    local iPad = W.iPad
    local iGap = W.iGap
    local iH   = W.iH
    local iRad = W.iRad

    local iW = iPad + iStarsW + iGap + tText.w + iGap + iTimeW + iPad
    local x  = (Sunset.ScrW - iW) / 2
    local y  = W.y

    -- ================================= Fond ==================================
    draw.RoundedBox(iRad, x, y, iW, iH, T.BarBg)

    -- Voile rouge uniforme qui pulse doucement
    local fPulse = .5 + math.abs(math.sin(CurTime() * 1.6)) * .5
    draw.RoundedBox(iRad, x, y, iW, iH, alpha(colVoile, T.WantedRed, 26 * fPulse))

    -- ================================ Etoiles ================================
    SHUD:DrawWantedStars(x + iPad + iStarsW / 2, y + iH / 2, iStarR, iStarGap, fStars)

    -- ================================= Textes ================================
    local iTextX = x + iPad + iStarsW + iGap

    draw.SimpleText(SHUD.Config.WantedHUDTitle, sFontTitle, iTextX, y + W.iTitleY, T.Txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(sReason, sFontReason, iTextX, y + W.iReasonY, T.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    draw.SimpleText(sTime, sFontTime, x + iW - iPad, y + iH / 2, fLeft and T.Txt or T.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

end

-- =====================================================================
--  Styles du HUD (12/12/2026)
--
--  Le joueur choisit son HUD dans le F6 (Options > Affichage), convar
--  sunset_hud_style :
--    0 Épuré (par défaut)   1 Capsules   2 Anneaux   3 Tuiles   4 Dock
--    5 Ancien : le HUD d'avant, dessiné comme avant par cl_hooks.lua,
--      cl_munitions.lua et SHUD:DrawInfosHUD (rien n'y a changé).
--
--  Tout est en Lua, sans flou. Les icônes sont de petits PNG rangés en
--  texte dans cl_functions.lua (SHUD.StyleIcons) et écrits une fois dans
--  data/sunset_hud/ : aucun contenu à télécharger.
--
--  Les mesures sont celles des maquettes (écran 1920 x 1080), mises à
--  l'échelle par U(). Appelé par cl_hooks.lua (S.Dessiner) et par
--  cl_munitions.lua (S.Munitions).
-- =====================================================================
do

local S = SHUD.Style or {}
SHUD.Style = S

local EPURE, CAPSULES, ANNEAUX, TUILES, DOCK, ANCIEN = 0, 1, 2, 3, 4, 5
S.EPURE, S.CAPSULES, S.ANNEAUX, S.TUILES, S.DOCK, S.ANCIEN = EPURE, CAPSULES, ANNEAUX, TUILES, DOCK, ANCIEN

local cvStyle = CreateClientConVar("sunset_hud_style", "0", true, false,
    "Style du HUD Sunset : 0 epure, 1 capsules, 2 anneaux, 3 tuiles, 4 dock, 5 ancien HUD", 0, 5)

-- Polices de chaque style (HUD, munitions, alertes), voir Mise()
S.tPolices = {
    [EPURE]    = { "b20", "b18", "b54", "b13", "b15", "b58", "s24" },
    [CAPSULES] = { "b20", "b18", "b13", "b15", "b34", "s20" },
    [ANNEAUX]  = { "b12", "b24", "b20", "b18", "s15", "b13", "b15", "b58", "s24" },
    [TUILES]   = { "b15", "b17", "s13", "b10", "b18", "b14", "b13", "b34", "s20" },
    [DOCK]     = { "b16", "b17", "s13", "b19", "s12", "s14", "b13", "b15", "b18", "b34", "s20" },
}

function S.Get()
    local i = cvStyle:GetInt()
    return (i >= 0 and i <= 5) and i or EPURE
end

-- ---------------------------------------------------------------------------
-- Couleurs
-- ---------------------------------------------------------------------------
local C = {
    fond    = Color(14, 16, 26, 235),
    bord    = Color(255, 255, 255, 26),
    sep     = Color(255, 255, 255, 31),
    piste   = Color(255, 255, 255, 38),
    pisteC  = Color(255, 255, 255, 61),
    pisteN  = Color(0, 0, 0, 140),
    rond    = Color(14, 16, 26, 232),
    txt     = Color(255, 255, 255, 255),
    txt2    = Color(255, 255, 255, 217),
    discret = Color(255, 255, 255, 158),
    point   = Color(255, 255, 255, 140),
    ombre   = Color(0, 0, 0, 215),
    fantome = Color(255, 255, 255, 200),
    fantomeF = Color(255, 255, 255, 60),
    vie     = Color(61, 220, 132, 255),
    vieF    = Color(61, 220, 132, 82),
    arm     = Color(77, 181, 255, 255),
    armF    = Color(77, 181, 255, 82),
    arm2    = Color(180, 225, 255, 255),
    arm2F   = Color(180, 225, 255, 87),
    faim    = Color(255, 197, 61, 255),
    faimF   = Color(255, 197, 61, 82),
    sou     = Color(46, 230, 168, 255),
    orange  = Color(255, 177, 85, 255),
    rouge   = Color(255, 77, 92, 255),
    rougeF  = Color(255, 77, 92, 92),
    puceBg  = Color(30, 20, 8, 210),
    puceBd  = Color(255, 177, 85, 153),
    puceBgN = Color(14, 16, 26, 200),
    puceBdN = Color(255, 255, 255, 70),
    keyBg   = Color(20, 22, 28, 180),
    keyBord = Color(255, 255, 255, 60),
    keyOmbre = Color(0, 0, 0, 110),
    voileH  = Color(0, 0, 0, 107),
    voileB  = Color(0, 0, 0, 140),
}

-- ---------------------------------------------------------------------------
-- Mesures et polices (refaites au changement de résolution)
-- ---------------------------------------------------------------------------
local M = { sw = 0, sh = 0, k = 1 }
local F, FH = {}, {}
local POIDS = { b = "Bold", s = "SemiBold", m = "Medium" }

-- Une police GMod de taille n fait n pixels de haut, accents et jambages
-- compris : les lettres sont plus petites que le même n en CSS. On compense.
local FONT_K = 1.36

-- F.b20 = Montserrat Bold, 20 px de la maquette. Créée à la première demande.
setmetatable(F, { __index = function(t, sCle)
    local iNom = math.max(8, math.Round(tonumber(string.sub(sCle, 2)) * FONT_K * M.k * 1920 / M.sw))
    local f = Sunset:CreateFont(POIDS[string.sub(sCle, 1, 1)] or "Bold", iNom) or "DermaDefault"
    rawset(t, sCle, f)
    FH[f] = iNom * M.sw / 1920
    return f
end })

-- pixels de la maquette -> pixels de l'écran
local function U(n)
    return math.Round(n * M.k)
end

local tLargeurs, tChaines = {}, {}

local function Mise()
    M.sw, M.sh = ScrW(), ScrH()
    M.k = math.min(M.sw / 1920, M.sh / 1080)
    for k in pairs(F) do F[k] = nil end
    for k in pairs(tLargeurs) do tLargeurs[k] = nil end

    M.o1, M.o2 = math.max(1, U(1)), math.max(1, U(2))
    M.t2 = math.max(2, U(2))

    -- La touche M est dessinée comme celles du rappel F1 / F4 / F6 (cl_hooks.lua)
    M.keyH    = math.Round(Sunset:RY(28))
    M.keyPad  = Sunset:RX(8)
    M.keyRad  = math.max(3, math.Round(Sunset:RY(5)))
    M.keyBord = math.max(1, math.Round(Sunset:RY(1)))
    M.keyBas  = math.max(2, math.Round(Sunset:RY(3)))
    M.fKey    = Sunset:CreateFont("Bold", 13) or "DermaDefault"
    M.fLbl    = Sunset:CreateFont("Bold", 16) or "DermaDefault"
    local sKey = input.GetKeyName(SHUD.Config.MapOpenKey or KEY_M)
    M.sKey = (isstring(sKey) and sKey ~= "") and string.upper(sKey) or "M"

    -- Hauteur de la barre d'infos : le haut de l'écran reste aligné dessus
    local fScale = SHUD.Config.InfosHUDScale or 1
    M.barY = Sunset:RY(SHUD.Config.InfosHUDPosY or 14)
    M.barH = Sunset:RY(34 * fScale)

    -- SUNSET PERF 21/12/2026 : polices du style choisi créées toutes ensemble, ici. Avant, chacune
    -- l'était au premier affichage en cours de partie (munitions à la première arme sortie, « + 500 € »
    -- au premier gain, tickets, faim...) et vidait à chaque fois les lettres de toutes les autres.
    for _, sCle in ipairs(S.tPolices[S.Get()] or S.tPolices[EPURE]) do local _ = F[sCle] end
end

local function Pret()
    if M.sw ~= ScrW() or M.sh ~= ScrH() then Mise() end
end

hook.Add("OnScreenSizeChanged", "SHUD:Styles", function() M.sw = 0 end)

-- Largeur d'un texte, mesurée seulement quand il change
local function TW(sCase, s, f)
    local t = tLargeurs[sCase]
    if not t then t = {} tLargeurs[sCase] = t end
    if t.s ~= s or t.f ~= f then
        surface.SetFont(f)
        t.s, t.f, t.w = s, f, (surface.GetTextSize(s))
    end
    return t.w
end

-- Nombre -> texte, refait seulement quand le nombre change
local function Str(sCase, n)
    local t = tChaines[sCase]
    if not t then t = {} tChaines[sCase] = t end
    if t.n ~= n then t.n, t.s = n, tostring(n) end
    return t.s
end

-- 9073358 -> « 9 073 358 € »
local function Argent(n)
    local s = tostring(math.floor(math.abs(n) + 0.5))
    local sOut = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
    sOut = string.gsub(sOut, "^ ", "")
    return (n < 0 and "-" or "") .. sOut .. " €"
end

-- Coupe un texte trop long, sans casser un caractère accentué en deux
local function Coupe(s, iMax)
    s = tostring(s or "")
    if #s <= iMax then return s end
    return (string.gsub(string.sub(s, 1, iMax), "[\192-\255][\128-\191]*$", "")) .. "..."
end

local function Txt(s, f, x, y, c, ax, ay)
    draw.SimpleText(s, f, x, y, c, ax or 0, ay or 1)
end

-- Texte avec une ombre portée (pour ce qui n'a pas de fond)
local function TxtO(s, f, x, y, c, ax, ay)
    ax, ay = ax or 0, ay or 1
    draw.SimpleText(s, f, x + M.o1, y + M.o2, C.ombre, ax, ay)
    draw.SimpleText(s, f, x, y, c, ax, ay)
end

-- Fond sombre arrondi avec son liseré
local function Boite(r, x, y, w, h)
    draw.RoundedBox(r, x - 1, y - 1, w + 2, h + 2, C.bord)
    draw.RoundedBox(r, x, y, w, h, C.fond)
end

-- ---------------------------------------------------------------------------
-- Icônes : PNG blancs en texte (SHUD.StyleIcons), écrits dans data/sunset_hud
-- ---------------------------------------------------------------------------
local tIcones = {}

local function IcoMat(sNom)
    local m = tIcones[sNom]
    if m ~= nil then return m end

    local tData = SHUD.StyleIcons
    if not tData then return false end -- cl_functions.lua pas encore lu
    m = false

    local sData = tData[sNom]
    local sBin = sData and util.Base64Decode(sData)
    if sBin and #sBin > 8 then
        local sFichier = "sunset_hud/" .. sNom .. "_" .. (tData._version or 1) .. ".png"
        if not file.IsDir("sunset_hud", "DATA") then file.CreateDir("sunset_hud") end
        if file.Size(sFichier, "DATA") ~= #sBin then file.Write(sFichier, sBin) end
        local mat = Material("../data/" .. sFichier, "smooth mips")
        if mat and not mat:IsError() then m = mat end
    end

    tIcones[sNom] = m
    return m
end

-- Icône centrée sur (cx, cy)
local function Ico(sNom, cx, cy, iTaille, c)
    local m = IcoMat(sNom)
    if not m then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(c)
    surface.DrawTexturedRect(math.Round(cx - iTaille / 2), math.Round(cy - iTaille / 2), iTaille, iTaille)
end

local function IcoO(sNom, cx, cy, iTaille, c)
    Ico(sNom, cx + M.o1, cy + M.o2, iTaille, C.ombre)
    Ico(sNom, cx, cy, iTaille, c)
end

-- ---------------------------------------------------------------------------
-- Part de texture en camembert : part de midi, tourne dans le sens des
-- aiguilles, f = 0 à 1. Sert aux anneaux. Les sommets sont réutilisés.
-- ---------------------------------------------------------------------------
local tPoly4 = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 } }
local tPoly3 = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 0, v = 0 } }

local function Sommet(v, cx, cy, R, dx, dy, iQuart)
    for _ = 1, iQuart do dx, dy = -dy, dx end
    v.x, v.y = cx + dx * R, cy + dy * R
    v.u, v.v = 0.5 + dx * 0.5, 0.5 + dy * 0.5
end

local function Camembert(m, cx, cy, R, f, c)
    if not m or f <= 0.002 then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(c)

    if f >= 0.998 then
        surface.DrawTexturedRect(cx - R, cy - R, R * 2, R * 2)
        return
    end

    local iPleins = math.floor(f * 4)
    for q = 0, iPleins - 1 do
        Sommet(tPoly4[1], cx, cy, R, 0, 0, q)
        Sommet(tPoly4[2], cx, cy, R, 0, -1, q)
        Sommet(tPoly4[3], cx, cy, R, 1, -1, q)
        Sommet(tPoly4[4], cx, cy, R, 1, 0, q)
        surface.DrawPoly(tPoly4)
    end

    local t = f * 4 - iPleins
    if t <= 0.004 then return end
    local a = t * math.pi / 2
    if t <= 0.5 then
        Sommet(tPoly3[1], cx, cy, R, 0, 0, iPleins)
        Sommet(tPoly3[2], cx, cy, R, 0, -1, iPleins)
        Sommet(tPoly3[3], cx, cy, R, math.tan(a), -1, iPleins)
        surface.DrawPoly(tPoly3)
    else
        Sommet(tPoly4[1], cx, cy, R, 0, 0, iPleins)
        Sommet(tPoly4[2], cx, cy, R, 0, -1, iPleins)
        Sommet(tPoly4[3], cx, cy, R, 1, -1, iPleins)
        Sommet(tPoly4[4], cx, cy, R, 1, -1 / math.tan(a), iPleins)
        surface.DrawPoly(tPoly4)
    end
end

-- ---------------------------------------------------------------------------
-- Photo Steam découpée (rond ou carré arrondi), peinte à la main
-- ---------------------------------------------------------------------------
local tMasque, tMasqueCle = {}, {}

local function Photo(ply, x, y, iTaille, iRayon)
    local av = S.vPhoto
    if not IsValid(av) then
        av = vgui.Create("AvatarImage")
        av:SetPaintedManually(true)
        av:SetMouseInputEnabled(false)
        av:SetKeyboardInputEnabled(false)
        S.vPhoto = av
    end

    local iRes = iTaille > 64 and 184 or 64
    if av.pSunset ~= ply or av.iSunsetRes ~= iRes then
        av:SetPlayer(ply, iRes)
        av.pSunset, av.iSunsetRes = ply, iRes
    end
    if av.iSunsetX ~= x or av.iSunsetY ~= y or av.iSunsetS ~= iTaille then
        av:SetPos(x, y)
        av:SetSize(iTaille, iTaille)
        av.iSunsetX, av.iSunsetY, av.iSunsetS = x, y, iTaille
    end

    -- Masque : polygone arrondi, refait seulement s'il bouge
    local K = tMasqueCle
    if K.x ~= x or K.y ~= y or K.s ~= iTaille or K.r ~= iRayon then
        K.x, K.y, K.s, K.r = x, y, iTaille, iRayon
        local n = 0
        local r = math.min(iRayon, iTaille / 2)
        for iCoin = 0, 3 do
            local ox = (iCoin == 0 or iCoin == 3) and (x + r) or (x + iTaille - r)
            local oy = (iCoin <= 1) and (y + r) or (y + iTaille - r)
            for i = 0, 8 do
                local a = math.pi + (iCoin + i / 8) * math.pi / 2
                n = n + 1
                local v = tMasque[n]
                if not v then v = {} tMasque[n] = v end
                v.x, v.y = ox + math.cos(a) * r, oy + math.sin(a) * r
            end
        end
    end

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
    surface.DrawPoly(tMasque)
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    av:PaintManual()
    render.SetStencilEnable(false)
    render.ClearStencil()
end

-- ---------------------------------------------------------------------------
-- Ce que le HUD affiche. D = valeurs du moment, A = valeurs animées (gardées
-- dans SHUD : un lua refresh ne les remet pas à zéro), I = infos du joueur.
-- ---------------------------------------------------------------------------
local D = { hp = 100, ar = 0, fd = 100, iTickets = 0, sTickets = "" }
local I = {}
local A = SHUD._tStyleAnim
if not A then
    A = { hp = 1, ar = 0, bonus = 0, fd = 1, fantome = 1, fantomeT = 0, fantomeCible = 1 }
    SHUD._tStyleAnim = A
end

local function Lire(ply)

    local ft = FrameTime()
    local hp = math.max(math.floor(ply:Health()), 0)
    local ar = math.max(math.floor(ply:Armor()), 0)
    local fd = math.Clamp(math.floor(ply:getDarkRPVar("Energy") or 100), 0, 100)
    D.hp, D.ar, D.fd = hp, ar, fd
    D.sHp, D.sAr, D.sFd = Str("hp", hp), Str("ar", ar), Str("fd", fd)

    local fHp = math.Clamp(hp / 100, 0, 1)
    local f = math.min(ft * 6, 1)
    A.hp    = Lerp(f, A.hp, fHp)
    A.ar    = Lerp(f, A.ar, math.Clamp(ar / 100, 0, 1))
    A.bonus = Lerp(f, A.bonus, math.Clamp((ar - 100) / 100, 0, 1))
    A.fd    = Lerp(f, A.fd, fd / 100)

    -- Dégâts : l'ancienne vie reste visible une demi-seconde, puis se vide
    if fHp >= A.fantome then
        A.fantome, A.fantomeCible = fHp, fHp
    else
        if A.fantomeCible ~= fHp then A.fantomeCible, A.fantomeT = fHp, CurTime() + 0.5 end
        if CurTime() > A.fantomeT then A.fantome = math.max(fHp, A.fantome - ft * 0.9) end
    end

    -- Vie basse : rouge, et ça bat en dessous de 15
    D.bBas = hp <= 25
    D.cVie = D.bBas and C.rouge or C.vie
    D.cVieF = D.bBas and C.rougeF or C.vieF
    D.cFaim = fd < 25 and C.rouge or C.faim

    -- Tickets en attente (staff)
    local iTickets = 0
    if SAdmin and SAdmin.Config and SAdmin.Config.AdminRanks and SAdmin.Config.AdminRanks[ply:GetUserGroup()] and SAdmin.GetTicketsCount then
        iTickets = tonumber(SAdmin:GetTicketsCount()) or 0
    end
    if D.iTickets ~= iTickets then
        D.iTickets = iTickets
        D.sTickets = iTickets .. (iTickets > 1 and " tickets" or " ticket")
    end

    -- Infos du joueur : textes refaits seulement quand une source change
    local iMoney = ply:getDarkRPVar("money")
    local sJob   = ply:getDarkRPVar("job") or "Sans métier"
    local iCount = player.GetCount()
    local sNick  = ply:Nick()
    local sGroup = ply:GetUserGroup()
    -- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026) : la puce montre le grade du staff, sinon le VIP
    local sVIP = SunsetVIP and SunsetVIP.Grade(ply)
    if sVIP and not SHUD.Config.RanksAdmin[sGroup] then sGroup = sVIP end

    if I.iMoney ~= iMoney or I.sJobBrut ~= sJob or I.iCount ~= iCount or I.sNickBrut ~= sNick or I.sGroup ~= sGroup then
        I.iMoney, I.sJobBrut, I.iCount, I.sNickBrut, I.sGroup = iMoney, sJob, iCount, sNick, sGroup
        I.sNick   = Coupe(sNick, 18)
        I.sJob    = Coupe(sJob, 22)
        I.sCount  = tostring(iCount)
        I.sJoueurs = iCount .. (iCount > 1 and " joueurs" or " joueur")
        I.sMoney  = Argent(iMoney or 0)
        I.sGrade  = SHUD.Config.GradeLabels[sGroup] or SHUD.Config.GradeDefaultLabel or "Joueur"
        I.sGradeMaj = string.upper(I.sGrade)
        if SunsetUI and SunsetUI.Upper then I.sGradeMaj = SunsetUI.Upper(I.sGrade) end
        I.bAccent = (SHUD.Config.RanksAdmin[sGroup] or SHUD.Config.RanksVIPs[sGroup]) and true or false
    end

    -- « + 500 € » quand l'argent change (pas à la première lecture)
    if iMoney ~= nil then
        if A.money ~= nil and iMoney ~= A.money then
            local now = CurTime()
            A.dMontant = ((now - (A.dT or -10) < 2.5) and (A.dMontant or 0) or 0) + (iMoney - A.money)
            A.dT = now
            A.sDelta = (A.dMontant >= 0 and "+ " or "- ") .. Argent(math.abs(A.dMontant))
        end
        A.money = iMoney
    end

end

-- Le « + 500 € » : monte doucement et s'efface en 2,5 s
local function Delta(x, y, ax, f)
    if not A.dT or not A.sDelta then return end
    local p = (CurTime() - A.dT) / 2.5
    if p < 0 or p >= 1 or A.dMontant == 0 then return end
    local fAlpha = p < 0.12 and (p / 0.12) or math.Clamp((1 - p) / 0.35, 0, 1)
    surface.SetAlphaMultiplier(fAlpha)
    TxtO(A.sDelta, f or F.b18, x, y - U(10) * p, A.dMontant > 0 and C.sou or C.rouge, ax, 1)
    surface.SetAlphaMultiplier(1)
end

-- ---------------------------------------------------------------------------
-- Morceaux communs
-- ---------------------------------------------------------------------------

-- Petite barre arrondie : fond, fantôme des dégâts, valeur, surplus de Kevlar
local function Barre(x, y, w, h, f, c, cPiste, fBonus, fFantome)
    local r = math.floor(h / 2)
    draw.RoundedBox(r, x, y, w, h, cPiste)
    if fFantome and fFantome > f + 0.004 then
        draw.RoundedBox(r, x, y, math.max(h, math.Round(w * fFantome)), h, C.fantome)
    end
    local wf = math.Round(w * f)
    if wf >= h then
        draw.RoundedBox(r, x, y, wf, h, c)
    elseif wf > 0 then
        surface.SetDrawColor(c)
        surface.DrawRect(x, y, wf, h)
    end
    if fBonus and fBonus > 0.004 then
        draw.RoundedBox(r, x, y, math.max(h, math.Round(w * fBonus)), h, C.arm2)
    end
end

-- Touche du clavier. Renvoie sa largeur.
local function Touche(x, cy, sKey)
    local w = math.max(M.keyH, TW("touche", sKey, M.fKey) + M.keyPad * 2)
    local y = math.Round(cy - M.keyH / 2)
    draw.RoundedBox(M.keyRad, x, y + M.keyBord, w, M.keyH, C.keyOmbre)
    draw.RoundedBox(M.keyRad, x, y, w, M.keyH, C.keyBord)
    draw.RoundedBox(M.keyRad, x + M.keyBord, y + M.keyBord, w - M.keyBord * 2, M.keyH - M.keyBord - M.keyBas, C.keyBg)
    draw.SimpleText(sKey, M.fKey, x + w / 2, y + (M.keyH - M.keyBas + M.keyBord) / 2, C.txt, 1, 1)
    return w
end

-- Pastille rouge « 2 tickets » (staff, seulement s'il y en a). Renvoie sa largeur.
local function Pastille(x, cy)
    if D.iTickets <= 0 then return 0 end
    local f = F.b13
    local h, iPad, iPoint, iGap = U(28), U(11), U(7), U(7)
    local w = iPad * 2 + iPoint + iGap + TW("tickets", D.sTickets, f)
    draw.RoundedBox(math.floor(h / 2), x, math.Round(cy - h / 2), w, h, C.rouge)
    draw.RoundedBox(math.floor(iPoint / 2), x + iPad, math.Round(cy - iPoint / 2), iPoint, iPoint, C.txt)
    draw.SimpleText(D.sTickets, f, x + iPad + iPoint + iGap, cy, C.txt, 0, 1)
    return w
end

local function TexteFaim()
    if D.fd >= 25 then return end
    return D.fd <= 0 and "Vous mourez de faim" or "Vous avez faim"
end

-- À droite des jauges : touche M + « Carte », tickets, alerte faim
local function Cote(x, cy)
    x = x + Touche(x, cy, M.sKey) + U(10)
    TxtO("Carte", M.fLbl, x, cy, C.txt)
    x = x + TW("carte", "Carte", M.fLbl) + U(18)
    local wp = Pastille(x, cy)
    if wp > 0 then x = x + wp + U(16) end
    local sFaim = TexteFaim()
    if sFaim then TxtO(sFaim, F.b15, x, cy, C.rouge) end
end

-- Annonce du serveur, quand le style n'a pas la barre du haut : une carte
-- qui s'ouvre vers le bas, en haut au centre. Même contenu que dans la barre.
local function Annonce(yHaut)

    local fScale = SHUD.Config.InfosHUDScale or 1
    local w = Sunset:RX(430 * fScale)
    local iPad = Sunset:RX(15 * fScale)
    tAnnCtx.w, tAnnCtx.padIn, tAnnCtx.fScale = w, iPad, fScale

    local bActive = SHUD.Announce and CurTime() < (SHUD.Announce.endT or 0)
    SHUD.fAnnOpen = Lerp(FrameTime() * 4, SHUD.fAnnOpen or 0, bActive and 1 or 0)

    local h = 0
    if SHUD.fAnnOpen > 0.005 and SHUD.Announce then
        local tDef = AnnKinds[SHUD.Announce.kind or "text"] or AnnKinds.text
        local tM = tAnnMeasure
        if tM.ann ~= SHUD.Announce or tM.def ~= tDef or tM.text ~= SHUD.Announce.text or tM.w ~= w
            or tM.padIn ~= iPad or tM.fScale ~= fScale or tM.sw ~= M.sw or tM.sh ~= M.sh then
            tM.fullH, tM.data = tDef.measure(SHUD.Announce, tAnnCtx)
            tM.ann, tM.def, tM.text, tM.w, tM.padIn, tM.fScale, tM.sw, tM.sh = SHUD.Announce, tDef, SHUD.Announce.text, w, iPad, fScale, M.sw, M.sh
        end
        h = tM.fullH * SHUD.fAnnOpen
        if h > 2 then
            local x = math.floor((M.sw - w) / 2)
            local r = math.floor(math.min(U(16), h / 2))
            Boite(r, x, yHaut, w, h)
            render.SetScissorRect(x, math.floor(yHaut), x + w, math.floor(yHaut + h), true)
                tDef.draw(SHUD.Announce, x, yHaut, tAnnCtx, tM.data)
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    elseif not bActive then
        SHUD.Announce = nil
    end

    -- Bas de la zone occupée en haut au centre (lu par l'alerte AFK du staffmod)
    SHUD.iInfosBottom, SHUD.fInfosBottomT = yHaut + h, RealTime()

end

-- ---------------------------------------------------------------------------
-- 0. Épuré : aucun fond, du texte avec une ombre et des traits fins
-- ---------------------------------------------------------------------------
local mVoileH = Material("vgui/gradient-u") -- noir en haut
local mVoileB = Material("vgui/gradient-d") -- noir en bas

local function EpureElement(x, cy, sIco, s, w, c, f)
    if sIco then
        local iIco = U(20)
        IcoO(sIco, x + iIco / 2, cy, iIco, c)
        x = x + iIco + U(9)
    end
    TxtO(s, f, x, cy, c)
    return x + w
end

local function EpurePoint(x, cy)
    local g, p = U(16), math.max(3, U(4))
    draw.RoundedBox(math.floor(p / 2), x + g, math.Round(cy - p / 2), p, p, C.point)
    return x + g * 2 + p
end

local function DessinerEpure(ply, bInfos)

    local sw, sh = M.sw, M.sh

    -- Voiles sombres : le texte reste lisible sur la neige
    surface.SetMaterial(mVoileB)
    surface.SetDrawColor(C.voileB)
    surface.DrawTexturedRect(0, sh - U(160), sw, U(160))

    if bInfos then
        surface.SetMaterial(mVoileH)
        surface.SetDrawColor(C.voileH)
        surface.DrawTexturedRect(0, 0, sw, U(110))

        -- La barre du haut, sans son fond
        local f = F.b20
        local cy = M.barY + M.barH / 2
        local iIco = U(20) + U(9)
        local wC, wN, wJ = TW("eC", I.sCount, f), TW("eN", I.sNick, f), TW("eJ", I.sJob, f)
        local wG, wM = TW("eG", I.sGrade, f), TW("eM", I.sMoney, f)
        local iSep = U(16) * 2 + math.max(3, U(4))
        local x = math.floor((sw - (iIco * 3 + wC + wN + wJ + wG + wM + iSep * 4)) / 2)

        x = EpurePoint(EpureElement(x, cy, "group", I.sCount, wC, C.txt, f), cy)
        x = EpurePoint(EpureElement(x, cy, "user", I.sNick, wN, C.txt, f), cy)
        x = EpurePoint(EpureElement(x, cy, "job", I.sJob, wJ, C.txt, f), cy)
        x = EpurePoint(EpureElement(x, cy, nil, I.sGrade, wG, I.bAccent and C.orange or C.txt, f), cy)
        EpureElement(x, cy, nil, I.sMoney, wM, C.sou, f)
        Delta(x + wM / 2, cy + U(34), 1)

        Annonce(M.barY + M.barH + U(6))
        SHUD:DrawLogoHUD()
    end

    -- Bas gauche : la vie en très gros, armure et faim à côté, deux traits dessous
    local x0 = U(30)
    local yArm = sh - U(20) - U(3)
    local yVie = yArm - U(3) - U(4)
    local yBase = yVie - U(9)          -- ligne de base des chiffres
    local wTrait = U(330)

    local fGros = F.b54
    local hGros = FH[fGros]
    local iCoeur = U(26)
    IcoO("heart", x0 + iCoeur / 2, yBase - iCoeur / 2 - U(1), iCoeur, D.cVie)
    local xHp = x0 + iCoeur + U(9)
    TxtO(D.sHp, fGros, xHp, yBase - hGros * 0.804, D.bBas and C.rouge or C.txt, 0, 3)
    local xMini = xHp + TW("eHp", D.sHp, fGros) + U(20)

    local fMini = F.b18
    local iMini = U(17)
    local cyFaim = yBase - U(9)
    local cyArm = cyFaim - U(25)
    if D.ar > 0 then
        IcoO("shield", xMini + iMini / 2, cyArm, iMini, C.arm)
        TxtO(D.sAr, fMini, xMini + iMini + U(8), cyArm, C.txt)
    end
    IcoO("food", xMini + iMini / 2, cyFaim, iMini, D.cFaim)
    TxtO(D.sFd, fMini, xMini + iMini + U(8), cyFaim, D.fd < 25 and C.rouge or C.txt)
    TxtO("%", F.b13, xMini + iMini + U(8) + TW("eFd", D.sFd, fMini) + U(4), cyFaim + U(1), C.txt2)

    Barre(x0, yVie, wTrait, U(4), A.hp, D.cVie, C.pisteC, nil, A.fantome)
    Barre(x0, yArm, wTrait, U(3), A.ar, C.arm, C.pisteC, A.bonus)

    Cote(x0 + wTrait + U(32), sh - U(20) - U(15))

end

-- ---------------------------------------------------------------------------
-- 1. Capsules : la barre du haut ne change pas, le bas prend le même style
-- ---------------------------------------------------------------------------
local function CapsuleSegment(x, cy, w, sIco, s, sCase, c, f, fBonus, fFantome, sUnite)
    local iPad = U(20)
    local iIco = U(19)
    local fNum = F.b20
    local cyHaut = cy - U(6)
    Ico(sIco, x + iPad + iIco / 2, cyHaut, iIco, c)
    local xt = x + iPad + iIco + U(9)
    Txt(s, fNum, xt, cyHaut, C.txt)
    if sUnite then
        Txt(sUnite, F.b13, xt + TW(sCase, s, fNum) + U(4), cyHaut + U(1), C.discret)
    end
    Barre(x + iPad, cy + U(11), w - iPad * 2, U(4), f, c, C.piste, fBonus, fFantome)
end

local function DessinerCapsules(ply, bInfos)

    local sh = M.sh

    if bInfos then
        SHUD:DrawInfosHUD(ply) -- barre du haut, annonces et logo, comme avant
        local tK = SHUD._segCache
        Delta(M.sw / 2 + (SHUD._segTotal or 0) / 2 - ((tK and tK[5] and tK[5].w) or 0) / 2, M.barY + M.barH + U(22), 1)
    end

    local h, wSeg = U(56), U(150)
    local x, y = U(20), sh - U(20) - h
    local cy = y + h / 2
    Boite(math.floor(h / 2), x, y, wSeg * 3, h)

    CapsuleSegment(x, cy, wSeg, "heart", D.sHp, "cHp", D.cVie, A.hp, nil, A.fantome)
    CapsuleSegment(x + wSeg, cy, wSeg, "shield", D.sAr, "cAr", C.arm, A.ar, A.bonus)
    CapsuleSegment(x + wSeg * 2, cy, wSeg, "food", D.sFd, "cFd", D.cFaim, A.fd, nil, nil, "%")

    surface.SetDrawColor(C.sep)
    surface.DrawRect(x + wSeg, y + math.Round(h * 0.24), 1, math.Round(h * 0.52))
    surface.DrawRect(x + wSeg * 2, y + math.Round(h * 0.24), 1, math.Round(h * 0.52))

    Cote(x + wSeg * 3 + U(20), cy)

end

-- ---------------------------------------------------------------------------
-- 2. Anneaux : trois ronds en bas à gauche, argent et métier sous le logo
-- ---------------------------------------------------------------------------
local function Anneau(cx, cy, r, f, c, sIco, s, fBonus, fFantome)
    draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, C.rond)

    -- La texture a 1 px de marge sur 32 : on la dessine un peu plus grande
    local R = r * 32 / 31
    local m = IcoMat("ring")
    if fFantome and fFantome > f + 0.004 then Camembert(m, cx, cy, R, fFantome, C.fantome) end
    Camembert(m, cx, cy, R, f, c)
    if fBonus and fBonus > 0.004 then
        Camembert(IcoMat("ring2"), cx, cy, (r + U(5)) * 32 / 31, fBonus, C.arm2)
    end

    local iIco = U(19)
    Ico(sIco, cx, cy - U(7), iIco, c)
    Txt(s, F.b12, cx, cy + U(11), C.txt, 1, 1)
end

-- Juste sous le logo (son image a une marge vide en bas), ou sous la hauteur
-- de la barre du haut tant qu'il n'est pas chargé
local function SousLeLogo()
    local yBas = SHUD:DrawLogoHUD()
    return yBas and (yBas - U(14)) or (M.barY + M.barH + U(8))
end

local function DessinerAnneaux(ply, bInfos)

    local sw, sh = M.sw, M.sh
    local r = U(30)
    local cy = sh - U(20) - r
    local x = U(24) + r
    local iPas = r * 2 + U(12)

    Anneau(x, cy, r, A.hp, D.cVie, "heart", D.sHp, nil, A.fantome)
    Anneau(x + iPas, cy, r, A.ar, C.arm, "shield", D.sAr, A.bonus)
    Anneau(x + iPas * 2, cy, r, A.fd, D.cFaim, "food", D.sFd)

    Cote(x + iPas * 2 + r + U(22), cy)

    if not bInfos then return end

    Annonce(M.barY)

    -- Sous le logo, aligné à droite : argent, métier + grade, nom + joueurs
    local xd = sw - U(30)
    local y = SousLeLogo()

    local fArgent = F.b24
    local hA, iPadA = U(42), U(18)
    local wA = TW("aM", I.sMoney, fArgent) + iPadA * 2
    Boite(math.floor(hA / 2), xd - wA, y, wA, hA)
    Txt(I.sMoney, fArgent, xd - iPadA, y + hA / 2, C.sou, 2, 1)
    Delta(xd - wA - U(12), y + hA / 2 + U(5), 2)
    y = y + hA + U(9)

    -- Métier + puce du grade
    local fJob, fPuce = F.b20, F.b12
    local hP, iPadP = U(24), U(9)
    local wP = TW("aG", I.sGradeMaj, fPuce) + iPadP * 2
    local cyJ = y + U(13)
    draw.RoundedBox(U(6), xd - wP, cyJ - hP / 2, wP, hP, I.bAccent and C.puceBd or C.puceBdN)
    draw.RoundedBox(U(5), xd - wP + 1, cyJ - hP / 2 + 1, wP - 2, hP - 2, I.bAccent and C.puceBg or C.puceBgN)
    Txt(I.sGradeMaj, fPuce, xd - wP / 2, cyJ, I.bAccent and C.orange or C.txt2, 1, 1)
    TxtO(I.sJob, fJob, xd - wP - U(10), cyJ, C.txt, 2, 1)
    y = y + U(26) + U(9)

    -- Nom · joueurs
    local fNom = F.s15
    local iIco = U(16)
    local cyN = y + U(9)
    local wC = TW("aC", I.sCount, fNom)
    TxtO(I.sCount, fNom, xd, cyN, C.txt2, 2, 1)
    IcoO("group", xd - wC - U(7) - iIco / 2, cyN, iIco, C.txt2)
    local xp = xd - wC - U(7) - iIco - U(10)
    local p = math.max(3, U(4))
    draw.RoundedBox(math.floor(p / 2), xp - p, math.Round(cyN - p / 2), p, p, C.point)
    xp = xp - p - U(10)
    TxtO(I.sNick, fNom, xp, cyN, C.txt2, 2, 1)
    IcoO("user", xp - TW("aN", I.sNick, fNom) - U(7) - iIco / 2, cyN, iIco, C.txt2)

end

-- ---------------------------------------------------------------------------
-- 3. Tuiles : des carrés où la couleur monte comme un liquide
-- ---------------------------------------------------------------------------
local function TuileCouche(r, x, y, s, f, cFond, cTrait)
    if f <= 0.004 then return end
    local yT = y + math.Round(s * (1 - math.min(f, 1)))
    render.SetScissorRect(x, yT, x + s, y + s, true)
    draw.RoundedBox(r, x, y, s, s, cFond)
    if cTrait then
        render.SetScissorRect(x, yT, x + s, math.min(yT + M.t2, y + s), true)
        draw.RoundedBox(r, x, y, s, s, cTrait)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
end

local function TuileJauge(x, y, s, f, c, cFond, sIco, sNum, fBonus, fFantome)
    local r = U(14)
    Boite(r, x, y, s, s)
    if fFantome and fFantome > f + 0.004 then TuileCouche(r, x, y, s, fFantome, C.fantomeF) end
    TuileCouche(r, x, y, s, f, cFond, c)
    if fBonus and fBonus > 0.004 then TuileCouche(r, x, y, s, fBonus, C.arm2F, C.arm2) end
    Ico(sIco, x + s / 2, y + s / 2 - U(10), U(19), C.txt)
    Txt(sNum, F.b15, x + s / 2, y + s / 2 + U(12), C.txt, 1, 1)
end

-- Tuile « photo + nom + métier · grade ». Renvoie sa largeur.
local function TuileJoueur(ply, x, y, h, r, iPhoto, iRayonPhoto, iPadG, iPadD)
    local fNom, fSous = F.b17, F.s13
    local wNom = TW("tNom", I.sNick, fNom)
    local wJob, wGr = TW("tJob", I.sJob, fSous), TW("tGr", I.sGrade, fSous)
    local wPt = TW("tPt", "  ·  ", fSous)
    local wTxt = math.max(wNom, wJob + wPt + wGr)
    local w = iPadG + iPhoto + U(11) + wTxt + iPadD
    if r then Boite(r, x, y, w, h) end
    Photo(ply, x + iPadG, math.Round(y + (h - iPhoto) / 2), iPhoto, iRayonPhoto)
    local xt = x + iPadG + iPhoto + U(11)
    local cy = y + h / 2
    Txt(I.sNick, fNom, xt, cy - U(10), C.txt)
    Txt(I.sJob, fSous, xt, cy + U(11), C.discret)
    Txt("  ·  ", fSous, xt + wJob, cy + U(11), C.discret)
    Txt(I.sGrade, fSous, xt + wJob + wPt, cy + U(11), I.bAccent and C.orange or C.discret)
    return w
end

local function DessinerTuiles(ply, bInfos)

    local sw, sh = M.sw, M.sh
    local s, g, r = U(62), U(8), U(14)
    local x, y = U(22), sh - U(18) - s

    TuileJauge(x, y, s, A.hp, D.cVie, D.cVieF, "heart", D.sHp, nil, A.fantome)
    TuileJauge(x + s + g, y, s, A.ar, C.arm, C.armF, "shield", D.sAr, A.bonus)
    TuileJauge(x + (s + g) * 2, y, s, A.fd, D.cFaim, D.fd < 25 and C.rougeF or C.faimF, "food", D.sFd)
    x = x + (s + g) * 3

    if bInfos then
        x = x + TuileJoueur(ply, x, y, s, r, U(42), U(10), U(10), U(16)) + g

        -- Argent
        local fT, fA = F.b10, F.b18
        local iPad = U(16)
        local w = math.max(TW("tA", I.sMoney, fA), TW("tAT", "ARGENT", fT)) + iPad * 2
        Boite(r, x, y, w, s)
        Txt("ARGENT", fT, x + iPad, y + s / 2 - U(12), C.discret)
        Txt(I.sMoney, fA, x + iPad, y + s / 2 + U(9), C.sou)
        Delta(x + w / 2, y - U(14), 1)
        x = x + w + g

        Annonce(M.barY)

        -- Sous le logo : nombre de joueurs
        local fJ = F.b14
        local hJ, iPadJ, iIco = U(34), U(12), U(16)
        local wJ = iPadJ * 2 + iIco + U(8) + TW("tJ", I.sJoueurs, fJ)
        local xJ, yJ = sw - U(34) - wJ, SousLeLogo()
        Boite(U(10), xJ, yJ, wJ, hJ)
        Ico("group", xJ + iPadJ + iIco / 2, yJ + hJ / 2, iIco, C.txt)
        Txt(I.sJoueurs, fJ, xJ + iPadJ + iIco + U(8), yJ + hJ / 2, C.txt)
    end

    Cote(x + U(10), y + s / 2)

end

-- ---------------------------------------------------------------------------
-- 4. Dock : tout dans une seule barre, en bas au centre
-- ---------------------------------------------------------------------------
local function DockJauge(x, cy, sIco, f, c, s, fBonus, fFantome)
    local iIco, wB, hB = U(18), U(92), U(8)
    Ico(sIco, x + iIco / 2, cy, iIco, c)
    Barre(x + iIco + U(9), math.Round(cy - hB / 2), wB, hB, f, c, C.piste, fBonus, fFantome)
    Txt(s, F.b16, x + iIco + U(9) + wB + U(9), cy, C.txt)
    return x + iIco + U(9) + wB + U(9) + U(32)
end

local function DockSep(x, y, h)
    surface.SetDrawColor(C.sep)
    surface.DrawRect(x, y + math.Round(h * 0.24), 1, math.Round(h * 0.52))
end

local function DessinerDock(ply, bInfos)

    local sw, sh = M.sw, M.sh
    local h = U(60)
    local y = sh - U(14) - h
    local cy = y + h / 2

    -- Largeurs des blocs
    local fNom, fSous = F.b17, F.s13
    local iPhoto = U(44)
    local wQui = 0
    if bInfos then
        local wTxt = math.max(TW("tNom", I.sNick, fNom), TW("tJob", I.sJob, fSous) + TW("tPt", "  ·  ", fSous) + TW("tGr", I.sGrade, fSous))
        wQui = U(2) + iPhoto + U(11) + wTxt + U(20)
    end
    local wUne = U(18) + U(9) + U(92) + U(9) + U(32)
    local wJauges = U(20) + wUne * 3 + U(22) * 2 + U(8)
    local fArgent, fJoueurs = F.b19, F.s12
    local wArgent = 0
    if bInfos then
        wArgent = U(20) * 2 + math.max(TW("dM", I.sMoney, fArgent), U(12) + U(6) + TW("dJ", I.sJoueurs, fJoueurs))
    end
    local fCarte = F.s14
    local wCarte = U(18) + math.max(M.keyH, TW("touche", M.sKey, M.fKey) + M.keyPad * 2) + U(9) + TW("dC", "Carte", fCarte) + U(14)

    local iPad = U(8)
    local w = iPad * 2 + wQui + wJauges + wArgent + wCarte
    -- Centré, sauf s'il est très large (nom long) : il s'arrête avant les munitions
    local x = math.max(U(20), math.min(math.floor((sw - w) / 2), sw - U(420) - w))
    Boite(U(16), x, y, w, h)
    x = x + iPad

    if bInfos then
        TuileJoueur(ply, x, y, h, nil, iPhoto, iPhoto / 2, U(2), U(20))
        x = x + wQui
        DockSep(x, y, h)
    end

    local xj = x + U(20)
    xj = DockJauge(xj, cy, "heart", A.hp, D.cVie, D.sHp, nil, A.fantome) + U(22)
    xj = DockJauge(xj, cy, "shield", A.ar, C.arm, D.sAr, A.bonus) + U(22)
    DockJauge(xj, cy, "food", A.fd, D.cFaim, D.sFd)
    x = x + wJauges

    if bInfos then
        DockSep(x, y, h)
        Txt(I.sMoney, fArgent, x + U(20), cy - U(9), C.sou)
        Ico("group", x + U(20) + U(6), cy + U(13), U(12), C.discret)
        Txt(I.sJoueurs, fJoueurs, x + U(20) + U(12) + U(6), cy + U(13), C.discret)
        Delta(x + wArgent / 2, y - U(16), 1)
        x = x + wArgent
    end

    DockSep(x, y, h)
    local wk = Touche(x + U(18), cy, M.sKey)
    Txt("Carte", fCarte, x + U(18) + wk + U(9), cy, C.txt2)

    -- Accrochés au-dessus du dock : tickets à droite, alerte faim à gauche
    local xFin = x + wCarte + iPad
    if D.iTickets > 0 then
        local wp = U(11) * 2 + U(7) * 2 + TW("tickets", D.sTickets, F.b13)
        Pastille(xFin - U(16) - wp, y - U(9))
    end
    local sFaim = TexteFaim()
    if sFaim then TxtO(sFaim, F.b15, xFin - w + U(18), y - U(18), C.rouge) end

    if bInfos then
        Annonce(M.barY)
        SHUD:DrawLogoHUD()
    end

end

-- ---------------------------------------------------------------------------
-- Dessin du HUD (appelé par le HUDPaint de cl_hooks.lua, sauf style Ancien)
-- ---------------------------------------------------------------------------
function S.Dessiner(ply, iStyle, bInfos)

    Pret()
    Lire(ply)

    if iStyle == CAPSULES then
        DessinerCapsules(ply, bInfos)
    elseif iStyle == ANNEAUX then
        DessinerAnneaux(ply, bInfos)
    elseif iStyle == TUILES then
        DessinerTuiles(ply, bInfos)
    elseif iStyle == DOCK then
        DessinerDock(ply, bInfos)
    else
        DessinerEpure(ply, bInfos)
    end

end

-- ---------------------------------------------------------------------------
-- Munitions, en bas à droite (appelé par cl_munitions.lua, sauf style Ancien)
--   iClip < 0 : arme sans chargeur (grenades...), la réserve est en gros.
-- Comme avant : la boîte monte au-dessus de la barre des rerolls, publie sa
-- place pour le badge SAFEZONE et dessine le compteur d'éliminations.
-- ---------------------------------------------------------------------------
local Mu = {}
local MAX_AFFICHE = 999

function S.Munitions(ply, wep, iClip, iReserve, iStyle)

    Pret()

    if Mu.wep ~= wep or Mu.clip ~= iClip or Mu.res ~= iReserve then
        Mu.wep, Mu.clip, Mu.res = wep, iClip, iReserve
        if iClip >= 0 then
            local iMax = wep:GetMaxClip1()
            Mu.sGros = tostring(math.min(iClip, MAX_AFFICHE))
            Mu.sPetit = iReserve >= 0 and ("/ " .. tostring(math.min(iReserve, MAX_AFFICHE))) or nil
            Mu.c = (iClip == 0 and C.rouge) or ((iMax > 0 and iClip <= iMax * 0.25) and C.orange) or C.txt
            Mu.f = iMax > 0 and math.Clamp(iClip / iMax, 0, 1) or 1
        else
            Mu.sGros = tostring(math.min(iReserve, MAX_AFFICHE))
            Mu.sPetit = nil
            Mu.c = iReserve == 0 and C.rouge or C.txt
            Mu.f = iReserve > 0 and 1 or 0
        end
    end

    local dy = SunsetAmelio and SunsetAmelio.HUDDecalage and SunsetAmelio.HUDDecalage(wep) or 0
    local xd = M.sw - U(20)
    local yBas = M.sh - U(20) - dy
    local x, y, w, h

    if iStyle == EPURE or iStyle == ANNEAUX then

        -- Sans boîte : un gros chiffre, la réserve à côté, un trait dessous
        local fG, fP = F.b58, F.s24
        local wG = TW("mG", Mu.sGros, fG)
        local wP = Mu.sPetit and (TW("mP", Mu.sPetit, fP) + U(16)) or 0
        local wT, hT = U(170), U(4)
        h = U(56)
        w = math.max(wG + wP, wT)
        x, y = xd - w, yBas - h

        local yBase = yBas - hT - U(7)
        if Mu.sPetit then
            TxtO(Mu.sPetit, fP, xd, yBase - FH[fP] * 0.804, C.txt2, 2, 3)
        end
        TxtO(Mu.sGros, fG, xd - wP, yBase - FH[fG] * 0.804, Mu.c, 2, 3)
        Barre(xd - wT, yBas - hT, wT, hT, Mu.f, C.txt, C.pisteN)

    else

        -- Dans une boîte du style choisi
        local r, iPad
        if iStyle == CAPSULES then h, r, iPad = U(56), U(28), U(24)
        elseif iStyle == TUILES then h, r, iPad = U(62), U(14), U(20)
        else h, r, iPad = U(60), U(16), U(22) end

        local fG, fP = F.b34, F.s20
        local iIco = U(22)
        local wG = TW("mG", Mu.sGros, fG)
        local wP = Mu.sPetit and (TW("mP", Mu.sPetit, fP) + U(9)) or 0
        w = iPad * 2 + iIco + U(12) + wG + wP
        x, y = xd - w, yBas - h
        local cy = y + h / 2

        Boite(r, x, y, w, h)
        Ico("ammo", x + iPad + iIco / 2, cy, iIco, C.orange)
        Txt(Mu.sGros, fG, x + iPad + iIco + U(12), cy, Mu.c)
        if Mu.sPetit then
            Txt(Mu.sPetit, fP, x + iPad + iIco + U(12) + wG + U(9), cy + U(3), C.discret)
        end

        -- Tuiles : un trait blanc en bas qui suit le chargeur
        if iStyle == TUILES and Mu.f > 0.004 then
            local iT = math.max(2, U(3))
            render.SetScissorRect(x, y + h - iT, x + math.Round(w * Mu.f), y + h, true)
            draw.RoundedBox(r, x, y, w, h, C.txt)
            render.SetScissorRect(0, 0, 0, 0, false)
        end

    end

    -- Place de la boîte, lue par le badge SAFEZONE (opti_gms_zone) pour se poser au-dessus
    local P = SunsetHUDMunitions
    if not P then P = {} SunsetHUDMunitions = P end
    P.frame, P.haut, P.droite = FrameNumber(), y, xd

    -- Compteur d'éliminations de l'arme (sunseteasy_ameliorations), à gauche
    if SunsetAmelio and SunsetAmelio.HUDCompteur then SunsetAmelio.HUDCompteur(wep, x, y, h) end

end

end
]=])
A("addons/opti_sunset_hud/lua/","sunset_hud/client/cl_functions.lua",[=[
-- Cached imgur materials.
-- Avoids allocating a new closure every frame (huge GC pressure at 100 players)
-- and re-requesting the same material each frame. Keyed by URL so it works both
-- for SHUD.Config.ImgurLinks values and for raw blip icon URLs.
SHUD.Mats = SHUD.Mats or {}
SHUD.MatsRequested = SHUD.MatsRequested or {}
function SHUD:GetMaterial(sURL)

	if not sURL then return end

	local mCached = SHUD.Mats[sURL]
	if mCached then return mCached end

	if not SHUD.MatsRequested[sURL] then
		SHUD.MatsRequested[sURL] = true
		WasiedImgur:GetMaterial(sURL, function(mIcon)
			SHUD.Mats[sURL] = mIcon
		end)
	end

	-- nil until the async fetch resolves (then cached forever)
	return SHUD.Mats[sURL]

end

-- Calculate the ratio of the map
function SHUD:GetRatio(w, h)

	local eWorld = game.GetWorld()
	local vecMin, vecMax = eWorld:GetRenderBounds()

	local iWorldW = math.abs(vecMax.x) + math.abs(vecMin.x)
	local iWorldH = math.abs(vecMax.y) + math.abs(vecMin.y)

	local iScaleX = w / iWorldW
	local iScaleY = h / iWorldH

	return iScaleX, iScaleY

end

-- Convert a 2D position into a 3D position
function SHUD:Convert2DTo3D(iRatioX, iRatioY, x, y)
	return Vector(x / iRatioX, y / iRatioY)
end

-- Convert a 3D position into a 2D position
function SHUD:Convert3DTo2D(iRatioX, iRatioY, vecPos)
	return Vector(vecPos.x * iRatioX + SHUD.Config.OffsetX, vecPos.y * iRatioY + SHUD.Config.OffsetY)
end

local vecCache = Vector(0, 0, 20)
function SHUD:GetDoorPos(eDoor)

    local vecDim = eDoor:OBBMaxs() -eDoor:OBBMins()
    local vecCenter = eDoor:OBBCenter()
    local iMin, iKey
    local vecNorm, angRot, vecPos, iDot
    
    for i = 1, 3 do

        if not iMin or vecDim[i] <= iMin then

            iKey = i
            iMin = vecDim[i]

        end

    end
    
    vecNorm = Vector()
    vecNorm[iKey] = 1
    angRot = Angle(0, vecNorm:Angle().y +90, 90)

    if eDoor:GetClass() == "prop_door_rotating" then
        vecPos = Vector(vecCenter.x, vecCenter.y, 15) +angRot:Up() *(iMin /6)
    else
        vecPos = vecCenter + vecCache + angRot:Up() *(( iMin *.5 ) -0.1)
    end

    local angRotNew = eDoor:LocalToWorldAngles(angRot)
    iDot = angRotNew:Up():Dot(LocalPlayer():GetShootPos() -eDoor:WorldSpaceCenter())

    if iDot < 0 then

        angRot:RotateAroundAxis(angRot:Right(), 180)
        vecPos = vecPos -(2 *vecPos *-angRot:Up())
        angRotNew = eDoor:LocalToWorldAngles(angRot)
        
    end

    vecPos = eDoor:LocalToWorld(vecPos)
    return vecPos, angRotNew

end

-- Get the title text
function SHUD:GetTitleDoor(eDoor)

    if not IsValid(eDoor) then return end
    if not Sunset:IsEntDoor(eDoor) then return end
    
    if IsValid(eDoor:getDoorOwner()) then
        return "Appartient à"
    elseif eDoor:getKeysDoorGroup() then
        return eDoor:getKeysTitle() or "Appartient au groupe"
    elseif eDoor:getKeysDoorTeams() then
        return eDoor:getKeysTitle() or "Appartient au(x) emploi(s)"
    elseif not eDoor:getKeysNonOwnable() and not eDoor:isKeysOwned() then
        return "Sans propriétaire"
    end

    return ""

end

-- Get the description text
function SHUD:GetDescDoor(eDoor)

    if not IsValid(eDoor) then return end
    if not Sunset:IsEntDoor(eDoor) then return end

    local pOwner = eDoor:getDoorOwner()
    if IsValid(pOwner) then
        -- Tenue BAC : proprietaire sans le grade police (opti_gms_police_rank)
        return pOwner.JBR_NomAffiche and pOwner:JBR_NomAffiche() or pOwner:Nick()
    elseif eDoor:getKeysDoorGroup() then
        return eDoor:getKeysDoorGroup()
    elseif eDoor:getKeysDoorTeams() then

        local sTeams = ""
        for i, b in pairs(eDoor:getKeysDoorTeams()) do
            
            if sTeams == "" then
                sTeams = team.GetName(i)
            else
                sTeams = sTeams .. "\n" .. team.GetName(i)
            end

        end

        return sTeams

    elseif not eDoor:getKeysNonOwnable() and not eDoor:isKeysOwned() then
        return "Appuyez sur F2 pour l'acheter"
    end

    return ""

end

-- Icônes des styles du HUD (12/12/2026) : petits PNG blancs en base64, écrits une
-- fois dans data/sunset_hud/ puis chargés comme matériaux (cl_design.lua, IcoMat).
-- Changer _version si une image change : les joueurs la réécrivent.
SHUD.StyleIcons = {
    _version = 1,
    heart = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAE5ElEQVR42u2b32tcVRDHP/duarAooggaKEJRi4og4i8QQR9EaxuKIkUrPoj0ycciqKDQBwX/ANEnEX0QBaW22PrSIijWNhatCkZiSQULQSKtKFbT7O7Xh53Bw3Jz9/7c3Wt24LKbbM7JfL/nnJk5M7ORJNazxKxzmRAwIWBCwISAdS1TFcwRJTzuW7v2XiXnjoOflfAUV75EHBABLaCd8W/jgJCq/tYXsVOUiCIEuIKd4BjdBNwIXAFcCawAvwKngHng92B8KxjbL/2fXQ7cAFwHXAVMA78BZ4EfbO5uhnnXFkl5njh4v0nSs5K+knRBydKVtCxpn6SdkiIb20qZuyXpMUkf2di1ZEXSnKQ9kmZsbNSn48AnD3hXekrSS5LOJoBtS1q1p5Og9DFJWwPAUfAgaVbSiYRxnWDetv2vUJYlPZega2UE+IRbJH0W/GMH2k3ZAU5MSMjevvkjSa8Gn7cDoGlzOzEuhyVdk7BbSxHgE90s6ZdAwa7yS0jE+5KmJW2UdCDh8zzSDYhYkLQ5KwmDjKC7nRngC2AzsApsKOk6O2a0jpgVv9e8SVm37Lp9D9xnxjfVVaYREPr1Q8ADFSlJECPECe+piIT3gF2BS80dCfrAJ2sAT+BKOxVHpBtszseB7YahVTQOuAg4ab5YDQqdndTP7Siw1jGIUwISgPstwGnavcH1vwe4NW3xBoGatcFtmie+C7anYY3XMH4++PYg5m+q3BYQkmsHXApcG5DS1Kv+9Wa8lYRjEAEXN3jlHewMsLGIG+yWvWuPiUynLWQaAX811PglBUbnixDwt93paehOcJ2XgH/yEODG4gLwY4MJ8PB33nZBlIRjUCD05f/gCBztw5SJAGfvUHBza9r2n7KVP9iHKTMBEfAdcNwm7DRs+8vuAvOGpVvkNijgjeBa3KQYIAJeH4RzUD7Ar5dzwC0V39vrXP3YdL57UDwTDzhHsXmDFxvkDVzH57PkGuKMN6qPgX2Fc+/DvQG2gHeAT/vqF4ULI24Lrga+ttdxPAqu0yJwB3AuzfjlKY76xEvA7qpqcjVse5nbe4pe5Wgg+DxZHt9aB4FXxvAouH4vmOtrZQGftzYYFi0/BB6pKEVeVjxZ+xbwdABedRRH3R5cAhwG7qwhW1wE/BF6qa/VvMczLmBoIuBP4GGLsqZGdBwc/HFgJ72KdG5XHZewtkv0kqanR2ATHPy3dhTPDSqAVN0i48WGRWCrvQ6LBAd/EnjIFqIQ+LK5fre8C0bCqSGQ4OC/AbYZ+FZR8FUUO5yEn4AH7bVVUyrNwZ8IVr404XGFPnjRSFgwRds1Gbxt9FJ1ley2uOJA5LSRMF8hCQ7+qBnd5Swx/ij6BJ2En+lVk49VQELo52fpNUiVOvN1N0o6CWdsJ+wvQYKD3w/sCFxdZ9w7Rf0K/QfwKPB2ThI8/TYFvGlznC/j6qpsk8vbUufdX69l7C0KG65eLtr6VlebXFESXPm9fd1dSeBdngm606I6daybAF9Bb7PbHXRzdRLAr0jaNSzwWbrEqLgxu21+/F3gssCgteh1dD0BfFJDHFFLs3QZEu4CPgA22e/PmLGbGyb4URAQkrAFOGC/21FTBDmWBISd3TP8V8EdSZotGuH3BkO/Xo+PH3MCwuqTmvyVmSqqOEy+NDUhYELAhIAJASOQfwGMuhP0imkbKwAAAABJRU5ErkJggg==",
    shield = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAEeklEQVR42u2bv6scVRTHP/fOKthYBAvBwhRBRGNEsbCwiHYpLJQkjZiIihobKxv/AY1YCYLRiKKIxAQTTBkwkIioYCQaogQVxRAtJAlPXvT5dudYzLm847CbzN25Oz/MXBh2Zti9e873nh/3x/c4EeFqbp6rvI1a/G8HZHo/AVoxRdeCCzi1vEnpfQbkTQPRJABelQ+KXw/s0Pt3gSUDhCgY/wsAyiO7HnhMr5v13S/AO3r9fAVL6QUAwb/H5t09wNPAdh19jHIhFiwB+4A9wFelWLWYOCEiKS8nIqPS8xYROSgiY1lrqyKSm+dc34U21t9s0T5Cf6PSc+0rlQWU/fs6YCvwFHCf+d5YR9vNGg/tw2anT4E3gAPAX6njRF0AyoLcCDwKPAncYpTKDUiVDHPKb84Ae4H3gN9nAN8IANOC00ZV+hHgBn2XJ5pslfv5A3hfwThVN43GADAtsN2vZv4wcK0JbG4Bs8ygXAiY/wAfqXscnTdgVgXAm5EYAQ8BzwAPRPh3srg9JU58ArwOHDQD5KvEiBgLWKcm/gRwp3k/ifTvlEDkxiIATqpFfABcSJEGM/3cLiJnTZqalNJa222sMoV2VmW2Oky9fAW/B9gM3ASsmOicdWhRlxmTX1FZN5d0qLUcXjYBqMtLaG9S83LK/YA2fDzFinPYEBkAGAAYABgAGAAYABgAGAAYABgAqAdAH09Q8xQAhAXQSo+ACDJeSrkcvtSzlSDA3yksIKB5vgqaHQPgYhWrrQrAOf57hNWHuPZrSgB+Ym27Wzru/45iZ/jHlAD8APzWo0B4jrVT5toAOIozuZM9ACCcVn2tMru6AFi//7xHAfDLqjHLR+TVI3rf5dljOB88UtVafcSM6oTGAtcUfWXOmd8ZdYFKs8GqFpABq8CHHY4DQab95pxSUh+O3gp8S3EwKR2aGNn0dwfwfdXDUR9hXl47Phyz2GjY/D+OUT52ORxG+5WOjT6GJbJ7kfsB4Rj8M+BQExS2SLkOafrzMdYZS5EJnd+mWeEaRd+16PuiAfpu4LvYLOXn8LUMOA28Gov2gnzfqyyn55FnXpKUo6DCfQHcbgRpQ/lTwL069ZXYFO1r5NtlYBcFWSn6jxOa/i7DBZCmNkWDKxwHnmuY6R1IUhnwLAWRMpvXFX1NE8wo2Fkv630TWSEwxHZTcAWzpomSs0iTeykYZOMFFmKEvt+k4CfWtrwUXGFngHiLogYgNXXOUuLepmClkiL2+IQBaQLsBF40hMlJIpMPLNWXgMfNf0qX6PJORLze7xSRi4bDl8/B/csNF/G8iOzQvn1KynzqegFLTLxLRI5fpkbgcorb2oFjIrKpCumxKwBYQTMRecFYQwBiMqVgYlJS/IKIPG+sKluErIsCACM4IrJBRF4TkaXSaK+WlBYR+VO/u2FGX3SxYqRqbcF6ikqSbbp4GZn0dkJ3cw6YLe2sr0VTVyqp8cAm4EF9Pgx8Y2ZzjZXONV046fUaM7uSNW9yhelaKp52JT5v3sKCqlUAGCgyHWn/AlKsOx4gJRpiAAAAAElFTkSuQmCC",
    food = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAD0UlEQVR42u2bu4sUQRDGf/NYUFEOFDUQUUwMBHMNBEUjFf0XRA0EQeQwEA1Ez+DAQBATQTExEsTIyEQQBQMzQYRLVPB5Hqh3Pm5nyuCqoRhm1p51dufO7YZil5nanq6vq6q7vt6JRIRRbjEj3gIAow5A6qkXqdgmKoPUq9vK+uz9g/8kCcYq3aY9IFIU16nk5oHvgGmDugBrgfUFvffAZw+9D8An88w6IZybvpYDK7WPz3/tT0R6SaqfkyIyLyJzKvMiMm50nN6E3ps1emf1XkcFETlv9Gb1+3mjh4ck5vtmETknIg9FZEpEvuuYrQ2l4psDOuotsUE+KXiJ86jUxLjVK3pearwi6SMfZcA24AKwX2e+OObGkmCuRmYlRpclsswMtMr9bH9xzSSXA6eAS8AqvZaZe6kJiUZXgagi25bpRT308OyvTD8HrgEn9XpXPSgxwEaefXoD0HZz4ZQBN4DjxvB0FDZCzvgTBeOjpboTjDyvWeM3ABMaAnETxrcJgHhes8AcBVYbAEamFsg0zg+ZBLfki6Go5rVlwCaTDEM1GAAIAAQAAgDDZITKWqIVV8csT3EFyJ1CdRb/DwB8BeZVXPteovfNU29RA5CVzN5hZXYS9YAc2Gt03Bp+EBgz1VoG7DZ6uSljFx0AzogZs111AOxTqQoP1/aoVOm5LfC0L5E5TADcrLwtMSwrmbWkJL7zggdZPTF9vl6MALjBPAJ+6pbUJbykgu6qYmyr+o+AL8DjNkIh9vCAWGfnwQAG6AC4ryDEw/aAOsvRZePKTQwyV+N/AJNNV3lNAuC84DlwUd0++0cQcpNQzwCvCivCovMAN9hLwC1DaXdrHGk5va6hy68A19syvi4AuWFmTutGKPWgv4tMbQp8BI7o7MfGI5ZELRADV4GdwE0WjrTEgwLPgTcsUNo7gNttzny/W2Exa/cL4BiwBtgK7NJEaTO5O8EZB54CL9VzMLmk7rPFk0wdaDWYmTieBp4A9yrcOAPuAs/U+MQwvXVaxxRcPgcvAy+G8sJ2dqyH7hgLp8RRH4a72Z8xucYavuJf7Egb2szkfzEs65POdh41B2wvGO7AuAMc0GckbQDAkM4RvlXcm28rBGiZSo+aOCdYSgDUOU0KnGAAIAAQAAgABAACAAGAAEAAIAAQAAgADLMaLOPthsH2Som0AkBSwtUlDJ4niMyzE1r6s7QAvwpH3hHwe8Be0DWS6GfH9/WZJt4ZcszMMmBLxXnAlAIxiLaRBdI1L+S2jyo9D22iUX9zNB3SqpIPIQfQz2t4UXh3OGyEAgAj3f4AGnTBYC9Y7BUAAAAASUVORK5CYII=",
    user = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAD7UlEQVR42u2by4sUVxTGf7e6x2dUUERFQrKIbgYV4s6FIK4SBBVRSUCy8wUSSFbu/B9kDAk+cOULXCS4cqWErAUVNAQ02QSJIZqoozPd9WXR58KlmB67uup2V0/XgaKrqe7b93z33HO+c85tJ4lxloQxlxqAGoAagBqAGoAagDGW5hB/22XeaxwAcEDDlG1nnjXseXuQYLgBUuFGRulFwBK7fwvMzPPZkbYAb+ptYAVwANgB7AQ22LM/gbvAz8BN4JX5J0W3BkkxLxfcH5L0SO+Xh5L2Bd93MecYcws4uyaA74GvAkuQrbALHGAa+AiAKeDrwAo0ShbgJDXs/rKt7Kykdg8W0JbUsvuzNkYyahbgndhRW/1WTn/jo0QTOAxcj+UYYwDgTIHVwENgXWDyecRvid+AbcB0MHalmaAf8wiw3hRJ+hxHwCZgf2BZlafCqb3uKWG1Uhvj88zYlQXAm+hyYIu9TwrOzwGTtvrpHBS6ksnQMiM9ZZGoD4Glo5QNzprnL0smYs01FgDTwN8ljvfM8oXKAyAz23fAgy5ZXx7xrPG+JUvJKIXBWwEdLkqnf4o135hEaJVZwcaCROgJsBV4PSpESBayXgJnbNJpzomHydFpU74RIyGK5QRTm/AF4LJx+laPCqRBHjAVMw+IXRHy+7cJnDdqTKBI0oVBerp7DjgVWIRGvSDyraRnPaTDf0g6thAKIllLSC0z/BL4zKjyMvvMv8A94EfgBvBiUCWxYRZFlwfm3gLeDKMo6gZ8QMKXvFrzPFuwZfFsgtOtMaKF1BhxmbQ2pMaaZ6u4gAtEBSUWE/QKd8sIF9NpjIRV4RnLIbotlPogVAMFILGrlQFjLfCp0dmPgM3Ax8CawAm2LXt8CjwGfreocA/4aw4w0rKqQ2UAkGSIzFJgF7CbTgdoskBx5CWdwuovwG3gTmAlSRllsqIAhOFqEviCThn7ky5l7pAXzOUEw7g/l396BFwFrgC/lhIyCzA836zYJumqpJmAzaVBIyRV/5LaGLOZcd5KuiRpU9A46YsxFqW330j6L5hYr92ffsWD4eW5pONd5haFCrtgn180c/dMrlF2xbbHzhHAD8DJfvqIeQBwQXy+BhwcguLzAfGdgZDkcYxJTm+f0un3HbTKb3OIymep9Qlgb1CLKB2A1BQ+XqDdFZNtCjiWNzQmOet8K+n06pKKnTDz23C7ZZnq1TLzKrFkyCb/PllhxdixPSeoQWSDcY+sFFN8IABMlNDwiOUIJ2IDIOAfI0KqEAh+LtN5raAfJvhBhR2h6JwxVJVLYoz6YWnHAooEzUGEGur/C9QA1ADUANQA1ADUANQAVFD+B5ALIuuH3ngAAAAAAElFTkSuQmCC",
    job = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAACwUlEQVR42u2bPYsUQRCGn5790PXOO8w0UkEERbjESMTs/oOJICIiBv4NI0MRQQXNxFwQjD1BDLzAWNDA7FD0RHdn2mCroVnmo3d2Zr3eqYZl2GG6d+rpqreKvjpjraXLI6HjQwF0HUB/Sb9jZq5Vw85cowbQA9KaBvlz29mZFrOA8QweAMeBjQAIBvgBfAPGM+tE4wH+S98FbgGnBUTI+At8Bh4CD7zQsTF4gPEAPAWuL7jeI+C2CLZtGkIbAFzc3pHdG8u9eVzZAJk83xeIz9rQhKYBGO+lPwAX5Huv5nqprLkDXGnDA9rSgCPASc9tXfz+DBTBdbkmcj0LjIBfTYtiWwCG3q5bT9nPC4Q8I9y9deATsOnNHQGHBUCUhZADsQf8rnhuvIwCqC4Aw2IV3xD4U+EBw4rsYuaoJBsD4NTXBv7wuCS/ZwE1QJln2CaryH7grruF1ioU3e3isZydMnJ/EKABRXNtgAimohVpiGBWpUG3wFXghqS1tUBos4bUyQLzzkWM3wWeAC8lkxR7nbU272Pkg7X2vo133PPsybW1yANc/FwDngMTLy8vIph2CXP9Aqon3vuiSBPKQqAHvAe2Fqzm/tdIZcPeAZeLBDQpob8BnJFnYjw5clXkOeCoJ6DBR2LDFTkyOySbqWeC8wIweiqsAFbfCzQENAQUgAJQDVAPUAAaAuoBCkABFJ7DqwcoAAWgALQQUg9QABoC6gEKoGMA0hWyM60DYI9pZ1fjvXksrykrA76LLcEArNzfB16LGE4iBDARO14x7UxL8jayqD/AtZWcAt4CJ+R7FoE3GO9P+l+AS8DXolaZsgYJ1x+0BTwGLkbmATvATaZNl4XNUlVNUo7aANhm2iQ1OuCG7wMfgTfy7qVNUiHN0klAb99BznJZE93ifuOyiUD9baheGf3HSa0EFYACUAAKoLvjH1p4r6WcT4CfAAAAAElFTkSuQmCC",
    group = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAE4UlEQVR42u1az48URRT+qpuRBEEPKqzsQhxANHCQC0FMNBEvxph48ehfYEyM0cSDBw+aGG5oOABGEyFRTAh/gImaiAl68oIgBnBlzbpGcOWnsDPdn5dX5qWo6anurt3ZdauSyvR0d31V76uqV997M4YklnPJsMxLIiARkAhIBCQCEgGJgERAImC5lhWR8QyAXD4BoJTKSHgEULTAu7ODSMFQpgz2lbwmEUYwi4r+GIOIGARkyvAJAHsAjMvgfgXwNYAZz7sheGOCt1FI+Q3AlwCma+BVF5Jtai6fm0h+RPIK7yyXSb5Pcp28m1Xg2WcTJPeT/MuD9zfJQyQ3BuANrW2Mtx3vIDmpBliQ7Ekt1P1TQhRIGg+evbeN5NkAvHMkt7cloY3xhuRmktMyoDmSpWfGSnlGkj+SfEDaGg/ehCKzCu+2XF+UNqYpCW1n/3M12GHFvrPX2T76+sMGeAfbrIImTtA6ni0ATquj1AxpZ53VJQBbAVxxjrf1AM4CuDsQzw78uuDNSBvOtxCybZ4B0BHDTGA7A2AtgN3qnsV7GsBqMcAEHpUEsAbAU03taaMEJ4ac/b5iRcwW57xvgwcAm0dBQJvzN4+Ml41CCl+sMKbKcAPggtrHdPCyBkRONiWxjRPcBOCnmk7QALgsTmvWcYJjAH4WP1DHCd4UvOmFcoKltLsA4Lh02g/crwbAETE+VysgFy9+tAZeX979TIzPG8UGLYXQwyRnawiXSZHErnCxeBtIztQQVjMiiRdcCGnhsYfk72qA/Qrp+liFaLH3dovCGyaFp0g+MSop7Cq4rSQ/JnnVM2OXSO4jOV4jGOqSPKBWly6z8qwbIxiKHQ5vEIH0oAqHvwLwR8NweL3gjct+nxK8aOHwYk2IWNVYVOCxdS4gIgFLNiW2IpLRbnVnkk5tS3AsvEYrwCgNXzZYhplqGyOv1wqvDgG2I1ekrALQlYDkflF0HXk2JwLnTwDnRLLe8qxCd1nbVXMfgFfU957COw/gFwD/BOC12gKZs5/vArAdwJMAdkkouk4ZPajMiff+BsB3AE4AOKMI1Y6N0u81MeYdD15P8L5VeKflfohjDlKCOmvzEMm3SJ4RUeJTaFYEzUm14sWn6G6T/IHkqyTHBvRp02YvkrxJ8pb0UQ7IEJ0i+YakyXx4wUJI5+x2kvyU5A2nQ2tsOWBAPoKsqut7xM0hko94Bt2Rz9dUv1T9+vCukvxEKc98QCIWqMjOguTbSsfbzotAg0MJ6TtEvOwoPKMIOemQMAzvOsnXPZM6kAAbVKwkeVgB9yIZXUWG3lbvOUGSJeAFFR/UwftA2WaqCMg82dn5NLxq4G86JEAm5nwgCW7k+K4vdtDHYC4e93EAJ+U6C0xQxizWa98A8KhKdBh5dgTASzK+kGwU1RG6TfIY/yVOMufsBYDnVMOFNl6PaQ2AZ9XkWGOnaqa/rLErATzvpvF8GaF7FsHP9lbIdD3psWuBKTPfKugupT9IGCcIgue6KV76h0gioCIWKMRj9mPG3TVLr8LRlQ3G11e5hKEE3CuBTWeEE9NRJ4FbVjcYX0fZNpAAy/YxOWrKEW4R2/cJz0r4Qmayzvjsu9+7eLFTYv8LH5AvIudYePxAVvP3SHclFPOZFE3HYCIgEZAISAQkAhIBiYBEQCIgEbA0yr9Do0z4QYUAlQAAAABJRU5ErkJggg==",
    ammo = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAADqUlEQVR42u2aS2sVMRTHf5mZtj6qrX1I8YUgaltRxI3gpgv3bsQX+ADBryCiuPAbuBF3LkT8COLagisRFETQlVAXgiK1aFvb3uPintB4ufc2ycyUQnMgzB1ukv/JPycnmZNjRITNLBmbXBIBiYBEQCKgKjHan6lR38oxigoVEy3ue9WDrxwjq8iKBDgAPAaG9D2r2FIFGFGM/ZVhiEiZkulzTETeSlNeiciAiBgtZTFsHwMiMq0Yb0Rkd4sOUaWsYpmI7BSR16rYgj5fiEiviOQlSTDaR5+IvGzBmBaRftXBrDcBVjFE5Lkq9Lfl+VD/z0sQYNs+6oDxtCxGWcVuqSJLsioN5/1cCQVtm/MORsPBsRjXy5BgIj6GrEPaC7wHBto41IZ66S/ASeCXvjcCMYaAd8CeNk7PYnwHTgDfAjFK7QICPAB2dfDGGbACHARuax0TgXFXiW50wGgAo8D92C0x1AIs6CHgA9Dr7Mmt4s7QUeCn595tMcaAj2phnbY829dvYAKYcdrXYgF2oDeBPmeQ3QYyClwJwLN1rgGDHWbf1acB9AM3ukxGJQQYNese4EIAmACXHatYS1a034ueZm11uATk2r4WAmzdM8Bhz5OYPbefdtoYD+d3XJ2n8cQAOAac0t95XRYAMOXMlK/V9Drtuiln/zur3ykrnla2rGOZCh1XCAHWfCcjvDnAeADGeEtbXxkPWGpBBFhnUzgEZIGWM+nM1lrrfyLQoVldJhyrq2UX6FWvHqKcrTfm4Jku9YoIDByMvpC2MQRsi9w6B5xzw1oxiv4SGEWdJ8GtJYIovsoVwPZIC9jitK31IBQjecSyiYkaFZs9KCopKpwISAQkAhIBiYBEQCIgEZAISAQkAhIBiYBEAFWnyCxpkYCLEUP3YChtwtwxGEt1E5CxehscKiOegzFal8iwW1YHATbKMgvco3k9FioLWjpFbcSpd4dmfC/GOmdDIkNmsydLF3UHHdvMkI/0lMBYDokLJgsITFIcBp7o+gzx0BkwB1wF5ln77uEZsIPu+QftMOZp5i788E2k9LUA4+QFzZQwzWFW84WkA8ZOHUDsUtsHfPUloIiIuc/RvB4L3aNnPdemaN3BCIw/ofcCReQNTx6hXL7BMNJROBEQuQSE/9PWfU+RssEwSvkAE3HTm28wjOhdYDHSQS0G4CxGfg0uhlpB6Ekwp5nulgcC2bydTx4JTBlwpATG55AcoXQUXuedo7GBMJIFpHNAIiARwD8ArPFkhkO0iwAAAABJRU5ErkJggg==",
    ring = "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",
    ring2 = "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",
}
]=])

