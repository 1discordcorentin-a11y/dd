-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_sits.lua
local slib = _G.slib
sReport = sReport or {}
sReport.sits = sReport.sits or {}

local plyStatus = function(ply)
    if !IsValid(ply) then return 3 end

    if sReport.GetNetVar(ply, "timingOut") == 1 then return 4 end
    return sReport.GetNetVar(ply, "isAway") == 1 and 2 or 1
end

local plus_ico, meeting_ico, status_ico, mute_ico, unmute_ico, closesit_ico, kick_ico, invite_ico = Material("sReport/plus.png", "smooth"), Material("sReport/meeting.png", "smooth"), Material("sReport/status_24.png", "smooth"), Material("sReport/voice.png", "smooth"), Material("sReport/mute-microphone.png", "smooth"), Material("sReport/unclaim.png", "smooth"), Material("sReport/return.png", "smooth"), Material("sReport/invite.png", "smooth")
local gap, titlecol, maincol_min35, maincol, maincol_7, maincol_8, maincol_10, maincol_12, maincol_20, textcol, textcol_30, textcolor_60, accentcol = slib.getTheme("margin"), slib.getTheme("textcolor", -50), slib.getTheme("maincolor", -35), slib.getTheme("maincolor"), slib.getTheme("maincolor", 7), slib.getTheme("maincolor", 8), slib.getTheme("maincolor", 10), slib.getTheme("maincolor", 12), slib.getTheme("maincolor", 20), slib.getTheme("textcolor"), slib.getTheme("textcolor", -30), slib.getTheme("textcolor", -60), slib.getTheme("accentcolor")
local maincol_12_200, maincol_0_240 = table.Copy(maincol_12), table.Copy(maincol)
maincol_12_200.a = 200
maincol_0_240.a = 240

local away_col, disconnect_col, available_col, muted_col, white_transparacy_col, invite_col = Color(255,188,44), Color(199,31,31), Color(0,200,0), Color(209,38,38), Color(255,255,255,100), Color(84,179,84)

local ply_status_to_col = {
    [1] = available_col,
    [2] = away_col,
    [3] = disconnect_col,
    [4] = away_col
}

local sit_icons = {
    Material("sReport/shield32.png"),
    Material("sReport/alert32.png"),
    Material("sReport/user32.png")
}

local title_font, nick_font, sid_font, comment_font, invite_font, invite_small_font = slib.createFont("Roboto", 17), slib.createFont("Roboto", 15), slib.createFont("Roboto", 12), slib.createFont("Roboto", 13), slib.createFont("Roboto", 18), slib.createFont("Roboto", 14)
local w, h = slib.getScaledSize(400, "x"), slib.getScaledSize(300, "y")
local top_bar, ply_h = slib.getScaledSize(22, "y"), slib.getScaledSize(24, "y")
local meetin_ico_size = top_bar * .65

if IsValid(sReport.sit_menu) then sReport.sit_menu:Remove() end

local isInBounds = function(frame)
    local frame_x, frame_y = frame:GetPos()
    local w, h = frame:GetSize()
    local x, y = gui.MouseX(), gui.MouseY()

    return ((x > frame_x and x < frame_x + w) and (y > frame_y and y < frame_y + h))
end

sReport.sits.OpenFriendRequest = function(relations)
    if !relations or table.IsEmpty(relations) then return end
    
    local entIndexToVal = {}

    for k,v in ipairs(relations) do
        if !v[1] or !v[2] then continue end

        entIndexToVal[v[1]] = sReport.RelationsUnderstanding[v[2]]
    end

    local font, sid_font = slib.createFont("Roboto", 16), slib.createFont("Roboto", 12)

    local friend_infos = vgui.Create("SFrame")
    friend_infos:SetSize(slib.getScaledSize(470, "x"), slib.getScaledSize(360, "y"))
    :setTitle(slib.getLang("sreport", sReport.config.language, "friend_request_title", sReport.lastRequestedRequest[2]))
    :MakePopup()
    :addCloseButton()
    :Center()
    :SetBG(true, true, nil, true)
    :setBlur(true)

    local relationToCol = {
        ["friend"] = invite_col,
        ["requested"] = away_col,
        ["no_relation"] = titlecol,
        ["blocked"] = muted_col
    }

    local friends_scroll = vgui.Create("SScrollPanel", friend_infos.frame)
    friends_scroll:Dock(FILL)
    friends_scroll:DockMargin(0,gap,0,0)

    for k,v in ipairs(player.GetAll()) do
        if v == sReport.lastRequestedRequest[1] then continue end

        surface.SetFont(font)

        local nick = v:Nick()
        local txt_w = surface.GetTextSize(nick)
        local status = (entIndexToVal[v:EntIndex()] or "no_relation")

        local ply = vgui.Create("EditablePanel", friends_scroll)
        ply:Dock(TOP)
        ply:DockMargin(gap,0,gap,gap)
        ply:SetTall(slib.getScaledSize(26, "y"))
        ply.Paint = function(s,w,h)
            surface.SetDrawColor(maincol_7)
            surface.DrawRect(0,0,w,h)

            draw.SimpleText(nick, font, h + gap * 2, h * .5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            if !status then return end
            
            draw.SimpleText("[ "..slib.getLang("sreport", sReport.config.language, status).." ]", sid_font, (h + gap * 3) + txt_w, h * .5, relationToCol[status], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local avatar = vgui.Create("AvatarImage", ply)
        avatar:SetSize(ply:GetTall(), ply:GetTall())
        avatar:SetPlayer(v, 64)

        local open_profile_h = slib.getScaledSize(22, "y")
        local gap_top_bottom = (ply:GetTall() - open_profile_h) / 2

        if v:IsBot() then return end

        local open_profile = vgui.Create("SButton", ply)
        open_profile:setTitle(slib.getLang("sreport", sReport.config.language, "open_profile"))
        open_profile:SetTall(open_profile_h)
        open_profile:Dock(RIGHT)
        open_profile:DockMargin(0,gap_top_bottom,gap,gap_top_bottom)

        open_profile.DoClick = function()
            gui.OpenURL("http://steamcommunity.com/profiles/"..v:SteamID64())
        end
    end
end

sReport.sits.CreateSitPanel = function()
    sReport.sit_menu = vgui.Create("EditablePanel")
    sReport.sit_menu:SetSize(w, h)
    sReport.sit_menu:SetPos(ScrW() * .5 - w * .5, gap * 2)
    sReport.sit_menu.Paint = function(s,w,h)
        local isHovering = isInBounds(sReport.sit_menu) or IsValid(sReport.sit_menu.dropdownOpen)

        surface.SetDrawColor(isHovering and maincol or maincol_0_240)
        surface.DrawRect(0,0,w,h)

        surface.SetDrawColor(isHovering and maincol_12 or maincol_12_200)
        surface.DrawRect(0,0,w,top_bar)

        surface.SetDrawColor(color_white)
        surface.SetMaterial(meeting_ico)
        surface.DrawTexturedRect(gap, top_bar * .5 - meetin_ico_size * .5, meetin_ico_size, meetin_ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "admin_sit_title"), title_font, gap + meetin_ico_size + gap, top_bar * .5, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close_ico_size = top_bar * .6

    local close_sit = vgui.Create("SButton", sReport.sit_menu)
    close_sit:SetSize(top_bar, top_bar)
    close_sit:SetPos(sReport.sit_menu:GetWide() - close_sit:GetWide(), 0)
    close_sit.Paint = function(s, w, h)
        surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
        surface.SetMaterial(closesit_ico)
        surface.DrawTexturedRect(w * .5 - close_ico_size * .5,h * .5 - close_ico_size * .5,close_ico_size,close_ico_size)
    end


    close_sit.DoClick = function()
        sReport.OpenSitTools()
    end

    sReport.sit_menu.frame = vgui.Create("EditablePanel", sReport.sit_menu)
    sReport.sit_menu.frame:SetPos(0, top_bar)
    sReport.sit_menu.frame:SetSize(sReport.sit_menu:GetWide(), 0)

    local add_player = vgui.Create("SPlayerSelector", sReport.sit_menu.frame)
    :SetTall(top_bar)
    :Dock(BOTTOM)

    add_player:setTitle(slib.getLang("sreport", sReport.config.language, "add_player"), TEXT_ALIGN_LEFT, true)
    add_player.search.SetPlaceholder(add_player.search, sReport.SitText("search_placeholder"))
    add_player.search:SetTall(top_bar)
    add_player.droppedMenu:SetPos(0,top_bar)
    add_player.bg = maincol_20
    add_player.filter = function(ply)
        if sReport.GetNetVar(LocalPlayer(), "sit") == sReport.GetNetVar(ply, "sit") then return false end

        return true
    end

    add_player.onValueChange = function(val, ply)
        add_player:setTitle(slib.getLang("sreport", sReport.config.language, "add_player"), TEXT_ALIGN_LEFT, true)

        net.Start("sReport:Networking")
        net.WriteUInt(2, 3)
        net.WriteUInt(1, 2)
        net.WriteEntity(ply)
        net.SendToServer()
        
        add_player:setTitle(slib.getLang("sreport", sReport.config.language, "add_player"), TEXT_ALIGN_LEFT, true)

        sReport.sit_menu.dropdownOpen = nil
    end

    local old_func = add_player.DoClick
    add_player.DoClick = function(...)
        old_func(...)

        sReport.sit_menu.dropdownOpen = add_player
    end

    local plus_ico_size = top_bar * .5

    add_player.PaintOver = function(s,w,h)
        if !s:HasFocus() then s.titl = slib.getLang("sreport", sReport.config.language, "add_player") end

        surface.SetDrawColor(textcolor_60)
        surface.SetMaterial(plus_ico)
        surface.DrawTexturedRect(w - plus_ico_size - gap, h * .5 - plus_ico_size * .5, plus_ico_size, plus_ico_size)
    end

    add_player.onClose = function()
        sReport.sit_menu.dropdownOpen = nil
    end

    sReport.sit_menu.dropdownOpen = add_player

    sReport.sit_menu.Resize = function()
        local canAddPlayer = sReport.hasSitPerms(LocalPlayer(), sReport.IsSitActive)
        close_sit:SetTooltip(sReport.SitText("sit_tools"))
        add_player:SetVisible(canAddPlayer)
        add_player:SetMouseInputEnabled(canAddPlayer)

        local child_count = 0
    
        for k,v in ipairs(sReport.sit_menu.frame:GetChildren()) do
            if IsValid(v) then child_count = child_count + 1 end
        end
    
        local frame_tall = top_bar + (child_count - 1) * ply_h + gap
        local final_size = (canAddPlayer and top_bar or 0) + frame_tall
    
        sReport.sit_menu:SetTall(final_size)
        sReport.sit_menu.frame:SetTall(frame_tall)
    end
    
    sReport.sit_menu.Resize()
end

sReport.sits.AddPlayer = function(data)
    local y_offset = gap * 1.5
    local ply = slib.sid64ToPly[data.sid64] or (data.entIndex and Entity(data.entIndex))
    
    local ply_pnl = vgui.Create("SButton", sReport.sit_menu.frame)
    ply_pnl:Dock(TOP)
    ply_pnl:DockPadding(0,gap,gap * 3,0)
    ply_pnl:SetTall(ply_h)
    ply_pnl.icons = {}
    ply_pnl.isply = true
    ply_pnl.identifier = data.sid64 or tostring(data.entIndex)
    ply_pnl.DoClick = function()
        local dropdown = vgui.Create("SDropDown")
        dropdown.buttonh = slib.getScaledSize(12, "y")
        dropdown.buttonfont = slib.createFont("Roboto", 13)
        dropdown.buttonbg = maincol_20
        dropdown.buttoncol = maincol_min35

        if data.sid64 then
            dropdown:addOption(slib.getLang("sreport", sReport.config.language, "open_profile"))
        end

        dropdown:addOption(slib.getLang("sreport", sReport.config.language, "copy_name"))
        
        if data.sid64 then
            dropdown:addOption(slib.getLang("sreport", sReport.config.language, "copy_sid64"))
            :addOption(slib.getLang("sreport", sReport.config.language, "copy_sid"))
            
            if sReport.hasSitPerms(LocalPlayer(), sReport.IsSitActive) then dropdown:addOption(slib.getLang("sreport", sReport.config.language, "check_friends")) end
        end

        if sReport.hasSitPerms(LocalPlayer(), sReport.IsSitActive) then
            dropdown.addOption(dropdown, sReport.SitText("sit_toggle_text"))
            dropdown:addOption(slib.getLang("sreport", sReport.config.language, "ban"))
            
            if IsValid(ply_pnl.ply) then
                dropdown:addOption(slib.getLang("sreport", sReport.config.language, "kick"))
                dropdown:addOption(function() return sReport.SitText(IsValid(ply_pnl.ply) and ply_pnl.ply:IsFlagSet(FL_FROZEN) and "unfreeze" or "freeze") end)
            end
        end

        if sReport.HasPermission(LocalPlayer(), "sReport_InspectParticipant") and ply_pnl.ply != LocalPlayer() then
            dropdown.addOption(dropdown, sReport.SitText("sit_inspect"))
        end
        dropdown.onValueChange = function(val)
            if val == sReport.SitText("sit_inspect") then
                if IsValid(ply_pnl.ply) then sReport.SendSitTool(1, ply_pnl.ply) end
            elseif val == sReport.SitText("sit_toggle_text") then
                if IsValid(ply_pnl.ply) then sReport.SendSitTool(2, ply_pnl.ply) end
            elseif val == slib.getLang("sreport", sReport.config.language, "open_profile") then
                if IsValid(ply_pnl.ply) then ply_pnl.ply:ShowProfile() else gui.OpenURL("https://steamcommunity.com/profiles/"..data.sid64) end
            elseif val == slib.getLang("sreport", sReport.config.language, "copy_name") then
                SetClipboardText(IsValid(ply_pnl.ply) and ply_pnl.ply:Nick() or ply_pnl.nick)
            elseif val == slib.getLang("sreport", sReport.config.language, "copy_sid") then
                SetClipboardText(util.SteamIDFrom64(data.sid64))
            elseif val == slib.getLang("sreport", sReport.config.language, "copy_sid64") then
                SetClipboardText(data.sid64)
            elseif val == slib.getLang("sreport", sReport.config.language, "check_friends") then
                if !IsValid(ply_pnl.ply) then return end

                sReport.lastRequestedRequest = {ply_pnl.ply, ply_pnl.nick}

                net.Start("sReport:Networking")
                net.WriteUInt(5, 3)
                net.WriteBit(0)
                net.WriteEntity(ply_pnl.ply)
                net.SendToServer()
            elseif val == slib.getLang("sreport", sReport.config.language, "ban") then
                sReport.ban(ply_pnl.ply, data.sid64)
            elseif val == slib.getLang("sreport", sReport.config.language, "kick") and IsValid(ply_pnl.ply) then
                sReport.kick(ply_pnl.ply)
            elseif val == sReport.SitText("freeze") or val == sReport.SitText("unfreeze") then
                if !IsValid(ply_pnl.ply) then return end
                
                sReport.toggleFreeze(ply_pnl.ply)
            end


        end

        dropdown:popupAlone()

        sReport.sit_menu.dropdownOpen = dropdown
    end

    ply_pnl.DoRightClick = ply_pnl.DoClick

    if data.icons then
        for k, v in ipairs(data.icons) do
            table.insert(ply_pnl.icons, sit_icons[v])
        end
    end
    
    local sid64_txt, nick_w, sid64_w = "", 0, 0

    ply_pnl.recalculateTxtWidth = function()
        if !ply_pnl.nick then return end

        surface.SetFont(nick_font)
        nick_w = select(1, surface.GetTextSize(ply_pnl.nick))
        sid64_txt = data.sid64 and "["..data.sid64.."]" or ""

        surface.SetFont(sid_font)
        sid64_w = select(1, surface.GetTextSize(sid64_txt)) or 0
    end

    local avatar_h = ply_h - gap

    local avatar = vgui.Create("AvatarImage", ply_pnl)
    avatar:SetSize(avatar_h, avatar_h)
    avatar:SetPos(gap, gap)
    avatar:SetPlayer(ply, 32)

    if !IsValid(ply) and data.sid64 then
        avatar.PaintOver = function(s, w, h)
            if IsValid(s.ply) then s.PaintOver = nil end

            surface.SetDrawColor(color_white)
            surface.SetMaterial(slib.findAvatar(data.sid64, true))
            surface.DrawTexturedRect(0,0,w,h)
        end
    end

    local ico_size = math.ceil(avatar_h * .55)
    local status_h = avatar_h * .4
    local inner_h = ply_pnl:GetTall() - gap * 2

    ply_pnl.Paint = function(s,w,h)
        if !IsValid(s.ply) then
            s.ply = slib.sid64ToPly[data.sid64] or (data.entIndex and Entity(data.entIndex))
            ply = s.ply
        else
            local changed = s.nick != s.ply:Nick()
            s.nick = changed and s.ply:Nick() or s.nick or s.ply:Nick()

            if changed then
                avatar:SetPlayer(slib.sid64ToPly[data.sid64] or (data.entIndex and Entity(data.entIndex)), 32)
                s.recalculateTxtWidth()
            end
        end

        if !s.nick and data.sid64 then
            local oldNick = s.nick
            s.nick = slib.findName(data.sid64)

            if s.nick != oldNick then
                s.recalculateTxtWidth()
            end
        end

        surface.SetDrawColor((isInBounds(sReport.sit_menu) or IsValid(sReport.sit_menu.dropdownOpen)) and maincol_12 or maincol_12_200)
        surface.DrawRect(gap,gap,w - gap * 2,h - gap)

        draw.SimpleText(s.nick, nick_font, avatar_h + gap * 2, y_offset + inner_h * .5, textcol_30, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if data.sid64 then
            draw.SimpleText(sid64_txt, sid_font, avatar_h + gap * 2 + nick_w + gap, y_offset + inner_h * .5, textcol_30, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        for k, v in ipairs(s.icons) do
            surface.SetDrawColor(color_white)
            surface.SetMaterial(v)
            surface.DrawTexturedRect(w - ico_size - gap * 2 - ((ico_size + gap * 1.5) * (k - 1)), y_offset + inner_h * .5 - ico_size * .5, ico_size, ico_size)
        end

        local status = plyStatus(s.ply)
        if s.lastSitStatus != status then
            s.lastSitStatus = status
            local key = status == 4 and "sit_timing_out" or (status == 3 and "sit_offline" or nil)
            s:SetTooltip(key and sReport.SitText(key) or "")
        end
        surface.SetDrawColor(ply_status_to_col[status])
        surface.SetMaterial(status_ico)
        surface.DrawTexturedRect(avatar_h + gap * 2 + nick_w + (!data.sid64 and 0 or gap) + sid64_w + gap * 2, y_offset + inner_h * .5 - status_h * .5, status_h, status_h)
    end

    local top_gap = (inner_h - ico_size) / 2
    local mute_bttn = vgui.Create("SButton", ply_pnl)
    mute_bttn:SetWide(ico_size + gap)
    mute_bttn:Dock(RIGHT)
    mute_bttn:DockMargin(0,top_gap,ico_size * (ply_pnl.icons and #ply_pnl.icons or 0),top_gap)
    mute_bttn.DoClick = function()
        local lply = LocalPlayer()

        if !IsValid(lply) or !IsValid(ply) or !sReport.hasSitPerms(lply, sReport.IsSitActive) or ply_pnl.ply == lply then return end

        net.Start("sReport:Networking")
        net.WriteUInt(3, 3)
        net.WriteUInt(1, 2)
        net.WriteEntity(ply_pnl.ply)
        net.WriteBit(sReport.GetNetVar(ply, "isGagged") == 1 and 0 or 1)
        net.SendToServer()
    end

    mute_bttn.Paint = function(s,w,h)
        local lply = LocalPlayer()
        if !IsValid(lply) or !IsValid(ply_pnl.ply) or !sReport.hasSitPerms(lply, sReport.GetNetVar(lply, "sit")) or ply_pnl.ply == lply then return end

        local isMuted = IsValid(ply_pnl.ply) and sReport.GetNetVar(ply_pnl.ply, "isGagged") == 1

        surface.SetDrawColor(isMuted and muted_col or slib.lerpColor(s, s:IsHovered() and color_white or white_transparacy_col, 2))
        surface.SetMaterial(isMuted and unmute_ico or mute_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5,h * .5 - ico_size * .5,ico_size,ico_size)
    end

    local kick_bttn = vgui.Create("SButton", ply_pnl)
    kick_bttn:SetWide(ico_size + gap)
    kick_bttn:Dock(RIGHT)
    kick_bttn:DockMargin(0,top_gap,gap,top_gap)
    kick_bttn.DoClick = function()
        local lply = LocalPlayer()

        if !IsValid(lply) or !IsValid(ply) or !sReport.hasSitPerms(lply, sReport.IsSitActive) or ply_pnl.ply == lply then return end

        net.Start("sReport:Networking")
        net.WriteUInt(2, 3)
        net.WriteUInt(2, 2)
        net.WriteString(data.sid64 or tostring(data.entIndex))
        net.SendToServer()
    end

    kick_bttn.Paint = function(s,w,h)
        local lply = LocalPlayer()
        if !IsValid(lply) or !IsValid(ply_pnl.ply) or !sReport.hasSitPerms(lply, sReport.GetNetVar(lply, "sit")) or ply_pnl.ply == lply then return end

        surface.SetDrawColor(slib.lerpColor(s, s:IsHovered() and muted_col or white_transparacy_col, 2))
        surface.SetMaterial(kick_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5,h * .5 - ico_size * .5,ico_size,ico_size)
    end

    sReport.sit_menu.Resize()
end

sReport.sits.InvitePopup = function(ply, sit_id)
    if IsValid(sitsinviteframe) then sitsinviteframe:Remove() end

    if !IsValid(ply) then return end
    local keys = sReport.config.sit_invite_keys or {}
    local acceptKey, declineKey = keys.accept, keys.decline
    if acceptKey == nil then acceptKey = keys.accepter end
    if declineKey == nil then declineKey = keys.refuser end
    local acceptLabel = sReport.SitText("join", acceptKey and " ["..acceptKey[1].."]" or "")
    local declineLabel = sReport.SitText("deny", declineKey and " ["..declineKey[1].."]" or "")
    surface.SetFont(invite_font)

    local txt = slib.getLang("sreport", sReport.config.language, "person_seeks_assistance", ply:Nick()) 
    local txt_wide = select(1, surface.GetTextSize(txt))
    local h = slib.getScaledSize(52, "y")
    surface.SetFont(invite_small_font)
    local acceptWidth = surface.GetTextSize(acceptLabel)
    local declineWidth = surface.GetTextSize(declineLabel)
    local buttons_w = math.max(slib.getScaledSize(100, "x"), acceptWidth + gap * 4, declineWidth + gap * 4)
    local inner_frame_w = math.min(h + txt_wide + h * .1, ScrW() - buttons_w - gap * 4)

    local frame = vgui.Create("EditablePanel")
    frame:SetSize(inner_frame_w + buttons_w, h)
    frame:SetMouseInputEnabled(true)

    local inner_frame = vgui.Create("EditablePanel", frame)
    inner_frame:SetSize(inner_frame_w, h)

    local ico_size = frame:GetTall() * .6

    inner_frame.Paint = function(s, w, h)
        local isHovering = isInBounds(frame)

        draw.RoundedBoxEx(32, 0, 0, w, h, slib.lerpColor(s, isInBounds(frame) and maincol or maincol_0_240, 2), true, false, true, false)

        surface.SetMaterial(invite_ico)
        surface.SetDrawColor(invite_col)
        surface.DrawTexturedRect(h * .5 - ico_size * .5, h * .5 - ico_size * .5,ico_size,ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "sit_invite"), invite_small_font, h * .9, h * .5, textcolor_60, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(txt, invite_font, h * .9, h * .5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local buttons = vgui.Create("EditablePanel", frame)
    buttons:SetSize(buttons_w, h)
    buttons:SetPos(inner_frame_w, 0)

    local button_h = math.Round(buttons:GetTall() * .5)

    local deny = vgui.Create("SButton", buttons)
    deny:SetSize(buttons:GetWide() - 1, button_h)
    deny:SetPos(1, 0)
    deny.Paint = function(s,w,h)
        local hovered = s:IsHovered()

        draw.RoundedBoxEx(32, 1, 0, w - 1, h - 1, slib.lerpColor(s, isInBounds(frame) and (hovered and accentcol or maincol) or maincol_0_240, 2), false, true, false, false)

        draw.SimpleText(declineLabel, invite_small_font, w * .5, h * .5, hovered and color_black or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    deny.DoClick = function()
        net.Start("sReport:Networking")
        net.WriteUInt(2, 3)
        net.WriteUInt(3, 2)
        net.WriteUInt(sit_id, 16)
        net.WriteBool(false)
        net.SendToServer()
        if IsValid(sitsinviteframe) then sitsinviteframe:Remove() end
    end

    local join = vgui.Create("SButton", buttons)
    join:SetSize(buttons:GetWide() - 1, button_h)
    join:SetPos(1, deny:GetTall())
    join.Paint = function(s,w,h)
        local hovered = s:IsHovered()

        draw.RoundedBoxEx(32, 1, 1, w - 1, h, slib.lerpColor(s, isInBounds(frame) and (hovered and accentcol or maincol) or maincol_0_240, 2), false, false, false, true)

        draw.SimpleText(acceptLabel, invite_small_font, w * .5, h * .5, hovered and color_black or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    join.DoClick = function()
        if IsValid(sitsinviteframe) then sitsinviteframe:Remove() end

        net.Start("sReport:Networking")
        net.WriteUInt(2, 3)
        net.WriteUInt(3, 2)
        net.WriteUInt(sit_id, 16)
        net.WriteBool(true)
        net.SendToServer()
    end

    frame.Think = function()
        if declineKey and declineKey[2] and input.IsKeyDown(declineKey[2]) then
            deny.DoClick()
        elseif acceptKey and acceptKey[2] and input.IsKeyDown(acceptKey[2]) then
            join.DoClick()
        end
    end

    frame:SetPos(ScrW() * .5 - frame:GetWide() * .5, ScrH())
    frame:MoveTo(ScrW() * .5 - frame:GetWide() * .5, ScrH() - frame:GetTall() - gap * 2, .3)

    sitsinviteframe = frame

    surface.PlaySound("ui/hint.wav")
end

------------------------------------------------------76561199085400690

