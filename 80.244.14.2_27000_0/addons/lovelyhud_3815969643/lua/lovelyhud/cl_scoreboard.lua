-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_scoreboard.lua
--[[
    lovelyHud – Scoreboard (hold TAB)

    Replaces the default scoreboard, and FAdmin's on DarkRP. Uses the colors of the current theme.
    Click a player for more options, admins get a button for their admin menu.
]]

local D = LovelyHud.Draw
local S = D.S
local L = LovelyHud.L

local board
local fadminOpen = false

local function Active()
    return LovelyHud.Config.Scoreboard and LovelyHud.IsSupported()
end

-- DarkRP's FAdmin scoreboard would show up instead of ours, so its hooks step aside while ours is
-- on. They're kept and come back when a superadmin turns ours off (editor, Server tab).
local fadminHooks = {}

local function UpdateFAdminBoard()
    local active = Active()
    for _, event in ipairs({ "ScoreboardShow", "ScoreboardHide" }) do
        local hooks = hook.GetTable()[event]
        if active and hooks and hooks.FAdmin_scoreboard then
            fadminHooks[event] = hooks.FAdmin_scoreboard
            hook.Remove(event, "FAdmin_scoreboard")
        elseif not active and fadminHooks[event] then
            hook.Add(event, "FAdmin_scoreboard", fadminHooks[event])
            fadminHooks[event] = nil
        end
    end
end

hook.Add("InitPostEntity", "LovelyHud_Scoreboard", UpdateFAdminBoard)
hook.Add("LovelyHud_ConfigChanged", "LovelyHud_Scoreboard", UpdateFAdminBoard)
if GAMEMODE then UpdateFAdminBoard() end -- this file was reloaded while playing

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------

local PING_GOOD, PING_OK, PING_BAD = Color(90, 210, 120), Color(240, 190, 70), Color(240, 80, 80)

local function PingColor(ping)
    return ping < 80 and PING_GOOD or ping < 150 and PING_OK or PING_BAD
end

-- "admin" -> "Admin", nothing for normal players
local function Rank(ply)
    local group = ply:GetUserGroup()
    if group == "" or group == "user" then return end
    return (string.gsub(group, "^%l", string.upper))
end

local function SortedPlayers(darkrp)
    local list = player.GetAll()
    table.sort(list, function(a, b)
        if darkrp then
            if a:Team() ~= b:Team() then return a:Team() < b:Team() end
        elseif a:Frags() ~= b:Frags() then
            return a:Frags() > b:Frags()
        end
        return string.lower(a:Nick()) < string.lower(b:Nick())
    end)
    return list
end

-- lovelyHud's admin menu, or else the menu of whichever admin mod the server uses
local function AdminMenu()
    if LovelyHud.HasAdminMenu() then
        return function()
            board:SetVisible(false)
            LovelyHud.OpenAdminMenu()
        end
    end

    if not LovelyHud.IsAdmin(LocalPlayer()) then return end
    if sam then return function() RunConsoleCommand("sam", "menu") end end
    if ulx then return function() RunConsoleCommand("ulx", "menu") end end
    if serverguard then return function() RunConsoleCommand("serverguard_menu_toggle") end end
    if FAdmin then
        return function()
            -- FAdmin's menu stays open while TAB is held and closes with it
            board:SetVisible(false)
            RunConsoleCommand("+FAdmin_menu")
            fadminOpen = true
        end
    end
end

-- Where the columns go in a row of this width
local function Columns(w, minimal)
    local col = { avatar = S(minimal and 26 or 32), muteSize = S(28) }
    col.avatarX = S(10)
    col.nameX = col.avatarX + col.avatar + S(12)
    col.muteX = w - S(8) - col.muteSize
    col.ping = col.muteX - S(14)                 -- right edge of the ping
    col.job = math.floor(w * 0.52)               -- DarkRP: left edge of the job
    col.deaths = col.ping - S(80)                -- Sandbox: right edges of deaths and kills
    col.kills = col.deaths - S(70)
    return col
end

------------------------------------------------------------------------
-- Player rows
------------------------------------------------------------------------

local function OpenPlayerMenu(ply, c)
    if IsValid(board.menu) then board.menu:Remove() end

    -- text, what it does, its icon
    local options = {
        { L"Copy SteamID", function() SetClipboardText(ply:SteamID()) end, D.Icons.copy },
        { L"Steam profile", function() ply:ShowProfile() end, D.Icons.profile },
    }
    if ply ~= LocalPlayer() then
        local muted = ply:IsMuted()
        table.insert(options, { muted and L"Unmute" or L"Mute", function() ply:SetMuted(not ply:IsMuted()) end, muted and D.Mat.Speaker or D.Mat.Muted })
    end
    if LovelyHud.HasAdminMenu() then
        table.insert(options, { L"Admin actions", function()
            board:SetVisible(false)
            LovelyHud.OpenAdminMenu(ply)
        end, D.Icons.admin })
    end

    -- as wide as its longest option
    local itemH, menuW, icon = S(34), S(180), S(16)
    for _, option in ipairs(options) do menuW = math.max(menuW, D.TextWidth(option[1], "LovelyHud_Small") + icon + S(42)) end
    local menu = vgui.Create("EditablePanel", board)
    menu:SetSize(menuW, #options * itemH + S(12))
    local mx, my = board:CursorPos()
    menu:SetPos(math.min(mx, board:GetWide() - menu:GetWide() - S(8)), math.min(my, board:GetTall() - menu:GetTall() - S(8)))

    local bg = Color(c.Background.r, c.Background.g, c.Background.b, 250)
    menu.Paint = function(_, w, h)
        D.Box(0, 0, w, h, S(10), bg)
    end

    for i, option in ipairs(options) do
        local item = vgui.Create("DButton", menu)
        item:SetText("")
        item:SetPos(S(6), S(6) + (i - 1) * itemH)
        item:SetSize(menu:GetWide() - S(12), itemH)
        item.Paint = function(self, w, h)
            if self:IsHovered() then D.RoundedBox(S(6), 0, 0, w, h, c.Track) end
            D.Icon(option[3], S(10) + icon / 2, h / 2, icon, self:IsHovered() and c.Accent or c.TextDim)
            D.Text(option[1], "LovelyHud_Small", S(10) + icon + S(10), h / 2, c.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        item.DoClick = function()
            option[2]()
            menu:Remove()
        end
    end

    board.menu, board.menuPlayer = menu, ply
end

-- The player model's face (the job's look), for the scoreboard on DarkRP and the admin menu.
-- radius rounds its corners. 3D models ignore the clipping of the panels around them:
-- pass clip to cut it off at that panel's edges.
function LovelyHud.ModelPortrait(parent, ply, size, radius, clip)
    local mdl = vgui.Create("DModelPanel", parent)
    mdl:SetSize(size, size)
    mdl:SetMouseInputEnabled(false)
    mdl:SetModel(ply:GetModel())
    mdl.LayoutEntity = function() end -- don't spin

    local ent = mdl.Entity
    if not IsValid(ent) then return mdl end

    ent:SetSkin(ply:GetSkin())
    for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
    ent.GetPlayerColor = function() return IsValid(ply) and ply:GetPlayerColor() or Vector(1, 1, 1) end

    -- camera in front of the face. The head bone sits low (around the chin), so aim
    -- a little higher and stay far enough back that hair and hats fit in as well.
    ent:SetupBones()
    local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
    local head = bone and ent:GetBonePosition(bone) or ent:OBBCenter() + Vector(0, 0, 20)
    local face = head + Vector(0, 0, 3)
    mdl:SetLookAt(face)
    mdl:SetCamPos(face + Vector(28, 0, 0))
    mdl:SetFOV(32)

    -- A model with less than full alpha is drawn see-through and shows its insides (collar, back
    -- of the head). While it fades, its depth goes in first so only its front gets drawn.
    mdl.PreDrawModel = function(self, entity)
        local alpha = self:GetAlpha()
        if alpha >= 255 then return end
        render.SetBlend(1)
        render.OverrideColorWriteEnable(true, false)
        entity:DrawModel()
        render.OverrideColorWriteEnable(false, false)
        render.SetBlend(alpha / 255)
    end

    local paint = mdl.Paint
    mdl.Paint = function(self, w, h)
        if self:GetAlpha() <= 0 then return end
        if clip then
            local lx, ly = clip:LocalToScreen(0, 0)
            render.SetScissorRect(lx, ly, lx + clip:GetWide(), ly + clip:GetTall(), true)
        end
        D.ClipRounded(w, h, radius, paint, self, w, h)
        if clip then render.SetScissorRect(0, 0, 0, 0, false) end
    end

    return mdl
end

-- DarkRP: the player model instead of the Steam avatar, cut off where the list ends
local function AddPortrait(row, ply, list, col, rowH)
    local mdl = LovelyHud.ModelPortrait(row, ply, col.avatar, S(6), list)
    mdl:SetPos(col.avatarX, math.floor((rowH - col.avatar) / 2))
end

local portraitBg = Color(0, 0, 0, 60)

local function AddRow(list, ply, c, darkrp, minimal, rowH)
    local row = vgui.Create("DButton", list)
    row:SetText("")
    row:Dock(TOP)
    row:SetTall(rowH)

    local col = Columns(1, minimal)
    if darkrp then
        AddPortrait(row, ply, list, col, rowH)
    else
        local avatar = vgui.Create("AvatarImage", row)
        avatar:SetSize(col.avatar, col.avatar)
        avatar:SetPos(col.avatarX, math.floor((rowH - col.avatar) / 2))
        avatar:SetPlayer(ply, 64)
        avatar:SetMouseInputEnabled(false)
    end

    -- speaker button to mute someone (not yourself)
    local mute
    if ply ~= LocalPlayer() then
        mute = vgui.Create("DButton", row)
        mute:SetText("")
        mute.Paint = function(self, w, h)
            if not IsValid(ply) then return end
            local muted = ply:IsMuted()
            local color = muted and c.LowAmmo or self:IsHovered() and c.Text or c.TextDim
            D.Icon(muted and D.Mat.Muted or D.Mat.Speaker, w / 2, h / 2, w * 0.8, color)
        end
        mute.DoClick = function() ply:SetMuted(not ply:IsMuted()) end
    end

    row.PerformLayout = function(self, w, h)
        if mute then
            local cols = Columns(w, minimal)
            mute:SetSize(cols.muteSize, cols.muteSize)
            mute:SetPos(cols.muteX, math.floor((h - cols.muteSize) / 2))
        end
    end

    local nameFont, smallFont = D.Font("LovelyHud_Value", minimal), D.Font("LovelyHud_Small", minimal)

    row.Paint = function(self, w, h)
        if not IsValid(ply) then return end
        local cols = Columns(w, minimal)

        if self:IsHovered() or (IsValid(board.menu) and board.menuPlayer == ply) then
            D.RoundedBox(S(8), 0, 0, w, h, c.Track)
        end
        if ply == LocalPlayer() then
            D.RoundedBox(S(2), 0, S(10), S(3), h - S(20), c.Accent)
        end
        if darkrp then -- soft frame behind the player model
            D.RoundedBox(S(6), cols.avatarX, math.floor((h - cols.avatar) / 2), cols.avatar, cols.avatar, portraitBg)
        end

        -- rank badge right after the name
        local rank = Rank(ply)
        local rankW = rank and D.TextWidth(rank, smallFont) + S(14) or 0
        local nameEnd = darkrp and cols.job - S(16) or cols.kills - S(60)
        local name = D.FitText(ply:Nick(), nameFont, nameEnd - cols.nameX - (rank and rankW + S(8) or 0))
        local nameW = D.Text(name, nameFont, cols.nameX, h / 2, c.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if rank then
            local bh = D.FontHeight(smallFont) + S(4)
            local bx = cols.nameX + nameW + S(8)
            D.RoundedBox(math.floor(bh / 2), bx, (h - bh) / 2, rankW, bh, board.badge)
            D.Text(rank, smallFont, bx + rankW / 2, h / 2, c.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if darkrp then
            -- job with a dot in the team color
            local dot = S(minimal and 7 or 8)
            D.RoundedBox(dot / 2, cols.job, (h - dot) / 2, dot, dot, team.GetColor(ply:Team()))
            local job = ply.getDarkRPVar and ply:getDarkRPVar("job") or team.GetName(ply:Team())
            D.Text(D.FitText(job, smallFont, cols.ping - S(60) - cols.job), smallFont, cols.job + dot + S(8), h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            D.Text(tostring(ply:Frags()), nameFont, cols.kills, h / 2, c.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            D.Text(tostring(ply:Deaths()), nameFont, cols.deaths, h / 2, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        if ply:IsBot() then
            D.Text("BOT", smallFont, cols.ping, h / 2, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        else
            local ping = ply:Ping()
            D.Text(tostring(ping), smallFont, cols.ping, h / 2, PingColor(ping), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    row.DoClick = function() OpenPlayerMenu(ply, c) end
end

------------------------------------------------------------------------
-- The board
------------------------------------------------------------------------

local function Build()
    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local c, minimal = theme.Colors, settings.minimal == true
    local darkrp = LovelyHud.Gamemode() == "darkrp"

    local pad, headH, colH, rowH = S(minimal and 12 or 18), S(minimal and 60 or 76), S(26), S(minimal and 40 or 48)
    local titleFont, smallFont = D.Font("LovelyHud_Big", minimal), D.Font("LovelyHud_Small", minimal)

    board = vgui.Create("EditablePanel")
    board.badge = Color(c.Accent.r, c.Accent.g, c.Accent.b, 40)

    local list = vgui.Create("DScrollPanel", board)
    local bar = list:GetVBar()
    bar:SetWide(S(4))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h) D.RoundedBox(math.floor(w / 2), 0, 0, w, h, c.Track) end

    -- the list follows who is on the server and how they are sorted
    local order = ""
    local function Refresh()
        local players = SortedPlayers(darkrp)
        local key = {}
        for i, ply in ipairs(players) do key[i] = ply:UserID() end
        key = table.concat(key, ",")
        if key == order then return end
        order = key

        list:Clear()
        for _, ply in ipairs(players) do AddRow(list, ply, c, darkrp, minimal, rowH) end

        local w = S(minimal and 700 or 820)
        local h = math.min(headH + colH + #players * rowH + pad, math.floor(ScrH() * 0.8))
        board:SetSize(w, h)
        board:SetPos((ScrW() - w) / 2, (ScrH() - h) / 2)
        list:SetPos(pad, headH + colH)
        list:SetSize(w - pad * 2, h - headH - colH - pad)

        if IsValid(board.adminButton) then
            board.adminButton:SetPos(w - pad - board.adminButton:GetWide(), pad)
        end
    end

    local nextRefresh = 0
    board.Think = function()
        if RealTime() < nextRefresh then return end
        nextRefresh = RealTime() + 1
        Refresh()
    end

    -- clicking next to the player menu closes it
    board.OnMousePressed = function()
        if IsValid(board.menu) then board.menu:Remove() end
    end

    board.Paint = function(_, w, h)
        D.Box(0, 0, w, h, S(minimal and math.min(theme.Radius, 10) or theme.Radius), c.Background)

        D.Text(D.FitText(GetHostName(), titleFont, w - pad * 2 - S(150)), titleFont, pad, pad, c.Text)
        local players = L("{1}  ·  {2} / {3} players", game.GetMap(), player.GetCount(), game.MaxPlayers())
        D.Text(players, smallFont, pad, pad + D.FontHeight(titleFont) + S(2), c.TextDim)

        -- column titles, lined up with the rows below
        local cols, y = Columns(list:GetWide(), minimal), headH + colH / 2
        surface.SetDrawColor(c.Text.r, c.Text.g, c.Text.b, 18)
        surface.DrawRect(pad, headH - S(6), w - pad * 2, 1)
        D.Text(D.Upper(L"Player"), smallFont, pad + cols.nameX, y, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if darkrp then
            D.Text(D.Upper(L"Job"), smallFont, pad + cols.job, y, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            D.Text(D.Upper(L"Kills"), smallFont, pad + cols.kills, y, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            D.Text(D.Upper(L"Deaths"), smallFont, pad + cols.deaths, y, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        D.Text(D.Upper(L"Ping"), smallFont, pad + cols.ping, y, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    -- admins get a button for their admin menu
    local openAdminMenu = AdminMenu()
    if openAdminMenu then
        local button = vgui.Create("DButton", board)
        local icon, iconGap = S(16), S(8)
        button:SetText("")
        button:SetSize(math.max(S(130), icon + iconGap + D.TextWidth(L"Admin menu", smallFont) + S(36)), S(32))
        board.adminButton = button -- placed by Refresh() once the board has its size
        button.Paint = function(self, w, h)
            D.RoundedBox(math.floor(h / 2), 0, 0, w, h, self:IsHovered() and c.Accent or board.badge)
            -- icon and text together in the middle
            local color = self:IsHovered() and c.Background or c.Accent
            local x = math.Round((w - icon - iconGap - D.TextWidth(L"Admin menu", smallFont)) / 2)
            D.Icon(D.Icons.admin, x + icon / 2, h / 2, icon, color)
            D.Text(L"Admin menu", smallFont, x + icon + iconGap, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        button.DoClick = openAdminMenu
    end

    Refresh()
end

------------------------------------------------------------------------
-- Holding TAB
------------------------------------------------------------------------

hook.Add("ScoreboardShow", "LovelyHud_Scoreboard", function()
    if not Active() then return end

    if IsValid(board) then board:Remove() end -- rebuilt every time, so theme changes show up
    Build()
    board:MakePopup()
    board:SetKeyboardInputEnabled(false)
    return true
end)

hook.Add("ScoreboardHide", "LovelyHud_Scoreboard", function()
    -- (ours goes away even if it was turned off while it was open)
    if IsValid(board) then board:Remove() end
    if fadminOpen then
        RunConsoleCommand("-FAdmin_menu")
        fadminOpen = false
    end
    if Active() then return true end
end)

