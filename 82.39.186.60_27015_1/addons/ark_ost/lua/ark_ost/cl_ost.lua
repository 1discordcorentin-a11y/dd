-- oink.industries
-- lua source: addons/ark_ost/lua/ark_ost/cl_ost.lua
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

include("sh_ost.lua")

local ostFrame
local currentLocalMusic
local favoriteSongs = {}
-- Volume persistant entre les sessions (avant : reset a chaque connexion, il
-- fallait rouvrir le menu pour le rebaisser).
ARK_OST.LocalVolume = math.Clamp(tonumber(cookie.GetString("ark_ost_vol", "1")) or 1, 0, 1)

-- Opt-out : "je ne veux plus entendre les OST des autres". Persistant, renvoye au
-- serveur a chaque spawn (seule protection anti-troll sans admin en ligne).
ARK_OST.OptOut = cookie.GetNumber("ark_ost_optout", 0) == 1

function ARK_OST.SendOptOut()
    net.Start("ARK_OST_SetOptOut")
    net.WriteBool(ARK_OST.OptOut and true or false)
    net.SendToServer()
end

function ARK_OST.SetOptOut(state)
    ARK_OST.OptOut = state and true or false
    cookie.Set("ark_ost_optout", ARK_OST.OptOut and "1" or "0")
    ARK_OST.SendOptOut()
    if ARK_OST.OptOut and ARK_OST_ActiveSounds and ARK_OST_StopIndex then
        for idx in pairs(ARK_OST_ActiveSounds) do ARK_OST_StopIndex(idx) end
    end
end

hook.Add("InitPostEntity", "ARK_OST_SyncOptOut", function()
    timer.Simple(5, function() ARK_OST.SendOptOut() end)
end)
local ARK_OST_YouTubePanel = nil

local currentSongName = nil
local currentSongPath = nil
local currentCategoryKey = nil
local currentSongIndex = 0
local isPaused = false
local isLooping = false
-- Zone ON par defaut : lancer une OST la joue pour TOUT LE MONDE autour, au meme
-- rendu qu'une ecoute locale (plein volume, aucune spatialisation).
-- PREVIEW OFF par defaut : en mode zone on entend DEJA la zone, donc garder la
-- preview activee jouait la musique DEUX FOIS chez le lanceur. Les deux modes sont
-- desormais exclusifs (activer l'un coupe l'autre).
local isZoneMode = true
local isPreviewMode = false
-- Portee par defaut, en metres (le slider va de 10 a 500).
-- A 52.5 unites/metre, 500m = 26000 unites = pratiquement toute la map : c'etait
-- le MAXIMUM du slider mis en valeur par defaut, tout le monde entendait tout.
-- 80m = ~4200 unites, soit une grande place de village, sans deborder au-dela.
local zoneRange = 80

local activeZoneEntIndex = nil

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw
local RNDX_Out    = RNDX.DrawOutlined
local RNDX_Shadow = RNDX.DrawShadows
local RNDX_NO_TR  = RNDX.NO_TR
local RNDX_NO_BR  = RNDX.NO_BR

local baseWidth, baseHeight = 1920, 1080
local scaleX, scaleY = ScrW() / baseWidth, ScrH() / baseHeight
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end
local function RFS(v) return v * math.min(scaleX, scaleY) end

local PANEL_BG      = Color(15, 22, 30)
local PANEL_INNER   = Color(20, 29, 39)
local CARD_BG       = Color(26, 37, 49)
local CARD_HOVER    = Color(34, 48, 63)
local INPUT_BG      = Color(12, 18, 25)

local ACCENT        = Color(64, 142, 224)
local ACCENT_HOVER  = Color(92, 168, 245)

local TEXT_WHITE    = Color(232, 239, 248)
local TEXT_GRAY     = Color(150, 165, 182)
local TEXT_DIM      = Color(98, 112, 130)

local GOLD          = Color(255, 199, 88)
local DANGER        = Color(180, 58, 58)
local DANGER_HOVER  = Color(214, 76, 76)

local SUCCESS       = Color(70, 170, 90)
local SUCCESS_HOVER = Color(88, 196, 112)

local BORDER        = Color(42, 56, 72)
local SCROLL_GRIP   = Color(64, 142, 224, 150)
local SHADOW        = Color(0, 0, 0, 230)

local FAVORITES_FILE = "ark_ost_favorites.txt"
local LoadFavorites, SaveFavorites

LoadFavorites = function()
    if not file.Exists(FAVORITES_FILE, "DATA") then
        file.Write(FAVORITES_FILE, "[]")
    end
    local json = file.Read(FAVORITES_FILE, "DATA") or "[]"
    local data = util.JSONToTable(json) or {}
    favoriteSongs = {}
    for _, path in ipairs(data) do
        favoriteSongs[path] = true
    end
end

SaveFavorites = function()
    local list = {}
    for path, fav in pairs(favoriteSongs or {}) do
        if fav then table.insert(list, path) end
    end
    file.Write(FAVORITES_FILE, util.TableToJSON(list, true))
end

hook.Add("InitPostEntity", "ARK_OST_LoadFavoritesOnInit", function()
    LoadFavorites()
end)

net.Receive("ARK_OST_SendFavorites", function()
    LoadFavorites()
end)

local function RefreshFonts()
    surface.CreateFont("ArkOST_Title",  { font = "Poppins SemiBold", size = RFS(26), weight = 600, antialias = true })
    surface.CreateFont("ArkOST_Button", { font = "Poppins SemiBold", size = RFS(16), weight = 600, antialias = true })
    surface.CreateFont("ArkOST_Heading",{ font = "Poppins SemiBold", size = RFS(15), weight = 600, antialias = true })
    surface.CreateFont("ArkOST_Small",  { font = "Poppins",          size = RFS(13), weight = 500, antialias = true })
    surface.CreateFont("ArkOST_Time",   { font = "Poppins",          size = RFS(12), weight = 500, antialias = true })
    surface.CreateFont("ArkOST_Star",   { font = "Poppins SemiBold", size = RFS(22), weight = 600, antialias = true })
end
RefreshFonts()

hook.Add("OnScreenSizeChanged", "ARK_OST_Rescale", function()
    scaleX, scaleY = ScrW() / baseWidth, ScrH() / baseHeight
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

local function StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(RSX(6))
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(self, w, h)
        RNDX_Draw(w * 0.5, 0, 0, w, h, SCROLL_GRIP)
    end
end

local function MakeButton(parent, text, baseCol, hoverCol, txtCol, font)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    b._anim = 0
    local lc = NewLerp()
    b.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, lc(self._anim, baseCol, hoverCol))
        draw.SimpleText(self.drawText or text, font or "ArkOST_Small", w * 0.5, h * 0.5,
            txtCol or TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

local function MakeToggle(parent, getActive, getText)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetCursor("hand")
    b._anim = 0
    local lc = NewLerp()
    b.Paint = function(self, w, h)
        local active = getActive()
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        local base  = active and SUCCESS or CARD_BG
        local hover = active and SUCCESS_HOVER or CARD_HOVER
        RNDX_Draw(8, 0, 0, w, h, lc(self._anim, base, hover))
        draw.SimpleText(getText(), "ArkOST_Small", w * 0.5, h * 0.5, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

local function StyleSlider(slider)
    slider.Label:SetFont("ArkOST_Small")
    slider.Label:SetTextColor(TEXT_GRAY)
    if IsValid(slider.TextArea) then slider.TextArea:SetVisible(false) end

    slider.Slider.Paint = function(self, w, h)
        if not IsValid(self) or not IsValid(self.Knob) then return end
        RNDX_Draw(RSY(3), 0, h / 2 - RSY(3), w, RSY(6), INPUT_BG)
        local knobW = self.Knob:GetWide()
        local fillW = self:GetSlideX() * (w - knobW) + knobW * 0.5
        RNDX_Draw(RSY(3), 0, h / 2 - RSY(3), fillW, RSY(6), ACCENT)
    end

    slider.Slider.Knob:SetSize(RSX(14), RSX(14))
    slider.Slider.Knob.Paint = function(_, w, h)
        RNDX.DrawCircle(w * 0.5, h * 0.5, w, TEXT_WHITE)
    end
end

local function StopMusic(isStartingNewSong)
    if IsValid(currentLocalMusic) then
        currentLocalMusic:Stop()
        currentLocalMusic = nil
    end

    -- On ne coupe QUE sa propre zone. Avant, cette fonction bouclait sur TOUTES
    -- les stations actives (donc celles des autres joueurs) : lancer sa musique
    -- ou cliquer "Arreter" rendait sourd aux zones d'autrui DEFINITIVEMENT (le
    -- serveur nous croyait toujours a portee, il ne renvoyait donc jamais le son).
    if activeZoneEntIndex and ARK_OST_StopIndex then
        ARK_OST_StopIndex(activeZoneEntIndex)
    end

    if not isStartingNewSong then
        currentSongName = nil
        currentSongPath = nil
        currentSongIndex = 0
        isPaused = false
        activeZoneEntIndex = nil
        -- (plus de RunConsoleCommand("stopsound") : ca coupait TOUS les sons du
        -- jeu - ambiance, jutsu - alors que la station est deja stoppee ci-dessus)
        net.Start("ARK_OST_PlayGlobal")
        net.WriteString("stop")
        net.WriteFloat(0)
        net.WriteFloat(0)
        net.SendToServer()
    end
end

local function UpdateAllVolumes()
    if IsValid(currentLocalMusic) then
        currentLocalMusic:SetVolume(ARK_OST.LocalVolume)
    end
end

local function UpdateEntityVolumes()
    if ARK_OST_ActiveSounds then
        for _, station in pairs(ARK_OST_ActiveSounds) do
            if IsValid(station) then station:SetVolume(ARK_OST.LocalVolume) end
        end
    end
end

-- Annonces du serveur (sv_ost.lua, Annoncer) : le texte arrive comme une
-- donnee et la ligne est composee ici, avec le rendu qu'avait l'ancien
-- BroadcastLua.
local OST_JAUNE, OST_BLANC = Color(255, 200, 0), Color(255, 255, 255)
local OST_ROUGE_PALE, OST_BLEU_PALE, OST_ROUGE = Color(255, 180, 180), Color(180, 220, 255), Color(255, 100, 100)

net.Receive("ARK_OST_Annonce", function()
    local genre = net.ReadUInt(3)
    local qui, quoi = net.ReadString(), net.ReadString()
    if genre == 1 then
        chat.AddText(OST_JAUNE, "[OST] ", OST_BLANC, qui, " joue ", OST_BLEU_PALE, quoi)
    elseif genre == 2 then
        chat.AddText(OST_JAUNE, "[OST] ", OST_BLANC, qui, " a arrete ", OST_ROUGE_PALE, quoi, " pour tout le monde.")
    elseif genre == 3 then
        chat.AddText(OST_JAUNE, "[OST] ", OST_BLANC, qui, " a supprime la zone de ", OST_ROUGE_PALE, quoi)
    elseif genre == 4 then
        chat.AddText(OST_JAUNE, "[OST] ", OST_BLANC, qui, " joue une video ", OST_ROUGE, "YouTube")
    elseif genre == 5 then
        chat.AddText(OST_JAUNE, "[OST] ", OST_BLANC, qui, " a arrete la video ", OST_ROUGE, "YouTube")
    end
end)

-- Le serveur nous donne l'index de NOTRE zone des sa creation (fiable, meme hors
-- PVS) : c'est ce qui rend pause / seek / portee / arret operants.
net.Receive("ARK_OST_ZoneOwner", function()
    activeZoneEntIndex = net.ReadUInt(16)
end)

-- Appele par l'entite quand une station s'arrete : si c'etait la notre, on oublie
-- l'index (sinon un clic pause tardif agissait sur une zone qui n'existe plus, ou
-- pire sur une autre zone ayant recycle le meme index).
function ARK_OST.NotifyZoneGone(entIndex)
    if activeZoneEntIndex == entIndex then
        activeZoneEntIndex = nil
        isPaused = false
    end
end

local function PlaySong(songData, songIndex, categoryKey)
    StopMusic(true)
    currentSongName = songData.name
    currentSongPath = songData.path
    currentSongIndex = songIndex or 0
    currentCategoryKey = categoryKey
    isPaused = false

    if isZoneMode then
        net.Start("ARK_OST_PlayGlobal")
        net.WriteString(songData.path)
        net.WriteFloat(ARK_OST.LocalVolume)
        net.WriteFloat(zoneRange)
        net.SendToServer()

        -- (l'index de la zone arrive par le net ARK_OST_ZoneOwner ci-dessus)
    end

    -- Ecoute locale UNIQUEMENT hors mode zone : en zone, on entend la station de la
    -- zone comme tout le monde (au meme rendu). Garde-fou en dur contre le double son.
    if not isZoneMode then
        sound.PlayFile("sound/" .. songData.path, "noplay", function(station, err)
            if IsValid(station) then
                currentLocalMusic = station
                station:SetVolume(ARK_OST.LocalVolume)
                station:Play()
            else
                sound.PlayFile(songData.path, "noplay", function(s2)
                    if IsValid(s2) then
                        currentLocalMusic = s2
                        s2:SetVolume(ARK_OST.LocalVolume)
                        s2:Play()
                    end
                end)
            end
        end)
    end
end

hook.Add("Think", "ARK_OST_LoopCheck", function()
    if not isLooping then return end
    if not IsValid(currentLocalMusic) then return end
    local len = currentLocalMusic:GetLength()
    if len > 0 and currentLocalMusic:GetTime() >= len - 0.2 then
        currentLocalMusic:SetTime(0)
    end
end)

function ARK_OST.OpenMenu()
    if ARK_MENU and ARK_MENU:IsAnyOpen() then return end
    if IsValid(ostFrame) then return end

    scaleX, scaleY = ScrW() / baseWidth, ScrH() / baseHeight

    local lp = LocalPlayer()
    local isAdmin = IsValid(lp) and (lp:IsAdmin() or lp:IsSuperAdmin())
    local isSuper = IsValid(lp) and lp:IsSuperAdmin()

    ostFrame = vgui.Create("DFrame")
    ostFrame:SetSize(ScrW(), ScrH())
    ostFrame:SetTitle("")
    ostFrame:Center()
    ostFrame:MakePopup()
    ostFrame:SetDraggable(false)
    ostFrame:ShowCloseButton(false)
    ostFrame:SetDeleteOnClose(true)

    if ARK_MENU then ARK_MENU:Set(ostFrame) end

    ostFrame.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self.m_fCreateTime or SysTime())
        surface.SetDrawColor(0, 0, 0, 190)
        surface.DrawRect(0, 0, w, h)
    end

    ostFrame.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE or key == KEY_F7 then
            if ARK_MENU then ARK_MENU:Close() else self:Close() end
        end
    end

    ostFrame.OnClose = function()
        if ARK_MENU and ARK_MENU.Current == ostFrame then
            ARK_MENU.Current = nil
        end
        ostFrame = nil
    end

    local W, H     = RSX(1180), RSY(720)
    local pad      = RSX(22)
    local gap      = RSX(16)
    local headerH  = RSY(50)
    local contentY = pad + headerH + RSY(8)
    local contentH = H - contentY - pad
    local leftW    = RSX(235)

    local zonesW    = isAdmin and RSX(225) or 0
    local zonesGapW = isAdmin and gap or 0

    local middleX = pad + leftW + gap
    local middleW = W - middleX - pad - zonesW - zonesGapW
    local zonesX  = middleX + middleW + gap

    local ytBlock = isSuper and (RSY(46) + gap) or 0
    local ctrlH   = RSY(186)
    local musicH  = contentH - ctrlH - gap - ytBlock
    local ctrlY   = contentY + musicH + gap
    local ytY     = ctrlY + ctrlH + gap

    local root = vgui.Create("DPanel", ostFrame)
    root:SetSize(W, H)
    root:Center()
    root.Paint = function(self, w, h)
        RNDX_Shadow(18, 0, 0, w, h, SHADOW, 32, 45)
        RNDX_Draw(18, 0, 0, w, h, PANEL_BG)
        draw.SimpleText("Bandes originales", "ArkOST_Title", pad, pad + headerH * 0.5 - RSY(2),
            TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        RNDX_Draw(0, pad, contentY - RSY(8), w - pad * 2, RSY(1), BORDER)
    end

    local closeBtn = vgui.Create("DButton", root)
    local closeSz = RSX(34)
    closeBtn:SetSize(closeSz, closeSz)
    closeBtn:SetPos(W - pad - closeSz, pad + (headerH - closeSz) * 0.5)
    closeBtn:SetText("")
    closeBtn:SetCursor("hand")
    closeBtn._anim = 0
    local closeLerp = NewLerp()
    closeBtn.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, closeLerp(self._anim, PANEL_INNER, DANGER))
        draw.SimpleText("✕", "ArkOST_Button", w * 0.5, h * 0.5, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        if ARK_MENU then ARK_MENU:Close() else ostFrame:Close() end
    end

    local left = vgui.Create("DPanel", root)
    left:SetPos(pad, contentY)
    left:SetSize(leftW, contentH)
    left.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end

    local searchBar = vgui.Create("DTextEntry", left)
    searchBar:SetPos(RSX(10), RSY(10))
    searchBar:SetSize(leftW - RSX(20), RSY(38))
    searchBar:SetDrawBackground(false)
    searchBar:SetDrawBorder(false)
    searchBar:SetFont("ArkOST_Small")
    searchBar:SetTextColor(TEXT_WHITE)
    searchBar:SetCursorColor(TEXT_WHITE)
    searchBar:SetUpdateOnType(true)
    searchBar:SetDrawLanguageID(false)
    searchBar:SetPlaceholderText("Rechercher un son...")
    searchBar._anim = 0
    local searchLerp = NewLerp()
    searchBar.Paint = function(self, w, h)
        self._anim = Lerp(FrameTime() * 10, self._anim, self:HasFocus() and 1 or 0)
        RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
        RNDX_Out(8, 0, 0, w, h, searchLerp(self._anim, BORDER, ACCENT), 1)
        self:DrawTextEntryText(TEXT_WHITE, ACCENT, TEXT_WHITE)
        if self:GetValue() == "" and not self:HasFocus() then
            draw.SimpleText(self:GetPlaceholderText(), "ArkOST_Small", RSX(10), h * 0.5,
                TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local categoryScroll = vgui.Create("DScrollPanel", left)
    categoryScroll:SetPos(RSX(8), RSY(58))
    categoryScroll:SetSize(leftW - RSX(16), contentH - RSY(66))
    StyleScroll(categoryScroll)

    -- LES LIGNES VONT DIRECTEMENT DANS LA ZONE DE DEFILEMENT, ancrees en haut.
    -- Une liste intermediaire (DListLayout) ancree en FILL prenait la hauteur
    -- VISIBLE de la zone au lieu de celle de son contenu : la zone ne grandissait
    -- jamais, la molette ne faisait rien, et les musiques au-dela de la huitieme
    -- etaient coupees (report du 13/10/2026, jusqu'a 40 musiques par categorie).
    local categoryList = categoryScroll

    local selectedCat = nil
    local catButtons = {}

    local function SetSelectedCat(key)
        selectedCat = key
    end

    local function MakeCategoryButton(label, key, onClick)
        local b = vgui.Create("DButton", categoryList)
        b:SetTall(RSY(40))
        b:Dock(TOP)
        b:DockMargin(0, 0, 0, RSY(8))
        b:SetText("")
        b:SetCursor("hand")
        b._anim = 0
        local lc = NewLerp()
        b.Paint = function(self, w, h)
            local active = (selectedCat == key)
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            RNDX_Draw(8, 0, 0, w, h, lc(self._anim, active and CARD_HOVER or CARD_BG, CARD_HOVER))
            if active then
                RNDX_Draw(8, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR)
            end
            draw.SimpleText(label, "ArkOST_Button", RSX(16), h * 0.5,
                active and TEXT_WHITE or TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        b.DoClick = onClick
        catButtons[#catButtons + 1] = b
        return b
    end

    local musicPanel = vgui.Create("DPanel", root)
    musicPanel:SetPos(middleX, contentY)
    musicPanel:SetSize(middleW, musicH)
    musicPanel.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end

    local musicScroll = vgui.Create("DScrollPanel", musicPanel)
    musicScroll:SetPos(RSX(10), RSY(10))
    musicScroll:SetSize(middleW - RSX(20), musicH - RSY(20))
    StyleScroll(musicScroll)

    local musicList = musicScroll   -- voir categoryList

    local function BuildSongRow(parent, songData, onPlay)
        local row = vgui.Create("DButton", parent)
        row:SetTall(RSY(44))
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, RSY(6))
        row:SetText("")
        row:SetCursor("hand")
        row._anim = 0
        local lc = NewLerp()
        row.Paint = function(self, w, h)
            local playing = currentSongPath == songData.path
            self._anim = Lerp(FrameTime() * 12, self._anim, self:IsHovered() and 1 or 0)
            RNDX_Draw(8, 0, 0, w, h, lc(self._anim, playing and CARD_HOVER or CARD_BG, CARD_HOVER))
            if playing then
                RNDX_Draw(8, 0, 0, RSX(3), h, ACCENT, RNDX_NO_TR + RNDX_NO_BR)
            end
            draw.SimpleText(songData.name or "Inconnu", "ArkOST_Button", RSX(46), h * 0.5,
                playing and ACCENT or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = onPlay

        local star = vgui.Create("DButton", row)
        star:SetSize(RSY(44), RSY(44))
        star:SetPos(0, 0)
        star:SetText("")
        star:SetCursor("hand")
        star.Paint = function(self, w, h)
            local fav = favoriteSongs[songData.path]
            draw.SimpleText(fav and "★" or "☆", "ArkOST_Star", w * 0.5, h * 0.5,
                fav and GOLD or TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        star.DoClick = function()
            local nowFav = not favoriteSongs[songData.path]
            favoriteSongs[songData.path] = nowFav or nil
            SaveFavorites()
        end
        return row
    end

    local function PopulateMusicList(category, customSongs)
        musicList:Clear()
        -- une nouvelle categorie se lit depuis le debut
        musicScroll:GetVBar():SetScroll(0)
        local songs = customSongs
        if not songs then
            if type(category) == "string" then
                songs = ARK_OST.Music[category]
            end
        end
        if not songs then return end

        for idx, songData in ipairs(songs) do
            local catKey = (category ~= "Favoris" and category) or currentCategoryKey
            BuildSongRow(musicList, songData, function()
                PlaySong(songData, idx, catKey)
            end)
        end

        local spacer = vgui.Create("DPanel", musicList)
        spacer:SetTall(RSY(4))
        spacer:Dock(TOP)
        spacer.Paint = nil
    end

    local searchResults = vgui.Create("DScrollPanel", musicPanel)
    searchResults:SetPos(RSX(10), RSY(10))
    searchResults:SetSize(middleW - RSX(20), musicH - RSY(20))
    searchResults:SetVisible(false)
    searchResults:SetZPos(1)
    searchResults.Paint = function(_, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end
    StyleScroll(searchResults)

    local searchResultsList = searchResults   -- voir categoryList

    local function UpdateSearchResults(query)
        searchResultsList:Clear()
        searchResults:GetVBar():SetScroll(0)
        query = string.lower(query or "")

        if query == "" then
            searchResults:SetVisible(false)
            musicScroll:SetVisible(true)
            return
        end

        searchResults:SetVisible(true)
        musicScroll:SetVisible(false)

        for catName, songs in pairs(ARK_OST.Music or {}) do
            for _, song in ipairs(songs or {}) do
                if string.find(string.lower(song.name), query, 1, true)
                    or string.find(string.lower(catName), query, 1, true)
                    or string.find(string.lower(song.path), query, 1, true) then
                    BuildSongRow(searchResultsList, song, function()
                        PlaySong(song, nil, nil)
                    end)
                end
            end
        end
    end

    searchBar.OnValueChange = function(_, newValue)
        UpdateSearchResults(newValue)
    end

    local ctrlPanel = vgui.Create("DPanel", root)
    ctrlPanel:SetPos(middleX, ctrlY)
    ctrlPanel:SetSize(middleW, ctrlH)
    ctrlPanel.Paint = function(self, w, h)
        RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
    end
    ctrlPanel:DockPadding(RSX(18), RSY(12), RSX(18), RSY(12))

    local row1 = vgui.Create("DPanel", ctrlPanel)
    row1:SetTall(RSY(22))
    row1:Dock(TOP)
    row1:DockMargin(0, 0, 0, RSY(6))
    row1.Paint = function(_, w, h)
        local name = currentSongName or "Aucune musique"
        draw.SimpleText(name, "ArkOST_Heading", 0, h * 0.5, TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if IsValid(currentLocalMusic) then
            local cur = currentLocalMusic:GetTime()
            local total = currentLocalMusic:GetLength()
            draw.SimpleText(
                ARK_OST.FormatTime(cur) .. " / " .. ARK_OST.FormatTime(total),
                "ArkOST_Time", w, h * 0.5,
                TEXT_GRAY, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
            )
        end
    end

    local seekBar = vgui.Create("DPanel", ctrlPanel)
    seekBar:SetTall(RSY(12))
    seekBar:Dock(TOP)
    seekBar:DockMargin(0, 0, 0, RSY(10))
    seekBar.Paint = function(_, w, h)
        RNDX_Draw(RSY(3), 0, h * 0.5 - RSY(3), w, RSY(6), INPUT_BG)
        if IsValid(currentLocalMusic) then
            local len = currentLocalMusic:GetLength()
            if len > 0 then
                local frac = math.Clamp(currentLocalMusic:GetTime() / len, 0, 1)
                RNDX_Draw(RSY(3), 0, h * 0.5 - RSY(3), w * frac, RSY(6), ACCENT)
            end
        end
    end
    seekBar.OnMousePressed = function(self, mc)
        if mc == MOUSE_LEFT and IsValid(currentLocalMusic) then
            local mx = self:CursorPos()
            local frac = math.Clamp(mx / self:GetWide(), 0, 1)
            local len = currentLocalMusic:GetLength()
            if len > 0 then
                currentLocalMusic:SetTime(frac * len)
                if isZoneMode and activeZoneEntIndex then
                    net.Start("ARK_OST_ZoneAction")
                    net.WriteUInt(3, 3)
                    net.WriteFloat(frac)
                    net.SendToServer()
                end
            end
        end
    end

    -- Rangée lecture
    local row3 = vgui.Create("DPanel", ctrlPanel)
    row3:SetTall(RSY(36))
    row3:Dock(TOP)
    row3:DockMargin(0, 0, 0, RSY(8))
    row3.Paint = nil

    local stopBtn = MakeButton(row3, "Arrêter", CARD_BG, CARD_HOVER)
    stopBtn:Dock(LEFT)
    stopBtn:SetWide(RSX(78))
    stopBtn.DoClick = function() StopMusic(false) end

    local sp1 = vgui.Create("DPanel", row3); sp1:Dock(LEFT); sp1:SetWide(RSX(8)); sp1.Paint = nil

    local prevBtn = MakeButton(row3, "◄◄", CARD_BG, CARD_HOVER)
    prevBtn:Dock(LEFT)
    prevBtn:SetWide(RSX(48))
    prevBtn.DoClick = function()
        if not currentCategoryKey then return end
        local songs = ARK_OST.Music[currentCategoryKey]
        if not songs or #songs == 0 then return end
        local idx = currentSongIndex - 1
        if idx < 1 then idx = #songs end
        PlaySong(songs[idx], idx, currentCategoryKey)
    end

    local sp2 = vgui.Create("DPanel", row3); sp2:Dock(LEFT); sp2:SetWide(RSX(5)); sp2.Paint = nil

    local playPauseBtn = MakeButton(row3, "Pause", ACCENT, ACCENT_HOVER)
    playPauseBtn:Dock(LEFT)
    playPauseBtn:SetWide(RSX(92))
    playPauseBtn.Think = function(self) self.drawText = isPaused and "Reprendre" or "Pause" end
    playPauseBtn.DoClick = function()
        isPaused = not isPaused
        if IsValid(currentLocalMusic) then
            if isPaused then currentLocalMusic:Pause() else currentLocalMusic:Play() end
        end
        -- Uniquement SA zone (avant : boucle sur toutes les stations -> on mettait
        -- en pause la musique des autres joueurs chez soi, sans jamais pouvoir la
        -- reprendre puisque l'opcode n'est envoye que pour sa propre zone).
        if activeZoneEntIndex and ARK_OST_ActiveSounds then
            local st = ARK_OST_ActiveSounds[activeZoneEntIndex]
            if IsValid(st) then
                if isPaused then st:Pause() else st:Play() end
            end
        end
        if isZoneMode and activeZoneEntIndex then
            net.Start("ARK_OST_ZoneAction")
            net.WriteUInt(isPaused and 1 or 2, 3)
            net.SendToServer()
        end
    end

    local sp3 = vgui.Create("DPanel", row3); sp3:Dock(LEFT); sp3:SetWide(RSX(5)); sp3.Paint = nil

    local nextBtn = MakeButton(row3, "►►", CARD_BG, CARD_HOVER)
    nextBtn:Dock(LEFT)
    nextBtn:SetWide(RSX(48))
    nextBtn.DoClick = function()
        if not currentCategoryKey then return end
        local songs = ARK_OST.Music[currentCategoryKey]
        if not songs or #songs == 0 then return end
        local idx = currentSongIndex + 1
        if idx > #songs then idx = 1 end
        PlaySong(songs[idx], idx, currentCategoryKey)
    end

    local sp4 = vgui.Create("DPanel", row3); sp4:Dock(LEFT); sp4:SetWide(RSX(8)); sp4.Paint = nil

    local loopBtn = MakeToggle(row3,
        function() return isLooping end,
        function() return isLooping and "Loop ON" or "Loop" end)
    loopBtn:Dock(LEFT)
    loopBtn:SetWide(RSX(68))
    loopBtn.DoClick = function() isLooping = not isLooping end

    local volSlider = vgui.Create("DNumSlider", row3)
    volSlider:Dock(FILL)
    volSlider:DockMargin(RSX(15), 0, 0, 0)
    volSlider:SetText("Volume local : " .. math.Round(ARK_OST.LocalVolume * 100) .. "%")
    volSlider:SetMin(0)
    volSlider:SetMax(100)
    volSlider:SetDecimals(0)
    volSlider:SetValue(math.Round(ARK_OST.LocalVolume * 100))
    StyleSlider(volSlider)
    volSlider.OnValueChanged = function(_, val)
        val = math.floor(val + 0.5)
        ARK_OST.LocalVolume = val / 100
        volSlider:SetText("Volume local : " .. val .. "%")
        cookie.Set("ark_ost_vol", tostring(ARK_OST.LocalVolume))   -- persiste
        UpdateAllVolumes()
        UpdateEntityVolumes()
    end

    local row4 = vgui.Create("DPanel", ctrlPanel)
    row4:SetTall(RSY(36))
    row4:Dock(TOP)
    row4:DockMargin(0, 0, 0, 0)
    row4.Paint = nil

    local zoneBtn = MakeToggle(row4,
        function() return isZoneMode end,
        function() return isZoneMode and "Zone : ON" or "Zone : OFF" end)
    zoneBtn:Dock(LEFT)
    zoneBtn:SetWide(RSX(112))
    -- Zone et Preview sont EXCLUSIFS : en zone on entend deja la musique, activer
    -- la preview en plus la jouerait deux fois chez le lanceur.
    zoneBtn.DoClick = function()
        isZoneMode = not isZoneMode
        if isZoneMode then isPreviewMode = false end
    end

    local sp5 = vgui.Create("DPanel", row4); sp5:Dock(LEFT); sp5:SetWide(RSX(6)); sp5.Paint = nil

    local prevCbBtn = MakeToggle(row4,
        function() return isPreviewMode end,
        function() return isPreviewMode and "Preview : ON" or "Preview : OFF" end)
    prevCbBtn:Dock(LEFT)
    prevCbBtn:SetWide(RSX(116))
    prevCbBtn.DoClick = function()
        isPreviewMode = not isPreviewMode
        if isPreviewMode then isZoneMode = false end   -- exclusif (voir Zone)
    end

    local spOO = vgui.Create("DPanel", row4); spOO:Dock(LEFT); spOO:SetWide(RSX(6)); spOO.Paint = nil

    -- Opt-out : rend sourd aux OST des AUTRES joueurs, de facon persistante.
    local optOutBtn = MakeToggle(row4,
        function() return ARK_OST.OptOut end,
        function() return ARK_OST.OptOut and "Sourd : ON" or "Sourd : OFF" end)
    optOutBtn:Dock(LEFT)
    optOutBtn:SetWide(RSX(112))
    optOutBtn:SetTooltip("Ne plus entendre les musiques lancees par les autres joueurs (memorise)")
    optOutBtn.DoClick = function() ARK_OST.SetOptOut(not ARK_OST.OptOut) end

    local sp6 = vgui.Create("DPanel", row4); sp6:Dock(LEFT); sp6:SetWide(RSX(12)); sp6.Paint = nil

    local zoneSlider = vgui.Create("DNumSlider", row4)
    zoneSlider:Dock(FILL)
    zoneSlider:SetText("Portée : " .. zoneRange .. "m")
    zoneSlider:SetMin(10)
    zoneSlider:SetMax(500)
    zoneSlider:SetDecimals(0)
    zoneSlider:SetValue(zoneRange)
    StyleSlider(zoneSlider)

    local lastZoneRange = zoneRange
    zoneSlider.OnValueChanged = function(_, val)
        val = math.floor(val + 0.5)
        zoneRange = val
        zoneSlider:SetText("Portée : " .. val .. "m")
    end
    zoneSlider.Think = function(self)
        if self.Slider and not self.Slider.Depressed then
            if zoneRange ~= lastZoneRange then
                lastZoneRange = zoneRange
                if isZoneMode and activeZoneEntIndex then
                    net.Start("ARK_OST_ZoneAction")
                    net.WriteUInt(4, 3)
                    net.WriteFloat(zoneRange)
                    net.SendToServer()
                end
            end
        end
    end

    -- Ordre EXPLICITE des categories (ARK_OST.CategoryOrder, ex "Nouveau" en tete) ;
    -- toute categorie non listee est ajoutee a la suite (pairs = ordre non garanti).
    local orderedCats, seenCats = {}, {}
    for _, cat in ipairs(ARK_OST.CategoryOrder or {}) do
        if ARK_OST.Music[cat] then
            orderedCats[#orderedCats + 1] = cat
            seenCats[cat] = true
        end
    end
    for category, _ in pairs(ARK_OST.Music) do
        if not seenCats[category] then orderedCats[#orderedCats + 1] = category end
    end

    local firstCategory
    for _, category in ipairs(orderedCats) do
        if not firstCategory then firstCategory = category end
        MakeCategoryButton(category, category, function()
            SetSelectedCat(category)
            PopulateMusicList(category)
        end)
    end

    MakeCategoryButton("★ Favoris", "Favoris", function()
        SetSelectedCat("Favoris")
        local songs = {}
        for path, _ in pairs(favoriteSongs) do
            local sd = ARK_OST.GetSongByPath(path)
            if sd then table.insert(songs, sd) end
        end
        PopulateMusicList("Favoris", songs)
    end)

    if isAdmin then
        local zonesPanel = vgui.Create("DPanel", root)
        zonesPanel:SetPos(zonesX, contentY)
        zonesPanel:SetSize(zonesW, contentH)
        zonesPanel.Paint = function(self, w, h)
            RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
            draw.SimpleText("Zones actives", "ArkOST_Heading", RSX(14), RSY(16),
                TEXT_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        local zonesScroll = vgui.Create("DScrollPanel", zonesPanel)
        zonesScroll:SetPos(RSX(8), RSY(44))
        zonesScroll:SetSize(zonesW - RSX(16), contentH - RSY(52))
        StyleScroll(zonesScroll)

        local zonesList = zonesScroll   -- voir categoryList

        local function RebuildZones()
            if not IsValid(zonesList) then return end
            zonesList:Clear()

            local p = LocalPlayer()
            if not IsValid(p) then return end
            local myPos = p:GetPos()

            for _, ent in ipairs(ents.FindByClass("ent_ark_ostsound")) do
                if not IsValid(ent) then continue end

                local dist = myPos:Distance(ent:GetPos())
                local maxDist = ent:GetNWFloat("OST_MaxDistance", 16000)
                if dist > maxDist * 1.5 then continue end

                local sName = ent:GetNWString("OST_SongName", "Musique inconnue")
                local sOwner = ent:GetNWString("OST_OwnerName", "Inconnu")
                local bPaused = ent:GetNWBool("OST_Paused", false)
                local ownerSID = ent:GetNWString("OST_OwnerSID", "")

                local zoneRow = vgui.Create("DPanel", zonesList)
                zoneRow:SetTall(RSY(50))
                zoneRow:Dock(TOP)
                zoneRow:DockMargin(0, 0, 0, RSY(6))
                zoneRow.Paint = function(_, w, h)
                    RNDX_Draw(8, 0, 0, w, h, CARD_BG)

                    local displayName = #sName > 18 and string.sub(sName, 1, 18) .. ".." or sName
                    draw.SimpleText(displayName, "ArkOST_Small", RSX(10), RSY(9),
                        TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    draw.SimpleText(sOwner, "ArkOST_Time", RSX(10), RSY(28),
                        TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

                    if bPaused then
                        draw.SimpleText("PAUSE", "ArkOST_Time", w - RSX(10), RSY(9),
                            GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
                    end
                end

                local delBtn = vgui.Create("DButton", zoneRow)
                delBtn:SetSize(RSX(22), RSX(22))
                delBtn:SetText("")
                delBtn:SetCursor("hand")
                delBtn.Paint = function(self, w, h)
                    local col = self:IsHovered() and DANGER_HOVER or DANGER
                    RNDX_Draw(6, 0, 0, w, h, col)
                    draw.SimpleText("✕", "ArkOST_Time", w * 0.5, h * 0.5, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                delBtn.PerformLayout = function(self)
                    self:SetPos(zoneRow:GetWide() - RSX(32), RSY(24))
                end
                delBtn.DoClick = function()
                    net.Start("ARK_OST_ZoneAction")
                    net.WriteUInt(5, 3)
                    net.WriteString(ownerSID)
                    net.SendToServer()
                end
            end
        end

        RebuildZones()
        zonesPanel.Think = function(self)
            self._nextRefresh = self._nextRefresh or 0
            if CurTime() < self._nextRefresh then return end
            self._nextRefresh = CurTime() + 1
            RebuildZones()
        end
    end

    if isSuper then
        local ytPanel = vgui.Create("DPanel", root)
        ytPanel:SetPos(middleX, ytY)
        ytPanel:SetSize(middleW, RSY(46))
        ytPanel.Paint = function(self, w, h)
            RNDX_Draw(12, 0, 0, w, h, PANEL_INNER)
            RNDX_Draw(12, 0, 0, RSX(3), h, DANGER, RNDX_NO_TR + RNDX_NO_BR)
        end
        ytPanel:DockPadding(RSX(14), RSY(7), RSX(10), RSY(7))

        local ytLabel = vgui.Create("DPanel", ytPanel)
        ytLabel:Dock(LEFT)
        ytLabel:SetWide(RSX(70))
        ytLabel.Paint = function(_, w, h)
            draw.SimpleText("YouTube", "ArkOST_Button", 0, h * 0.5, DANGER_HOVER, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local ytEntry = vgui.Create("DTextEntry", ytPanel)
        ytEntry:Dock(FILL)
        ytEntry:DockMargin(RSX(6), 0, RSX(8), 0)
        ytEntry:SetDrawBackground(false)
        ytEntry:SetDrawBorder(false)
        ytEntry:SetFont("ArkOST_Small")
        ytEntry:SetTextColor(TEXT_WHITE)
        ytEntry:SetCursorColor(TEXT_WHITE)
        ytEntry:SetDrawLanguageID(false)
        ytEntry:SetPlaceholderText("Coller un lien YouTube...")
        ytEntry._anim = 0
        local ytLerp = NewLerp()
        ytEntry.Paint = function(self, w, h)
            self._anim = Lerp(FrameTime() * 10, self._anim, self:HasFocus() and 1 or 0)
            RNDX_Draw(8, 0, 0, w, h, INPUT_BG)
            RNDX_Out(8, 0, 0, w, h, ytLerp(self._anim, BORDER, DANGER), 1)
            self:DrawTextEntryText(TEXT_WHITE, DANGER_HOVER, TEXT_WHITE)
            if self:GetValue() == "" and not self:HasFocus() then
                draw.SimpleText(self:GetPlaceholderText(), "ArkOST_Small", RSX(10), h * 0.5,
                    TEXT_DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        local ytPlayBtn = MakeButton(ytPanel, "Lancer", DANGER, DANGER_HOVER)
        ytPlayBtn:Dock(RIGHT)
        ytPlayBtn:SetWide(RSX(90))
        ytPlayBtn.DoClick = function()
            local url = ytEntry:GetText()
            if not url or url == "" then return end
            local videoID = ARK_OST.ExtractYouTubeID(url)
            if not videoID then
                chat.AddText(Color(255, 100, 100), "[OST] Lien YouTube invalide.")
                return
            end
            net.Start("ARK_OST_PlayYouTube")
            net.WriteString(url)
            net.SendToServer()
            ytEntry:SetText("")
            if ARK_MENU then ARK_MENU:Close() else ostFrame:Close() end
        end

        local ytStopBtn = MakeButton(ytPanel, "Stop YT", CARD_BG, CARD_HOVER)
        ytStopBtn:Dock(RIGHT)
        ytStopBtn:SetWide(RSX(90))
        ytStopBtn:DockMargin(0, 0, RSX(6), 0)
        ytStopBtn.DoClick = function()
            net.Start("ARK_OST_StopYouTube")
            net.SendToServer()
        end
    end

    if firstCategory then
        SetSelectedCat(firstCategory)
        PopulateMusicList(firstCategory)
    else
        SetSelectedCat("Favoris")
        PopulateMusicList("Favoris", {})
    end
end

net.Receive("ARK_OST_Open", function()
    if not IsValid(ostFrame) then ARK_OST.OpenMenu() end
end)

net.Receive("ARK_OST_Close", function()
    if IsValid(ostFrame) then ostFrame:Close() end
end)

hook.Add("PostDrawTranslucentRenderables", "ARK_OST_DrawZoneSphere", function()
    if not IsValid(ostFrame) then return end
    if not isZoneMode then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local zoneUnits = zoneRange * 52.5
    render.DrawWireframeSphere(lp:GetPos(), zoneUnits, 30, 30, Color(255, 255, 255, 40), true)
end)

local function StopYouTubePlayer()
    if IsValid(ARK_OST_YouTubePanel) then
        ARK_OST_YouTubePanel:Remove()
        ARK_OST_YouTubePanel = nil
    end
end

local function SetYouTubeVolume(vol01)
    if IsValid(ARK_OST_YouTubePanel) then
        local jsVol = math.Clamp(math.floor(vol01 * 100), 0, 100)
        ARK_OST_YouTubePanel:RunJavascript(string.format("try{document.querySelector('video').volume=%0.2f;}catch(e){}", jsVol / 100))
    end
end

hook.Add("Think", "ARK_OST_YouTubeVolumeSync", function()
    if not IsValid(ARK_OST_YouTubePanel) then return end
    if not ARK_OST_YouTubePanel._lastVolSync or CurTime() - ARK_OST_YouTubePanel._lastVolSync > 0.5 then
        ARK_OST_YouTubePanel._lastVolSync = CurTime()
        SetYouTubeVolume(ARK_OST.LocalVolume or 0.7)
    end
end)

net.Receive("ARK_OST_PlayYouTube", function()
    local videoID = net.ReadString()
    local playerName = net.ReadString()

    if not ARK_OST.IsValidYouTubeID(videoID) then return end

    StopMusic(true)
    StopYouTubePlayer()

    ARK_OST_YouTubePanel = vgui.Create("DHTML")
    ARK_OST_YouTubePanel:SetSize(640, 360)
    ARK_OST_YouTubePanel:SetPos(-1000, -1000)
    ARK_OST_YouTubePanel:SetMouseInputEnabled(false)
    ARK_OST_YouTubePanel:SetKeyboardInputEnabled(false)

    local vol = math.Clamp(math.floor((ARK_OST.LocalVolume or 0.7) * 100), 0, 100)
    local embedURL = string.format(
        "https://www.youtube.com/embed/%s?autoplay=1&volume=%d&controls=0&disablekb=1&fs=0&modestbranding=1&playsinline=1",
        videoID, vol)
    ARK_OST_YouTubePanel:OpenURL(embedURL)

    ARK_OST_YouTubePanel.OnFinishLoadingDocument = function(self)
        timer.Simple(1, function()
            if IsValid(self) then
                local jsVol = math.Clamp(math.floor((ARK_OST.LocalVolume or 0.7) * 100), 0, 100)
                self:RunJavascript(string.format(
                    "try{document.querySelector('video').volume=%0.2f;}catch(e){}", jsVol / 100))
            end
        end)
    end

    chat.AddText(
        Color(255, 200, 0), "[OST] ",
        Color(255, 255, 255), playerName,
        Color(255, 255, 255), " joue une vidéo ",
        Color(255, 100, 100), "YouTube")
end)

net.Receive("ARK_OST_StopYouTube", function()
    StopYouTubePlayer()

    chat.AddText(
        Color(255, 200, 0), "[OST] ",
        Color(255, 255, 255), "La vidéo YouTube a été arrêtée.")
end)

