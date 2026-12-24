-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_admin_menu.lua
local slib = _G.slib
sReport = sReport or {}
sReport.data = sReport.data or {}
sReport.data.adminStats = sReport.data.adminStats or {}

local gap, maincol, maincol_3, maincol_5, maincol_7, maincol_8, maincol_10, textcol, textcol_60, textcol_min50, textcol_min90 = slib.getTheme("margin"), slib.getTheme("maincolor"), slib.getTheme("maincolor", 3), slib.getTheme("maincolor", 5), slib.getTheme("maincolor", 7), slib.getTheme("maincolor", 8), slib.getTheme("maincolor", 10), slib.getTheme("textcolor"), slib.getTheme("textcolor", 60), slib.getTheme("textcolor", -50), slib.getTheme("textcolor", -90)
local accentcol, linecol = slib.getTheme("accentcolor"), Color(24,24,24,160)
local overlineFont, underlineFont, emptyFont, commentFont = slib.createFont("Roboto", 13), slib.createFont("Roboto", 15), slib.createFont("Roboto", 22), slib.createFont("Roboto", 14)
local toph = slib.getScaledSize(25, "y")

local loading_ico, arrow_ico = Material("slib/load.png", "smooth noclamp"), Material("slib/down-arrow.png", "smooth noclamp")
local thumbs_ico, disappointed_ico, stars_ico = Material("sreport/rating.png", "smooth"), Material("sreport/disappointed.png", "smooth noclamp"), Material("sreport/rating32.png", "smooth noclamp")

local whitecol_150 = Color(255,255,255,150)
local good_col, ok_col, bad_col = Color(56,228,107), Color(255,188,44), Color(209,38,38)

local ratingToCol = {
    [-1] = bad_col,
    [0] = whitecol_150,
    [1] = good_col
}

local ratingToRotation = {
    [-1] = 180,
    [0] = -90,
    [1] = 0
}

local function networkMenuState(bool)
    net.Start("sReport:AdminMenu")
    net.WriteUInt(0, 2)
    net.WriteBool(bool)
    net.SendToServer()
end

local addMultibox = function(parent, data)
    local refbttn_width = 0

    local panel = vgui.Create("EditablePanel", parent)
    panel:DockMargin(gap,gap,gap,0)
    panel:SetTall(slib.getScaledSize(33, "y"))
    panel:Dock(TOP)
    panel.name = isfunction(data[1].val) and data[1].val() or data[1].val
    
    panel.Paint = function(s,w,h)
        local icosize = h * .6
        surface.SetDrawColor(maincol_10)
        surface.DrawRect(0,0,w,h)

        local xoffset = s.avatar and h - 2 + gap or gap

        for k,v in ipairs(data) do
            panel.name = isfunction(v.val) and v.val() or v.val
            draw.SimpleText(v.title, overlineFont, xoffset + (w * v.offset), gap, textcol_min50, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(panel.name, underlineFont, xoffset + (w * v.offset), h - gap, textcol, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end

    return panel
end

local createStatBox = function(parent, title, stat)
    if !IsValid(curBox) or #curBox:GetChildren() >= 2 then
        curBox = vgui.Create("EditablePanel", parent)
        curBox:SetTall(slib.getScaledSize(70, "y"))
        curBox:Dock(TOP)
        curBox:DockMargin(0,gap,0,0)
    end

    local wide = (parent:GetWide() * .5) - (gap * 1.5)
    local box = vgui.Create("EditablePanel", curBox)
    box:Dock(LEFT)
    box:DockMargin(gap,0,0,0)
    box:SetWide(wide)

    local font = slib.createFont("Roboto", 18)
    local font_2 = slib.createFont("Roboto", 25)

    box.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_10)
        surface.DrawRect(0,0,w,h)

        surface.SetDrawColor(maincol_5)
        surface.DrawRect(0,math.ceil(h * .6),w,math.ceil(h * .4))

        draw.SimpleText(isfunction(stat) and stat() or stat, font_2, w * .5, h * .3, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(title, font, w * .5, h * .8, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function titleBox(txt, parent)
    local title_font = slib.createFont("Roboto", 18)
    local title = vgui.Create("EditablePanel", parent)
    title:Dock(TOP)
    title:DockMargin(gap,gap,gap,0)
    title:SetTall(toph)

    title.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_5)
        surface.DrawRect(0,0,w,h)

        draw.SimpleText(txt, title_font, w * .5, h * .5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    return title
end

local function getAdminStat(data)
    return sReport.data.adminStats[data] or 0
end

local createPaginator = function(parent)
    local font = slib.createFont("Roboto", 16)
    local paginator_tall = slib.getScaledSize(25, "y")
    local paginator = vgui.Create("EditablePanel", parent)
    paginator:Dock(BOTTOM)
    paginator:DockPadding(gap,gap,gap,gap)
    paginator:SetTall(paginator_tall)
    paginator.page = 1
    paginator.maxpage = 5

    paginator.Paint = function(s,w,h)
        surface.SetDrawColor(linecol)
        surface.DrawRect(0,0,w,1)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "page_of_page", s.page, s.maxpage), font, w * .5, h * .5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    surface.SetFont(font)
    local prev_w = select(1, surface.GetTextSize(slib.getLang("sreport", sReport.config.language, "previous")))
    local next_w = select(1, surface.GetTextSize(slib.getLang("sreport", sReport.config.language, "next")))

    local left = vgui.Create("SButton", paginator)
    :Dock(LEFT)
    :SetWide(paginator_tall + prev_w)

    local ico_size = paginator:GetTall() * .5

    left.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_7)
        surface.DrawRect(0,0,w,h)

        local hover = s:IsHovered()
        local curCol = slib.lerpColor(s, hover and accentcol or color_white)

        s.move = s.move or 1
        s.move = math.Clamp(hover and s.move + .05 or s.move - .05, 0, 2)

        surface.SetDrawColor(curCol)
        surface.SetMaterial(arrow_ico)
        surface.DrawTexturedRectRotated(h * .5 - s.move, h * .5,ico_size ,ico_size, -90)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "previous"), font, w - gap, h * .5, curCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    left.DoClick = function()
        if paginator.page <= 1 then return end

        paginator.onPageChanged(paginator.page - 1, paginator.listview.getSearch())
    end

    local right = vgui.Create("SButton", paginator)
    :Dock(RIGHT)
    :SetWide(paginator_tall + next_w)

    right.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_7)
        surface.DrawRect(0,0,w,h)

        local hover = s:IsHovered()
        local curCol = slib.lerpColor(s, hover and accentcol or color_white)

        s.move = s.move or 1
        s.move = math.Clamp(hover and s.move + .05 or s.move - .05, 0, 2)

        surface.SetDrawColor(curCol)
        surface.SetMaterial(arrow_ico)
        surface.DrawTexturedRectRotated(w - (h * .5 - s.move), h * .5,ico_size ,ico_size, 90)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "next"), font, gap, h * .5, curCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    right.DoClick = function()
        if paginator.page >= paginator.maxpage then return end

        paginator.onPageChanged(paginator.page + 1, paginator.listview.getSearch())
    end

    return paginator
end


local function createListView(parent, enableSearch, columns, options)
    local listview, search_bar

    if enableSearch then 
        search_bar = vgui.Create("SSearchBar", parent)
        search_bar:DockMargin(0,0,0,2)
        :addIcon()

        search_bar.entry.onValueChange = function(newval)
            listview.paginator.onPageChanged(1, newval)
        end

        search_bar.SetPlaceholder(search_bar, sReport.SitText("search_placeholder"))
        search_bar.bg = maincol_10
    end


    listview = vgui.Create("SListView", parent)
    :Dock(FILL)

    for k,v in ipairs(columns) do
        listview:addColumn(v)
    end

    listview.pnls = {}

    listview.addLineToView = function(...)
        local _, line = listview:addLine(...)
        line.isLine = true

        local optionsKeyToFunc, dropdown
        
        if options then            
            line.DoClick = function()
                local optionsKeyToFunc = {}

                local dropdown = vgui.Create("SDropDown")
                dropdown.buttonh = slib.getScaledSize(20, "y")
                dropdown.buttonfont = slib.createFont("Roboto", 15)
                dropdown.buttonbg = maincol_10
                dropdown.buttoncol = maincol_min35

                for k,v in ipairs(options) do
                    dropdown:addOption(v[1])

                    optionsKeyToFunc[v[1]] = v[2]
                end
                
                dropdown.onValueChange = function(val)
                    if optionsKeyToFunc[val] then optionsKeyToFunc[val](line.data_id) end
                end

                if line.preDropdown then line.preDropdown(dropdown, optionsKeyToFunc) end

                dropdown:popupAlone()
            end
        end

        return line
    end

    local paginator = createPaginator(parent)

    paginator.listview = listview

    listview.getSearch = function()
        local text = enableSearch and search_bar.entry:GetText() or ""

        return text == search_bar.entry.placeholder and "" or text
    end

    listview.refreshPage = function()
        paginator.onPageChanged(paginator.page, search_str)
    end

    listview.paginator = paginator

    listview.clearChilds = function()
        for k,v in ipairs(listview:GetCanvas():GetChildren()) do
            if !v.isLine then continue end
            v:Remove()
        end

        listview:GetCanvas():SetTall(listview:GetTall())
    end

    local oldPaint = listview.PaintOver

    listview.PaintOver = function(s,w,h)
        if s.frame and #s.frame:GetCanvas():GetChildren() <= 0 then oldPaint(s,w,h) return end

        local top_h = slib.getScaledSize(25, "y")

        oldPaint(s,w,top_h)

        local ico_size = slib.getScaledSize(72, "x")
        
        surface.SetDrawColor(whitecol_150)
        surface.SetMaterial(disappointed_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5, top_h + (h - top_h) * .2 - ico_size * .5, ico_size, ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "this_looks_empty"), emptyFont, w * .5, top_h + (h - top_h) * .2 + ico_size * .5 + gap * 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    return listview
end

local function showInfoMenu(...)
    local stats = {...}
    local rows = math.ceil((#stats - 2) / 2)

    local info = vgui.Create("SFrame")
    :SetSize(slib.getScaledSize(stats[2], "x"), slib.getScaledSize((70 * rows) + 30, "y") + gap * (rows + 1))
    :setTitle(stats[1])
    :addCloseButton()
    :setBlur(true)
    :SetBG(true, true, nil, true)
    :Center()
    :MakePopup()

    for i = 3, #stats do
        createStatBox(info.frame, stats[i][1], function() return isfunction(stats[i][2]) and stats[i][2]() or stats[i][2] end)
    end

    return info
end

local requestPage = function(requestType, page, search_str)
    net.Start("sReport:AdminMenu")
    net.WriteUInt(1, 2)
    net.WriteUInt(requestType, 2)
    net.WriteUInt(page, 16)
    net.WriteString(search_str)
    net.SendToServer()
end

local admin_menu

sReport.openAdminMenu = function()
    if IsValid(admin_menu) then admin_menu:SetVisible(true) networkMenuState(true) return end
    networkMenuState(true)

    admin_menu = vgui.Create("SFrame")
    :SetSize(math.min(ScrW() - gap * 4, math.max(600, slib.getScaledSize(870, "x"))), math.min(ScrH() - gap * 4, math.max(400, slib.getScaledSize(590, "y"))))
    :setTitle(slib.getLang("sreport", sReport.config.language, "admin_menu_title"))
    :addCloseButton()
    :Center()
    :MakePopup()
    :addTab(slib.getLang("sreport", sReport.config.language, "statistics"), "sreport/tabs/trend.png")
    :addTab(slib.getLang("sreport", sReport.config.language, "performance"), "sreport/tabs/emoticons.png")
    :addTab(slib.getLang("sreport", sReport.config.language, "reports"), "sreport/tabs/report.png")
    :addTab(slib.getLang("sreport", sReport.config.language, "sits"), "sreport/tabs/sit.png")
    :setActiveTab(slib.getLang("sreport", sReport.config.language, "statistics"))

    admin_menu.onClose = function()
        networkMenuState(false)
    end

    admin_menu.onlyHide = true

    -- Statistics Tab
    createStatBox(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")], slib.getLang("sreport", sReport.config.language, "total_reports"), function() return getAdminStat("reports") end)
    createStatBox(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")], slib.getLang("sreport", sReport.config.language, "total_sits"), function() return getAdminStat("sits") end)
    createStatBox(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")], slib.getLang("sreport", sReport.config.language, "finished_reports"), function() return getAdminStat("reportsCompleted") end)
    createStatBox(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")], slib.getLang("sreport", sReport.config.language, "finished_sits"), function() return getAdminStat("sitsCompleted") end)

    local ico_size = slib.getScaledSize(64, "y")

    admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")].PaintOver = function(s,w,h)
        if admin_menu.statsLoaded then return end
        surface.SetDrawColor(maincol.r, maincol.r, maincol.b, 235)
        surface.DrawRect(0,0,w,h)

        slib.DrawBlur(s, 2)

        s.rotation = s.rotation or 0
        s.rotation = s.rotation + .8

        surface.SetDrawColor(color_white)
        surface.SetMaterial(loading_ico)
        surface.DrawTexturedRectRotated(w * .5, h * .5, ico_size, ico_size, -s.rotation)
    end

    local leaderboard_title = titleBox(slib.getLang("sreport", sReport.config.language, "performance_leaderboard"), admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")])

    local topcolors = {
        [1] = Color(212, 175, 55),
        [2] = Color(211, 211, 211),
        [3] = Color(205, 127, 50)
    }

    local leaderboard = vgui.Create("SScrollPanel", admin_menu.tab[slib.getLang("sreport", sReport.config.language, "statistics")])
    leaderboard:Dock(FILL)
    leaderboard:DockMargin(gap,0,gap,gap)
    leaderboard.Paint = function(s,w,h)
        surface.SetDrawColor(maincol_3)
        surface.DrawRect(0,0,w,h)

        if #s:GetCanvas():GetChildren() > 0 then return end

        local ico_size = slib.getScaledSize(72, "x")
        
        surface.SetDrawColor(whitecol_150)
        surface.SetMaterial(disappointed_ico)
        surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .15, ico_size, ico_size)

        draw.SimpleText(slib.getLang("sreport", sReport.config.language, "this_looks_empty"), emptyFont, w * .5, h * .15 + ico_size + gap * 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    leaderboard.rebuildScore = function()
        admin_menu.statsLoaded = nil

        for k,v in ipairs(leaderboard:GetCanvas():GetChildren()) do
            v:Remove()
        end

        for k,v in ipairs(sReport.data.performanceLeaderboard or {}) do
            local ply = addMultibox(leaderboard, {
                [1] = {
                    title = slib.getLang("sreport", sReport.config.language, "name"),
                    val = function() return v.admin_nick or slib.findName(v.sid64) end,
                    offset = 0
                },
                [2] = {
                    title = slib.getLang("sreport", sReport.config.language, "reports"),
                    val = v.reports,
                    offset = 0.45
                },
                [3] = {
                    title = slib.getLang("sreport", sReport.config.language, "sits"),
                    val = v.sits,
                    offset = 0.6
                },
                [4] = {
                    title = slib.getLang("sreport", sReport.config.language, "points"),
                    val = v.points,
                    offset = 0.75
                }
            })

            ply.PaintOver = function(s,w,h)
                draw.SimpleText("#"..k, slib.createFont("Roboto", 18), w - gap, h * .5, topcolors[k] or textcol_min50, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

        admin_menu.statsLoaded = true
    end

    leaderboard.rebuildScore()

    admin_menu.leaderboard = leaderboard

    -- Performance Tab
    admin_menu.performance_listview = createListView(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "performance")], true, {slib.getLang("sreport", sReport.config.language, "name"), slib.getLang("sreport", sReport.config.language, "reports"), slib.getLang("sreport", sReport.config.language, "sits"), slib.getLang("sreport", sReport.config.language, "points")}, {
        {slib.getLang("sreport", sReport.config.language, "more_info"), function(data_id)
            local v = sReport.data.performanceRequest[data_id]
            showInfoMenu(slib.getLang("sreport", sReport.config.language, "performance_info_title"), 440, {slib.getLang("sreport", sReport.config.language, "total_reports"), v.report_count}, {slib.getLang("sreport", sReport.config.language, "total_sits"), v.sits_count}, {slib.getLang("sreport", sReport.config.language, "finished_reports"), v.report_finished_count}, {slib.getLang("sreport", sReport.config.language, "finished_sits"), v.sits_finished_count}, {slib.getLang("sreport", sReport.config.language, "thumb_ups"), v.report_thumbsup}, {slib.getLang("sreport", sReport.config.language, "thumb_downs"), v.report_thumbsdown})
        end},
        {slib.getLang("sreport", sReport.config.language, "copy_name"), function(data_id) SetClipboardText(sReport.data.performanceRequest[data_id].nick) end},
        {slib.getLang("sreport", sReport.config.language, "copy_sid64"), function(data_id) SetClipboardText(sReport.data.performanceRequest[data_id].sid64) end}})

    if !sReport.config.disable_rating then
        admin_menu.performance_listview:addColumn(slib.getLang("sreport", sReport.config.language, "rating"))
    end

    admin_menu.performance_listview.paginator.onPageChanged = function(page, search_str)
        requestPage(0, page, search_str)
    end

    admin_menu.performance_listview.paginator.onPageChanged(0, "")

    -- Reports Tab
    admin_menu.reports_listview = createListView(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "reports")], true, {slib.getLang("sreport", sReport.config.language, "reporter"), slib.getLang("sreport", sReport.config.language, "admin"), slib.getLang("sreport", sReport.config.language, "reason"), slib.getLang("sreport", sReport.config.language, "created"), slib.getLang("sreport", sReport.config.language, "waiting_time"), slib.getLang("sreport", sReport.config.language, "duration"), slib.getLang("sreport", sReport.config.language, "rating")}, {
        {slib.getLang("sreport", sReport.config.language, "more_info"), function(data_id)
            local v = sReport.data.reportsRequest[data_id]

            local info_menu = showInfoMenu(slib.getLang("sreport", sReport.config.language, "reports_info"), 440, {slib.getLang("sreport", sReport.config.language, "created"), os.date("%d/%m/%Y - %H:%M" , v.created)}, {slib.getLang("sreport", sReport.config.language, "finished"), os.date("%d/%m/%Y - %H:%M" , v.finished)})
                info_menu:SetTall(info_menu:GetTall() + slib.getScaledSize(150, "y"))

                local title = titleBox(slib.getLang("sreport", sReport.config.language, "comment"), info_menu.frame)

                local comment_textbox_container = vgui.Create("EditablePanel", info_menu.frame)
                comment_textbox_container:Dock(FILL)
                comment_textbox_container:DockMargin(gap,0,gap,gap)
                comment_textbox_container:DockPadding(gap,gap,gap,gap)
                comment_textbox_container.Paint = function(s,w,h)
                    surface.SetDrawColor(maincol_8)
                    surface.DrawRect(0,0,w,h)
                end

                local comment_textbox = vgui.Create("DTextEntry", comment_textbox_container)
                comment_textbox:Dock(FILL)
                comment_textbox:SetFont(commentFont)
                comment_textbox:SetMultiline(true)
                comment_textbox:SetValue(v.comment)
                comment_textbox:SetMouseInputEnabled(false)
                comment_textbox:SetKeyboardInputEnabled(false)
                comment_textbox:SetDrawLanguageID(false)
                comment_textbox.Paint = function(s,w,h)
                    local txt = s:GetValue()

                    if #txt > sReport.config.char_limit.max then
                        s:SetText(string.sub(txt, 1, sReport.config.char_limit.max))
                        surface.PlaySound("garrysmod/ui_return.wav")
                        comment_textbox_container:RequestFocus()
                    end

                    s:DrawTextEntryText(textcol, accentcol, textcol)
                    draw.SimpleText(#txt.."/"..sReport.config.char_limit.max, commentFont, w - gap * .5, h - gap * .5, textcol_60, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                end
        end},
        {slib.getLang("sreport", sReport.config.language, "copy_admin_name"), function(data_id) SetClipboardText(sReport.data.reportsRequest[data_id].admin_nick) end},
        {slib.getLang("sreport", sReport.config.language, "copy_admin_sid64"), function(data_id) SetClipboardText(sReport.data.reportsRequest[data_id].admin_sid64) end},
        {slib.getLang("sreport", sReport.config.language, "copy_reporter_name"), function(data_id) SetClipboardText(sReport.data.reportsRequest[data_id].reporter_nick) end},
        {slib.getLang("sreport", sReport.config.language, "copy_reporter_sid64"), function(data_id) SetClipboardText(sReport.data.reportsRequest[data_id].reporter_sid64) end},
        {slib.getLang("sreport", sReport.config.language, "copy_comment"), function(data_id) SetClipboardText(sReport.data.reportsRequest[data_id].comment) end},
    })

    admin_menu.reports_listview.paginator.onPageChanged = function(page, search_str)
        requestPage(1, page, search_str)
    end

    admin_menu.reports_listview.paginator.onPageChanged(1, "")

    -- Sits Tab
    admin_menu.sits_listview = createListView(admin_menu.tab[slib.getLang("sreport", sReport.config.language, "sits")], true, {slib.getLang("sreport", sReport.config.language, "admin"), slib.getLang("sreport", sReport.config.language, "particiants"), slib.getLang("sreport", sReport.config.language, "created"), slib.getLang("sreport", sReport.config.language, "duration")}, {
        {slib.getLang("sreport", sReport.config.language, "more_info"), function(data_id)
            local v = sReport.data.sitsRequest[data_id]
            local participants = util.JSONToTable(v.participants)

            local flipped_participants = {}
            for k,v in ipairs(participants) do
                table.insert(flipped_participants, {slib.getLang("sreport", sReport.config.language, "participant_number")..k, v[1]})
            end

            showInfoMenu(slib.getLang("sreport", sReport.config.language, "sits_info"), 440, {slib.getLang("sreport", sReport.config.language, "created"), os.date("%d/%m/%Y - %H:%M" , v.created)}, {slib.getLang("sreport", sReport.config.language, "finished"), function() return (tonumber(v.finished) or 0) > 0 and os.date("%d/%m/%Y - %H:%M" , v.finished) or slib.getLang("sreport", sReport.config.language, "not_applicable") end}, unpack(flipped_participants))
        end}
    })
    admin_menu.sits_listview.paginator.onPageChanged = function(page, search_str)
        requestPage(2, page, search_str)
    end

    admin_menu.sits_listview.paginator.onPageChanged(1, "")

    sReport.AdminMenu = admin_menu
end

sReport.getDuration = function(claimed, finished)
    claimed, finished = tonumber(claimed) or 0, tonumber(finished) or 0
    if claimed <= 0 or finished < 0 then return slib.getLang("sreport", sReport.config.language, "not_applicable") end
    local time = math.max(0, finished - claimed)

    if finished == 0 then
        if claimed <= 0 then
            return slib.getLang("sreport", sReport.config.language, "not_applicable")
        else
            time = os.time() - claimed
        end
    end

    local h, m, s = 0, 0, 0
    
    local result = ""

    h = math.floor(time / 3600)
    time = time - (h * 3600)

    m = math.floor(time / 60)
    time = time - (m * 60)

    if h > 0 then
        result = result..h..slib.getLang("sreport", sReport.config.language, "hour_standsfor")
    end

    if m > 0 then
        result = result..m..slib.getLang("sreport", sReport.config.language, "minute_standsfor")
    end

    time = math.Round(time)

    if time > 0 then
        result = result..time..slib.getLang("sreport", sReport.config.language, "second_standsfor")
    end

    return result == "" and slib.getLang("sreport", sReport.config.language, "not_applicable") or result
end

hook.Add("sR:NetworkedAdminMenu", "sR:PopulateScore", function(dataType)
    if !IsValid(admin_menu) then return end

    local data = sReport.data[dataType]

    if dataType == "performanceLeaderboard" then
        admin_menu.leaderboard.rebuildScore()
    elseif dataType == "performanceRequest" then
        admin_menu.performance_listview.clearChilds()
        admin_menu.performance_listview.paginator.page, admin_menu.performance_listview.paginator.maxpage = data.cur_page, data.total_pages

        for k,v in ipairs(data) do
            v.report_count, v.report_finished_count, v.sits_count, v.sits_finished_count, v.points, v.report_thumbsup, v.report_thumbsdown = v.report_count or 0, v.report_finished_count or 0, v.sits_count or 0, v.sits_finished_count or 0, v.points or 0, v.report_thumbsup or 0, v.report_thumbsdown or 0

            local line = admin_menu.performance_listview.addLineToView(v.nick, v.report_count, v.sits_count, v.points, !sReport.config.disable_rating and "         " or nil)

            if !sReport.config.disable_rating then
                line.rating = v.points / sReport.getPoints(v.report_count, v.sits_count, v.report_finished_count, v.sits_finished_count, v.report_finished_count, 0)
            end

            line.data_id = k
        end

        if !sReport.config.disable_rating then
            local columns = admin_menu.performance_listview.Columns
            columns[#columns].customRender = function(x, y, w, h, line)
                local xpos, ypos = line:LocalToScreen(line:GetPos())

                local rating = line.rating or 0

                local ico_size = h * .5

                local ico_x, ico_y, ico_w, ico_h = x + gap, y + h * .5 - ico_size * .5, ico_size * 5.015625, ico_size
                local scrh = ScrH()

                render.SetScissorRect(xpos + ico_x + ico_w * rating, 0, xpos + ico_x + ico_w, scrh, true)
                    surface.SetDrawColor(textcol_min90)
                    surface.SetMaterial(stars_ico)
                    surface.DrawTexturedRect(ico_x, ico_y, ico_w, ico_h)
                render.SetScissorRect(0, 0, 0, 0, false)
            
                local rating_col = rating > .7 and good_col or rating > .45 and ok_col or bad_col

                render.SetScissorRect(xpos + ico_x, 0, xpos + ico_x + ico_w * rating, scrh, true)
                    surface.SetDrawColor(rating_col)
                    surface.SetMaterial(stars_ico)
                    surface.DrawTexturedRect(ico_x, ico_y, ico_w, ico_h)
                render.SetScissorRect(0, 0, 0, 0, false)
                
                return true
            end
        end
    elseif dataType == "reportsRequest" then
        admin_menu.reports_listview.clearChilds()
        admin_menu.reports_listview.paginator.page, admin_menu.reports_listview.paginator.maxpage = data.cur_page, data.total_pages

        for k,v in ipairs(data) do
            local created, claimed, finished = tonumber(v.created) or 0, tonumber(v.claimed) or 0, tonumber(v.finished) or 0
            local line = admin_menu.reports_listview.addLineToView(v.reporter_nick,
                (!v.admin_sid64 or v.admin_sid64 == "NULL") and slib.getLang("sreport",
                sReport.config.language, "not_applicable") or v.admin_nick, sReport.reasonTypes[tonumber(v.reason) or 0] or slib.getLang("sreport", sReport.config.language, "not_applicable"),
                os.date("%d/%m/%Y - %H:%M" , v.created),
                function() return sReport.getDuration(created, claimed > 0 and claimed or finished) end,
                function() return claimed <= 0 and slib.getLang("sreport", sReport.config.language, "not_applicable") or sReport.getDuration(claimed, finished) end,
                slib.getLang("sreport", sReport.config.language, "not_applicable").."   ")
            line.data_id = k
        end

        local columns = admin_menu.reports_listview.Columns
        columns[#columns].customRender = function(x, y, w, h, line)
            if !line.data_id then return end

            local data = data[line.data_id]

            if !data then return end

            local ico_size = h * .65

            local rating = tonumber(data.rating) or 0

            if rating == 0 then return end

            surface.SetDrawColor(ratingToCol[rating])
            surface.SetMaterial(thumbs_ico)
            surface.DrawTexturedRectRotated(x + gap + ico_size * .5, y + h * .5, ico_size, ico_size, ratingToRotation[rating])

            return true
        end
    elseif dataType == "sitsRequest" then
        admin_menu.sits_listview.clearChilds()
        admin_menu.sits_listview.paginator.page, admin_menu.sits_listview.paginator.maxpage = data.cur_page, data.total_pages

        for k,v in ipairs(data) do
            local participants = util.JSONToTable(v.participants)

            local line = admin_menu.sits_listview.addLineToView(participants and participants[1] or slib.getLang("sreport", sReport.config.language, "not_applicable"), participants and #participants or 0, os.date("%d/%m/%Y - %H:%M" , v.created), function() return tonumber(v.finished) == -1 and slib.getLang("sreport", sReport.config.language, "not_applicable") or sReport.getDuration(v.created, v.finished) end)
            line.data_id = k

            line.preDropdown = function(dropdown, optionKeyToFunc)
                for k, v in ipairs(participants or {}) do
                    dropdown:addOption(slib.getLang("sreport", sReport.config.language, "copy_person_name", v[1]))
                    if v[2] then dropdown:addOption(slib.getLang("sreport", sReport.config.language, "copy_person_sid64", v[1])) end
    
                    optionKeyToFunc[slib.getLang("sreport", sReport.config.language, "copy_person_name", v[1])] = function() SetClipboardText(v[1]) end
                    optionKeyToFunc[slib.getLang("sreport", sReport.config.language, "copy_person_sid64", v[1])] = function() SetClipboardText(v[2]) end
                end
            end
        end
    elseif dataType == "refreshPerformance" then
        admin_menu.performance_listview.paginator.onPageChanged(admin_menu.reports_listview.paginator.page, admin_menu.reports_listview.getSearch())
    elseif dataType == "refreshReports" then
        admin_menu.reports_listview.paginator.onPageChanged(admin_menu.reports_listview.paginator.page, admin_menu.reports_listview.getSearch())
    elseif dataType == "refreshSits" then
        admin_menu.sits_listview.paginator.onPageChanged(admin_menu.sits_listview.paginator.page, admin_menu.sits_listview.getSearch())
    end
end)

net.Receive("sReport:AdminMenu", function()
    local action = net.ReadUInt(1)

    if action == 0 then
        local dataType, rawData = net.ReadString(), net.ReadString()
        local data = util.JSONToTable(rawData)

        if rawData == "" then
            data = true -- Can be used like an RPC     ​​  0   00  0
        end

        sReport.data[dataType] = data

        hook.Run("sR:NetworkedAdminMenu", dataType)
    elseif action == 1 then
        notification.AddLegacy(sReport.config.prefix..slib.getLang("sreport", sReport.config.language, net.ReadString()), 3, 3)
    end
end)

concommand.Add("sreport_admin", function()
    if !sReport.HasPermission(LocalPlayer(), "sReport_AdminMenu") then return end

    sReport.openAdminMenu()
end)
