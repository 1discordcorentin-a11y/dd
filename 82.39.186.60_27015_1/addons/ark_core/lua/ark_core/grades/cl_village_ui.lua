-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/grades/cl_village_ui.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(0, 0, 0, 235) }

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_Out    = RNDX.DrawOutlined
local RNDX_Shadow = RNDX.DrawShadows
local RNDX_NO_BL  = RNDX.NO_BL
local RNDX_NO_BR  = RNDX.NO_BR
local RNDX_NO_TL  = RNDX.NO_TL
local RNDX_NO_TR  = RNDX.NO_TR

local baseW, baseH = 1920, 1080
local scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end
local function RFS(v) return v * math.min(scaleX, scaleY) end

local BG_OVERLAY   = Color(0, 0, 0, 190)
local PANEL_BG     = Color(15, 22, 30)
local PANEL_INNER  = Color(20, 29, 39)
local CARD_BG      = Color(26, 37, 49)
local CARD_HOVER   = Color(34, 48, 63)
local INPUT_BG     = Color(12, 18, 25)
local HEAD_BG      = Color(12, 18, 25)

local ACCENT       = Color(64, 142, 224)
local ACCENT_HOVER = Color(92, 168, 245)
local ACCENT_DIM   = Color(64, 142, 224, 55)

local TEXT_WHITE   = Color(232, 239, 248)
local TEXT_GRAY    = Color(150, 165, 182)
local TEXT_DIM     = Color(98, 112, 130)

local GOLD         = Color(255, 199, 88)
local DANGER       = Color(180, 58, 58)
local DANGER_HOVER = Color(214, 76, 76)
local SUCCESS      = Color(70, 170, 90)
local SUCCESS_HOVER= Color(88, 196, 112)
local ONLINE       = Color(80, 200, 80)

local BORDER       = Color(42, 56, 72)
local SCROLL_GRIP  = Color(64, 142, 224, 150)

local function RefreshFonts()
    surface.CreateFont("ArkVillage_Title",   { font = "Poppins SemiBold", size = RFS(33), weight = 600, antialias = true })
    surface.CreateFont("ArkVillage_Sub",     { font = "Poppins",          size = RFS(17), weight = 500, antialias = true })
    surface.CreateFont("ArkVillage_Section", { font = "Poppins SemiBold", size = RFS(18), weight = 600, antialias = true })
    surface.CreateFont("ArkVillage_Name",    { font = "Poppins SemiBold", size = RFS(20), weight = 600, antialias = true })
    surface.CreateFont("ArkVillage_Grade",   { font = "Poppins",          size = RFS(16), weight = 500, antialias = true })
    surface.CreateFont("ArkVillage_Button",  { font = "Poppins SemiBold", size = RFS(17), weight = 600, antialias = true })
    surface.CreateFont("ArkVillage_Search",  { font = "Poppins",          size = RFS(18), weight = 400, antialias = true })
    surface.CreateFont("ArkVillage_Small",   { font = "Poppins",          size = RFS(14), weight = 500, antialias = true })
    surface.CreateFont("ArkVillage_Quota",   { font = "Poppins SemiBold", size = RFS(28), weight = 700, antialias = true })
    surface.CreateFont("ArkVillage_Big",     { font = "Poppins SemiBold", size = RFS(23), weight = 600, antialias = true })
    -- dossier des forces spéciales : tampon et mention « CONFIDENTIEL »
    surface.CreateFont("ArkVillage_Tampon",  { font = "Poppins SemiBold", size = RFS(40), weight = 700, antialias = true })
    surface.CreateFont("ArkVillage_Mention", { font = "Poppins SemiBold", size = RFS(13), weight = 600, antialias = true })
end
RefreshFonts()

hook.Add("OnScreenSizeChanged", "ARK_Village_Rescale", function()
    scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
    RefreshFonts()
end)

local function NewLerp()
    local c = Color(0, 0, 0, 255)
    return function(t, from, to)
        c.r = from.r + (to.r - from.r) * t
        c.g = from.g + (to.g - from.g) * t
        c.b = from.b + (to.b - from.b) * t
        c.a = (from.a or 255) + ((to.a or 255) - (from.a or 255)) * t
        return c
    end
end

local function MakeButton(parent, text, baseCol, hoverCol, font)
    local btn = vgui.Create("DButton", parent)
    btn:SetText("")
    btn:SetCursor("hand")
    btn._anim = 0
    local lerp = NewLerp()
    btn.Paint = function(self, w, h)
        local enabled = self:IsEnabled()
        self._anim = Lerp(FrameTime() * 12, self._anim, (enabled and self:IsHovered()) and 1 or 0)
        local col = lerp(self._anim, baseCol, hoverCol)
        if not enabled then col = Color(col.r, col.g, col.b, 60) end
        RNDX_Draw(8, 0, 0, w, h, col)
        draw.SimpleText(self.drawText or text, font or "ArkVillage_Button", w / 2, h / 2,
            enabled and TEXT_WHITE or TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return btn
end

local function StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(RSX(6))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(self, w, h)
        RNDX_Draw(w * 0.5, 0, 0, w, h, self:IsHovered() and ACCENT or SCROLL_GRIP)
    end
end

-- ── Dossier des forces spéciales (18/11/2026) ─────────────────────────────
-- Le chef des forces spéciales ne se nomme qu'au Kage (catégorie « Force
-- spéciale », plus bas). Pour tout autre, un dossier scellé : le serveur ne
-- lui envoie ni chef ni effectif (ark_forces_speciales, ArkFS_KageInfo).
-- Déclaré ici, avant le menu : le bouton « Force spéciale » de la barre de
-- gauche s'en sert aussi.
local SECRET_ROUGE     = Color(206, 52, 52)
local SECRET_ROUGE_DIM = Color(206, 52, 52, 90)
local SECRET_VOILE     = Color(206, 52, 52, 16)
local SECRET_FOND      = Color(24, 17, 20)
local SECRET_BANDEAU   = Color(58, 18, 22)
local SECRET_SURVOL    = Color(46, 30, 35)
local SECRET_CENSURE   = Color(6, 5, 6)
local SECRET_MOT       = Color(98, 112, 130, 70)
-- lignes caviardées du dossier : largeur relative de la barre noire
local CENSURE_HAUT = { 0.62, 0.41, 0.74 }
local CENSURE_BAS  = { 0.53, 0.68, 0.29 }

-- Tampon encré et sceau des forces spéciales (contenu Workshop), chargés une
-- fois. Tampon absent (item pas encore à jour) : on retombe sur le tampon dessiné.
local TAMPON_MAT    = Material("slayn/arkaia/arkaia_fs/arkaia_fs_tampon_confidentiel.png", "smooth mips")
local TAMPON_OK     = not TAMPON_MAT:IsError()
local TAMPON_RATIO  = 340 / 1024          -- hauteur / largeur de l'image
local TAMPON_ANGLE  = -9                  -- degrés, comme un coup de tampon donné à la main
local TAMPON_COS    = math.cos(math.rad(math.abs(TAMPON_ANGLE)))
local TAMPON_SIN    = math.sin(math.rad(math.abs(TAMPON_ANGLE)))
local TAMPON_DUREE  = 0.18                -- s : le tampon tombe (1,25 -> 1) et s'encre (0 -> opaque)
local TAMPON_SON    = "slayn/arkaia/arkaia_fs/arkaia_fs_marque.wav"
local SCEAU_MAT     = Material("slayn/arkaia/arkaia_fs/arkaia_fs_sceau")
local SCEAU_OK      = not SCEAU_MAT:IsError()
local SCEAU_ALPHA   = 32                  -- filigrane : à peine visible
local tamponSonPour = nil                 -- le coup de tampon déjà joué (un son par ouverture)
local TAMPON_ENCRE  = Color(206, 52, 52)  -- tampon dessiné : couleur dont l'alpha suit l'animation

local CONF_LETTRES = { "C", "O", "N", "F", "I", "D", "E", "N", "T", "I", "E", "L" }
local confMesures  = {}   -- [police] = { echelle, largeurs = {}, total, haut }

-- Largeurs des lettres mesurées une fois par police et par échelle d'écran :
-- le dessin, appelé à chaque image, n'alloue rien.
local function MesureConfidentiel(police)
    local ech = math.min(scaleX, scaleY)
    local m = confMesures[police]
    if m and m.echelle == ech then return m end
    m = { echelle = ech, largeurs = {}, total = 0, haut = 0 }
    surface.SetFont(police)
    for i = 1, #CONF_LETTRES do
        local lw, lh = surface.GetTextSize(CONF_LETTRES[i])
        m.largeurs[i] = lw
        m.total = m.total + lw
        if lh > m.haut then m.haut = lh end
    end
    confMesures[police] = m
    return m
end

local function LargeurConfidentiel(police, espace)
    local m = MesureConfidentiel(police)
    return m.total + espace * (#CONF_LETTRES - 1), m.haut
end

-- « CONFIDENTIEL » en capitales espacées, comme une mention de dossier.
-- x = bord gauche, y = centre vertical.
local function DessinerConfidentiel(police, x, y, espace, col)
    local m = MesureConfidentiel(police)
    for i = 1, #CONF_LETTRES do
        draw.SimpleText(CONF_LETTRES[i], police, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + m.largeurs[i] + espace
    end
end

-- Cadenas dessiné : anse en arc (le bas est caché par le corps), puis corps plein.
-- x, y = coin haut gauche, t = hauteur ; largeur = t * 0.78. trou = couleur de la serrure (option).
local function DessinerCadenas(x, y, t, col, trou)
    local cw, ch = t * 0.78, t * 0.56
    local aw = t * 0.5
    local ep = math.max(2, math.floor(t * 0.13))
    RNDX_Out(aw * 0.5, x + (cw - aw) * 0.5, y, aw, t * 0.64, col, ep)
    RNDX_Draw(math.max(1, t * 0.12), x, y + t - ch, cw, ch, col)
    if trou then
        RNDX_Draw(ep * 0.5, x + (cw - ep) * 0.5, y + t - ch * 0.72, ep, ch * 0.42, trou)
    end
end

-- Une ligne caviardée : un mot grisé, puis la barre noire qui cache la suite.
local function LigneCaviardee(x, y, largeur, frac)
    local lh = RSY(12)
    RNDX_Draw(3, x, y, RSX(58), lh, SECRET_MOT)
    RNDX_Draw(3, x + RSX(70), y - RSY(2), math.max(RSX(20), (largeur - RSX(70)) * frac), lh + RSY(4), SECRET_CENSURE)
end

local mainFrame         = nil
local selectedMember    = nil
local allMembers        = {}
local currentView       = "members"
local activeGradeFilter = nil
local currentFaction    = nil
local isLoading         = false

local _membersCallback = nil
local _quotasCallback  = nil

-- Snapshot membres garde par faction avec son CRC : le serveur ne renvoie
-- les ~37KB (apparences des portraits) que si le contenu a change — sinon
-- une reponse "a jour" de quelques octets et on re-affiche depuis ce cache.
local MembersSnapshot = {}   -- [faction] = { crc = n, members = t }
local _lastRequestedFaction = nil

local function RequestMembers(faction)
    _lastRequestedFaction = faction
    local snap = MembersSnapshot[faction]
    net.Start("ARK_Village_RequestMembers")
        net.WriteString(faction)
        net.WriteUInt(snap and snap.crc or 0, 32)
    net.SendToServer()
end

ARK_BIGNET.Receive("ARK_Village_SendMembers", function(payload)
    if not istable(payload) then return end
    local members = payload.members or payload
    if payload.crc and _lastRequestedFaction then
        MembersSnapshot[_lastRequestedFaction] = { crc = payload.crc, members = members }
    end
    if not IsValid(mainFrame) then return end
    isLoading = false
    if members and _membersCallback then
        _membersCallback(members)
    end
end)

net.Receive("ARK_Village_MembersUpToDate", function()
    local faction = net.ReadString()
    local snap = MembersSnapshot[faction]
    if not IsValid(mainFrame) then return end
    isLoading = false
    if snap and snap.members and _membersCallback then
        _membersCallback(snap.members)
    end
end)

net.Receive("ARK_Village_SendQuotas", function()
    if not IsValid(mainFrame) then return end
    local counts = net.ReadTable()
    isLoading = false
    if _quotasCallback then
        _quotasCallback(counts)
    end
end)

-- ── Sections + Accès ───────────────────────────────────────────────────────
local _sectionsCallback = nil
local _permsCallback    = nil
local sectionsData      = nil   -- { faction, canEdit, sections = { {key,label,head,members={cid}} } }
local permsData         = nil   -- { faction, canEditAccess, grid = { [grade]={ [cap]=bool } } }
local _rouleauxCallback = nil
local rouleauxData      = nil   -- { village, dispo, age, rouleaux = {{tech,key,lieu,max,qui,coffre,maitres}}, adverses = {{village,total,rouleaux}} }

-- mes capacités effectives, dérivées de la grille serveur (jamais de confiance
-- aveugle : le serveur revalide chaque action).
local function MyCap(capKey)
    local lp = LocalPlayer()
    if IsValid(lp) and lp:IsSuperAdmin() then return true end
    if not permsData or not permsData.grid then return false end
    local g = IsValid(lp) and lp:GetNWString("CharacterGrade", "") or ""
    local gp = permsData.grid[g]
    return gp and gp[capKey] == true
end

local function MemberById(charId)
    for _, m in ipairs(allMembers) do
        if tonumber(m.ark_char_id) == charId then return m end
    end
    return nil
end

local function MemberName(charId)
    local m = MemberById(charId)
    return m and m.ark_firstname or ("#" .. tostring(charId))
end

net.Receive("ARK_Village_SendSections", function()
    if not IsValid(mainFrame) then return end
    local faction = net.ReadString()
    local canEdit = net.ReadBool()
    local n = net.ReadUInt(8)
    local secs = {}
    for i = 1, n do
        local key   = net.ReadString()
        local label = net.ReadString()
        local head  = net.ReadUInt(32)
        local nm    = net.ReadUInt(16)
        local members = {}
        for j = 1, nm do members[j] = net.ReadUInt(32) end
        secs[i] = { key = key, label = label, head = head, members = members }
    end
    sectionsData = { faction = faction, canEdit = canEdit, sections = secs }
    if _sectionsCallback then _sectionsCallback() end
end)

net.Receive("ARK_Village_SendRouleaux", function()
    if not IsValid(mainFrame) then return end
    local n = net.ReadUInt(16)
    local t = util.JSONToTable(util.Decompress(net.ReadData(n) or "") or "")
    if not istable(t) then t = { dispo = false } end
    t.rouleaux = istable(t.rouleaux) and t.rouleaux or {}
    t.adverses = istable(t.adverses) and t.adverses or {}
    rouleauxData = t
    if _rouleauxCallback then _rouleauxCallback() end
end)

net.Receive("ARK_Village_SendPerms", function()
    if not IsValid(mainFrame) then return end
    local faction = net.ReadString()
    local canEditAccess = net.ReadBool()
    local grid = {}
    for _, g in ipairs(ARK_GRADES_ORDERED) do
        grid[g] = {}
        for _, c in ipairs(ARK_VILLAGE_CONFIG.Capabilities) do
            grid[g][c.key] = net.ReadBool()
        end
    end
    permsData = { faction = faction, canEditAccess = canEditAccess, grid = grid }
    if _permsCallback then _permsCallback() end
end)

local function IsPlayerOnline(steamID)
    for _, p in ipairs(player.GetAll()) do
        if p:SteamID() == steamID then return true end
    end
    return false
end

-- Derniere connexion (depuis sam_players.last_join, timestamp unix) + statut en ligne.
-- Retourne (texte, couleur).
local function LastSeen(m)
    if not m then return "—", TEXT_DIM end
    if m.ark_steamid and IsPlayerOnline(m.ark_steamid) then return "En ligne", ONLINE end
    local lj = tonumber(m.last_join)
    if lj and lj > 0 then return os.date("%d/%m/%Y", lj), TEXT_GRAY end
    return "Jamais vu", TEXT_DIM
end
local function LastSeenById(charId) return LastSeen(MemberById(charId)) end

local function DrawLoadingSpinner(panel)
    panel.SpinAngle = (panel.SpinAngle or 0) + FrameTime() * 220
    local cx, cy = panel:GetWide() / 2, panel:GetTall() / 2
    local r = RSX(18)
    local segments = 8
    for i = 0, segments - 1 do
        local angle = math.rad(panel.SpinAngle + (i / segments) * 360)
        local alpha = math.floor((i / segments) * 200 + 55)
        local x1 = cx + math.cos(angle) * r
        local y1 = cy + math.sin(angle) * r
        RNDX.DrawCircle(x1, y1, RSX(6), Color(ACCENT.r, ACCENT.g, ACCENT.b, alpha))
    end
    draw.SimpleText("Chargement...", "ArkVillage_Grade", cx, cy + r + RSY(18), TEXT_DIM, TEXT_ALIGN_CENTER)
end

function ARK_Village_OpenMenu(faction)
    if IsValid(mainFrame) then mainFrame:Remove() end
    selectedMember    = nil
    currentView       = "overview"
    activeGradeFilter = nil
    allMembers        = {}
    currentFaction    = faction
    isLoading         = false

    scaleX, scaleY = ScrW() / baseW, ScrH() / baseH

    local fw, fh = RSX(1200), RSY(800)
    local headerH = RSY(82)

    mainFrame = vgui.Create("DFrame")
    mainFrame:SetSize(fw, fh)
    mainFrame:Center()
    mainFrame:SetTitle("")
    mainFrame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(mainFrame, function(p) p:Remove() end)
    end
    mainFrame:SetDraggable(false)
    mainFrame:ShowCloseButton(false)
    mainFrame:SetDeleteOnClose(true)
    mainFrame._anim = 0

    mainFrame.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, 1)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime or SysTime())
        RNDX_Shadow(16, 0, 0, w, h, Color(0, 0, 0, 235 * self._anim), 32, 48)
        RNDX_Draw(16, 0, 0, w, h, PANEL_BG)

        RNDX_Draw(16, 0, 0, w, headerH, ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(ACCENT)
        surface.DrawRect(0, headerH - 2, w, 2)

        draw.SimpleText("Gestion du village", "ArkVillage_Title", RSX(30), RSY(30), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(faction:upper(), "ArkVillage_Sub", RSX(31), RSY(56), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", mainFrame)
    close:SetText("")
    close:SetCursor("hand")
    close:SetSize(RSY(36), RSY(36))
    close:SetPos(fw - RSY(36) - RSX(24), RSY(23))
    close._anim = 0
    local closeLerp = NewLerp()
    close.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, closeLerp(self._anim, CARD_BG, DANGER))
        local pad = RSY(12)
        surface.SetDrawColor(TEXT_WHITE)
        surface.DrawLine(pad, pad, w - pad, h - pad)
        surface.DrawLine(w - pad, pad, pad, h - pad)
    end
    close.DoClick = function()
        mainFrame:AlphaTo(0, 0.15, 0, function() if IsValid(mainFrame) then mainFrame:Close() end end)
    end

    local refreshBtn = MakeButton(mainFrame, "Actualiser", CARD_BG, ACCENT)
    refreshBtn:SetSize(RSX(130), RSY(36))
    refreshBtn:SetPos(close:GetX() - RSX(130) - RSX(14), RSY(23))
    refreshBtn.DoClick = function()
        if isLoading then return end
        allMembers = {}
        selectedMember = nil
        if IsValid(mainFrame) then mainFrame.RefreshContent() end
    end

    -- ── Navigation : sidebar verticale a gauche (scalable, labels complets) ──
    local sidebarW   = RSX(196)
    local sideX      = RSX(20)
    local sideY      = headerH + RSY(16)
    local sideH      = fh - headerH - RSY(16) - RSY(20)
    local sidebar = vgui.Create("EditablePanel", mainFrame)
    sidebar:SetPos(sideX, sideY); sidebar:SetSize(sidebarW, sideH)
    sidebar.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end

    local NAV = {
        { name = "overview", label = "Vue d'ensemble" },
        { name = "members",  label = "Membres" },
        { name = "planning", label = "Planning" },
        { name = "sanctions", label = "Sanctions" },
        { name = "formations", label = "Formations" },
        { name = "sections", label = "Sections" },
        -- toujours visible, même sans droit : le dossier existe aux yeux de
        -- tous, l'ouvrir montre « ACCÈS CONFIDENTIEL » (seul le Kage y entre)
        { name = "fs",       label = "Force spéciale", secret = true },
        { name = "access",   label = "Accès" },
        { name = "quotas",   label = "Quotas" },
        { name = "rouleaux", label = "Rouleaux" },
        { name = "police",   label = "Police" },
        { name = "barriere", label = "Barrière" },
    }
    local policeNavBtn = nil
    local barriereNavBtn = nil
    local sanctionsNavBtn = nil
    local planningNavBtn = nil
    local formationsNavBtn = nil

    -- Les boutons sont crees a la suite, puis REPOSITIONNES en fonction de ce
    -- qui est reellement visible (voir RelayoutNav plus bas).
    --
    -- Empiler les positions dans cette boucle marchait tant que le seul bouton
    -- masquable etait le dernier. Avec deux capacites optionnelles, un village
    -- qui accorde Barriere sans Police laissait un trou de 52 px la ou Police
    -- aurait du etre.
    local navBtns = {}
    for _, def in ipairs(NAV) do
        local nm, lbl = def.name, def.label
        local b = vgui.Create("DButton", sidebar)
        b:SetSize(sidebarW - RSX(20), RSY(46))
        navBtns[#navBtns + 1] = b
        -- Police et Barrière : masqués tant que la capacité n'est pas confirmée.
        if nm == "police" then
            policeNavBtn = b
            b:SetVisible(false)
        elseif nm == "barriere" then
            barriereNavBtn = b
            b:SetVisible(false)
        elseif nm == "sanctions" then
            sanctionsNavBtn = b
            b:SetVisible(false)
        elseif nm == "formations" then
            -- qui forme qui (droit « promote » : ceux qui font monter)
            formationsNavBtn = b
            b:SetVisible(false)
        elseif nm == "planning" then
            -- le planning de la semaine (ark_planning) : droit « planning »
            planningNavBtn = b
            b:SetVisible(false)
        end
        b:SetText(""); b:SetCursor("hand"); b._anim = 0
        local lerp = NewLerp()
        if def.secret then
            -- Force spéciale : liseré rouge et cadenas, il se distingue avant même le clic
            b.Paint = function(self, w, h)
                local active = currentView == nm
                self._anim = Lerp(FrameTime() * 12, self._anim, (active or self:IsHovered()) and 1 or 0)
                RNDX_Draw(8, 0, 0, w, h, active and SECRET_BANDEAU or lerp(self._anim, CARD_BG, SECRET_SURVOL))
                RNDX_Draw(8, 0, 0, RSX(3), h, active and SECRET_ROUGE or SECRET_ROUGE_DIM, RNDX_NO_TR + RNDX_NO_BR)
                draw.SimpleText(lbl, "ArkVillage_Button", RSX(20), h / 2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local t = RSY(15)
                DessinerCadenas(w - RSX(16) - t * 0.78, h / 2 - t * 0.5, t, active and SECRET_ROUGE or SECRET_ROUGE_DIM)
            end
        else
            b.Paint = function(self, w, h)
                local active = currentView == nm
                self._anim = Lerp(FrameTime() * 12, self._anim, (active or self:IsHovered()) and 1 or 0)
                RNDX_Draw(8, 0, 0, w, h, active and ACCENT or lerp(self._anim, CARD_BG, CARD_HOVER))
                if active then RNDX_Draw(8, 0, 0, RSX(3), h, GOLD, RNDX_NO_TR + RNDX_NO_BR) end
                draw.SimpleText(lbl, "ArkVillage_Button", RSX(20), h / 2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            if currentView == nm then
                if nm == "members" then activeGradeFilter = nil mainFrame.RefreshContent() end
                return
            end
            currentView = nm
            if nm == "members" then activeGradeFilter = nil end
            mainFrame.RefreshContent()
        end
    end

    -- Reempile les boutons visibles, sans trou. Rappelee des que les
    -- permissions arrivent : c'est a ce moment que Police et Barrière
    -- apparaissent ou non.
    local function RelayoutNav()
        local y = RSY(12)
        for _, b in ipairs(navBtns) do
            if IsValid(b) and b:IsVisible() then
                b:SetPos(RSX(10), y)
                y = y + RSY(52)
            end
        end
    end
    RelayoutNav()

    -- Bouton REPLI au bas de la sidebar (visible seulement si la capacite "repli")
    local repliBtn = MakeButton(sidebar, "⚠ REPLI", DANGER, DANGER_HOVER)
    repliBtn:SetSize(sidebarW - RSX(20), RSY(44))
    repliBtn:SetPos(RSX(10), sideH - RSY(44) - RSY(12))
    repliBtn:SetVisible(false)
    repliBtn.DoClick = function()
        Derma_Query("Ordonner un REPLI général à tout le village ?", "REPLI",
            "OUI, ALERTER", function()
                net.Start("ARK_Village_Repli") net.WriteString(faction) net.SendToServer()
            end, "ANNULER")
    end

    local content = vgui.Create("EditablePanel", mainFrame)
    content:SetPos(sideX + sidebarW + RSX(16), sideY)
    content:SetSize(fw - (sideX + sidebarW + RSX(16)) - RSX(20), sideH)

    mainFrame.RefreshContent = function()
        content:Clear()
        if currentView == "overview" then
            ShowOverviewView(content, faction)
        elseif currentView == "members" then
            ShowMembersView(content, faction)
        elseif currentView == "sections" then
            ShowSectionsView(content, faction)
        elseif currentView == "fs" then
            ShowForceSpecialeView(content, faction)
        elseif currentView == "access" then
            ShowAccessView(content, faction)
        elseif currentView == "rouleaux" then
            ShowRouleauxView(content, faction)
        elseif currentView == "sanctions" then
            if MyCap("sanction") then
                ShowSanctionsView(content, faction)
            else
                local l = vgui.Create("DLabel", content)
                l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
                l:SetTextColor(TEXT_DIM)
                l:SetText("Accès réservé au haut commandement (capacité Sanctions).")
            end
        elseif currentView == "formations" then
            if MyCap("promote") then
                ShowFormationsView(content, faction)
            else
                local l = vgui.Create("DLabel", content)
                l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
                l:SetTextColor(TEXT_DIM)
                l:SetText("Accès réservé à ceux qui font monter en grade.")
            end
        elseif currentView == "police" then
            -- Vue fournie par ark_police (cl_police_menu.lua). Gardes : addon
            -- absent du serveur, ou capacité "police" non accordée à ce grade.
            if ShowPoliceView and MyCap("police") then
                ShowPoliceView(content, faction)
            else
                local l = vgui.Create("DLabel", content)
                l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
                l:SetTextColor(TEXT_DIM)
                l:SetText(ShowPoliceView and "Accès réservé au haut commandement (capacité Police)."
                    or "Module police non chargé.")
            end
        elseif currentView == "planning" then
            -- Vue fournie par ark_planning (cl_planning_editeur.lua). Gardes :
            -- addon absent, ou capacité « planning » non accordée à ce grade.
            if ShowPlanningView and MyCap("planning") then
                ShowPlanningView(content, faction)
            else
                local l = vgui.Create("DLabel", content)
                l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
                l:SetTextColor(TEXT_DIM)
                l:SetText(ShowPlanningView and "Accès réservé au haut commandement (capacité Planning)."
                    or "Module planning non chargé.")
            end
        elseif currentView == "barriere" then
            -- Vue fournie par ark_barriere (cl_barriere_office.lua). Mêmes
            -- gardes que Police : addon absent, ou capacité non accordée.
            if ShowBarriereView and MyCap("barriere") then
                ShowBarriereView(content, faction)
            else
                local l = vgui.Create("DLabel", content)
                l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
                l:SetTextColor(TEXT_DIM)
                l:SetText(ShowBarriereView and "Accès réservé au haut commandement (capacité Barrière)."
                    or "Module barrière non chargé.")
            end
        else
            ShowQuotasView(content, faction)
        end
    end

    -- (Le bouton REPLI est désormais en bas de la sidebar, voir plus haut.)

    -- Réception des permissions : met à jour le bouton repli + rafraîchit
    -- l'onglet Accès s'il est ouvert.
    _permsCallback = function()
        if IsValid(repliBtn) then repliBtn:SetVisible(MyCap("repli")) end
        if IsValid(policeNavBtn) then policeNavBtn:SetVisible(ShowPoliceView ~= nil and MyCap("police")) end
        if IsValid(barriereNavBtn) then barriereNavBtn:SetVisible(ShowBarriereView ~= nil and MyCap("barriere")) end
        if IsValid(sanctionsNavBtn) then sanctionsNavBtn:SetVisible(MyCap("sanction")) end
        if IsValid(planningNavBtn) then planningNavBtn:SetVisible(ShowPlanningView ~= nil and MyCap("planning")) end
        if IsValid(formationsNavBtn) then formationsNavBtn:SetVisible(MyCap("promote")) end
        RelayoutNav()
        if IsValid(mainFrame) and (currentView == "access" or currentView == "police"
            or currentView == "barriere" or currentView == "sanctions" or currentView == "planning"
            or currentView == "formations") then
            mainFrame.RefreshContent()
        end
    end
    net.Start("ARK_Village_RequestPerms") net.WriteString(faction) net.SendToServer()

    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.3)
    mainFrame.RefreshContent()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VUE D'ENSEMBLE (dashboard) — calculé 100% client depuis les membres chargés
-- ═══════════════════════════════════════════════════════════════════════════
function ShowOverviewView(parent, faction)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    StyleScroll(scroll)

    local gradeIdx = {}
    for i, g in ipairs(ARK_GRADES_ORDERED or {}) do gradeIdx[g] = i end
    local chuninIdx = gradeIdx["chunin"] or 3

    local function Build()
        if not IsValid(scroll) then return end
        scroll:Clear()

        local byGrade, total, ranked = {}, 0, 0
        for _, m in ipairs(allMembers) do
            local g = m.ark_grade or "genin"
            byGrade[g] = (byGrade[g] or 0) + 1
            total = total + 1
            if (gradeIdx[g] or 0) >= chuninIdx then ranked = ranked + 1 end
        end

        local title = scroll:Add("DLabel"); title:Dock(TOP); title:SetTall(RSY(40))
        title:DockMargin(RSX(4), RSY(2), 0, RSY(4)); title:SetFont("ArkVillage_Big")
        title:SetTextColor(TEXT_WHITE); title:SetText("VUE D'ENSEMBLE — " .. faction:upper())

        local cards = scroll:Add("DPanel"); cards:Dock(TOP); cards:SetTall(RSY(94))
        cards:DockMargin(RSX(4), RSY(6), RSX(4), RSY(18)); cards.Paint = function() end
        local function StatCard(value, label, col)
            local c = vgui.Create("DPanel", cards)
            c.Paint = function(self, w, h)
                RNDX_Draw(10, 0, 0, w, h, CARD_BG)
                RNDX_Draw(10, 0, 0, w, RSY(3), col, RNDX_NO_BL + RNDX_NO_BR)
                draw.SimpleText(value, "ArkVillage_Quota", RSX(18), h / 2 - RSY(8), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(label, "ArkVillage_Small", RSX(18), h / 2 + RSY(20), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            return c
        end
        local c1 = StatCard(tostring(total),         "MEMBRES AU TOTAL",  ACCENT)
        local c2 = StatCard(tostring(ranked),        "GRADÉS (CHUNIN+)",  GOLD)
        local c3 = StatCard(tostring(total - ranked), "ASPIRANTS / GENIN", SUCCESS)
        cards.PerformLayout = function(self, w, h)
            local gap = RSX(12); local cw = (w - gap * 2) / 3
            c1:SetPos(0, 0);              c1:SetSize(cw, h)
            c2:SetPos(cw + gap, 0);       c2:SetSize(cw, h)
            c3:SetPos((cw + gap) * 2, 0); c3:SetSize(cw, h)
        end

        -- ── Terrains d'entraînement ────────────────────────────────────────
        -- Fermer ne barre pas l'accès : cela retire la protection. Terrain
        -- ouvert, un coup fatal déclenche un reset ; terrain fermé, on y meurt
        -- pour de bon. C'est une décision de commandement, d'où sa place ici.
        --
        -- Un terrain = une ligne = un bouton. Le village en a plusieurs et le Kage
        -- doit pouvoir en fermer un seul, l'autre, ou les deux — d'ou la liste
        -- plutot qu'un interrupteur unique.
        --
        -- Etat lu depuis ARK_ClientTrainingZones (systeme par zone, le meme que la
        -- commande SAM training_zone). Le serveur revalide de toute facon village
        -- et autorite a la reception.
        do
            local villageZones = {}
            local allZones = ARK_COORDS and ARK_COORDS.TrainingZones
                and ARK_COORDS.TrainingZones[game.GetMap()] or {}
            for _, z in ipairs(allZones) do
                if z.name and z.village == faction then
                    villageZones[#villageZones + 1] = z
                end
            end

            if #villageZones > 0 then
                local trTitle = scroll:Add("DLabel"); trTitle:Dock(TOP); trTitle:SetTall(RSY(28))
                trTitle:DockMargin(RSX(4), 0, 0, RSY(8)); trTitle:SetFont("ArkVillage_Section")
                trTitle:SetTextColor(TEXT_WHITE); trTitle:SetText("Terrains d'entraînement")

                local states = ARK_ClientTrainingZones or {}

                for i, zone in ipairs(villageZones) do
                    local zoneName = zone.name
                    local closed   = states[zoneName] == true
                    local isLast   = (i == #villageZones)

                    local card = scroll:Add("DPanel")
                    card:Dock(TOP); card:SetTall(RSY(72))
                    card:DockMargin(RSX(4), 0, RSX(4), isLast and RSY(16) or RSY(6))
                    card.Paint = function(self, w, h)
                        RNDX_Draw(10, 0, 0, w, h, CARD_BG)
                        draw.SimpleText(zoneName, "ArkVillage_Name",
                            RSX(18), h / 2 - RSY(10),
                            TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(closed
                                and "FERMÉ — les combats y sont réels : on peut y mourir."
                                or  "OUVERT — protection active : aucun coup n'y est fatal.",
                            "ArkVillage_Small", RSX(18), h / 2 + RSY(14),
                            closed and DANGER or SUCCESS, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end

                    local btn = MakeButton(card, closed and "ROUVRIR" or "FERMER",
                        closed and SUCCESS or DANGER,
                        closed and SUCCESS or DANGER_HOVER, "ArkVillage_Button")
                    btn:SetSize(RSX(180), RSY(44))
                    card.PerformLayout = function(self, w, h)
                        btn:SetPos(w - RSX(180) - RSX(16), (h - RSY(44)) / 2)
                    end
                    btn.DoClick = function()
                        Derma_Query(
                            closed and ("Rouvrir « " .. zoneName .. " » ?")
                                   or  ("Fermer « " .. zoneName .. " » ?\n" ..
                                        "Les combats qui s'y déroulent deviendront mortels."),
                            "TERRAIN D'ENTRAÎNEMENT",
                            closed and "OUI, ROUVRIR" or "OUI, FERMER", function()
                                net.Start("ARK_SetTrainingZoneStatus")
                                net.WriteString(zoneName)
                                net.WriteBool(not closed)
                                net.SendToServer()
                                timer.Simple(0.4, function()
                                    if IsValid(mainFrame) and mainFrame.RefreshContent then
                                        mainFrame.RefreshContent()
                                    end
                                end)
                            end,
                            "ANNULER"
                        )
                    end
                end
            end
        end

        local secTitle = scroll:Add("DLabel"); secTitle:Dock(TOP); secTitle:SetTall(RSY(28))
        secTitle:DockMargin(RSX(4), 0, 0, RSY(8)); secTitle:SetFont("ArkVillage_Section")
        secTitle:SetTextColor(TEXT_WHITE); secTitle:SetText("Répartition par grade")

        if total == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(36)); l:DockMargin(RSX(4), RSY(6), 0, 0)
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM)
            l:SetText(isLoading and "Chargement des données du village..." or "Aucun membre.")
        else
            local maxCount = 1
            for _, c in pairs(byGrade) do if c > maxCount then maxCount = c end end
            for _, g in ipairs(ARK_GRADES_ORDERED or {}) do
                local cnt = byGrade[g] or 0
                if cnt > 0 then
                    local frac = cnt / maxCount
                    local row = scroll:Add("DPanel"); row:Dock(TOP); row:SetTall(RSY(34)); row:DockMargin(RSX(4), 0, RSX(4), RSY(6))
                    row.Paint = function(self, w, h)
                        RNDX_Draw(8, 0, 0, w, h, PANEL_INNER)
                        local barX   = RSX(170)
                        local barMax = w - barX - RSX(54)
                        RNDX_Draw(6, barX, h / 2 - RSY(7), math.max(barMax * frac, RSX(3)), RSY(14), ACCENT)
                        draw.SimpleText(ARK_GetGradeLabel(g), "ArkVillage_Grade", RSX(16), h / 2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                        draw.SimpleText(tostring(cnt), "ArkVillage_Name", w - RSX(16), h / 2, GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                    end
                end
            end
        end
    end

    _membersCallback = function(members)
        allMembers = members or allMembers or {}
        Build()
    end

    isLoading = true
    RequestMembers(faction)
    Build()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ROULEAUX — TRAÇABILITÉ (refaite le 23/11/2026, Slayn)
--   • votre village     → chaque rouleau : où il est (sac d'un ninja, coffre du
--     village, coffre de clan, compte en banque), et qui au village maîtrise déjà
--     la technique ; vue « par rouleau » ou « par détenteur », recherche.
--   • villages adverses → agrégé (rouleaux présents et leur nombre, détenteurs masqués).
-- Données : ARK_Village_RequestRouleaux/SendRouleaux (compressé), le serveur lit la
-- table ark_scroll_trace que le hub recalcule toutes les 4 minutes.
-- ═══════════════════════════════════════════════════════════════════════════
local RL_BANQUE = Color(170, 132, 236)

-- Coupe un texte en lignes qui tiennent dans maxW (mot à mot).
local function RlEnvelopper(texte, police, maxW)
    surface.SetFont(police)
    local lignes, cur = {}, ""
    for mot in string.gmatch(tostring(texte or ""), "%S+") do
        local essai = (cur == "") and mot or (cur .. " " .. mot)
        if cur == "" or surface.GetTextSize(essai) <= maxW then cur = essai
        else lignes[#lignes + 1] = cur; cur = mot end
    end
    if cur ~= "" then lignes[#lignes + 1] = cur end
    if #lignes == 0 then lignes[1] = "" end
    return lignes
end

-- Coupe une ligne trop longue avec « ... ».
local function RlCouper(texte, police, maxW)
    texte = tostring(texte or "")
    surface.SetFont(police)
    if surface.GetTextSize(texte) <= maxW then return texte end
    local n = utf8.len(texte) or #texte
    while n > 0 do
        local coupe = string.sub(texte, 1, (utf8.offset(texte, n + 1) or (#texte + 1)) - 1) .. "..."
        if surface.GetTextSize(coupe) <= maxW then return coupe end
        n = n - 1
    end
    return "..."
end

-- Où est le rouleau : étiquette, couleur, texte, porteur (pour « en jeu »).
local function RlLieu(e)
    local qui = e.qui
    local function decrit(p)
        if not p then return "?" end
        local g = (p.grade ~= "" and ARK_GetGradeLabel) and ARK_GetGradeLabel(p.grade) or p.grade
        local s = p.nom .. ((g and g ~= "") and (" — " .. g) or "") .. ((p.clan ~= "") and (" · " .. p.clan) or " · sans clan")
        if p.mort then s = s .. " (mort)" end
        return s
    end
    if e.coffre and e.coffre.type == "banque" then
        return "BANQUE", RL_BANQUE, "Compte en banque de " .. decrit(qui), qui
    elseif e.coffre and e.coffre.type == "clan" then
        return "CLAN", SUCCESS, e.coffre.nom, nil
    elseif e.coffre then
        return "COFFRE", GOLD, e.coffre.nom, nil
    end
    local quoi = (e.lieu == "equipement") and "Équipé par " or ((e.lieu == "main") and "En main : " or "Sac de ")
    return "SAC", ACCENT, quoi .. decrit(qui), qui
end

local function RlMaitres(e)
    local m = e.maitres or {}
    if #m == 0 then return nil end
    local parts = {}
    for _, x in ipairs(m) do
        local etat = (x.niv >= (e.max or 5)) and "maître" or ("niv. " .. x.niv .. "/" .. (e.max or 5))
        parts[#parts + 1] = x.nom .. " (" .. etat .. (x.enJeu and " · en jeu" or "") .. ")"
    end
    local s = table.concat(parts, ", ")
    if e.plusMaitres then s = s .. " et " .. e.plusMaitres .. " autre(s)" end
    return s
end

function ShowRouleauxView(parent, faction)
    local mode, filtre = "rouleau", ""
    local largeur = math.max(RSX(400), parent:GetWide() - RSX(40))

    -- ── En-tête fixe : titre, fraîcheur, chiffres ─────────────────────────────
    local tete = vgui.Create("DPanel", parent)
    tete:Dock(TOP); tete:SetTall(RSY(132)); tete:DockMargin(RSX(4), 0, RSX(8), RSY(6))
    tete.Paint = function(self, w, h)
        draw.SimpleText("ROULEAUX — TRAÇABILITÉ", "ArkVillage_Big", 0, RSY(16), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local d = rouleauxData
        local sous = "Où est chaque rouleau du village, et qui maîtrise déjà sa technique."
        if d and d.dispo then
            local min = math.floor((d.age or 0) / 60)
            sous = (d.village or faction) .. " · mis à jour " .. ((min < 1) and "à l'instant" or ("il y a " .. min .. " min")) .. " · recalculé toutes les 4 minutes"
        end
        draw.SimpleText(sous, "ArkVillage_Small", 0, RSY(40), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if not (d and d.dispo) then return end
        local R = d.rouleaux or {}
        local nSac, nCoffre, enJeu, sansMaitre, vu = 0, 0, 0, 0, {}
        for _, e in ipairs(R) do
            if e.coffre then nCoffre = nCoffre + 1 else nSac = nSac + 1 end
            if e.qui and e.qui.enJeu and not e.coffre then enJeu = enJeu + 1 end
            if not vu[e.key] then vu[e.key] = true; if #(e.maitres or {}) == 0 then sansMaitre = sansMaitre + 1 end end
        end
        local cases = {
            { tostring(#R), "rouleaux au village", TEXT_WHITE },
            { tostring(nSac), "sur des ninjas", ACCENT },
            { tostring(nCoffre), "en coffre ou en banque", GOLD },
            { tostring(enJeu), "porteurs en jeu", enJeu > 0 and ONLINE or TEXT_DIM },
            { tostring(sansMaitre), "techniques que personne ne maîtrise", sansMaitre > 0 and DANGER_HOVER or TEXT_DIM },
        }
        local gap = RSX(10)
        local cw = (w - gap * (#cases - 1)) / #cases
        for i, c in ipairs(cases) do
            local x = (i - 1) * (cw + gap)
            RNDX_Draw(8, x, RSY(62), cw, RSY(62), PANEL_INNER)
            draw.SimpleText(c[1], "ArkVillage_Quota", x + RSX(14), RSY(84), c[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(RlCouper(c[2], "ArkVillage_Small", cw - RSX(24)), "ArkVillage_Small", x + RSX(14), RSY(110), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- ── Barre d'outils : recherche, vue, actualiser ───────────────────────────
    local barre = vgui.Create("DPanel", parent)
    barre:Dock(TOP); barre:SetTall(RSY(42)); barre:DockMargin(RSX(4), 0, RSX(8), RSY(10))
    barre.Paint = nil

    local Build
    local boutons = {}
    local function BoutonVue(texte, cle)
        local b = MakeButton(barre, texte, CARD_BG, CARD_HOVER, "ArkVillage_Small")
        b:Dock(RIGHT); b:SetWide(RSX(130)); b:DockMargin(RSX(8), 0, 0, 0)
        local peindre = b.Paint
        b.Paint = function(self, w, h)
            peindre(self, w, h)
            if mode == cle then RNDX_Out(8, 0, 0, w, h, ACCENT, 2) end
        end
        b.DoClick = function() surface.PlaySound("ui/buttonclick.wav"); mode = cle; Build() end
        boutons[cle] = b
        return b
    end
    local actualiser = MakeButton(barre, "Actualiser", CARD_BG, CARD_HOVER, "ArkVillage_Small")
    actualiser:Dock(RIGHT); actualiser:SetWide(RSX(110)); actualiser:DockMargin(RSX(8), 0, 0, 0)
    actualiser.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        rouleauxData = nil; Build()
        net.Start("ARK_Village_RequestRouleaux") net.WriteString(faction) net.SendToServer()
    end
    BoutonVue("Par détenteur", "detenteur")
    BoutonVue("Par rouleau", "rouleau")

    local recherche = vgui.Create("DPanel", barre)
    recherche:Dock(FILL); recherche._anim = 0
    local rLerp = NewLerp()
    local saisie = vgui.Create("DTextEntry", recherche)
    saisie:Dock(FILL); saisie:DockMargin(RSX(14), RSY(4), RSX(12), RSY(4))
    saisie:SetFont("ArkVillage_Search"); saisie:SetTextColor(TEXT_WHITE); saisie:SetCursorColor(TEXT_WHITE)
    saisie:SetDrawBackground(false); saisie:SetDrawBorder(false)
    recherche.Paint = function(self, w, h)
        local focus = saisie:HasFocus()
        self._anim = Lerp(FrameTime() * 10, self._anim, focus and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, rLerp(self._anim, BORDER, ACCENT), 1)
        if not focus and saisie:GetValue() == "" then
            draw.SimpleText("Technique, ninja, coffre...", "ArkVillage_Search", RSX(14), h / 2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    saisie.OnChange = function(self) filtre = string.lower(self:GetValue() or ""); Build() end

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    StyleScroll(scroll)

    -- ── Lignes d'une carte (hauteur connue d'avance, dessin au Paint) ─────────
    local hTitre, hLigne, hPetit = RSY(30), RSY(26), RSY(21)
    local function LTitre(texte, droite, col)
        return { h = hTitre, draw = function(x, y, w)
            draw.SimpleText(RlCouper(texte, "ArkVillage_Name", w - RSX(150)), "ArkVillage_Name", x, y + hTitre / 2 - RSY(2), col or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if droite then draw.SimpleText(droite, "ArkVillage_Small", x + w, y + hTitre / 2 - RSY(2), TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        end }
    end
    local function LLieu(etiq, col, texte, enJeu, supprime)
        surface.SetFont("ArkVillage_Mention")
        local bw = surface.GetTextSize(etiq) + RSX(14)
        local reste = largeur - RSX(40) - bw - RSX(10) - (enJeu and RSX(80) or 0) - (supprime and RSX(150) or 0)
        local t = RlCouper(texte, "ArkVillage_Grade", reste)
        return { h = hLigne, draw = function(x, y)
            RNDX_Draw(6, x, y + RSY(3), bw, RSY(20), ColorAlpha(col, 55))
            draw.SimpleText(etiq, "ArkVillage_Mention", x + bw / 2, y + RSY(13), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local tx = x + bw + RSX(10)
            draw.SimpleText(t, "ArkVillage_Grade", tx, y + RSY(13), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.SetFont("ArkVillage_Grade")
            tx = tx + surface.GetTextSize(t) + RSX(10)
            if enJeu then
                RNDX.DrawCircle(tx + RSX(5), y + RSY(13), RSY(9), ONLINE)
                draw.SimpleText("en jeu", "ArkVillage_Small", tx + RSX(14), y + RSY(13), ONLINE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                tx = tx + RSX(80)
            end
            if supprime then
                draw.SimpleText("coffre supprimé : irrécupérable en jeu", "ArkVillage_Small", tx, y + RSY(13), DANGER_HOVER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end }
    end
    local function LTexte(lignes, texte, police, col, retrait)
        for _, l in ipairs(RlEnvelopper(texte, police, largeur - RSX(40) - (retrait or 0))) do
            lignes[#lignes + 1] = { h = hPetit, draw = function(x, y)
                draw.SimpleText(l, police, x + (retrait or 0), y + hPetit / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end }
        end
    end
    local function Carte(lignes, accent)
        local h = RSY(12) + RSY(10)
        for _, l in ipairs(lignes) do h = h + l.h end
        local row = scroll:Add("DPanel")
        row:Dock(TOP); row:SetTall(h); row:DockMargin(RSX(4), 0, RSX(8), RSY(8))
        row.Paint = function(self, w, hh)
            RNDX_Draw(8, 0, 0, w, hh, CARD_BG)
            RNDX_Draw(8, 0, 0, RSX(3), hh, accent or GOLD, RNDX_NO_TR + RNDX_NO_BR)
            local y = RSY(10)
            for _, l in ipairs(lignes) do l.draw(RSX(18), y, w - RSX(36)); y = y + l.h end
        end
        return row
    end
    local function Titre(texte, col, sous)
        local s = scroll:Add("DPanel")
        s:Dock(TOP); s:SetTall(sous and RSY(48) or RSY(32)); s:DockMargin(RSX(4), RSY(8), RSX(8), RSY(6))
        s.Paint = function(self, w, h)
            draw.SimpleText(texte, "ArkVillage_Section", 0, RSY(14), col or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if sous then draw.SimpleText(sous, "ArkVillage_Small", 0, RSY(36), TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        end
    end
    local function Message(texte, col)
        local l = scroll:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(34)); l:DockMargin(RSX(6), RSY(4), 0, RSY(4))
        l:SetFont("ArkVillage_Grade"); l:SetTextColor(col or TEXT_DIM); l:SetText(texte)
    end

    -- La recherche porte sur la technique, le porteur, le coffre et les maîtres.
    local function Correspond(e)
        if filtre == "" then return true end
        local t = { e.tech or "" }
        if e.qui then t[#t + 1] = e.qui.nom; t[#t + 1] = e.qui.clan end
        if e.coffre then t[#t + 1] = e.coffre.nom; t[#t + 1] = e.coffre.clan or "" end
        for _, m in ipairs(e.maitres or {}) do t[#t + 1] = m.nom end
        return string.find(string.lower(table.concat(t, " ")), filtre, 1, true) ~= nil
    end

    local function VueParRouleau(R)
        local groupes, ordre = {}, {}
        for _, e in ipairs(R) do
            if not groupes[e.key] then groupes[e.key] = {}; ordre[#ordre + 1] = e.key end
            table.insert(groupes[e.key], e)
        end
        table.sort(ordre, function(a, b) return string.lower(groupes[a][1].tech or a) < string.lower(groupes[b][1].tech or b) end)
        for _, k in ipairs(ordre) do
            local g = groupes[k]
            local e0 = g[1]
            local lignes = { LTitre(e0.tech or k, (#g > 1) and (#g .. " exemplaires") or nil) }
            for _, e in ipairs(g) do
                local etiq, col, texte, porteur = RlLieu(e)
                lignes[#lignes + 1] = LLieu(etiq, col, texte, porteur and porteur.enJeu and not e.coffre, e.coffre and e.coffre.supprime)
            end
            lignes[#lignes + 1] = { h = RSY(4), draw = function() end }
            local m = RlMaitres(e0)
            if m then LTexte(lignes, "Maîtrisée au village par : " .. m, "ArkVillage_Small", TEXT_GRAY)
            else LTexte(lignes, "Personne au village ne maîtrise encore cette technique.", "ArkVillage_Small", TEXT_DIM) end
            Carte(lignes, (#(e0.maitres or {}) == 0) and DANGER or GOLD)
        end
    end

    local function VueParDetenteur(R)
        local groupes, ordre = {}, {}
        for _, e in ipairs(R) do
            local etiq, col, texte, porteur = RlLieu(e)
            local cle = etiq .. "|" .. texte
            if not groupes[cle] then
                groupes[cle] = { etiq = etiq, col = col, texte = texte, enJeu = porteur and porteur.enJeu and not e.coffre,
                    supprime = e.coffre and e.coffre.supprime, techs = {} }
                ordre[#ordre + 1] = cle
            end
            table.insert(groupes[cle].techs, e.tech or e.key)
        end
        local rang = { SAC = 1, BANQUE = 2, CLAN = 3, COFFRE = 4 }
        table.sort(ordre, function(a, b)
            local A, B = groupes[a], groupes[b]
            if A.etiq ~= B.etiq then return (rang[A.etiq] or 9) < (rang[B.etiq] or 9) end
            if (A.enJeu and 1 or 0) ~= (B.enJeu and 1 or 0) then return A.enJeu end
            return string.lower(A.texte) < string.lower(B.texte)
        end)
        for _, cle in ipairs(ordre) do
            local g = groupes[cle]
            table.sort(g.techs, function(a, b) return string.lower(a) < string.lower(b) end)
            local lignes = { LLieu(g.etiq, g.col, g.texte, g.enJeu, g.supprime) }
            LTexte(lignes, #g.techs .. " rouleau" .. (#g.techs > 1 and "x" or "") .. " : " .. table.concat(g.techs, ", "), "ArkVillage_Grade", TEXT_WHITE)
            Carte(lignes, g.col)
        end
    end

    Build = function()
        if not IsValid(scroll) then return end
        scroll:Clear()
        local d = rouleauxData
        if not d then Message("Chargement du renseignement...", TEXT_DIM); return end
        if not d.dispo then
            Message("Renseignement pas encore disponible : il est recalculé toutes les 4 minutes.", TEXT_DIM)
            return
        end

        local R = {}
        for _, e in ipairs(d.rouleaux or {}) do if Correspond(e) then R[#R + 1] = e end end
        Titre(string.upper(d.village or faction) .. " — VOTRE VILLAGE", SUCCESS,
            (filtre ~= "") and (#R .. " résultat(s) sur " .. #(d.rouleaux or {})) or nil)
        if #(d.rouleaux or {}) == 0 then
            Message("Aucun rouleau recensé dans votre village.", TEXT_DIM)
        elseif #R == 0 then
            Message("Aucun rouleau ne correspond à la recherche.", TEXT_DIM)
        elseif mode == "detenteur" then
            VueParDetenteur(R)
        else
            VueParRouleau(R)
        end

        Titre("VILLAGES ADVERSES", DANGER, "Renseignement partiel : les rouleaux présents, jamais leurs détenteurs.")
        local A = d.adverses or {}
        if #A == 0 then
            Message("Aucun rouleau recensé chez les autres villages.", TEXT_DIM)
        else
            for _, en in ipairs(A) do
                local noms = {}
                for _, nm in ipairs(en.rouleaux or {}) do
                    if filtre == "" or string.find(string.lower(nm), filtre, 1, true) then noms[#noms + 1] = nm end
                end
                local lignes = { LTitre(en.village or "?", (en.total or 0) .. " rouleau" .. ((en.total or 0) > 1 and "x" or ""), DANGER_HOVER) }
                LTexte(lignes, (#noms > 0) and table.concat(noms, ", ") or "Aucun rouleau ne correspond à la recherche.", "ArkVillage_Grade", (#noms > 0) and TEXT_WHITE or TEXT_DIM)
                Carte(lignes, DANGER)
            end
        end
    end

    rouleauxData = nil
    _rouleauxCallback = function() Build() end
    net.Start("ARK_Village_RequestRouleaux") net.WriteString(faction) net.SendToServer()
    Build()
    timer.Simple(10, function()
        if IsValid(scroll) and not rouleauxData then
            scroll:Clear()
            Message("Le serveur n'a pas répondu. Réessayez avec « Actualiser ».", DANGER_HOVER)
        end
    end)
end

function ShowMembersView(parent, faction)
    local cw, ch = parent:GetWide(), parent:GetTall()
    local listW = RSX(320)
    local gap = RSX(20)

    local listContainer = vgui.Create("EditablePanel", parent)
    listContainer:SetPos(0, 0)
    listContainer:SetSize(listW, ch)

    local searchPanel = vgui.Create("DPanel", listContainer)
    searchPanel:Dock(TOP)
    searchPanel:SetTall(RSY(46))
    searchPanel:DockMargin(0, 0, 0, RSY(10))
    searchPanel._anim = 0
    local searchLerp = NewLerp()
    searchPanel.Paint = function(self, w, h)
        local focused = self.SearchEntry:HasFocus()
        self._anim = Lerp(FrameTime() * 10, self._anim, focused and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, searchLerp(self._anim, BORDER, ACCENT), 1)
        if not focused and self.SearchEntry:GetValue() == "" then
            draw.SimpleText("Rechercher un ninja...", "ArkVillage_Search", RSX(16), h/2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local searchEntry = vgui.Create("DTextEntry", searchPanel)
    searchEntry:Dock(FILL)
    searchEntry:DockMargin(RSX(14), RSY(5), RSX(12), RSY(5))
    searchEntry:SetFont("ArkVillage_Search")
    searchEntry:SetTextColor(TEXT_WHITE)
    searchEntry:SetCursorColor(TEXT_WHITE)
    searchEntry:SetDrawBackground(false)
    searchEntry:SetDrawBorder(false)
    searchPanel.SearchEntry = searchEntry

    local countLabel = vgui.Create("DLabel", listContainer)
    countLabel:Dock(TOP)
    countLabel:SetTall(RSY(22))
    countLabel:DockMargin(RSX(4), 0, 0, RSY(8))
    countLabel:SetFont("ArkVillage_Small")
    countLabel:SetTextColor(TEXT_DIM)
    countLabel:SetText("")

    local listPanel = vgui.Create("DScrollPanel", listContainer)
    listPanel:Dock(FILL)
    StyleScroll(listPanel)
    listPanel.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
        if activeGradeFilter then
            draw.SimpleText("FILTRÉ : " .. ARK_GetGradeLabel(activeGradeFilter):upper(), "ArkVillage_Small", RSX(12), RSY(10), ACCENT)
        end
        if isLoading then DrawLoadingSpinner(self) end
    end

    local detailPanel = vgui.Create("DPanel", parent)
    detailPanel:SetPos(listW + gap, 0)
    detailPanel:SetSize(cw - listW - gap, ch)
    detailPanel.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end

    local function RefreshMemberList(filter)
        if not IsValid(listPanel) then return end
        listPanel:Clear()
        local searchTxt = string.lower(filter or "")
        local filtered = {}

        for _, m in ipairs(allMembers) do
            local matchSearch = (searchTxt == "") or string.find(string.lower(m.ark_firstname or ""), searchTxt, 1, true)
            local matchGrade  = (not activeGradeFilter) or (m.ark_grade == activeGradeFilter)
            if matchSearch and matchGrade then
                table.insert(filtered, m)
            end
        end

        if IsValid(countLabel) then
            local total = #allMembers
            local onlineCount = 0
            for _, m in ipairs(allMembers) do
                if m.ark_steamid and IsPlayerOnline(m.ark_steamid) then onlineCount = onlineCount + 1 end
            end
            countLabel:SetText(string.format("%d membre%s · %d en ligne", total, total > 1 and "s" or "", onlineCount))
        end

        local topPad = activeGradeFilter and RSY(28) or RSY(10)

        local firstBtn = nil
        for i, member in ipairs(filtered) do
            local isOnline = member.ark_steamid and IsPlayerOnline(member.ark_steamid)

            local btn = listPanel:Add("DButton")
            btn:Dock(TOP)
            btn:SetTall(RSY(64))
            btn:DockMargin(RSX(10), i == 1 and topPad or 0, RSX(10), RSY(8))
            btn:SetText("")
            btn:SetCursor("hand")
            btn._anim = 0
            local lerp = NewLerp()
            btn.Paint = function(self, w, h)
                local isSel = selectedMember and selectedMember.ark_char_id == member.ark_char_id
                self._anim = Lerp(FrameTime() * 12, self._anim, (isSel or self:IsHovered()) and 1 or 0)
                RNDX_Draw(10, 0, 0, w, h, lerp(self._anim, CARD_BG, CARD_HOVER))
                if isSel then
                    RNDX_Draw(10, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR)
                end

                RNDX.DrawCircle(RSX(24), h/2, RSY(11), isOnline and ONLINE or TEXT_DIM)

                draw.SimpleText(member.ark_firstname or "?", "ArkVillage_Name", RSX(42), h/2 - RSY(10), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(ARK_GetGradeLabel(member.ark_grade), "ArkVillage_Grade", RSX(42), h/2 + RSY(11), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local lsTxt, lsCol = LastSeen(member)
                draw.SimpleText(lsTxt, "ArkVillage_Name", w - RSX(14), h/2 - RSY(10), lsCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                if not isOnline then
                    draw.SimpleText("dernière connexion", "ArkVillage_Small", w - RSX(14), h/2 + RSY(11), TEXT_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
            btn.DoClick = function()
                surface.PlaySound("ui/buttonclick.wav")
                selectedMember = member
                ShowMemberDetail(detailPanel, member, faction)
            end
            if i == 1 then firstBtn = btn end
        end

        if firstBtn and not selectedMember then
            firstBtn:DoClick()
        elseif selectedMember then
            ShowMemberDetail(detailPanel, selectedMember, faction)
        end
    end

    searchEntry.OnTextChanged = function(self)
        RefreshMemberList(self:GetValue())
    end

    if #allMembers > 0 then
        RefreshMemberList()
    end

    isLoading = true

    timer.Simple(10, function()
        if not isLoading then return end
        isLoading = false
        if IsValid(listPanel) then
            listPanel:Clear()
            local errLabel = listPanel:Add("DLabel")
            errLabel:Dock(FILL)
            errLabel:SetText("Impossible de charger les membres.\nVérifiez la connexion au serveur.")
            errLabel:SetFont("ArkVillage_Grade")
            errLabel:SetTextColor(DANGER_HOVER)
            errLabel:SetContentAlignment(5)
        end
    end)
    _membersCallback = function(members)
        table.sort(members, function(a, b)
            local idxA, idxB = 0, 0
            for i, g in ipairs(ARK_GRADES_ORDERED) do
                if g == a.ark_grade then idxA = i end
                if g == b.ark_grade then idxB = i end
            end
            if idxA ~= idxB then return idxA > idxB end
            return (a.ark_firstname or "") < (b.ark_firstname or "")
        end)
        allMembers = members
        if IsValid(listPanel) then RefreshMemberList(IsValid(searchEntry) and searchEntry:GetValue() or "") end
    end

    RequestMembers(faction)
end

function ShowQuotasView(parent, faction)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL)
    scroll:DockPadding(RSX(20), RSY(20), RSX(20), RSY(20))
    StyleScroll(scroll)

    local title = vgui.Create("DLabel", scroll)
    title:Dock(TOP)
    title:SetText("RÉCAPITULATIF DES QUOTAS DE GRADE")
    title:SetFont("ArkVillage_Section")
    title:SetTextColor(TEXT_GRAY)
    title:SetTall(RSY(34))
    title:DockMargin(0, 0, 0, RSY(20))

    local loadingLabel = vgui.Create("DLabel", scroll)
    loadingLabel:Dock(TOP)
    loadingLabel:SetText("Chargement des données...")
    loadingLabel:SetFont("ArkVillage_Grade")
    loadingLabel:SetTextColor(TEXT_DIM)
    loadingLabel:SetTall(RSY(30))

    local flow = vgui.Create("DIconLayout", scroll)
    flow:Dock(TOP)
    flow:SetSpaceX(RSX(20))
    flow:SetSpaceY(RSY(20))

    local function AddQuotaCard(gradeKey, current, max)
        local card = flow:Add("DPanel")
        card:SetSize(RSX(355), RSY(120))
        card._anim = 0
        local lerp = NewLerp()
        card.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            RNDX_Draw(12, 0, 0, w, h, lerp(self._anim, CARD_BG, CARD_HOVER))
            local ratio = max > 0 and (current / max) or 0
            local barCol = ratio >= 1 and DANGER_HOVER or (ratio >= 0.8 and GOLD or ACCENT)
            draw.SimpleText(ARK_GetGradeLabel(gradeKey):upper(), "ArkVillage_Name", RSX(20), RSY(22), TEXT_WHITE, TEXT_ALIGN_LEFT)
            draw.SimpleText(current .. " / " .. max, "ArkVillage_Quota", RSX(20), RSY(48), barCol, TEXT_ALIGN_LEFT)
            RNDX_Draw(5, RSX(20), RSY(90), w - RSX(40), RSY(10), INPUT_BG)
            RNDX_Draw(5, RSX(20), RSY(90), (w - RSX(40)) * math.min(ratio, 1), RSY(10), barCol)
        end

        local manageBtn = MakeButton(card, "VOIR", PANEL_INNER, ACCENT)
        manageBtn:SetSize(RSX(90), RSY(30))
        manageBtn:SetPos(RSX(355 - 110), RSY(20))
        manageBtn.DoClick = function()
            activeGradeFilter = gradeKey
            currentView = "members"
            if IsValid(mainFrame) then mainFrame.RefreshContent() end
        end
    end

    isLoading = true
    _quotasCallback = function(counts)
        if IsValid(loadingLabel) then loadingLabel:Remove() end
        if not IsValid(flow) then return end
        flow:Clear()
        for i = #ARK_GRADES_ORDERED, 1, -1 do
            local gradeKey = ARK_GRADES_ORDERED[i]
            local max = ARK_VILLAGE_CONFIG.Quotas[gradeKey]
            if max then
                AddQuotaCard(gradeKey, counts[gradeKey] or 0, max)
            end
        end
    end

    net.Start("ARK_Village_RequestQuotas")
    net.WriteString(faction)
    net.SendToServer()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- PORTRAIT 3D : l'apparence se demande a l'unite
--
-- La liste des membres ne transporte plus les huit colonnes de rendu. Elles ne
-- servaient qu'ici, pour UN membre a la fois, et les ramener pour le millier de
-- vivants d'un village etait le gros du cout de la requete de liste.
--
-- Le resultat est garde en cache : rouvrir une fiche ne redemande rien. Une
-- reponse VIDE est mise en cache elle aussi, sinon un membre sans apparence
-- relancerait une requete a chaque ouverture.
-- ═══════════════════════════════════════════════════════════════════════════

local ApparenceCache = {}
local ApparenceAttente = {}

local function AppliquerApparence(preview, look)
    if not IsValid(preview) or not look then return end

    if look.ark_body_model and look.ark_body_model ~= "" then
        preview:SetModel(look.ark_body_model)
    end

    if IsValid(preview.HeadEnt) then preview.HeadEnt:Remove() end
    preview.HeadEnt = nil
    if not look.ark_head_model or look.ark_head_model == "" then return end

    local head = ClientsideModel(look.ark_head_model, RENDERGROUP_OPAQUE)
    if IsValid(head) then head:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    if not IsValid(head) then return end
    head:SetParent(preview.Entity)
    head:AddEffects(EF_BONEMERGE)
    head:SetNoDraw(true)
    preview.HeadEnt = head

    -- Une seule porte pour habiller une tete : le bandeau, les cheveux, les
    -- yeux, les cicatrices, la peau et les flexes y sont peints au meme endroit
    -- que partout ailleurs. Ce qui s'ajoutera la-bas apparaitra ici sans qu'on
    -- ait a y repenser.
    --
    -- La fiche du village ne garde qu'un chemin par oeil : ils partent en
    -- couple. `owner` reste nil, ce portrait se peint depuis une ligne de base
    -- de donnees et non depuis un joueur connecte.
    local oeilG, oeilD = look.ark_eye_submat_left, look.ark_eye_submat_right
    ARK_HabillerTete(head, preview.Entity, {
        subMats = {
            hair = look.ark_hair_submat,
            eyes = (oeilG or oeilD) and { oeilG, oeilD } or nil,
        },
        skin   = look.ark_skin_color,
        flexes = look.ark_flex_data and util.JSONToTable(look.ark_flex_data) or nil,
    })

    function preview:PostDrawModel(ent)
        if IsValid(self.HeadEnt) then self.HeadEnt:DrawModel() if ARK_DessinerCheveux then ARK_DessinerCheveux(self.HeadEnt) end end
    end
end

function ARK_Village_PeindrePortrait(preview, member, faction)
    if not IsValid(preview) or not member then return end

    -- Un instantane garde d'avant la mise a jour porte encore l'apparence : on
    -- s'en sert plutot que de redemander au serveur pour rien.
    if member.ark_body_model then
        AppliquerApparence(preview, member)
        return
    end

    local charId = tonumber(member.ark_char_id)
    if not charId then return end

    local cached = ApparenceCache[charId]
    if cached then
        AppliquerApparence(preview, cached)
        return
    end

    -- Le panneau en attente est retenu : la reponse peut arriver apres que le
    -- joueur a ouvert une autre fiche, et il ne faut alors rien y peindre.
    ApparenceAttente[charId] = ApparenceAttente[charId] or {}
    table.insert(ApparenceAttente[charId], preview)

    net.Start("ARK_Village_RequestAppearance")
        net.WriteString(faction or "")
        net.WriteUInt(charId, 32)
    net.SendToServer()
end

net.Receive("ARK_Village_SendAppearance", function()
    local charId = net.ReadUInt(32)
    local taille = net.ReadUInt(16)

    local look
    if taille and taille > 0 then
        local brut = util.Decompress(net.ReadData(taille) or "")
        look = brut and util.JSONToTable(brut) or nil
    end

    ApparenceCache[charId] = look or {}

    local attente = ApparenceAttente[charId]
    ApparenceAttente[charId] = nil
    if not attente or not look then return end
    for _, pnl in ipairs(attente) do
        AppliquerApparence(pnl, look)
    end
end)

function ShowMemberDetail(parent, member, faction)
    parent:Clear()
    if not member then return end

    local isOnline = member.ark_steamid and IsPlayerOnline(member.ark_steamid)

    local topInfo = vgui.Create("EditablePanel", parent)
    topInfo:Dock(TOP)
    topInfo:SetTall(RSY(92))
    topInfo:DockPadding(RSX(30), RSY(22), RSX(30), 0)
    topInfo.Paint = function(self, w, h)
        draw.SimpleText((member.ark_firstname or "?"):upper(), "ArkVillage_Big", 0, RSY(12), TEXT_WHITE, TEXT_ALIGN_LEFT)
        local statusTxt = isOnline and "● EN LIGNE" or "● HORS LIGNE"
        local statusCol = isOnline and ONLINE or TEXT_DIM
        draw.SimpleText(statusTxt, "ArkVillage_Grade", 0, RSY(46), statusCol, TEXT_ALIGN_LEFT)
        surface.SetDrawColor(BORDER)
        surface.DrawRect(0, RSY(78), w - RSX(50), 1)
    end

    local split = vgui.Create("EditablePanel", parent)
    split:Dock(FILL)

    local preview = vgui.Create("DModelPanel", split)
    preview:Dock(LEFT)
    preview:SetWide(RSX(250))
    preview:DockMargin(RSX(20), RSY(20), RSX(10), RSY(20))
    preview:SetModel("models/player/naruto/naruto.mdl")
    preview:SetFOV(35)
    preview:SetCamPos(Vector(50, 0, 50))
    preview:SetLookAt(Vector(0, 0, 55))
    function preview:LayoutEntity(ent) end
    -- Remplace le OnRemove de DModelPanel : le corps (self.Entity) est donc retire ici, sinon chaque fiche
    -- ouverte laissait le sien en memoire (meme fuite que la roue des emotes, 12/12).
    preview.OnRemove = function(self)
        if IsValid(self.HeadEnt) then self.HeadEnt:Remove() end
        if IsValid(self.Entity) then self.Entity:Remove() end
    end

    -- L'apparence arrive a part, et parfois plus tard : le portrait se peint
    -- donc quand elle est la. La liste, elle, ne la transporte plus (voir
    -- sv_village_logic.lua) — un millier d'apparences ramenees pour n'en
    -- afficher qu'une seule a la fois, c'etait le gros du cout de la requete.
    ARK_Village_PeindrePortrait(preview, member, faction)

    local actionPanel = vgui.Create("EditablePanel", split)
    actionPanel:Dock(FILL)
    actionPanel:DockPadding(RSX(20), RSY(24), RSX(20), RSY(24))

    local function CreateInfoRow(label, value, valueColor)
        local row = vgui.Create("DPanel", actionPanel)
        row:Dock(TOP)
        row:SetTall(RSY(38))
        row:DockMargin(0, 0, 0, RSY(8))
        row.Paint = function(self, w, h)
            RNDX_Draw(8, 0, 0, w, h, CARD_BG)
            draw.SimpleText(label, "ArkVillage_Grade", RSX(14), h/2, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(value, "ArkVillage_Name", w - RSX(14), h/2, valueColor or TEXT_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    CreateInfoRow("Grade actuel", ARK_GetGradeLabel(member.ark_grade), ACCENT_HOVER)
    CreateInfoRow("Faction",      (member.ark_faction or faction):upper())
    local promoText = "Jamais"
    if member.ark_last_promotion and member.ark_last_promotion ~= "" and member.ark_last_promotion ~= "NULL" then
        -- garde uniquement la date (YYYY-MM-DD) pour ne pas deborder sur le label
        promoText = member.ark_last_promotion:match("(%d%d%d%d%-%d%d%-%d%d)") or member.ark_last_promotion
    end
    CreateInfoRow("Dernière promo", promoText)

    -- Délai avant la prochaine montée, décompté EN DIRECT.
    -- Le serveur n'envoie qu'une échéance figée (promo_ready_at) : le compte à
    -- rebours est calculé ici à chaque frame, ce qui évite de renvoyer la liste
    -- des membres — et de casser son cache — une fois par seconde.
    do
        local row = vgui.Create("DPanel", actionPanel)
        row:Dock(TOP)
        row:SetTall(RSY(38))
        row:DockMargin(0, 0, 0, RSY(8))
        row.Paint = function(self, w, h)
            RNDX_Draw(8, 0, 0, w, h, CARD_BG)
            draw.SimpleText("Prochaine montée", "ArkVillage_Grade", RSX(14), h/2,
                TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local txt, col
            if not member.promo_next then
                txt, col = "Grade maximal", TEXT_GRAY
            else
                local ready = tonumber(member.promo_ready_at) or 0
                local left  = ready - os.time()
                if ready <= 0 or left <= 0 then
                    txt, col = "Disponible", Color(120, 220, 140)
                else
                    -- Sous 24 h on descend à l'heure puis à la minute : "1 jour"
                    -- pour 40 minutes restantes ne dit rien d'utile à un Kage.
                    local d = math.floor(left / 86400)
                    local h2 = math.floor((left % 86400) / 3600)
                    local m = math.floor((left % 3600) / 60)
                    if d > 0 then
                        txt = string.format("%dj %02dh", d, h2)
                    elseif h2 > 0 then
                        txt = string.format("%dh %02dm", h2, m)
                    else
                        txt = string.format("%dm %02ds", m, left % 60)
                    end
                    col = Color(235, 170, 90)
                end
            end

            draw.SimpleText(txt, "ArkVillage_Name", w - RSX(14), h/2,
                col or TEXT_WHITE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    local lsTxt, lsCol = LastSeen(member)
    CreateInfoRow("Dernière connexion", lsTxt, lsCol)

    local selectLabel = vgui.Create("DLabel", actionPanel)
    selectLabel:Dock(TOP)
    selectLabel:SetText("ATTRIBUER UN NOUVEAU GRADE")
    selectLabel:SetFont("ArkVillage_Section")
    selectLabel:SetTextColor(TEXT_GRAY)
    selectLabel:SetTall(RSY(22))
    selectLabel:DockMargin(0, RSY(18), 0, RSY(10))

    local gradeSelect = vgui.Create("DComboBox", actionPanel)
    gradeSelect:Dock(TOP)
    gradeSelect:SetTall(RSY(50))
    gradeSelect:SetFont("ArkVillage_Name")
    gradeSelect:SetTextColor(TEXT_WHITE)
    gradeSelect:SetValue("Sélectionner un rang...")
    gradeSelect:SetSortItems(false)
    gradeSelect._anim = 0
    local gradeLerp = NewLerp()
    gradeSelect.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, (self:IsHovered() or self:IsMenuOpen()) and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, gradeLerp(self._anim, BORDER, ACCENT), 1)
        self:SetTextInset(RSX(14), 0)
        draw.SimpleText("v", "ArkVillage_Grade", w - RSX(16), h/2, TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    gradeSelect.OnMenuOpened = function(self, menu)
        menu:SetDrawColumn(false)
        menu.Paint = function(s, w, h) RNDX_Draw(8, 0, 0, w, h, INPUT_BG) end
        for _, pnl in ipairs(menu:GetCanvas():GetChildren()) do
            pnl:SetTextColor(TEXT_WHITE)
            pnl:SetFont("ArkVillage_Grade")
            pnl.Paint = function(s, w, h)
                if s:IsHovered() then RNDX_Draw(0, 0, 0, w, h, ACCENT) end
            end
        end
    end
    for i = #ARK_GRADES_ORDERED, 1, -1 do
        local gKey = ARK_GRADES_ORDERED[i]
        if gKey ~= "sannin" then
            local isCurrent = (gKey == member.ark_grade)
            gradeSelect:AddChoice(ARK_GetGradeLabel(gKey) .. (isCurrent and " (actuel)" or ""), gKey)
        end
    end

    local updateBtn = MakeButton(actionPanel, "VALIDER LE GRADE", ACCENT, ACCENT_HOVER, "ArkVillage_Big")
    updateBtn:Dock(TOP)
    updateBtn:SetTall(RSY(54))
    updateBtn:DockMargin(0, RSY(24), 0, 0)
    updateBtn.DoClick = function()
        local _, newGrade = gradeSelect:GetSelected()
        if not newGrade then
            surface.PlaySound("common/warning.wav")
            return
        end
        if newGrade == member.ark_grade then
            -- Retour purement local : pas de joueur en premier argument ici,
            -- c'est la signature serveur (elle a longtemps cassé le réseau).
            ARK_ShowLocalNotification("Info", "Ce ninja a déjà ce grade.", "info", 4)
            return
        end

        Derma_Query(
            "Voulez-vous vraiment changer le grade de " .. (member.ark_firstname or "?") ..
            " en " .. ARK_GetGradeLabel(newGrade) .. " ?",
            "GESTION DE VILLAGE",
            "OUI, APPLIQUER", function()
                net.Start("ARK_Village_UpdateGrade")
                net.WriteUInt(member.ark_char_id, 32)
                net.WriteString(newGrade)
                net.WriteString(faction)
                net.SendToServer()
                if IsValid(mainFrame) then
                    mainFrame:AlphaTo(0, 0.2, 0, function() if IsValid(mainFrame) then mainFrame:Close() end end)
                end
            end,
            "ANNULER"
        )
    end

    -- MISE A LA RETRAITE. Action distincte du menu déroulant, et c'est
    -- nécessaire : le rang Sannin en est volontairement exclu (boucle
    -- ci-dessus), il ne s'attribue donc pas comme une promotion ordinaire.
    -- Un ninja mis à la retraite quitte la hiérarchie active pour ce rang
    -- honorifique, sans consommer de quota ni attendre le délai de montée.
    -- Le bouton n'apparaît que pour les grades qui en ont le droit (le Kage) :
    -- le serveur refuse les autres de toute façon.
    local lpRet = LocalPlayer()
    local peutRetraiter = IsValid(lpRet) and (lpRet:IsSuperAdmin()
        or (ARK_VILLAGE_CONFIG.RetireGrades or { kage = true })[lpRet:GetNWString("CharacterGrade", "")] == true)
    if member.ark_grade ~= "sannin" and peutRetraiter then
        local retireBtn = MakeButton(actionPanel, "METTRE À LA RETRAITE",
            Color(150, 110, 40), Color(185, 140, 55), "ArkVillage_Big")
        retireBtn:Dock(TOP)
        retireBtn:SetTall(RSY(48))
        retireBtn:DockMargin(0, RSY(10), 0, 0)
        retireBtn.DoClick = function()
            Derma_Query(
                "Mettre " .. (member.ark_firstname or "?") .. " à la retraite ?\n" ..
                "Il quittera la hiérarchie du village et deviendra Sannin.",
                "GESTION DE VILLAGE",
                "OUI, METTRE À LA RETRAITE", function()
                    net.Start("ARK_Village_RetireNinja")
                    net.WriteUInt(member.ark_char_id, 32)
                    net.WriteString(faction)
                    net.SendToServer()
                    if IsValid(mainFrame) then
                        mainFrame:AlphaTo(0, 0.2, 0, function()
                            if IsValid(mainFrame) then mainFrame:Close() end
                        end)
                    end
                end,
                "ANNULER"
            )
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET SECTIONS
-- ═══════════════════════════════════════════════════════════════════════════
-- Sélecteur de membre stylé avec recherche (remplace le DComboBox natif moche)
local function OpenMemberPicker(pickList, onPick, titre)
    local fw, fh = RSX(470), RSY(580)
    local fr = vgui.Create("DFrame")
    fr:SetSize(fw, fh); fr:Center(); fr:MakePopup()
    fr:SetTitle(""); fr:ShowCloseButton(false); fr:SetDraggable(false); fr:SetDeleteOnClose(true)
    fr._t = SysTime()
    fr.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self._t)
        RNDX_Shadow(16, 0, 0, w, h, _CP[1], 32, 48)
        RNDX_Draw(16, 0, 0, w, h, PANEL_BG)
        RNDX_Draw(16, 0, 0, w, RSY(56), ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(ACCENT); surface.DrawRect(0, RSY(56) - 2, w, 2)
        draw.SimpleText(titre or "AJOUTER UN MEMBRE", "ArkVillage_Section", RSX(20), RSY(28), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = MakeButton(fr, "X", PANEL_BG, DANGER)
    close:SetSize(RSY(32), RSY(32)); close:SetPos(fw - RSY(32) - RSX(12), RSY(12))
    close.DoClick = function() fr:Remove() end

    local searchBox = vgui.Create("DPanel", fr)
    searchBox:SetPos(RSX(16), RSY(68)); searchBox:SetSize(fw - RSX(32), RSY(40))
    searchBox.Paint = function(_, w, h) RNDX_Draw(8, 0, 0, w, h, INPUT_BG) RNDX_Out(8, 0, 0, w, h, BORDER, 1) end

    local search = vgui.Create("DTextEntry", searchBox)
    search:Dock(FILL); search:DockMargin(RSX(14), RSY(4), RSX(12), RSY(4))
    search:SetFont("ArkVillage_Search"); search:SetTextColor(TEXT_WHITE)
    search:SetPaintBackground(false); search:SetUpdateOnType(true)
    search.Paint = function(self, w, h)
        self:DrawTextEntryText(TEXT_WHITE, ACCENT, TEXT_WHITE)
        if self:GetText() == "" then
            draw.SimpleText("Rechercher un nom...", "ArkVillage_Search", 0, h / 2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local countLbl = vgui.Create("DLabel", fr)
    countLbl:SetPos(RSX(20), RSY(113)); countLbl:SetSize(fw - RSX(40), RSY(16))
    countLbl:SetFont("ArkVillage_Small"); countLbl:SetTextColor(TEXT_DIM)

    local scroll = vgui.Create("DScrollPanel", fr)
    scroll:SetPos(RSX(16), RSY(134)); scroll:SetSize(fw - RSX(32), fh - RSY(150))
    StyleScroll(scroll)

    local function Rebuild(filter)
        scroll:Clear()
        filter = string.lower(string.Trim(filter or ""))
        local shown = 0
        for _, m in ipairs(pickList) do
            local name = m.ark_firstname or "?"
            if filter == "" or string.find(string.lower(name), filter, 1, true) then
                shown = shown + 1
                local cid   = m.ark_char_id
                local grade = ARK_GetGradeLabel(m.ark_grade)
                local lsTxt, lsCol = LastSeen(m)
                local row = scroll:Add("DButton")
                row:Dock(TOP); row:SetTall(RSY(46)); row:DockMargin(0, 0, RSX(4), RSY(6))
                row:SetText(""); row:SetCursor("hand"); row._a = 0
                local lp = NewLerp()
                row.Paint = function(self, w, h)
                    self._a = Lerp(FrameTime() * 12, self._a, self:IsHovered() and 1 or 0)
                    RNDX_Draw(8, 0, 0, w, h, lp(self._a, CARD_BG, CARD_HOVER))
                    if self:IsHovered() then RNDX_Draw(8, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR) end
                    draw.SimpleText(name, "ArkVillage_Name", RSX(16), h / 2 - RSY(9), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(lsTxt, "ArkVillage_Small", RSX(16), h / 2 + RSY(10), lsCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(grade, "ArkVillage_Small", w - RSX(16), h / 2, GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
                row.DoClick = function()
                    surface.PlaySound("ark_sound/ark_click.wav")
                    onPick(cid)
                    fr:Remove()
                end
            end
        end
        countLbl:SetText(shown .. " résultat" .. (shown > 1 and "s" or ""))
        if shown == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(40))
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetContentAlignment(5)
            l:SetText("Aucun résultat.")
        end
    end

    search.OnChange = function() Rebuild(search:GetText()) end
    Rebuild("")
    search:RequestFocus()
end

-- Petit prompt texte stylé (création / renommage de section)
local function OpenTextPrompt(titleText, defaultText, onConfirm)
    local fw, fh = RSX(430), RSY(210)
    local fr = vgui.Create("DFrame")
    fr:SetSize(fw, fh); fr:Center(); fr:MakePopup()
    fr:SetTitle(""); fr:ShowCloseButton(false); fr:SetDraggable(false); fr:SetDeleteOnClose(true)
    fr._t = SysTime()
    fr.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self._t)
        RNDX_Shadow(16, 0, 0, w, h, _CP[1], 32, 48)
        RNDX_Draw(16, 0, 0, w, h, PANEL_BG)
        RNDX_Draw(16, 0, 0, w, RSY(52), ACCENT_DIM, RNDX_NO_BL + RNDX_NO_BR)
        draw.SimpleText(titleText, "ArkVillage_Section", RSX(20), RSY(26), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local box = vgui.Create("DPanel", fr)
    box:SetPos(RSX(20), RSY(72)); box:SetSize(fw - RSX(40), RSY(46))
    box.Paint = function(_, w, h) RNDX_Draw(8, 0, 0, w, h, INPUT_BG) RNDX_Out(8, 0, 0, w, h, BORDER, 1) end
    local entry = vgui.Create("DTextEntry", box)
    entry:Dock(FILL); entry:DockMargin(RSX(14), RSY(6), RSX(12), RSY(6))
    entry:SetFont("ArkVillage_Search"); entry:SetTextColor(TEXT_WHITE)
    entry:SetPaintBackground(false); entry:SetText(defaultText or "")
    entry.Paint = function(self, w, h) self:DrawTextEntryText(TEXT_WHITE, ACCENT, TEXT_WHITE) end

    local function confirm()
        local v = string.Trim(entry:GetValue() or "")
        if v ~= "" then onConfirm(v) end
        fr:Remove()
    end
    entry.OnEnter = confirm

    local okBtn = MakeButton(fr, "VALIDER", ACCENT, ACCENT_HOVER)
    okBtn:SetSize(RSX(150), RSY(42)); okBtn:SetPos(fw - RSX(150) - RSX(20), fh - RSY(42) - RSY(18))
    okBtn.DoClick = confirm
    local caBtn = MakeButton(fr, "ANNULER", CARD_BG, CARD_HOVER)
    caBtn:SetSize(RSX(120), RSY(42)); caBtn:SetPos(RSX(20), fh - RSY(42) - RSY(18))
    caBtn.DoClick = function() fr:Remove() end

    entry:RequestFocus()
end

function ShowSectionsView(parent, faction)
    local cw, ch = parent:GetWide(), parent:GetTall()
    local listW, gap = RSX(400), RSX(20)

    local listPanel = vgui.Create("DScrollPanel", parent)
    listPanel:SetPos(0, 0); listPanel:SetSize(listW, ch)
    StyleScroll(listPanel)
    listPanel.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end

    local detail = vgui.Create("DPanel", parent)
    detail:SetPos(listW + gap, 0); detail:SetSize(cw - listW - gap, ch)
    detail.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end

    local sel = nil
    local ShowSectionDetail, RebuildList

    local function FindSection(key)
        if not sectionsData then return nil end
        for _, s in ipairs(sectionsData.sections) do if s.key == key then return s end end
    end

    ShowSectionDetail = function()
        if not IsValid(detail) then return end   -- menu ferme / onglet change avant l'arrivee d'un net
        detail:Clear()
        local sec = sel and FindSection(sel)
        if not sec then
            local l = vgui.Create("DLabel", detail); l:Dock(FILL); l:SetContentAlignment(5)
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Sélectionne une section.")
            return
        end
        local canEdit = sectionsData.canEdit

        local title = vgui.Create("DLabel", detail); title:Dock(TOP); title:SetTall(RSY(48))
        title:DockMargin(RSX(24), RSY(16), 0, 0); title:SetFont("ArkVillage_Big"); title:SetTextColor(TEXT_WHITE)
        title:SetText(sec.label:upper())
        local sub = vgui.Create("DLabel", detail); sub:Dock(TOP); sub:SetTall(RSY(26))
        sub:DockMargin(RSX(24), 0, 0, RSY(8)); sub:SetFont("ArkVillage_Grade"); sub:SetTextColor(GOLD)
        sub:SetText("Responsable : " .. (sec.head > 0 and MemberName(sec.head) or "aucun")
            .. "   ·   " .. #sec.members .. " membre" .. (#sec.members > 1 and "s" or ""))

        -- Éditer la section elle-même (renommer / supprimer), en haut a droite
        if canEdit then
            local delBtn = MakeButton(detail, "Supprimer", PANEL_INNER, DANGER)
            delBtn:SetSize(RSX(108), RSY(32)); delBtn:SetPos(detail:GetWide() - RSX(108) - RSX(20), RSY(20))
            delBtn.DoClick = function()
                Derma_Query("Supprimer la section « " .. sec.label .. " » ? Les membres assignés seront retirés de cette section.",
                    "Supprimer la section", "OUI, SUPPRIMER", function()
                        sel = nil
                        net.Start("ARK_Village_DeleteSection") net.WriteString(faction) net.WriteString(sec.key) net.SendToServer()
                    end, "ANNULER")
            end
            local renBtn = MakeButton(detail, "Renommer", PANEL_INNER, ACCENT)
            renBtn:SetSize(RSX(108), RSY(32)); renBtn:SetPos(detail:GetWide() - RSX(108) * 2 - RSX(28), RSY(20))
            renBtn.DoClick = function()
                OpenTextPrompt("Renommer la section", sec.label, function(newLabel)
                    net.Start("ARK_Village_RenameSection") net.WriteString(faction) net.WriteString(sec.key) net.WriteString(newLabel) net.SendToServer()
                end)
            end
        end

        if canEdit then
            local addRow = vgui.Create("DPanel", detail); addRow:Dock(TOP); addRow:SetTall(RSY(44))
            addRow:DockMargin(RSX(24), 0, RSX(24), RSY(10)); addRow.Paint = function() end
            local inSec = {}
            for _, cid in ipairs(sec.members) do inSec[cid] = true end
            local pick = {}
            for _, m in ipairs(allMembers) do if not inSec[tonumber(m.ark_char_id)] then pick[#pick + 1] = m end end
            table.sort(pick, function(a, b) return (a.ark_firstname or "") < (b.ark_firstname or "") end)

            local addBtn = MakeButton(addRow, "+   Ajouter un membre", ACCENT, ACCENT_HOVER); addBtn:Dock(FILL)
            addBtn.DoClick = function()
                if #pick == 0 then surface.PlaySound("buttons/button10.wav") return end
                OpenMemberPicker(pick, function(cid)
                    net.Start("ARK_Village_AssignSection") net.WriteString(faction) net.WriteString(sec.key)
                        net.WriteUInt(tonumber(cid) or 0, 32) net.SendToServer()
                end)
            end
        end

        local scroll = vgui.Create("DScrollPanel", detail); scroll:Dock(FILL); scroll:DockMargin(RSX(16), RSY(2), RSX(16), RSY(16))
        StyleScroll(scroll)
        if #sec.members == 0 then
            local l = scroll:Add("DLabel"); l:Dock(TOP); l:DockMargin(RSX(8), RSY(10), 0, 0); l:SetTall(RSY(24))
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Aucun membre dans cette section.")
        end
        for _, cid in ipairs(sec.members) do
            local isHead = (sec.head == cid)
            local row = scroll:Add("DPanel"); row:Dock(TOP); row:SetTall(RSY(44)); row:DockMargin(RSX(4), 0, RSX(4), RSY(8))
            row.Paint = function(self, w, h)
                RNDX_Draw(8, 0, 0, w, h, CARD_BG)
                if isHead then RNDX_Draw(8, 0, 0, RSX(3), h, GOLD, RNDX_NO_TR + RNDX_NO_BR) end
                draw.SimpleText(MemberName(cid), "ArkVillage_Name", RSX(16), h/2 - RSY(9), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local lsTxt, lsCol = LastSeenById(cid)
                if isHead then
                    draw.SimpleText("RESPONSABLE · " .. lsTxt, "ArkVillage_Small", RSX(16), h/2 + RSY(9), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(lsTxt, "ArkVillage_Small", RSX(16), h/2 + RSY(9), lsCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
            if canEdit then
                local rm = MakeButton(row, "Retirer", PANEL_INNER, DANGER); rm:SetSize(RSX(86), RSY(30))
                rm.DoClick = function()
                    net.Start("ARK_Village_RemoveSection") net.WriteString(faction) net.WriteString(sec.key) net.WriteUInt(cid, 32) net.SendToServer()
                end
                local hb = MakeButton(row, isHead and "Retirer resp." or "Responsable", PANEL_INNER, GOLD); hb:SetSize(RSX(132), RSY(30))
                hb.DoClick = function()
                    net.Start("ARK_Village_SetSectionHead") net.WriteString(faction) net.WriteString(sec.key) net.WriteUInt(isHead and 0 or cid, 32) net.SendToServer()
                end
                row.PerformLayout = function(self, w, h)
                    rm:SetPos(w - RSX(96), RSY(7))
                    hb:SetPos(w - RSX(96) - RSX(140), RSY(7))
                end
            end
        end
    end

    RebuildList = function()
        if not IsValid(listPanel) then return end
        listPanel:Clear()
        if not sectionsData then return end
        for i, sec in ipairs(sectionsData.sections) do
            local btn = listPanel:Add("DButton"); btn:Dock(TOP); btn:SetTall(RSY(56))
            btn:DockMargin(RSX(10), i == 1 and RSY(10) or 0, RSX(10), RSY(8)); btn:SetText(""); btn:SetCursor("hand")
            btn._anim = 0; local lerp = NewLerp()
            btn.Paint = function(self, w, h)
                local isSel = (sel == sec.key)
                self._anim = Lerp(FrameTime() * 12, self._anim, (isSel or self:IsHovered()) and 1 or 0)
                RNDX_Draw(10, 0, 0, w, h, lerp(self._anim, CARD_BG, CARD_HOVER))
                if isSel then RNDX_Draw(10, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR) end
                draw.SimpleText(sec.label, "ArkVillage_Name", RSX(18), h/2 - RSY(10), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local meta = #sec.members .. " membre" .. (#sec.members > 1 and "s" or "")
                if sec.head > 0 then meta = meta .. " · resp. " .. MemberName(sec.head) end
                draw.SimpleText(meta, "ArkVillage_Grade", RSX(18), h/2 + RSY(11), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            btn.DoClick = function() sel = sec.key; ShowSectionDetail() end
        end

        if sectionsData.canEdit then
            local addSec = listPanel:Add("DButton"); addSec:Dock(TOP); addSec:SetTall(RSY(46))
            addSec:DockMargin(RSX(10), RSY(4), RSX(10), RSY(10)); addSec:SetText(""); addSec:SetCursor("hand")
            addSec._anim = 0; local lerp2 = NewLerp()
            addSec.Paint = function(self, w, h)
                self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
                RNDX_Draw(10, 0, 0, w, h, lerp2(self._anim, ACCENT_DIM, ACCENT))
                RNDX_Out(10, 0, 0, w, h, ACCENT, 1)
                draw.SimpleText("+  Nouvelle section", "ArkVillage_Button", w / 2, h / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            addSec.DoClick = function()
                OpenTextPrompt("Nouvelle section", "", function(label)
                    net.Start("ARK_Village_CreateSection") net.WriteString(faction) net.WriteString(label) net.SendToServer()
                end)
            end
        end
    end

    _sectionsCallback = function() RebuildList() ShowSectionDetail() end
    _membersCallback  = function(members) allMembers = members if _sectionsCallback then _sectionsCallback() end end

    if sectionsData and sectionsData.faction == faction then
        RebuildList()
    else
        local l = vgui.Create("DLabel", detail); l:Dock(FILL); l:SetContentAlignment(5)
        l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Chargement...")
    end

    net.Start("ARK_Village_RequestSections") net.WriteString(faction) net.SendToServer()
    RequestMembers(faction)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET FORCE SPÉCIALE (18/11/2026)
--
-- Les forces spéciales tiennent leur propre registre (ark_forces_speciales) :
-- rien à voir avec les sections du village. Le Kage y nomme le chef, qui
-- compose ensuite son équipe au bureau des forces spéciales.
-- La catégorie est visible de tous ceux qui ouvrent le bureau ; c'est le
-- serveur qui dit qui l'ouvre (ArkFS_KageInfo, `autorise` = Kage du village ou
-- superadmin). Pour les autres : « ACCÈS CONFIDENTIEL ». Cet écran n'ajoute
-- aucun blocage de son côté.
-- ═══════════════════════════════════════════════════════════════════════════
local fsInfo          = {}    -- [faction] = { autorise, chefId, chefNom, effectif } (dernière réponse)
local _fsInfoCallback = nil

net.Receive("ArkFS_KageInfo", function()
    local faction  = net.ReadString()
    local autorise = net.ReadBool()
    local d = { autorise = autorise, chefId = 0, chefNom = "", effectif = 0 }
    if autorise then
        d.chefId   = net.ReadUInt(32)
        d.chefNom  = net.ReadString()
        d.effectif = net.ReadUInt(8)
    end
    fsInfo[faction] = d
    if IsValid(mainFrame) and _fsInfoCallback then _fsInfoCallback(faction) end
end)

-- Demande au module des forces spéciales. Module absent du serveur : le nom de
-- message n'est pas enregistré, et net.Start lèverait une erreur.
local function DemandeFS(action, faction, charId)
    if (util.NetworkStringToID("ArkFS_Kage") or 0) == 0 then return false end
    net.Start("ArkFS_Kage")
        net.WriteString(action)
        net.WriteString(faction)
        net.WriteUInt(charId or 0, 32)
    net.SendToServer()
    return true
end

-- Ce que voit tout autre que le Kage : « ACCÈS CONFIDENTIEL », une chemise de
-- dossier frappée du tampon rouge, sans bouton ni donnée.
-- depart = SysTime() du premier affichage : quand la page se reconstruit à
-- l'arrivée d'une réponse, le tampon ne retombe pas une seconde fois.
local FS_NOM = "FORCE SPÉCIALE"
local function DossierScelle(parent, depart)
    local p = vgui.Create("DPanel", parent); p:Dock(FILL)
    -- textes fixes : mesurés une fois ici, jamais dans le Paint
    surface.SetFont("ArkVillage_Title")
    local titreW = surface.GetTextSize("ACCÈS CONFIDENTIEL")
    surface.SetFont("ArkVillage_Section")
    local nomW = surface.GetTextSize(FS_NOM)
    p.Paint = function(self, w, h)
        -- l'onglet de la chemise : cadenas + mention
        local ongletH, esp, t = RSY(28), RSX(3), RSY(13)
        local mentionW = LargeurConfidentiel("ArkVillage_Mention", esp)
        local ox = RSX(22)
        RNDX_Draw(8, ox, 0, RSX(38) + t * 0.78 + mentionW, ongletH + RSY(12), SECRET_BANDEAU, RNDX_NO_BL + RNDX_NO_BR)
        DessinerCadenas(ox + RSX(14), ongletH * 0.5 - t * 0.5, t, SECRET_ROUGE)
        DessinerConfidentiel("ArkVillage_Mention", ox + RSX(22) + t * 0.78, ongletH * 0.5, esp, SECRET_ROUGE)

        -- la chemise et son bandeau
        RNDX_Draw(12, 0, ongletH, w, h - ongletH, SECRET_FOND)
        RNDX_Out(12, 0, ongletH, w, h - ongletH, SECRET_ROUGE_DIM, 1)
        local bh = RSY(70)
        RNDX_Draw(12, 0, ongletH, w, bh, SECRET_BANDEAU, RNDX_NO_BL + RNDX_NO_BR)
        surface.SetDrawColor(SECRET_ROUGE); surface.DrawRect(0, ongletH + bh - 2, w, 2)
        draw.SimpleText("ACCÈS CONFIDENTIEL", "ArkVillage_Title", RSX(24), ongletH + bh * 0.5, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if RSX(24) + titreW + RSX(28) + nomW + RSX(24) <= w then
            draw.SimpleText(FS_NOM, "ArkVillage_Section", w - RSX(24), ongletH + bh * 0.5, TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        -- place du tampon : centré dans le reste, demi-hauteur une fois incliné
        local haut = ongletH + bh
        local cx, cy = w * 0.5, haut + (h - haut) * 0.46
        local tw = math.min(w * 0.78, RSX(620))
        local th = tw * TAMPON_RATIO
        local demiH
        if TAMPON_OK then
            demiH = (th * TAMPON_COS + tw * TAMPON_SIN) * 0.5
        else
            local _, lh = LargeurConfidentiel("ArkVillage_Tampon", 0)
            demiH = (lh + RSY(30)) * 0.5
        end

        -- le sceau des forces spéciales en filigrane
        if SCEAU_OK then
            local s = math.min(w * 0.6, (h - haut) * 0.8)
            surface.SetMaterial(SCEAU_MAT)
            surface.SetDrawColor(255, 255, 255, SCEAU_ALPHA)
            surface.DrawTexturedRect(cx - s * 0.5, cy - s * 0.5, s, s)
        end

        -- lignes caviardées au-dessus et au-dessous, tant qu'elles ont la place
        local lx, lw, pas = RSX(32), w - RSX(64), RSY(28)
        for i = 1, #CENSURE_HAUT do
            local y = haut + RSY(26) + (i - 1) * pas
            if y + RSY(14) < cy - demiH - RSY(8) then LigneCaviardee(lx, y, lw, CENSURE_HAUT[i]) end
        end
        local yTexte = cy + demiH + RSY(24)
        for i = 1, #CENSURE_BAS do
            local y = yTexte + RSY(38) + (i - 1) * pas
            if y + RSY(14) < h - RSY(18) then LigneCaviardee(lx, y, lw, CENSURE_BAS[i]) end
        end

        -- le coup de tampon : il tombe de 1,25 à 1 en s'encrant, un son à l'impact
        local k = math.Clamp((SysTime() - depart) / TAMPON_DUREE, 0, 1)
        local e = 1 - (1 - k) ^ 3
        if TAMPON_OK then
            local z = 1.25 - 0.25 * e
            surface.SetMaterial(TAMPON_MAT)
            surface.SetDrawColor(255, 255, 255, 255 * e)
            surface.DrawTexturedRectRotated(cx, cy, tw * z, th * z, TAMPON_ANGLE)
        else
            -- secours : cadre double et lettres espacées, droit
            local esp2, pad = RSX(7), RSX(26)
            local lw2, lh2 = LargeurConfidentiel("ArkVillage_Tampon", esp2)
            if lw2 + pad * 2 > w - RSX(24) then esp2 = 0; lw2 = LargeurConfidentiel("ArkVillage_Tampon", 0) end
            local bw, bh2 = lw2 + pad * 2, lh2 + RSY(30)
            local bx, by = cx - bw * 0.5, cy - bh2 * 0.5
            TAMPON_ENCRE.a = 255 * e
            RNDX_Draw(10, bx, by, bw, bh2, SECRET_VOILE)
            RNDX_Out(10, bx, by, bw, bh2, TAMPON_ENCRE, 3)
            RNDX_Out(6, bx + RSX(7), by + RSY(7), bw - RSX(14), bh2 - RSY(14), TAMPON_ENCRE, 1)
            DessinerConfidentiel("ArkVillage_Tampon", bx + pad, cy, esp2, TAMPON_ENCRE)
        end
        if k >= 1 and tamponSonPour ~= depart then
            tamponSonPour = depart
            surface.PlaySound(TAMPON_SON)
        end

        draw.SimpleText("Dossier réservé au Kage.", "ArkVillage_Grade", cx, yTexte, TEXT_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Ce que voit le Kage (ou un superadmin, qui compte comme Kage) : le chef et
-- l'effectif, nommer ou retirer le chef. L'équipe elle-même se compose au
-- bureau des forces spéciales, pas ici.
local function DossierKage(parent, faction, info)
    local chef = info.chefNom
    if chef == "" then
        if info.chefId > 0 then chef = MemberName(info.chefId) else chef = "Aucun" end
    end
    local n = info.effectif
    local effectif = "Effectif : " .. n .. (n > 1 and " agents" or " agent")

    -- le sceau en filigrane, sous la fiche
    local fond = vgui.Create("DPanel", parent); fond:Dock(FILL)
    fond.Paint = function(self, w, h)
        if not SCEAU_OK then return end
        local s = math.min(w, h) * 0.5
        surface.SetMaterial(SCEAU_MAT)
        surface.SetDrawColor(255, 255, 255, SCEAU_ALPHA)
        surface.DrawTexturedRect(w * 0.5 - s * 0.5, h * 0.62 - s * 0.5, s, s)
    end

    local title = vgui.Create("DLabel", fond); title:Dock(TOP); title:SetTall(RSY(48))
    title:DockMargin(RSX(24), RSY(16), RSX(24), 0); title:SetFont("ArkVillage_Big"); title:SetTextColor(TEXT_WHITE)
    title:SetText(FS_NOM)
    -- rappel discret, à droite du titre : ce dossier est fermé pour les autres
    title.PaintOver = function(self, w, h)
        local esp, t = RSX(3), RSY(13)
        local tw = LargeurConfidentiel("ArkVillage_Mention", esp)
        local x = w - tw - t * 0.78 - RSX(6)
        DessinerCadenas(x, h * 0.5 - t * 0.5, t, SECRET_ROUGE)
        DessinerConfidentiel("ArkVillage_Mention", x + t * 0.78 + RSX(6), h * 0.5, esp, SECRET_ROUGE)
    end

    local sub = vgui.Create("DLabel", fond); sub:Dock(TOP); sub:SetTall(RSY(26))
    sub:DockMargin(RSX(24), 0, 0, 0); sub:SetFont("ArkVillage_Grade"); sub:SetTextColor(GOLD)
    sub:SetText("Chef des forces spéciales : " .. chef)
    local eff = vgui.Create("DLabel", fond); eff:Dock(TOP); eff:SetTall(RSY(24))
    eff:DockMargin(RSX(24), 0, 0, RSY(12)); eff:SetFont("ArkVillage_Grade"); eff:SetTextColor(TEXT_GRAY)
    eff:SetText(effectif)

    local row = vgui.Create("DPanel", fond); row:Dock(TOP); row:SetTall(RSY(44))
    row:DockMargin(RSX(24), 0, RSX(24), RSY(10)); row.Paint = function() end

    if info.chefId > 0 then
        local rm = MakeButton(row, "RETIRER LE CHEF", PANEL_INNER, DANGER)
        rm:Dock(RIGHT); rm:SetWide(RSX(190)); rm:DockMargin(RSX(10), 0, 0, 0)
        rm.DoClick = function()
            Derma_Query("Retirer " .. chef .. " de la tête des forces spéciales ?",
                "Retirer le chef", "OUI, RETIRER", function()
                    DemandeFS("retirer", faction, 0)
                end, "ANNULER")
        end
    end

    local des = MakeButton(row, "DÉSIGNER LE CHEF", ACCENT, ACCENT_HOVER); des:Dock(FILL)
    des.DoClick = function()
        -- tout le village : le chef n'a pas à être déjà des forces spéciales
        local pick = {}
        for _, m in ipairs(allMembers) do
            if tonumber(m.ark_char_id) ~= info.chefId then pick[#pick + 1] = m end
        end
        if #pick == 0 then surface.PlaySound("buttons/button10.wav") return end
        table.sort(pick, function(a, b) return (a.ark_firstname or "") < (b.ark_firstname or "") end)
        OpenMemberPicker(pick, function(cid)
            cid = tonumber(cid) or 0
            if cid <= 0 then return end
            DemandeFS("nommer", faction, cid)
        end, "DÉSIGNER LE CHEF")
    end

    local note = vgui.Create("DLabel", fond); note:Dock(TOP); note:SetTall(RSY(24))
    note:DockMargin(RSX(24), 0, RSX(24), 0); note:SetFont("ArkVillage_Grade"); note:SetTextColor(TEXT_DIM)
    note:SetText("L'équipe se compose au bureau des forces spéciales.")
end

function ShowForceSpecialeView(parent, faction)
    local page = vgui.Create("EditablePanel", parent); page:Dock(FILL)
    local depart = nil   -- premier affichage du dossier scellé : le tampon ne tombe qu'une fois

    local function Construire()
        if not IsValid(page) then return end   -- onglet quitté avant l'arrivée d'un net
        page:Clear()
        local info = fsInfo[faction]
        if not info then
            -- en attendant la réponse : un simple « … », ni dossier ni erreur
            local l = vgui.Create("DLabel", page); l:Dock(FILL); l:SetContentAlignment(5)
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("…")
            return
        end
        if not info.autorise then
            depart = depart or SysTime()
            DossierScelle(page, depart)
            return
        end
        local fiche = vgui.Create("DPanel", page); fiche:Dock(FILL)
        fiche.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end
        DossierKage(fiche, faction, info)
    end

    _fsInfoCallback  = function(f) if f == faction then Construire() end end
    _membersCallback = function(members) allMembers = members Construire() end

    if not DemandeFS("info", faction, 0) then
        local l = vgui.Create("DLabel", page); l:Dock(TOP); l:SetTall(RSY(40)); l:SetFont("ArkVillage_Grade")
        l:SetTextColor(TEXT_DIM); l:SetText("Module forces spéciales non chargé.")
        return
    end
    Construire()          -- dernière réponse connue pour ce village, ou « … »
    RequestMembers(faction)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET SANCTIONS — retrogradation temporaire (16/10/2026)
--
-- Le haut grade choisit un ninja, un grade de sanction, une duree et un motif.
-- Le serveur revalide tout (sv_village_logic.lua, section SANCTIONS) : cet ecran
-- ne fait que proposer ce qui a une chance de passer.
-- ═══════════════════════════════════════════════════════════════════════════
local sanctionsData      = nil   -- { faction, maintenant, decalage, liste = { ... } }
local _sanctionsCallback = nil
local SANCTION_ORANGE    = Color(235, 170, 90)

-- Coupe un texte a la largeur donnee (avec « ... »), une fois a la mise en page.
local function CouperTexte(texte, police, maxW)
    texte = tostring(texte or "")
    surface.SetFont(police)
    if surface.GetTextSize(texte) <= maxW then return texte end
    local n = utf8.len(texte) or #texte
    while n > 0 do
        local coupe = string.sub(texte, 1, (utf8.offset(texte, n + 1) or (#texte + 1)) - 1) .. "..."
        if surface.GetTextSize(coupe) <= maxW then return coupe end
        n = n - 1
    end
    return "..."
end

net.Receive("ARK_Village_SendSanctions", function()
    local n = net.ReadUInt(16)
    local t = util.JSONToTable(util.Decompress(net.ReadData(n) or "") or "")
    if not istable(t) then return end
    -- Horloge du serveur : les comptes a rebours ne dependent pas de celle du client.
    t.decalage = (tonumber(t.maintenant) or os.time()) - os.time()
    t.liste = istable(t.liste) and t.liste or {}
    sanctionsData = t
    if IsValid(mainFrame) and _sanctionsCallback then _sanctionsCallback() end
end)

-- Meme reclassement que le serveur : le Sannin se place sous le Kage.
local function AutoriteClient(g)
    local idx = 0
    for i, v in ipairs(ARK_GRADES_ORDERED) do if v == g then idx = i break end end
    if g == "sannin" then
        for i, v in ipairs(ARK_GRADES_ORDERED) do if v == "kage" then return i - 0.5 end end
    end
    return idx
end

local function IndexGrade(g)
    for i, v in ipairs(ARK_GRADES_ORDERED) do if v == g then return i end end
    return 0
end

local function DureeTexte(heures)
    heures = math.floor(tonumber(heures) or 0)
    if heures == 0 then return "Définitive" end
    if heures < 24 then return heures .. " h" end
    local j, h = math.floor(heures / 24), heures % 24
    return j .. (j > 1 and " jours" or " jour") .. (h > 0 and (" " .. h .. " h") or "")
end

local function ResteTexte(s)
    if s <= 0 then return "imminente" end
    local d, h, m = math.floor(s / 86400), math.floor((s % 86400) / 3600), math.floor((s % 3600) / 60)
    if d > 0 then return string.format("%dj %02dh", d, h) end
    if h > 0 then return string.format("%dh %02dm", h, m) end
    return string.format("%dm %02ds", m, s % 60)
end

local STATUT_TEXTE = {
    terminee = "Terminée", levee = "Levée", caduque = "Close sans retour", annulee = "Annulée",
}

local function StyleCombo(cb)
    cb:SetFont("ArkVillage_Grade")
    cb:SetTextColor(TEXT_WHITE)
    cb:SetSortItems(false)
    cb._anim = 0
    local lerp = NewLerp()
    cb.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, (self:IsHovered() or self:IsMenuOpen()) and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, lerp(self._anim, BORDER, ACCENT), 1)
        self:SetTextInset(RSX(12), 0)
        draw.SimpleText("v", "ArkVillage_Grade", w - RSX(14), h / 2, TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    cb.OnMenuOpened = function(self, menu)
        menu:SetDrawColumn(false)
        menu.Paint = function(s, w, h) RNDX_Draw(8, 0, 0, w, h, INPUT_BG) end
        for _, pnl in ipairs(menu:GetCanvas():GetChildren()) do
            pnl:SetTextColor(TEXT_WHITE)
            pnl:SetFont("ArkVillage_Grade")
            pnl.Paint = function(s, w, h) if s:IsHovered() then RNDX_Draw(0, 0, 0, w, h, ACCENT) end end
        end
    end
end

local function Etiquette(parent, texte, marge)
    local l = vgui.Create("DLabel", parent)
    l:Dock(TOP); l:SetTall(RSY(20)); l:DockMargin(0, marge or RSY(12), 0, RSY(6))
    l:SetFont("ArkVillage_Small"); l:SetTextColor(TEXT_GRAY); l:SetText(texte)
    return l
end

function ShowSanctionsView(parent, faction)
    local cw, ch = parent:GetWide(), parent:GetTall()
    local formW, gap = RSX(360), RSX(20)

    -- ── Formulaire ─────────────────────────────────────────────────────────
    local form = vgui.Create("DPanel", parent)
    form:SetPos(0, 0); form:SetSize(formW, ch)
    form:DockPadding(RSX(18), RSY(16), RSX(18), RSY(16))
    form.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end

    local titre = vgui.Create("DLabel", form)
    titre:Dock(TOP); titre:SetTall(RSY(26))
    titre:SetFont("ArkVillage_Section"); titre:SetTextColor(TEXT_WHITE); titre:SetText("NOUVELLE SANCTION")

    local aide = vgui.Create("DLabel", form)
    aide:Dock(TOP); aide:DockMargin(0, RSY(6), 0, 0)
    aide:SetFont("ArkVillage_Small"); aide:SetTextColor(TEXT_DIM)
    aide:SetWrap(true); aide:SetAutoStretchVertical(true)
    aide:SetText("Le ninja descend au grade choisi pour la durée fixée, puis retrouve seul son grade. " ..
        "Ses techniques au-dessus du grade de sanction sont retirées et leurs points rendus : il les rachètera.")

    local choix = { membre = nil, grade = nil, heures = nil }
    local relireMembres = false

    Etiquette(form, "NINJA")
    local pick = vgui.Create("DButton", form)
    pick:Dock(TOP); pick:SetTall(RSY(46)); pick:SetText(""); pick:SetCursor("hand"); pick._a = 0
    local pickLerp = NewLerp()
    pick.Paint = function(self, w, h)
        self._a = Lerp(FrameTime() * 12, self._a, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, pickLerp(self._a, BORDER, ACCENT), 1)
        local m = choix.membre
        if m then
            draw.SimpleText(m.ark_firstname or "?", "ArkVillage_Name", RSX(12), h / 2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(ARK_GetGradeLabel(m.ark_grade), "ArkVillage_Small", w - RSX(12), h / 2, GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("Choisir un ninja...", "ArkVillage_Grade", RSX(12), h / 2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    Etiquette(form, "GRADE DE SANCTION")
    local gradeCb = vgui.Create("DComboBox", form)
    gradeCb:Dock(TOP); gradeCb:SetTall(RSY(42)); StyleCombo(gradeCb)
    gradeCb:SetValue("Choisissez d'abord un ninja")
    gradeCb.OnSelect = function(_, _, _, data) choix.grade = data end

    Etiquette(form, "DURÉE")
    local dureeCb = vgui.Create("DComboBox", form)
    dureeCb:Dock(TOP); dureeCb:SetTall(RSY(42)); StyleCombo(dureeCb)
    dureeCb:SetValue("Choisir une durée...")
    for _, hrs in ipairs(ARK_VILLAGE_CONFIG.SanctionDurees or {}) do
        dureeCb:AddChoice(DureeTexte(hrs), hrs)
    end
    -- jusqu'à ce qu'on la lève : le grade est rendu à la levée, sans délai de promotion
    dureeCb:AddChoice("Définitive (jusqu'à levée)", ARK_VILLAGE_CONFIG.SanctionDefinitive or 0)
    dureeCb.OnSelect = function(_, _, _, data) choix.heures = data end

    Etiquette(form, "MOTIF")
    local motifBox = vgui.Create("DPanel", form)
    motifBox:Dock(TOP); motifBox:SetTall(RSY(42))
    motifBox.Paint = function(_, w, h) RNDX_Draw(8, 0, 0, w, h, INPUT_BG) RNDX_Out(8, 0, 0, w, h, BORDER, 1) end
    local motif = vgui.Create("DTextEntry", motifBox)
    motif:Dock(FILL); motif:DockMargin(RSX(12), RSY(4), RSX(10), RSY(4))
    motif:SetFont("ArkVillage_Search"); motif:SetTextColor(TEXT_WHITE); motif:SetPaintBackground(false)
    motif.Paint = function(self, w, h)
        self:DrawTextEntryText(TEXT_WHITE, ACCENT, TEXT_WHITE)
        if self:GetText() == "" then
            draw.SimpleText("Raison de la sanction", "ArkVillage_Search", 0, h / 2, TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    local motifMax = ARK_VILLAGE_CONFIG.SanctionMotifMax or 200
    motif.AllowInput = function(self) return utf8.len(self:GetValue() or "") and utf8.len(self:GetValue()) >= motifMax end

    local go = MakeButton(form, "SANCTIONNER", DANGER, DANGER_HOVER, "ArkVillage_Big")
    go:Dock(TOP); go:SetTall(RSY(50)); go:DockMargin(0, RSY(22), 0, 0)

    local function RemplirGrades(m)
        gradeCb:Clear()
        choix.grade = nil
        local idx = IndexGrade(m.ark_grade)
        for i = idx - 1, 1, -1 do
            local g = ARK_GRADES_ORDERED[i]
            gradeCb:AddChoice(ARK_GetGradeLabel(g), g, i == idx - 1)
        end
        if idx > 1 then choix.grade = ARK_GRADES_ORDERED[idx - 1] end
    end

    local function EstSanctionne(charId)
        for _, s in ipairs(sanctionsData and sanctionsData.liste or {}) do
            if s.statut == "active" and tonumber(s.id) == charId then return true end
        end
        return false
    end

    pick.DoClick = function()
        local lp = LocalPlayer()
        local sa = IsValid(lp) and lp:IsSuperAdmin()
        local monAut = AutoriteClient(IsValid(lp) and lp:GetNWString("CharacterGrade", "") or "")
        local monId = IsValid(lp) and lp:GetNWInt("CharacterId", 0) or 0
        local liste = {}
        for _, m in ipairs(allMembers) do
            local cid = tonumber(m.ark_char_id) or 0
            if m.ark_grade ~= "sannin" and IndexGrade(m.ark_grade) > 1
                and (sa or (cid ~= monId and AutoriteClient(m.ark_grade) < monAut))
                and not EstSanctionne(cid) then
                liste[#liste + 1] = m
            end
        end
        if #liste == 0 then
            ARK_ShowLocalNotification("Sanction", #allMembers == 0 and "Liste des membres en chargement..."
                or "Aucun ninja que vous puissiez sanctionner.", "info", 4)
            return
        end
        OpenMemberPicker(liste, function(cid)
            local m = MemberById(tonumber(cid))
            if not m then return end
            choix.membre = m
            RemplirGrades(m)
        end, "SANCTIONNER UN NINJA")
    end

    go.DoClick = function()
        local m, g, hrs = choix.membre, choix.grade, choix.heures
        local txt = string.Trim(motif:GetValue() or "")
        if not m or not g or not hrs or (utf8.len(txt) or 0) < (ARK_VILLAGE_CONFIG.SanctionMotifMin or 5) then
            surface.PlaySound("common/warning.wav")
            ARK_ShowLocalNotification("Sanction", "Ninja, grade, durée et motif sont requis.", "info", 4)
            return
        end
        Derma_Query(
            string.format("Sanctionner %s : %s → %s %s ?\nSes techniques au-dessus de %s seront retirées, points rendus.",
                m.ark_firstname or "?", ARK_GetGradeLabel(m.ark_grade), ARK_GetGradeLabel(g),
                hrs == 0 and "définitivement (jusqu'à ce qu'on la lève)" or ("pendant " .. DureeTexte(hrs)), ARK_GetGradeLabel(g)),
            "SANCTION",
            "OUI, SANCTIONNER", function()
                net.Start("ARK_Village_Sanctionner")
                    net.WriteUInt(tonumber(m.ark_char_id) or 0, 32)
                    net.WriteString(g)
                    net.WriteUInt(hrs, 16)
                    net.WriteString(txt)
                    net.WriteString(faction)
                net.SendToServer()
                relireMembres = true
                choix.membre, choix.grade = nil, nil
                gradeCb:Clear(); gradeCb:SetValue("Choisissez d'abord un ninja")
                motif:SetValue("")
            end,
            "ANNULER")
    end

    -- ── Liste : en cours puis historique ────────────────────────────────────
    local list = vgui.Create("DScrollPanel", parent)
    list:SetPos(formW + gap, 0); list:SetSize(cw - formW - gap, ch)
    StyleScroll(list)
    list.Paint = function(self, w, h) RNDX_Draw(12, 0, 0, w, h, PANEL_INNER) end
    list:GetCanvas():DockPadding(RSX(16), RSY(14), RSX(16), RSY(14))

    local function Section(texte)
        local l = list:Add("DLabel")
        l:Dock(TOP); l:SetTall(RSY(26)); l:DockMargin(0, RSY(4), 0, RSY(8))
        l:SetFont("ArkVillage_Section"); l:SetTextColor(TEXT_GRAY); l:SetText(texte)
    end

    local function Reconstruire()
        if not IsValid(list) then return end
        if relireMembres then relireMembres = false RequestMembers(faction) end
        list:Clear()
        if not sanctionsData or sanctionsData.faction ~= faction then
            local l = list:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(40))
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Chargement...")
            return
        end
        local actives, anciennes = {}, {}
        for _, s in ipairs(sanctionsData.liste) do
            if s.statut == "active" then actives[#actives + 1] = s else anciennes[#anciennes + 1] = s end
        end

        Section("EN COURS (" .. #actives .. ")")
        if #actives == 0 then
            local l = list:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(34)); l:DockMargin(0, 0, 0, RSY(10))
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Aucune sanction en cours.")
        end
        for _, s in ipairs(actives) do
            local card = list:Add("DPanel")
            card:Dock(TOP); card:SetTall(RSY(86)); card:DockMargin(0, 0, 0, RSY(8))
            local grades = ARK_GetGradeLabel(s.avant) .. "  →  " .. ARK_GetGradeLabel(s.sanction)
            local basBrut = "par " .. (s.par ~= "" and s.par or "?") .. "  ·  " .. (s.motif or "")
            card._txt, card._sec, card._bas, card._basW = "", -1, "", -1
            card.Paint = function(self, w, h)
                RNDX_Draw(10, 0, 0, w, h, CARD_BG)
                RNDX_Draw(10, 0, 0, RSX(4), h, DANGER, RNDX_NO_TR + RNDX_NO_BR)
                -- Le texte du compte a rebours ne se refait qu'une fois par seconde.
                local maintenant = os.time() + (sanctionsData and sanctionsData.decalage or 0)
                if maintenant ~= self._sec then
                    self._sec = maintenant
                    local fin = tonumber(s.fin) or 0
                    self._txt = fin == 0 and "définitive · jusqu'à levée" or ("fin dans " .. ResteTexte(fin - maintenant))
                end
                draw.SimpleText(s.nom or "?", "ArkVillage_Name", RSX(18), RSY(20), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(grades, "ArkVillage_Small", RSX(18), RSY(44), GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(self._txt, "ArkVillage_Small", w - RSX(130), RSY(20), SANCTION_ORANGE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(self._bas, "ArkVillage_Small", RSX(18), RSY(66), TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            local lever = MakeButton(card, "LEVER", CARD_HOVER, SUCCESS)
            lever:SetSize(RSX(100), RSY(34))
            card.PerformLayout = function(self, w, h)
                lever:SetPos(w - RSX(112), RSY(10))
                if w ~= self._basW then
                    self._basW = w
                    self._bas = CouperTexte(basBrut, "ArkVillage_Small", w - RSX(36))
                end
            end
            lever.DoClick = function()
                Derma_Query("Lever la sanction de " .. (s.nom or "?") .. " ?\nIl retrouve tout de suite " ..
                    ARK_GetGradeLabel(s.avant) .. " (sans ses techniques retirées).",
                    "SANCTION", "OUI, LEVER", function()
                        net.Start("ARK_Village_LeverSanction")
                            net.WriteUInt(tonumber(s.id) or 0, 32)
                            net.WriteString(faction)
                        net.SendToServer()
                        relireMembres = true
                    end, "ANNULER")
            end
        end

        Section("HISTORIQUE (30 JOURS)")
        if #anciennes == 0 then
            local l = list:Add("DLabel"); l:Dock(TOP); l:SetTall(RSY(34))
            l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Rien sur les 30 derniers jours.")
        end
        for _, s in ipairs(anciennes) do
            local row = list:Add("DPanel")
            row:Dock(TOP); row:SetTall(RSY(52)); row:DockMargin(0, 0, 0, RSY(6))
            local haut = (s.nom or "?") .. "  ·  " .. ARK_GetGradeLabel(s.avant) .. " → " .. ARK_GetGradeLabel(s.sanction)
            local statut = STATUT_TEXTE[s.statut] or s.statut
            if s.statut == "levee" and s.closPar ~= "" then statut = statut .. " par " .. s.closPar end
            local basBrut = os.date("%d/%m %H:%M", tonumber(s.debut) or 0) .. "  ·  par " .. (s.par ~= "" and s.par or "?")
                .. "  ·  " .. (s.motif or "")
            row._bas, row._basW = "", -1
            row.PerformLayout = function(self, w, h)
                if w ~= self._basW then
                    self._basW = w
                    self._bas = CouperTexte(basBrut, "ArkVillage_Small", w - RSX(28))
                end
            end
            row.Paint = function(self, w, h)
                RNDX_Draw(8, 0, 0, w, h, CARD_BG)
                draw.SimpleText(haut, "ArkVillage_Grade", RSX(14), RSY(16), TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(statut, "ArkVillage_Small", w - RSX(14), RSY(16), TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(self._bas, "ArkVillage_Small", RSX(14), RSY(37), TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    _sanctionsCallback = Reconstruire
    _membersCallback = function(members) allMembers = members or allMembers or {} end
    Reconstruire()
    net.Start("ARK_Village_RequestSanctions") net.WriteString(faction) net.SendToServer()
    RequestMembers(faction)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET FORMATIONS (Slayn, 19/12/2026) : « que depuis le bureau des KG, les KG
-- puissent voir qui forme qui ne forme personne ». Les chiffres viennent du
-- serveur (ARK_Village_SendFormations), calcules comme le controle de montee.
-- Les cartes du haut filtrent la liste ; une ligne s'ouvre au clic.
-- ═══════════════════════════════════════════════════════════════════════════
local formationsData = nil
local _formationsCallback = nil

net.Receive("ARK_Village_SendFormations", function()
    local n = net.ReadUInt(16)
    local t = util.JSONToTable(util.Decompress(net.ReadData(n) or "") or "")
    if not istable(t) then return end
    t.liste = istable(t.liste) and t.liste or {}
    formationsData = t
    if IsValid(mainFrame) and _formationsCallback then _formationsCallback() end
end)

local GLACE      = Color(143, 208, 255)
local GLACE_FOND = Color(143, 208, 255, 38)
local OR_FOND    = Color(255, 199, 88, 38)
local ROUGE_FOND = Color(180, 58, 58, 60)

local function FormDate(ts)
    ts = tonumber(ts) or 0
    if ts <= 0 then return "jamais" end
    return os.date("%d/%m", ts)
end

local function FormPluriel(n, mot) return n .. " " .. mot .. (n > 1 and "s" or "") end

--- Une pastille : texte et couleurs precalcules, largeur mesuree hors Paint.
local function FormPuce(texte, fond, encre)
    surface.SetFont("ArkVillage_Small")
    local w = surface.GetTextSize(texte)
    return { t = texte, w = w + RSX(20), fond = fond, encre = encre }
end

function ShowFormationsView(parent, faction)
    local cw, ch = parent:GetWide(), parent:GetTall()
    local gap = RSX(12)
    local kpiH = RSY(96)
    local filtre = nil          -- nil, "forment", "personne", "prets"
    local ouvert = nil          -- id du membre deplie

    local kpis = vgui.Create("EditablePanel", parent)
    kpis:SetPos(0, 0); kpis:SetSize(cw, kpiH)

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(0, kpiH + RSY(14)); scroll:SetSize(cw, ch - kpiH - RSY(14))
    StyleScroll(scroll)

    local Reconstruire

    local function Classer(m)
        m.pret = (m.requis or 0) > 0 and (m.depuis or 0) >= m.requis
        m.personne = (m.total or 0) == 0 and (m.enCours or 0) == 0
        m.forme = (m.total or 0) > 0
    end

    local function Cartes(liste, seuilConnu)
        kpis:Clear()
        local n = { tous = #liste, forment = 0, personne = 0, prets = 0 }
        for _, m in ipairs(liste) do
            if m.forme then n.forment = n.forment + 1 end
            if m.personne then n.personne = n.personne + 1 end
            if m.pret then n.prets = n.prets + 1 end
        end
        local defs = {
            { cle = nil,        titre = "MEMBRES",             v = tostring(n.tous),     enc = TEXT_WHITE },
            { cle = "forment",  titre = "FORMENT",             v = tostring(n.forment),  enc = GLACE },
            { cle = "personne", titre = "NE FORMENT PERSONNE", v = tostring(n.personne), enc = TEXT_WHITE },
            { cle = "prets",    titre = seuilConnu and "PRÊTS CÔTÉ FORMATIONS" or "AUCUN SEUIL RÉGLÉ",
              v = seuilConnu and tostring(n.prets) or "—", enc = GOLD },
        }
        local w = (cw - gap * (#defs - 1)) / #defs
        for i, d in ipairs(defs) do
            local b = vgui.Create("DButton", kpis)
            b:SetText(""); b:SetCursor("hand")
            b:SetPos((i - 1) * (w + gap), 0); b:SetSize(w, kpiH)
            b._anim = 0
            local lerp = NewLerp()
            b.Paint = function(self, bw, bh)
                local actif = filtre == d.cle
                self._anim = Lerp(FrameTime() * 12, self._anim, (actif or self:IsHovered()) and 1 or 0)
                RNDX_Draw(12, 0, 0, bw, bh, lerp(self._anim, CARD_BG, CARD_HOVER))
                if actif then RNDX_Out(12, 0, 0, bw, bh, GLACE, 1) end
                draw.SimpleText(d.titre, "ArkVillage_Small", RSX(18), RSY(20), GLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(d.v, "ArkVillage_Quota", RSX(18), bh - RSY(32), d.enc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                -- `(x == y) and nil or z` rend toujours z : le second clic ne refermait jamais le filtre (R8, 19/12)
                if filtre == d.cle then filtre = nil else filtre = d.cle end
                ouvert = nil
                Reconstruire()
            end
        end
    end

    local function Ligne(m)
        -- ark_characters n'a qu'un champ de nom (ark_firstname) : il s'ecrit en gras
        local nom = (m.nom and m.nom ~= "") and m.nom or "?"
        local gradeTxt = ARK_GetGradeLabel(m.grade or "")
        if m.suivant then gradeTxt = gradeTxt .. "  ›  " .. ARK_GetGradeLabel(m.suivant) end
        local chiffre = m.requis > 0 and (m.depuis .. " / " .. m.requis) or tostring(m.depuis)
        local sousChiffre = "depuis la montée"
        local puces = {
            FormPuce(m.total .. " au total", CARD_HOVER, TEXT_GRAY),
            FormPuce(m.enCours .. " en cours", CARD_HOVER, TEXT_GRAY),
            FormPuce(FormPluriel(m.abandons, "abandon"), CARD_HOVER, TEXT_GRAY),
            FormPuce("dernière " .. FormDate(m.derniere), CARD_HOVER, TEXT_GRAY),
        }
        local etiquette
        if m.pret then etiquette = FormPuce("PRÊT À MONTER", OR_FOND, GOLD)
        elseif m.personne then etiquette = FormPuce("NE FORME PERSONNE", GLACE_FOND, GLACE) end
        local alerte = (m.suspectes or 0) > 0 and FormPuce(FormPluriel(m.suspectes, "lien suspect"), ROUGE_FOND, TEXT_WHITE) or nil

        local detail
        if #(m.nouveaux or {}) > 0 then
            local t = {}
            for _, nv in ipairs(m.nouveaux) do t[#t + 1] = tostring(nv.nom) .. " (" .. FormDate(nv.fin) .. ")" end
            detail = "Formés : " .. table.concat(t, ",  ")
        else
            detail = "Aucun nouveau formé jusqu'au bout"
        end
        if (m.nonRetenues or 0) > 0 then
            detail = detail .. "    ·    " .. FormPluriel(m.nonRetenues, "formation non retenue")
        end

        local hBase, hOuvert = RSY(64), RSY(96)
        local estOuvert = ouvert == m.id
        local b = scroll:Add("DButton")
        b:Dock(TOP); b:DockMargin(0, 0, RSX(8), RSY(8))
        b:SetTall(estOuvert and hOuvert or hBase)
        b:SetText(""); b:SetCursor("hand"); b._anim = 0
        local lerp = NewLerp()
        local colNom = m.personne and TEXT_GRAY or TEXT_WHITE
        local colChiffre = m.pret and GOLD or (m.depuis > 0 and GLACE or TEXT_DIM)
        b.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            RNDX_Draw(10, 0, 0, w, h, lerp(self._anim, CARD_BG, CARD_HOVER))
            if m.pret then RNDX_Draw(10, 0, 0, RSX(3), h, GOLD, RNDX_NO_TR + RNDX_NO_BR) end
            local y1 = RSY(22)
            draw.SimpleText(nom, "ArkVillage_Button", RSX(18), y1, colNom, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(gradeTxt, "ArkVillage_Small", RSX(18), RSY(44), TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local xc = w * 0.36
            draw.SimpleText(chiffre, "ArkVillage_Big", xc, y1, colChiffre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(sousChiffre, "ArkVillage_Small", xc, RSY(44), TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local x = w * 0.52
            local ph = RSY(26)
            for _, p in ipairs(puces) do
                if p.t ~= "" then
                    RNDX_Draw(ph * 0.5, x, RSY(32) - ph * 0.5, p.w, ph, p.fond)
                    draw.SimpleText(p.t, "ArkVillage_Small", x + p.w * 0.5, RSY(32), p.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    x = x + p.w + RSX(6)
                end
            end
            local xr = w - RSX(16)
            for _, p in ipairs({ etiquette, alerte }) do
                if p then
                    xr = xr - p.w
                    RNDX_Draw(ph * 0.5, xr, RSY(32) - ph * 0.5, p.w, ph, p.fond)
                    draw.SimpleText(p.t, "ArkVillage_Small", xr + p.w * 0.5, RSY(32), p.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    xr = xr - RSX(6)
                end
            end
            if h > hBase + 1 then
                draw.SimpleText(detail, "ArkVillage_Small", RSX(18), hBase + RSY(14), TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        b.DoClick = function()
            if ouvert == m.id then ouvert = nil else ouvert = m.id end   -- second clic : referme (R8, 19/12)
            Reconstruire()
        end
    end

    Reconstruire = function()
        if not IsValid(scroll) then return end
        scroll:Clear()
        local d = formationsData
        if not d or d.faction ~= faction then
            kpis:Clear()
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(30)); l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM)
            l:SetText("Chargement...")
            return
        end
        if d.ok == false then
            kpis:Clear()
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(30)); l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM)
            l:SetText("Formations illisibles pour le moment. Actualise dans un instant.")
            return
        end
        local seuilConnu = false
        for _, m in ipairs(d.liste) do
            m.total, m.depuis = tonumber(m.total) or 0, tonumber(m.depuis) or 0
            m.enCours, m.abandons = tonumber(m.enCours) or 0, tonumber(m.abandons) or 0
            m.requis = tonumber(m.requis) or 0
            m.suspectes, m.nonRetenues = tonumber(m.suspectes) or 0, tonumber(m.nonRetenues) or 0
            Classer(m)
            if m.requis > 0 then seuilConnu = true end
        end
        Cartes(d.liste, seuilConnu)
        local vue = {}
        for _, m in ipairs(d.liste) do
            if not filtre or (filtre == "forment" and m.forme) or (filtre == "personne" and m.personne)
                or (filtre == "prets" and m.pret) then
                vue[#vue + 1] = m
            end
        end
        table.sort(vue, function(a, b)
            if a.pret ~= b.pret then return a.pret end
            if a.depuis ~= b.depuis then return a.depuis > b.depuis end
            if a.total ~= b.total then return a.total > b.total end
            if a.enCours ~= b.enCours then return a.enCours > b.enCours end
            local ia, ib = IndexGrade(a.grade), IndexGrade(b.grade)
            if ia ~= ib then return ia > ib end
            return tostring(a.nom) < tostring(b.nom)
        end)
        if #vue == 0 then
            local l = scroll:Add("DLabel")
            l:Dock(TOP); l:SetTall(RSY(30)); l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM)
            l:SetText(filtre == "prets" and "Personne n'a encore toutes ses formations." or "Personne dans cette catégorie.")
            return
        end
        for _, m in ipairs(vue) do Ligne(m) end
    end

    _formationsCallback = Reconstruire
    Reconstruire()
    net.Start("ARK_Village_RequestFormations") net.WriteString(faction) net.SendToServer()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ONGLET ACCÈS (grille grades × capacités)
-- ═══════════════════════════════════════════════════════════════════════════
function ShowAccessView(parent, faction)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:Dock(FILL); scroll:DockPadding(RSX(24), RSY(18), RSX(24), RSY(18))
    StyleScroll(scroll)

    local title = vgui.Create("DLabel", scroll); title:Dock(TOP); title:SetTall(RSY(28)); title:DockMargin(0, 0, 0, RSY(8))
    title:SetFont("ArkVillage_Section"); title:SetTextColor(TEXT_GRAY)
    title:SetText("ACCÈS PAR GRADE — coche/décoche chaque capacité")

    if not permsData or permsData.faction ~= faction then
        local l = vgui.Create("DLabel", scroll); l:Dock(TOP); l:SetTall(RSY(30)); l:SetFont("ArkVillage_Grade"); l:SetTextColor(TEXT_DIM); l:SetText("Chargement...")
        net.Start("ARK_Village_RequestPerms") net.WriteString(faction) net.SendToServer()
        return
    end

    local caps     = ARK_VILLAGE_CONFIG.Capabilities
    local canEdit  = permsData.canEditAccess
    -- Colonnes reparties sur la largeur REELLE du panneau : a 150 chacune, huit
    -- capacites sortaient de l'ecran (la grille en avait deja sept).
    local gradeCol = RSX(170)
    local capCol   = math.max(RSX(64), math.floor((parent:GetWide() - RSX(48) - RSX(12) - gradeCol) / #caps))

    local header = vgui.Create("DPanel", scroll); header:Dock(TOP); header:SetTall(RSY(32)); header:DockMargin(0, RSY(2), 0, RSY(8))
    header.Paint = function(self, w, h)
        draw.SimpleText("GRADE", "ArkVillage_Small", RSX(8), h/2, TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        for i, c in ipairs(caps) do
            draw.SimpleText(c.court or string.upper(c.label), "ArkVillage_Small", gradeCol + (i - 1) * capCol + capCol/2, h/2, TEXT_GRAY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    for gi = #ARK_GRADES_ORDERED, 1, -1 do
        local grade = ARK_GRADES_ORDERED[gi]
        if grade ~= "sannin" then
            local row = vgui.Create("DPanel", scroll); row:Dock(TOP); row:SetTall(RSY(44)); row:DockMargin(0, 0, 0, RSY(6))
            row.Paint = function(self, w, h)
                RNDX_Draw(8, 0, 0, w, h, CARD_BG)
                draw.SimpleText(ARK_GetGradeLabel(grade), "ArkVillage_Name", RSX(12), h/2, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            for ci, c in ipairs(caps) do
                local locked      = (c.key == "access" and ARK_VILLAGE_CONFIG.AccessLockGrades[grade])
                local cellEnabled = canEdit and not locked
                local cell = vgui.Create("DButton", row); cell:SetText(""); cell:SetSize(RSY(28), RSY(28))
                cell:SetPos(gradeCol + (ci - 1) * capCol + capCol/2 - RSY(14), RSY(8))
                cell:SetCursor(cellEnabled and "hand" or "arrow")
                cell:SetTooltip(c.label)
                cell.Paint = function(self, w, h)
                    local on  = permsData.grid[grade] and permsData.grid[grade][c.key]
                    local col = locked and GOLD or (on and SUCCESS or INPUT_BG)
                    RNDX_Draw(6, 0, 0, w, h, col)
                    RNDX_Out(6, 0, 0, w, h, BORDER, 1)
                    if on or locked then
                        surface.SetDrawColor(TEXT_WHITE)
                        surface.DrawLine(RSY(7), RSY(15), RSY(12), RSY(20))
                        surface.DrawLine(RSY(12), RSY(20), RSY(21), RSY(8))
                    end
                end
                cell.DoClick = function()
                    if not cellEnabled then return end
                    local cur = permsData.grid[grade] and permsData.grid[grade][c.key]
                    net.Start("ARK_Village_SetPerm")
                        net.WriteString(faction) net.WriteString(grade) net.WriteString(c.key) net.WriteBool(not cur)
                    net.SendToServer()
                end
            end
        end
    end

    local note = vgui.Create("DLabel", scroll); note:Dock(TOP); note:SetTall(RSY(28)); note:DockMargin(0, RSY(10), 0, 0)
    note:SetFont("ArkVillage_Small"); note:SetTextColor(TEXT_DIM)
    note:SetText(canEdit and "Or = verrouillé (le grade garde toujours la gestion des accès)."
        or "Lecture seule — seul le haut commandement (Kage / Cmdt Jonin) peut modifier les accès.")
end

net.Receive("ARK_Village_OpenMenu", function()
    local faction = net.ReadString()
    ARK_Village_OpenMenu(faction)
end)

