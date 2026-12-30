-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_theme.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Thème Keisatsu : mêmes conventions que l'UI Gestion du village (RNDX,
-- Poppins, scale 1920x1080, refonts à OnScreenSizeChanged), accent or
-- "lanterne de poste" pour l'identité police.

local RNDX = include("rndx.lua")

ARK_POLICE_UI = ARK_POLICE_UI or {}
local UI = ARK_POLICE_UI

UI.RNDX = RNDX
UI.Draw   = RNDX.Draw
UI.Out    = RNDX.DrawOutlined
UI.Shadow = RNDX.DrawShadows
UI.NO_BL, UI.NO_BR, UI.NO_TL, UI.NO_TR = RNDX.NO_BL, RNDX.NO_BR, RNDX.NO_TL, RNDX.NO_TR

local baseW, baseH = 1920, 1080

-- Facteur de confort : l'UI Keisatsu est plus grande que la maquette 1920x1080
-- (textes et panneaux). Un seul point de réglage, tout suit proportionnellement.
UI.SCALE = 1.22

local scaleX, scaleY = ScrW() / baseW * UI.SCALE, ScrH() / baseH * UI.SCALE
function UI.RSX(v) return v * scaleX end
function UI.RSY(v) return v * scaleY end
function UI.RFS(v) return v * math.min(scaleX, scaleY) end

UI.BG_OVERLAY   = Color(0, 0, 0, 190)
UI.PANEL_BG     = Color(19, 24, 33)
UI.PANEL_INNER  = Color(22, 28, 38)
UI.CARD_BG      = Color(26, 33, 45)
UI.CARD_HOVER   = Color(34, 43, 58)
UI.INPUT_BG     = Color(13, 17, 24)

UI.ACCENT       = Color(232, 168, 72)    -- or lanterne
UI.ACCENT_HOVER = Color(244, 190, 112)
UI.ACCENT_DIM   = Color(232, 168, 72, 55)

UI.TEXT_WHITE   = Color(232, 238, 246)
UI.TEXT_GRAY    = Color(146, 160, 181)
UI.TEXT_DIM     = Color(97, 110, 131)

UI.GOLD         = Color(255, 199, 88)
UI.DANGER       = Color(198, 70, 70)
UI.DANGER_HOVER = Color(226, 84, 84)
UI.SUCCESS      = Color(68, 170, 106)
UI.SUCCESS_HOVER= Color(76, 189, 118)
UI.INFO         = Color(86, 152, 230)
UI.ONLINE       = Color(80, 200, 80)

UI.BORDER       = Color(44, 55, 74)
UI.SCROLL_GRIP  = Color(232, 168, 72, 150)

-- Couleur par statut de dossier / rang.
UI.StatusColor = {
    open          = UI.INFO,
    investigating = UI.GOLD,
    solved        = UI.SUCCESS,
    dismissed     = UI.TEXT_DIM,
}
UI.RankColor = {
    chef       = UI.GOLD,
    lieutenant = UI.ACCENT,
    officier   = UI.INFO,
    recrue     = UI.TEXT_GRAY,
}

-- Largeurs de pastilles memoisees par police puis par texte (voir UI.DrawPill).
-- Declare ici pour etre vide par le hook de rescale plus bas.
local _pillCache = {}

local function RefreshFonts()
    local RFS = UI.RFS
    surface.CreateFont("ArkPolice_Title",   { font = "Chinese Rocks Rg",  size = RFS(42), weight = 500, antialias = true })
    surface.CreateFont("ArkPolice_Big",     { font = "Poppins SemiBold",  size = RFS(25), weight = 600, antialias = true })
    surface.CreateFont("ArkPolice_Section", { font = "Poppins SemiBold",  size = RFS(20), weight = 600, antialias = true })
    surface.CreateFont("ArkPolice_Name",    { font = "Poppins SemiBold",  size = RFS(22), weight = 600, antialias = true })
    surface.CreateFont("ArkPolice_Body",    { font = "Poppins",           size = RFS(18), weight = 500, antialias = true })
    surface.CreateFont("ArkPolice_Button",  { font = "Poppins SemiBold",  size = RFS(19), weight = 600, antialias = true })
    surface.CreateFont("ArkPolice_Small",   { font = "Poppins",           size = RFS(15), weight = 500, antialias = true })
    surface.CreateFont("ArkPolice_Quota",   { font = "Poppins SemiBold",  size = RFS(30), weight = 700, antialias = true })
    surface.CreateFont("ArkPolice_Input",   { font = "Poppins",           size = RFS(19), weight = 400, antialias = true })
    surface.CreateFont("ArkPolice_HUD",     { font = "Chinese Rocks Rg",  size = RFS(28), weight = 500, antialias = true })
end
RefreshFonts()

hook.Add("OnScreenSizeChanged", "ARK_Police_Rescale", function()
    scaleX, scaleY = ScrW() / baseW * UI.SCALE, ScrH() / baseH * UI.SCALE
    RefreshFonts()
    -- Les largeurs memoisees incluent le padding RSX et la taille des polices :
    -- fausses des que la resolution change.
    _pillCache = {}
end)

function UI.NewLerp()
    local c = Color(0, 0, 0, 255)
    return function(t, from, to)
        c.r = from.r + (to.r - from.r) * t
        c.g = from.g + (to.g - from.g) * t
        c.b = from.b + (to.b - from.b) * t
        c.a = (from.a or 255) + ((to.a or 255) - (from.a or 255)) * t
        return c
    end
end

function UI.MakeButton(parent, text, baseCol, hoverCol, font)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetCursor("hand")
    btn._anim = 0
    local lerp = UI.NewLerp()
    btn.Paint = function(self, w, h)
        local enabled = self:IsEnabled()
        self._anim = Lerp(FrameTime() * 12, self._anim, (enabled and self:IsHovered()) and 1 or 0)
        local col = lerp(self._anim, baseCol or UI.CARD_BG, hoverCol or UI.ACCENT)
        if not enabled then col = Color(col.r, col.g, col.b, 60) end
        UI.Draw(8, 0, 0, w, h, col)
        draw.SimpleText(self.drawText or text, font or "ArkPolice_Button", w / 2, h / 2,
            enabled and UI.TEXT_WHITE or UI.TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return btn
end

function UI.StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(UI.RSX(6))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(self, w, h)
        UI.Draw(w * 0.5, 0, 0, w, h, self:IsHovered() and UI.ACCENT or UI.SCROLL_GRIP)
    end
end

-- Zone de saisie stylisée (fond + focus animé). Retourne (panel, entry).
function UI.MakeEntry(parent, placeholder, multiline)
    local pnl = vgui.Create("DPanel", parent)
    pnl._anim = 0
    local lerp = UI.NewLerp()
    pnl.Paint = function(self, w, h)
        local focused = IsValid(self.Entry) and self.Entry:HasFocus()
        self._anim = Lerp(FrameTime() * 10, self._anim, focused and 1 or 0)
        UI.Draw(8, 0, 0, w, h, UI.INPUT_BG)
        UI.Out(8, 0, 0, w, h, lerp(self._anim, UI.BORDER, UI.ACCENT), 1)
        if not focused and self.Entry:GetValue() == "" then
            draw.SimpleText(placeholder or "", "ArkPolice_Input", UI.RSX(14),
                multiline and UI.RSY(16) or h / 2, UI.TEXT_DIM, TEXT_ALIGN_LEFT,
                multiline and TEXT_ALIGN_CENTER or TEXT_ALIGN_CENTER)
        end
    end
    local entry = vgui.Create("DTextEntry", pnl)
    entry:Dock(FILL)
    entry:DockMargin(UI.RSX(12), UI.RSY(6), UI.RSX(10), UI.RSY(6))
    entry:SetFont("ArkPolice_Input")
    entry:SetTextColor(UI.TEXT_WHITE)
    entry:SetCursorColor(UI.TEXT_WHITE)
    entry:SetDrawBackground(false)
    entry:SetDrawBorder(false)
    if multiline then entry:SetMultiline(true) end
    pnl.Entry = entry
    return pnl, entry
end

-- Frame standard Keisatsu : blur + ombre + header or + bouton close.
-- Retourne (frame, contentPanel).
function UI.Frame(title, subtitle, fw, fh)
    local RSX, RSY = UI.RSX, UI.RSY
    local headerH = RSY(94)
    -- Jamais plus grand que l'écran (petites résolutions).
    fw = math.min(fw, ScrW() - UI.RSX(40))
    fh = math.min(fh, ScrH() - UI.RSY(40))

    local fr = vgui.Create("DFrame")
    fr:SetSize(fw, fh)
    fr:Center()
    fr:SetTitle("")
    fr:MakePopup()
    fr:SetDraggable(false)
    fr:ShowCloseButton(false)
    fr:SetDeleteOnClose(true)
    fr._anim = 0
    fr.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, 1)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime or SysTime())
        UI.Shadow(16, 0, 0, w, h, Color(0, 0, 0, 235 * self._anim), 32, 48)
        UI.Draw(16, 0, 0, w, h, UI.PANEL_BG)
        UI.Draw(16, 0, 0, w, headerH, UI.ACCENT_DIM, UI.NO_BL + UI.NO_BR)
        surface.SetDrawColor(UI.ACCENT)
        surface.DrawRect(0, headerH - 2, w, 2)
        draw.SimpleText(title or "KEISATSU", "ArkPolice_Title", RSX(30), RSY(34), UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if subtitle then
            draw.SimpleText(subtitle, "ArkPolice_Body", RSX(32), RSY(68), UI.GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local close = vgui.Create("DButton", fr)
    close:SetText("")
    close:SetCursor("hand")
    close:SetSize(RSY(42), RSY(42))
    close:SetPos(fw - RSY(42) - RSX(24), RSY(26))
    close._anim = 0
    local closeLerp = UI.NewLerp()
    close.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        UI.Draw(8, 0, 0, w, h, closeLerp(self._anim, UI.CARD_BG, UI.DANGER))
        local pad = RSY(12)
        surface.SetDrawColor(UI.TEXT_WHITE)
        surface.DrawLine(pad, pad, w - pad, h - pad)
        surface.DrawLine(w - pad, pad, pad, h - pad)
    end
    close.DoClick = function()
        fr:AlphaTo(0, 0.15, 0, function() if IsValid(fr) then fr:Close() end end)
    end

    local content = vgui.Create("EditablePanel", fr)
    content:SetPos(RSX(20), headerH + RSY(14))
    content:SetSize(fw - RSX(40), fh - headerH - RSY(14) - RSY(18))

    -- ECHAP FERME LA FENETRE, ET N'OUVRE PAS LE MENU. ECHAP n'atteint jamais le
    -- VGUI : le moteur consomme la touche avant le routage clavier des panneaux.
    -- On passe donc par le contrat du serveur (ARK_UI.PrendreEchap). Un seul
    -- branchement ici couvre les sept ecrans de Keisatsu, qui sortent tous de
    -- cette fabrique.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(fr, function(pnl) pnl:Close() end)
    end

    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.25)
    return fr, content
end

-- ── Sélecteur de personnage ────────────────────────────────────────────────
-- Une liste déroulante ne tient pas : un village compte des centaines de
-- personnages. Fenêtre dédiée avec recherche serveur, dans le style de
-- l'onglet Membres du bureau (nom, grade, dernière connexion).

-- Retourne (texte, couleur) de la dernière connexion. Le serveur envoie déjà le
-- libellé (en ligne, ou le jour de la dernière venue) : ni SteamID ni
-- horodatage exact ne quittent le serveur.
function UI.LastSeen(online, lastSeen)
    if online then return "En ligne", UI.ONLINE end
    if isstring(lastSeen) and lastSeen ~= "" then return lastSeen, UI.TEXT_GRAY end
    return "Jamais vu", UI.TEXT_DIM
end

-- opts : { title, subtitle, localTitle, localEntries = { {charId, name, sub} },
--          onSearch = function(text), onPick = function(charId, name) }
-- Le panneau retourné expose :SetResults(rows) pour les résultats serveur.
function UI.PickMember(opts)
    local RSX, RSY = UI.RSX, UI.RSY
    local fw, fh = RSX(660), RSY(720)
    local fr, content = UI.Frame(opts.title or "SÉLECTION", opts.subtitle, fw, fh)

    local searchPnl, searchEntry = UI.MakeEntry(content, "Rechercher un ninja...", false)
    searchPnl:Dock(TOP)
    searchPnl:SetTall(RSY(44))
    searchPnl:DockMargin(0, 0, 0, RSY(8))

    local info = vgui.Create("DLabel", content)
    info:Dock(TOP); info:SetTall(RSY(22)); info:DockMargin(RSX(4), 0, 0, RSY(6))
    info:SetFont("ArkPolice_Small"); info:SetTextColor(UI.TEXT_DIM)
    info:SetText("Personnages vivants du village (les persos d'animation sont exclus).")

    local scroll = vgui.Create("DScrollPanel", content)
    scroll:Dock(FILL)
    UI.StyleScroll(scroll)

    local results = nil

    local function Row(charId, name, sub, seenTxt, seenCol, accent)
        local btn = scroll:Add("DButton")
        btn:Dock(TOP); btn:SetTall(RSY(58)); btn:DockMargin(0, 0, RSX(6), RSY(6))
        btn:SetText(""); btn:SetCursor("hand"); btn._anim = 0
        local lerp = UI.NewLerp()
        btn.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            UI.Draw(10, 0, 0, w, h, lerp(self._anim, UI.CARD_BG, UI.CARD_HOVER))
            if accent then UI.Draw(10, 0, 0, RSX(3), h, accent, UI.NO_TR + UI.NO_BR) end
            draw.SimpleText(name, "ArkPolice_Name", RSX(16), h / 2 - RSY(11),
                UI.TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sub or "", "ArkPolice_Small", RSX(16), h / 2 + RSY(12),
                UI.TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if seenTxt then
                draw.SimpleText(seenTxt, "ArkPolice_Body", w - RSX(14), h / 2 - RSY(10),
                    seenCol or UI.TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText("dernière connexion", "ArkPolice_Small", w - RSX(14), h / 2 + RSY(12),
                    UI.TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        btn.DoClick = function()
            surface.PlaySound("ui/buttonclick.wav")
            if opts.onPick then opts.onPick(charId, name) end
            if IsValid(fr) then fr:Close() end
        end
        return btn
    end

    local function Header(text)
        local l = scroll:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(28)); l:DockMargin(RSX(4), RSY(4), 0, RSY(4))
        l:SetFont("ArkPolice_Section"); l:SetTextColor(UI.ACCENT); l:SetText(text)
    end

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local locals = opts.localEntries or {}
        if #locals > 0 then
            Header(opts.localTitle or "Déjà en poste")
            for _, e in ipairs(locals) do
                Row(e.charId, e.name, e.sub, nil, nil, UI.GOLD)
            end
            Header("Autres membres du village")
        end

        if not results then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(34)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM); l:SetText("Recherche...")
            return
        end
        if #results == 0 then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(34)); l:DockMargin(RSX(4), 0, 0, 0)
            l:SetFont("ArkPolice_Body"); l:SetTextColor(UI.TEXT_DIM)
            l:SetText("Aucun résultat. Affinez la recherche.")
            return
        end
        for _, c in ipairs(results) do
            local seenTxt, seenCol = UI.LastSeen(c.online, c.last_seen)
            Row(tonumber(c.ark_char_id) or 0, tostring(c.ark_firstname or "?"),
                ARK_GetGradeLabel and ARK_GetGradeLabel(c.ark_grade) or tostring(c.ark_grade or ""),
                seenTxt, seenCol)
        end
    end

    -- Recherche relancée à la frappe, débouncée (le serveur throttle aussi).
    -- Le Think vit sur le panneau de saisie : DFrame:Think gère son propre
    -- déplacement, on ne l'écrase pas.
    local nextSearch, pending = 0, nil
    local function Fire(txt)
        nextSearch, pending = 0, nil
        results = nil
        Build()
        if opts.onSearch then opts.onSearch(txt or "") end
    end
    searchEntry.OnValueChange = function(_, txt)
        pending = txt
        nextSearch = CurTime() + 0.35
    end
    searchEntry.OnEnter = function(self) Fire(self:GetValue()) end
    searchPnl.Think = function()
        if pending and nextSearch > 0 and CurTime() >= nextSearch then
            Fire(pending)
        end
    end

    function fr:SetResults(rows)
        results = rows or {}
        Build()
    end

    Build()
    if opts.onSearch then opts.onSearch("") end
    searchEntry:RequestFocus()
    return fr
end

-- Pastille de statut dessinée dans un Paint (largeur mémoïsée par texte).
-- Cache imbriqué police -> texte : pas de concaténation de clé par appel.
-- Fond : scratch muté en place, RNDX lit la couleur immédiatement.
local _pillCol = Color(0, 0, 0, 40)
function UI.DrawPill(text, font, x, y, col, alignRight)
    local byFont = _pillCache[font]
    if not byFont then
        byFont = {}
        _pillCache[font] = byFont
    end
    local wCached = byFont[text]
    if not wCached then
        surface.SetFont(font)
        local tw = surface.GetTextSize(text)
        wCached = tw + UI.RSX(20)
        byFont[text] = wCached
    end
    local h = UI.RSY(24)
    local px = alignRight and (x - wCached) or x
    _pillCol.r, _pillCol.g, _pillCol.b = col.r, col.g, col.b
    UI.Draw(h / 2, px, y, wCached, h, _pillCol)
    draw.SimpleText(text, font, px + wCached / 2, y + h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return wCached
end

