-- oink.industries
-- lua source: addons/globalmusic/lua/globalmusic/cl_globalmusic.lua
-- =====================================================================
--  GlobalMusic - CLIENT (lecture + panneau admin + HUD)
-- =====================================================================

local cfg = GlobalMusic.Config

-- Réglages personnels de chaque joueur (sauvegardés)
local cvVolume = CreateClientConVar("globalmusic_cl_volume", "100", true, false, "Ton volume perso pour la musique globale (0-100)", 0, 100)
local cvMute   = CreateClientConVar("globalmusic_cl_mute",   "0",   true, false, "Couper la musique globale pour toi (0/1)", 0, 1)
local cvHUD    = CreateClientConVar("globalmusic_cl_hud",    "1",   true, false, "Afficher le bandeau 'En cours de lecture' (0/1)", 0, 1)

GlobalMusic.Channel      = GlobalMusic.Channel or nil
GlobalMusic.MasterVolume = GlobalMusic.MasterVolume or cfg.DefaultVolume
GlobalMusic.NowPlaying   = GlobalMusic.NowPlaying or nil

-- ---------------------------------------------------------------------
--  Lecture
-- ---------------------------------------------------------------------
local function ComputeVolume()
    if cvMute:GetBool() then return 0 end
    return GlobalMusic.MasterVolume * (cvVolume:GetFloat() / 100)
end

local function ApplyVolume()
    if IsValid(GlobalMusic.Channel) then
        GlobalMusic.Channel:SetVolume(ComputeVolume())
    end
end

local function StopMusic()
    if IsValid(GlobalMusic.Channel) then
        GlobalMusic.Channel:Stop()
    end
    GlobalMusic.Channel = nil
    GlobalMusic.NowPlaying = nil
end

local playToken = 0 -- évite que deux musiques se superposent si on spam

local function PlayMusic(url, title, by, offset)
    StopMusic()
    playToken = playToken + 1
    local myToken = playToken

    GlobalMusic.NowPlaying = { title = title, by = by, loading = true, started = CurTime() }

    sound.PlayURL(url, "noblock", function(channel, errID, errName)
        if myToken ~= playToken then
            if IsValid(channel) then channel:Stop() end
            return
        end

        if not IsValid(channel) then
            GlobalMusic.NowPlaying = nil
            chat.AddText(Color(255, 90, 90), "[Musique] ", color_white,
                "Impossible de lire la musique (" .. tostring(errName or errID) .. ").")
            if GlobalMusic.CanUse(LocalPlayer()) then
                chat.AddText(Color(255, 200, 90), "[Musique] ", color_white,
                    "Vérifie que le lien pointe directement vers un fichier .mp3 / .ogg / .wav.")
            end
            return
        end

        GlobalMusic.Channel = channel
        channel:SetVolume(ComputeVolume())
        channel:Play()

        -- Synchronisation pour les joueurs arrivés en cours de route
        if offset and offset > 2 then
            local len = channel:GetLength()
            if len <= 0 or offset < len then
                channel:SetTime(offset)
            end
        end

        GlobalMusic.NowPlaying.loading = false
    end)
end

net.Receive("GlobalMusic_Play", function()
    local url    = net.ReadString()
    local title  = net.ReadString()
    local by     = net.ReadString()
    local offset = net.ReadFloat()
    GlobalMusic.MasterVolume = net.ReadFloat()
    PlayMusic(url, title, by, offset)
end)

net.Receive("GlobalMusic_Stop", StopMusic)

net.Receive("GlobalMusic_Volume", function()
    GlobalMusic.MasterVolume = net.ReadFloat()
    ApplyVolume()
end)

cvars.AddChangeCallback("globalmusic_cl_volume", ApplyVolume, "GlobalMusic")
cvars.AddChangeCallback("globalmusic_cl_mute",   ApplyVolume, "GlobalMusic")

-- Accessible à TOUS les joueurs : couper/remettre la musique pour soi
concommand.Add("globalmusic_mute", function()
    local muted = not cvMute:GetBool()
    RunConsoleCommand("globalmusic_cl_mute", muted and "1" or "0")
    chat.AddText(Color(120, 200, 255), "[Musique] ", color_white,
        muted and "Musique coupée pour toi." or "Musique réactivée.")
end)

-- ---------------------------------------------------------------------
--  Historique local des liens (panneau admin)
-- ---------------------------------------------------------------------
local HISTORY_FILE = "globalmusic_history.txt"

local function LoadHistory()
    local data = file.Read(HISTORY_FILE, "DATA")
    return data and util.JSONToTable(data) or {}
end

local function AddToHistory(url, title)
    local hist = LoadHistory()
    for i = #hist, 1, -1 do
        if hist[i].url == url then table.remove(hist, i) end
    end
    table.insert(hist, 1, { url = url, title = title })
    while #hist > cfg.HistorySize do table.remove(hist) end
    file.Write(HISTORY_FILE, util.TableToJSON(hist))
end

-- ---------------------------------------------------------------------
--  Panneau admin
-- ---------------------------------------------------------------------
local C_BG     = Color(24, 26, 32, 245)
local C_HEADER = Color(34, 37, 46)
local C_FIELD  = Color(40, 44, 54)
local C_ACCENT = Color(88, 166, 255)
local C_GREEN  = Color(60, 180, 110)
local C_RED    = Color(210, 70, 70)
local C_TEXT   = Color(230, 232, 238)
local C_MUTED  = Color(150, 155, 168)

surface.CreateFont("GlobalMusic_Title", { font = "Roboto", size = 20, weight = 700 })
surface.CreateFont("GlobalMusic_Text",  { font = "Roboto", size = 16, weight = 500 })
surface.CreateFont("GlobalMusic_Small", { font = "Roboto", size = 14, weight = 400 })

local function SendRequest(action, fn)
    net.Start("GlobalMusic_Request")
        net.WriteUInt(action, 2)
        if fn then fn() end
    net.SendToServer()
end

local function StyledButton(parent, text, col, onClick)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetTall(36)
    b.Paint = function(s, w, h)
        local c = s:IsHovered() and Color(col.r + 20, col.g + 20, col.b + 20) or col
        draw.RoundedBox(6, 0, 0, w, h, c)
        draw.SimpleText(text, "GlobalMusic_Text", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") onClick() end
    return b
end

local function StyledEntry(parent, placeholder)
    local e = vgui.Create("DTextEntry", parent)
    e:SetTall(32)
    e:SetFont("GlobalMusic_Text")
    e:SetPlaceholderText(placeholder)
    e:SetPaintBackground(false)
    e.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, C_FIELD)
        if s:HasFocus() then
            surface.SetDrawColor(C_ACCENT)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        s:DrawTextEntryText(C_TEXT, C_ACCENT, C_TEXT)
        if s:GetText() == "" and not s:HasFocus() then
            draw.SimpleText(placeholder, "GlobalMusic_Text", 6, h / 2, C_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    return e
end

local function Label(parent, text, font, col)
    local l = vgui.Create("DLabel", parent)
    l:SetText(text)
    l:SetFont(font or "GlobalMusic_Small")
    l:SetTextColor(col or C_MUTED)
    l:SizeToContents()
    return l
end

local Frame

local function OpenMenu(isPlaying, currentTitle, masterVol)
    if IsValid(Frame) then Frame:Remove() end

    Frame = vgui.Create("DFrame")
    Frame:SetSize(520, 560)
    Frame:Center()
    Frame:SetTitle("")
    Frame:ShowCloseButton(false)
    Frame:MakePopup()
    Frame.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, C_BG)
        draw.RoundedBoxEx(8, 0, 0, w, 44, C_HEADER, true, true, false, false)
        draw.SimpleText("Musique du serveur", "GlobalMusic_Title", 16, 22, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", Frame)
    close:SetText("")
    close:SetSize(32, 32)
    close:SetPos(520 - 40, 6)
    close.Paint = function(s, w, h)
        draw.SimpleText("✕", "GlobalMusic_Title", w / 2, h / 2, s:IsHovered() and C_RED or C_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() Frame:Close() end

    local body = vgui.Create("DPanel", Frame)
    body:Dock(FILL)
    body:DockMargin(10, 34, 10, 10)
    body.Paint = nil

    -- Statut
    local status = Label(body, "", "GlobalMusic_Text", C_TEXT)
    status:Dock(TOP)
    status:DockMargin(0, 0, 0, 10)
    status:SetTall(22)
    status.Think = function(s)
        local np = GlobalMusic.NowPlaying
        local txt = np and ("▶  En cours : " .. np.title .. (np.loading and "  (chargement…)" or ""))
            or (isPlaying and ("▶  En cours : " .. currentTitle) or "■  Aucune musique")
        if s:GetText() ~= txt then s:SetText(txt) end
    end

    Label(body, "Lien de la musique (Dropbox, Google Drive, Discord, lien direct .mp3/.ogg…)"):Dock(TOP)
    local urlEntry = StyledEntry(body, "https://www.dropbox.com/scl/fi/.../musique.mp3?dl=0")
    urlEntry:Dock(TOP)
    urlEntry:DockMargin(0, 4, 0, 10)

    Label(body, "Titre affiché aux joueurs (optionnel)"):Dock(TOP)
    local titleEntry = StyledEntry(body, "Ex : Musique de l'event")
    titleEntry:Dock(TOP)
    titleEntry:DockMargin(0, 4, 0, 12)

    -- Boutons
    local row = vgui.Create("DPanel", body)
    row:Dock(TOP)
    row:SetTall(36)
    row:DockMargin(0, 0, 0, 14)
    row.Paint = nil

    local playBtn = StyledButton(row, "▶  Lancer pour tout le monde", C_GREEN, function()
        local url = string.Trim(urlEntry:GetValue())
        if url == "" then
            chat.AddText(C_RED, "[Musique] ", color_white, "Colle un lien d'abord.")
            return
        end
        local title = string.Trim(titleEntry:GetValue())
        SendRequest(0, function()
            net.WriteString(url)
            net.WriteString(title)
        end)
        AddToHistory(url, title)
    end)
    playBtn:Dock(LEFT)
    playBtn:SetWide(320)

    local stopBtn = StyledButton(row, "■  Arrêter", C_RED, function() SendRequest(1) end)
    stopBtn:Dock(FILL)
    stopBtn:DockMargin(8, 0, 0, 0)

    -- Volume global (envoyé au serveur)
    Label(body, "Volume global (pour tous les joueurs)"):Dock(TOP)
    local volSlider = vgui.Create("DNumSlider", body)
    volSlider:Dock(TOP)
    volSlider:DockMargin(-150, 0, 0, 6)
    volSlider:SetMinMax(0, 100)
    volSlider:SetDecimals(0)
    volSlider:SetValue(math.Round(masterVol * 100))
    volSlider.Label:SetVisible(false)
    volSlider.TextArea:SetTextColor(C_TEXT)
    volSlider.OnValueChanged = function(_, val)
        timer.Create("GlobalMusic_VolDebounce", 0.25, 1, function()
            SendRequest(2, function() net.WriteFloat(math.Clamp(val / 100, 0, 1)) end)
        end)
    end

    -- Volume perso
    Label(body, "Ton volume perso (n'affecte que toi)"):Dock(TOP)
    local myVol = vgui.Create("DNumSlider", body)
    myVol:Dock(TOP)
    myVol:DockMargin(-150, 0, 0, 10)
    myVol:SetMinMax(0, 100)
    myVol:SetDecimals(0)
    myVol:SetConVar("globalmusic_cl_volume")
    myVol.Label:SetVisible(false)
    myVol.TextArea:SetTextColor(C_TEXT)

    -- Historique
    Label(body, "Historique (double-clic pour remplir)"):Dock(TOP)
    local list = vgui.Create("DListView", body)
    list:Dock(FILL)
    list:DockMargin(0, 4, 0, 0)
    list:SetMultiSelect(false)
    list:AddColumn("Titre"):SetFixedWidth(150)
    list:AddColumn("Lien")
    for _, h in ipairs(LoadHistory()) do
        local line = list:AddLine(h.title ~= "" and h.title or "-", h.url)
        line.histURL, line.histTitle = h.url, h.title
    end
    list.DoDoubleClick = function(_, _, line)
        urlEntry:SetValue(line.histURL)
        titleEntry:SetValue(line.histTitle or "")
    end
end

net.Receive("GlobalMusic_OpenMenu", function()
    local playing = net.ReadBool()
    local title   = net.ReadString()
    local vol     = net.ReadFloat()
    OpenMenu(playing, title, vol)
end)

-- ---------------------------------------------------------------------
--  HUD "En cours de lecture" avec petit visualiseur
-- ---------------------------------------------------------------------
local fft = {}

hook.Add("HUDPaint", "GlobalMusic_NowPlaying", function()
    if not cfg.ShowNowPlayingHUD or not cvHUD:GetBool() then return end
    local np = GlobalMusic.NowPlaying
    if not np then return end

    local text = (np.loading and "Chargement : " or "♪  ") .. np.title
    if cvMute:GetBool() then text = text .. "  (muet)" end

    surface.SetFont("GlobalMusic_Small")
    local tw = surface.GetTextSize(text)
    local w, h = tw + 80, 28
    local x, y = ScrW() / 2 - w / 2, 8

    draw.RoundedBox(6, x, y, w, h, Color(20, 22, 28, 200))
    draw.SimpleText(text, "GlobalMusic_Small", x + 10, y + h / 2, C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Mini visualiseur (6 barres)
    local ch = GlobalMusic.Channel
    if IsValid(ch) and ch:GetState() == GMOD_CHANNEL_PLAYING then
        ch:FFT(fft, FFT_256)
        for i = 1, 6 do
            local v = math.Clamp((fft[i * 3] or 0) * 60, 0.1, 1)
            local bh = math.max(2, v * (h - 10))
            surface.SetDrawColor(C_ACCENT)
            surface.DrawRect(x + w - 60 + (i - 1) * 8, y + h - 5 - bh, 5, bh)
        end
    end
end)

-- Si la musique se termine d'elle-même, on retire le bandeau
timer.Create("GlobalMusic_EndCheck", 1, 0, function()
    local np, ch = GlobalMusic.NowPlaying, GlobalMusic.Channel
    if np and not np.loading and IsValid(ch) and ch:GetState() == GMOD_CHANNEL_STOPPED then
        GlobalMusic.NowPlaying = nil
        GlobalMusic.Channel = nil
    end
end)

