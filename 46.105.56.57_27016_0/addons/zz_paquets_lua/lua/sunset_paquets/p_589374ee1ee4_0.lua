-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_589374ee1ee4.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_hint_panel.lua",[=[
local PANEL = {}
AccessorFunc(PANEL, "TextColor", "TextColor", FORCE_COLOR)
AccessorFunc(PANEL, "Color", "Color", FORCE_COLOR)
AccessorFunc(PANEL, "AccentColor", "AccentColor", FORCE_COLOR)

function PANEL:Init()
    local skin = esclib.addon:GetCurrentSkin()
    self.clr = skin.colors

    self:SetSize(100, 100)
    self:SetTextColor(self.clr.hint.text)
    self:SetColor(self.clr.hint.bg)
    self:SetAccentColor(self.clr.hint.bg2)
end

function PANEL:Setup(text, font, align, parent_panel, hovered_panel)

    font = font or esclib:AdaptiveFont("esclib", 20, 500)
    align = align or TEXT_ALIGN_CENTER

    local maxwidth = esclib.scrw * 0.3
    local multiline = esclib.text:Multiline(text, font, maxwidth)
    local width = multiline.width + 40
    local height = multiline.height + 10

    self:SetSize(width, height)
    self.hovered_panel = hovered_panel
    self.align = align
    self.multiline = multiline
    self.parent_panel = parent_panel

    self.Think = function()
        if not IsValid(self.hovered_panel) then
            self:Remove()
            return
        end

        local posx, posy = 0, 0
        if self.parent_panel and IsValid(self.parent_panel) then
            posx, posy = self.hovered_panel:LocalToScreen(0, 0)
        end

        local x, y = 0, 0
        if (self.align == TEXT_ALIGN_RIGHT) then
            x = posx + self.hovered_panel:GetWide() + 5
            y = posy + self.hovered_panel:GetTall() * 0.5 - self:GetTall() * 0.5
        elseif (self.align == TEXT_ALIGN_LEFT) then
            x = posx - self:GetWide() - 5
            y = posy + self.hovered_panel:GetTall() * 0.5 - self:GetTall() * 0.5
        elseif (self.align == TEXT_ALIGN_TOP) then
            x = posx + self.hovered_panel:GetWide() * 0.5 - self:GetWide() * 0.5
            y = posy - self:GetTall() - 5
        elseif (self.align == TEXT_ALIGN_BOTTOM) then
            x = posx + self.hovered_panel:GetWide() * 0.5 - self:GetWide() * 0.5
            y = posy + self.hovered_panel:GetTall() + 5
        else
            local mx, my = gui.MouseX(), gui.MouseY()
            if self.parent_panel and IsValid(self.parent_panel) then
                mx, my = self.parent_panel:ScreenToLocal(mx, my)
            end

            x = mx + 5
            y = my + 5
        end

        x = math.Clamp(x, 0, esclib.scrw - self:GetWide())
        y = math.Clamp(y, 0, esclib.scrh - self:GetTall())
        self:SetPos(x, y)
    end
end

function PANEL:Paint(w, h)
    draw.RoundedBox(8, 0, 0, w, h, self.AccentColor)
    draw.RoundedBox(6, 2, 2, w - 4, h - 4, self.Color)
    esclib.text:DrawMultilineShadow(self.multiline, 20, 5, self.TextColor, TEXT_ALIGN_LEFT)
end

vgui.Register("esclib.hint_panel", PANEL, "DPanel")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_iconlayout.lua",[=[
local max = math.max
local min = math.min
local floor = math.floor
local table_sort = table.sort

local PANEL = {}

AccessorFunc(PANEL, "BorderLeft", "BorderLeft", FORCE_NUMBER)
AccessorFunc(PANEL, "BorderTop", "BorderTop", FORCE_NUMBER)
AccessorFunc(PANEL, "BorderRight", "BorderRight", FORCE_NUMBER)
AccessorFunc(PANEL, "BorderBottom", "BorderBottom", FORCE_NUMBER)
AccessorFunc(PANEL, "MaxHeight", "MaxHeight", FORCE_NUMBER)
AccessorFunc(PANEL, "MinHeight", "MinHeight", FORCE_NUMBER)
AccessorFunc(PANEL, "IgnoreHiddenChildren", "IgnoreHiddenChildren", FORCE_BOOL)
AccessorFunc(PANEL, "ZPosSorting", "ZPosSorting", FORCE_BOOL)

-- Initialize panel properties
function PANEL:Init()
    self.Horizontal = false
    self.VerticalSpacer = 0
    self.HorizontalSpacer = 0
    self.BorderLeft = 0
    self.BorderTop = 0
    self.BorderRight = 0
    self.BorderBottom = 0
    self.AutoStretchWidth = false
    self.AutoStretchHeight = false
    self.LastX = 0
    self.LastY = 0
    self.ChildPanels = {}
    -- Height constraints (0 means no limit)
    self.MaxHeight = 0
    self.MinHeight = 0
    -- By default hidden children do not take space in layout
    self.IgnoreHiddenChildren = true
    self.ZPosSorting = false
end
-- Set auto height stretching
function PANEL:SetStretchHeight(bStretch)
    self.AutoStretchHeight = bStretch
    return self
end

-- Set auto width stretching
function PANEL:SetStretchWidth(bStretch)
    self.AutoStretchWidth = bStretch
    return self
end

-- Set panel border
function PANEL:SetBorder(border)
    self.BorderLeft = border
    self.BorderTop = border
    self.BorderRight = border
    self.BorderBottom = border
    return self
end

function PANEL:SetPadding(pLeft, pTop, pRight, pBottom)
    self.BorderLeft = pLeft or 0
    self.BorderTop = pTop or 0
    self.BorderRight = pRight or 0
    self.BorderBottom = pBottom or 0
    return self
end

function PANEL:GetBorder()
    return self.BorderLeft
end

-- Set horizontal spacing between panels
function PANEL:SetSpaceX(x)
    self.HorizontalSpacer = x
    return self
end

function PANEL:GetSpaceX()
    return self.HorizontalSpacer
end

-- Set vertical spacing between panels
function PANEL:SetSpaceY(y)
    self.VerticalSpacer = y
    return self
end

function PANEL:GetSpaceY()
    return self.VerticalSpacer
end

-- Override Add method to track child panels and update size
function PANEL:Add(pnl)
    if not ispanel(pnl) then 
        pnl = vgui.Create(pnl, self) 
    end
    pnl:SetParent(self)
    table.insert(self.ChildPanels, pnl)
    
    -- Perform layout and update size immediately if auto stretching is enabled
    self:Layout()
    
    return pnl
end

function PANEL:OnLayout()
    --Override to do something when layout is done
end

-- Main layout function to arrange child panels
function PANEL:Layout()
    local x = self.BorderLeft
    local y = self.BorderTop
    local maxWidth = 0
    local maxHeight = 0
    local row_height = 0
    
    -- Build a working list of children, optionally ignoring hidden, then sort by ZPos
    local panels = {}
    for k, pnl in ipairs(self.ChildPanels) do
        if not IsValid(pnl) then continue end
        if self.IgnoreHiddenChildren and not pnl:IsVisible() then continue end
        table.insert(panels, {pnl = pnl, eIndex = k+1})
    end
    if self.ZPosSorting then
        table_sort(panels, function(a, b)
            local za = a.pnl:GetZPos() or 0
            local zb = b.pnl:GetZPos() or 0
            if za == zb then return (a.eIndex or 0) < (b.eIndex or 0) end -- stable fallback?
            return za < zb
        end)
    end

    for _, pnls in ipairs(panels) do
        local pnl = pnls.pnl
        local pnlWidth, pnlHeight = pnl:GetSize()

        -- Check if we need to move to next row
        if x + pnlWidth + self.BorderRight > self:GetWide() and x > self.BorderLeft then
            x = self.BorderLeft
            y = y + row_height + self.VerticalSpacer
            row_height = 0
        end

        -- Position the panel
        pnl:SetPos(x, y)

        -- Update x position for next panel
        x = x + pnlWidth + self.HorizontalSpacer

        -- Update max width and row height
        maxWidth = max(maxWidth, x)
        row_height = max(row_height, pnlHeight)

        -- Update max height
        maxHeight = max(maxHeight, y + pnlHeight)
    end
    
    -- Calculate final dimensions considering borders
    self.LastX = maxWidth + self.BorderRight
    self.LastY = maxHeight + self.BorderBottom
    
    -- Auto stretch if enabled
    if self.AutoStretchWidth then
        self:SetWide(self.LastX)
    end
    
    if self.AutoStretchHeight then
        local targetHeight = self.LastY
        if self.MaxHeight and self.MaxHeight > 0 then
            targetHeight = min(targetHeight, self.MaxHeight)
        end
        if self.MinHeight and self.MinHeight > 0 then
            targetHeight = max(targetHeight, self.MinHeight)
        end
        self:SetTall(targetHeight)
    end

    self:OnLayout()

    return maxWidth, maxHeight
end

-- Recalculate size only, without repositioning elements
function PANEL:CalculateSize()
    local x = self.BorderLeft
    local y = self.BorderTop
    local maxWidth = 0
    local maxHeight = 0
    local row_height = 0
    
    for _, pnl in ipairs(self.ChildPanels) do
        if not IsValid(pnl) then continue end
        if self.IgnoreHiddenChildren and not pnl:IsVisible() then continue end

        local pnlWidth, pnlHeight = pnl:GetSize()
        local pnlX, pnlY = pnl:GetPos()

        -- Update max width and height based on panel position and size
        maxWidth = max(maxWidth, pnlX + pnlWidth)
        maxHeight = max(maxHeight, pnlY + pnlHeight)
    end
    
    -- Calculate final dimensions considering borders
    self.LastX = maxWidth + self.BorderRight
    self.LastY = maxHeight + self.BorderBottom
    
    -- Auto stretch if enabled
    if self.AutoStretchWidth then
        self:SetWide(self.LastX)
    end
    
    if self.AutoStretchHeight then
        local targetHeight = self.LastY
        if self.MaxHeight and self.MaxHeight > 0 then
            targetHeight = min(targetHeight, self.MaxHeight)
        end
        if self.MinHeight and self.MinHeight > 0 then
            targetHeight = max(targetHeight, self.MinHeight)
        end
        self:SetTall(targetHeight)
    end
end

-- Override PerformLayout to ensure layout is updated
function PANEL:PerformLayout(w, h)
    self:Layout()
end

-- Remove a child panel
function PANEL:RemoveItem(item)
    for k, v in pairs(self.ChildPanels) do
        if v == item then
            table.remove(self.ChildPanels, k)
            self:Layout()
            break
        end
    end
end

-- Clear all child panels
function PANEL:Clear()
    for k, v in pairs(self.ChildPanels) do
        if IsValid(v) then
            v:Remove()
        end
    end
    
    self.ChildPanels = {}
    self:Layout()
end

function PANEL:GetColumnSizeFor(cols)
    if not isnumber(cols) or cols < 1 then return 0 end
    
    local totalWidth = self:GetWide() - (self.BorderLeft + self.BorderRight)
    if totalWidth <= 0 then return 0 end
    
    local spacer = self.HorizontalSpacer or 0
    local columnWidth = (totalWidth - (spacer * (cols-1))) / cols
    
    return floor(columnWidth)
end

function PANEL:GetRowSizeFor(rows)
    if not isnumber(rows) or rows < 1 then return 0 end
    
    local totalHeight = self:GetTall() - (self.BorderTop + self.BorderBottom)
    if totalHeight <= 0 then return 0 end

    local spacer = self.VerticalSpacer or 0
    local rowHeight = (totalHeight - (spacer * (rows-1))) / rows
    
    return floor(rowHeight)
end

vgui.Register("esclib.iconlayout", PANEL, "Panel")



-- if IsValid(frame) then
--     frame:Remove()
-- end 
-- frame = vgui.Create("DFrame")
-- frame:SetSize(600, 400)
-- frame:Center()
-- frame:SetTitle("better iconlayout")
-- frame:MakePopup()

-- -- Create scroll panel container
-- local scroll = vgui.Create("DScrollPanel", frame)
-- scroll:SetSize(600, 350)
-- scroll:SetPos(0, 40) -- Position below buttons

-- local layout = vgui.Create("esclib.iconlayout", scroll)
-- layout:SetSize(600, 0) -- Height will be auto-expanded
-- layout:SetSpacing(10, 10)
-- layout:SetBorder(10, 10, 10, 10)
-- layout:SetStretchHeight(true)

-- local addButton = vgui.Create("DButton", frame)
-- addButton:SetSize(100, 30)
-- addButton:SetPos(10, 10)
-- addButton:SetText("Добавить панель")
-- addButton.DoClick = function()
--     local panel = vgui.Create("DButton")
--     local w = math.random(50, 100)
--     local h = math.random(50, 100)
--     panel:SetSize(w, h)

--     function panel:DoClick()
--         self:SizeTo(self:GetWide()*2, self:GetTall()*2, 0.5)
--     end
    
--     local color = Color(math.random(100, 255), math.random(100, 255), math.random(100, 255))
--     panel.Paint = function(s, w, h)
--         surface.SetDrawColor(color)
--         surface.DrawRect(0, 0, w, h)
--     end
    
--     layout:Add(panel)
    
--     print("New size: " .. layout:GetWide() .. "x" .. layout:GetTall())
-- end

-- local clearButton = vgui.Create("DButton", frame)
-- clearButton:SetSize(100, 30)
-- clearButton:SetPos(120, 10)
-- clearButton:SetText("clear")
-- clearButton.DoClick = function()
--     layout:Clear()
-- end

-- local setColumnsButton = vgui.Create("DButton", frame)
-- setColumnsButton:SetSize(100, 30)
-- setColumnsButton:SetPos(230, 10)
-- setColumnsButton:SetText("3 columns")
-- setColumnsButton.DoClick = function()
--     layout:SetColumnCount(3)
--     layout:InvalidateLayout(true)
-- end]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_label.lua",[=[
local PANEL = {}

PANEL.pallete = {
    red = Color(255, 0, 0),
    green = Color(0, 255, 0),
    blue = Color(0, 0, 255),
    yellow = Color(255, 255, 0),
    orange = Color(255, 165, 0),
    purple = Color(128, 0, 128),
    pink = Color(255, 192, 203),
    cyan = Color(0, 255, 255),
    white = Color(255, 255, 255),
    black = Color(0, 0, 0),
	gold = Color(255, 215, 0),
	silver = Color(192, 192, 192),
	gray = Color(128, 128, 128),
}

AccessorFunc(PANEL, "TextColor", "TextColor")
AccessorFunc(PANEL, "DrawShadow", "DrawShadow", FORCE_BOOL)
AccessorFunc(PANEL, "colors", "Colors") --addon colors

function PANEL:Init()
    self.RawText = {}
    self.Lines = {}
    self.MaxWidth = nil
    self.MaxHeight = nil
    self.TextWidth = 0
    self.TextHeight = 0
    self.Font = esclib:AdaptiveFont("esclib", 20, 500)
    self.LineHeight = 0
    self.TextColor = color_white
    self.LineOffset = 0
    self.DrawShadow = false

    self:SetColors(esclib.addon:GetColors())
    self:SetFont(self.Font)
end

function PANEL:SetMaxDimensions(maxWidth, maxHeight)
    self.MaxWidth = maxWidth
    self.MaxHeight = maxHeight
    self:ProcessText()
end

function PANEL:SetMaxWidth(maxWidth)
    self.MaxWidth = maxWidth
    self:ProcessText()
end

function PANEL:SetMaxHeight(maxHeight)
    self.MaxHeight = maxHeight
    self:ProcessText()
end

function PANEL:SetLineOffset(offset)
    self.LineOffset = offset
    self:ProcessText()
end

function PANEL:GetLineOffset()
    return self.LineOffset
end

function PANEL:SetFont(font)
    self.Font = font
    self.LineHeight = draw.GetFontHeight(font) + self.LineOffset
    self:ProcessText()
end

function PANEL:GetFont()
    return self.Font
end

function PANEL:SetText(...)
    self.RawText = {...}
    self:ProcessText()
end

function PANEL:AppendText(text)
    table.insert(self.RawText, text)
    self:ProcessText()
end

function PANEL:AppendColor(color)
    table.insert(self.RawText, color)
    self:ProcessText()
end

function PANEL:SetTextParsed(text)
    local bracket_match = esclib.text:MatchSplit(text, "<(.-)>")
    for k,v in ipairs(bracket_match) do
        if not v.matched then
            table.insert(self.RawText, v.value)
            continue
        end

        --If pattern is matched, get text between brackets
        local text = string.sub(v.value, 2, -2)
        local not_matched = true

        --Check in pallete
        local col = self.pallete[text]
        if col then
            table.insert(self.RawText, col)
            not_matched = false
        elseif text == "/" or text == "\\" then --restore original color
            table.insert(self.RawText, self:GetTextColor())
            not_matched = false
        end

        --Check in addon colors
        local splitted_text = string.Explode(".", text)
        local prev_col = self.colors
        for _, clr_name in ipairs(splitted_text) do
            if prev_col[clr_name] then
                prev_col = prev_col[clr_name]
            end
        end
        if IsColor(prev_col) then
            table.insert(self.RawText, prev_col)
            not_matched = false
        end

        if not_matched then
            table.insert(self.RawText, v.value)
        end
    end

    self:ProcessText()
end


function PANEL:GetText()
    return self.RawText
end

function PANEL:ProcessText()
    self.Lines = {}
    self.TextWidth = 0
    self.TextHeight = 0
    
    if #self.RawText == 0 then return end
    
    surface.SetFont(self.Font)
    
    local currentColor = self.TextColor
    local currentLine = {segments = {}, width = 0}
    local maxWidth = self.MaxWidth or 9999
    
    for _, item in ipairs(self.RawText) do
        if IsColor(item) then
            currentColor = item
        elseif type(item) == "string" then
            -- Replace escaped newlines with actual newlines
            local processedItem = string.Replace(item, "\\n", "\n")
            local parts = string.Explode("\n", processedItem)
            
            for i, part in ipairs(parts) do
                if i > 1 then
                    table.insert(self.Lines, currentLine)
                    currentLine = {segments = {}, width = 0}
                end
                
                if part ~= "" then
                    local segment = {text = part, color = currentColor}
                    local segmentWidth = surface.GetTextSize(part)
                    
                    if currentLine.width + segmentWidth > maxWidth then
                        local words = string.Explode(" ", part)
                        local currentWords = ""
                        
                        for _, word in ipairs(words) do
                            local testText = currentWords == "" and word or (currentWords .. " " .. word)
                            local testWidth = surface.GetTextSize(testText)
                            
                            if currentLine.width + testWidth > maxWidth then
                                if currentWords ~= "" then
                                    table.insert(currentLine.segments, {
                                        text = currentWords,
                                        color = currentColor
                                    })
                                    self.TextWidth = math.max(self.TextWidth, currentLine.width + surface.GetTextSize(currentWords))
                                    
                                    table.insert(self.Lines, currentLine)
                                    currentLine = {segments = {}, width = 0}
                                    currentWords = word
                                else
                                    currentWords = word
                                end
                            else
                                currentWords = testText
                            end
                        end
                        
                        if currentWords ~= "" then
                            table.insert(currentLine.segments, {
                                text = currentWords,
                                color = currentColor
                            })
                            currentLine.width = currentLine.width + surface.GetTextSize(currentWords)
                            self.TextWidth = math.max(self.TextWidth, currentLine.width)
                        end
                    else
                        table.insert(currentLine.segments, segment)
                        currentLine.width = currentLine.width + segmentWidth
                        self.TextWidth = math.max(self.TextWidth, currentLine.width)
                    end
                end
            end
        end
    end
    
    if #currentLine.segments > 0 then
        table.insert(self.Lines, currentLine)
    end
    
    local maxLines = self.MaxHeight and math.floor(self.MaxHeight / self.LineHeight) or #self.Lines
    
    if #self.Lines > maxLines then
        local lastLine = self.Lines[maxLines]
        local ellipsis = "..."
        local ellipsisWidth = surface.GetTextSize(ellipsis)
        
        if lastLine.width + ellipsisWidth <= maxWidth then
            table.insert(lastLine.segments, {
                text = ellipsis,
                color = Color(255, 255, 255)
            })
        end
        
        for i = maxLines + 1, #self.Lines do
            self.Lines[i] = nil
        end
    end
    
    self.TextHeight = #self.Lines * self.LineHeight
    
    local width = self.TextWidth
    local height = self.TextHeight
    
    if self.MaxWidth and width > self.MaxWidth then
        width = self.MaxWidth
    end
    
    if self.MaxHeight and height > self.MaxHeight then
        height = self.MaxHeight
    end
    
    self:SetSize(width, height)
end

function PANEL:GetTextSize()
    return self.TextWidth, self.TextHeight
end

function PANEL:GetTextWidth()
    return self.TextWidth
end

function PANEL:GetTextHeight()
    return self.TextHeight
end

function PANEL:Paint(w, h)
    surface.SetFont(self.Font)
    
    local y = 0
    
    for _, line in ipairs(self.Lines) do
        surface.SetTextPos(0, y)
        
        for _, segment in ipairs(line.segments) do
            if self.DrawShadow then
                local x, y = surface.GetTextPos()
                surface.SetTextColor(esclib.shadow)
                surface.SetTextPos(x + 1, y + 1)
                surface.DrawText(segment.text)
                surface.SetTextPos(x, y)
            end
            
            surface.SetTextColor(segment.color)
            surface.DrawText(segment.text)
        end
        
        y = y + self.LineHeight
    end
    
    return true
end

vgui.Register("esclib.label", PANEL, "DPanel")


-- if IsValid(test) then test:Remove() end

-- test = vgui.Create("esclib.label")
-- test:SetDrawShadow(true)
-- test:SetFont(esclib:AdaptiveFont("esclib", 20, 500))
-- test:SetMaxDimensions(500, 1000)
-- test:SetText(Color(255,0,0), "Hello", Color(0,255,0), "World")
-- test:SetTextParsed("Привет, <frame.bg>Мирs! lorem ipsum dolor <green>sit amet <yellow>consectetur</>, adipiscing elit. sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. lorem ipsum dolor sit amet, consectetur adipiscing elit. sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
-- esclib.print({test:GetSize()})]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_modelpanel.lua",[=[
local max, min, clamp = math.max, math.min, math.Clamp

local PANEL = {}

function PANEL:Init()
    
end

--For override
function PANEL:BeforePaint(w,h)

end

function PANEL:Paint( w, h )
    if ( !IsValid( self.Entity ) ) then return end

    self:BeforePaint(w,h)

    -- Get corners of the panel
    local x, y = self:LocalToScreen( 0, 0 )
    local scrw, scrh = esclib.scrw, esclib.scrh
    
    -- Make sure we have valid render coordinates even when partially off-screen
    local validX = max(0, min(x, scrw - 10))
    local validY = max(0, min(y, scrh - 10))
    local validW = clamp(w, 10, scrw)
    local validH = clamp(h, 10, scrh)
    
    self:LayoutEntity( self.Entity )
    
    local ang = self.aLookAngle
    if ( !ang ) then
        ang = ( self.vLookatPos - self.vCamPos ):Angle()
    end
    
    -- Calculate camera offset based on how much panel is off-screen
    local offsetX = validX - x
    local offsetY = validY - y
    
    -- Create adjusted camera position that shifts with the panel
    local adjustedCamPos = Vector(self.vCamPos)
    local right = ang:Right() * (offsetX * 0.1) -- Adjust multiplier as needed
    local up = ang:Up() * (-offsetY * 0.1) -- Negative because screen Y is inverted
    
    adjustedCamPos:Add(right)
    adjustedCamPos:Add(up)
    
    -- Use valid coordinates for 3D context with adjusted camera position
    cam.Start3D( adjustedCamPos, ang, self.fFOV, validX, validY, validW, validH, 5, self.FarZ )

    render.SuppressEngineLighting( true )
    render.SetLightingOrigin( self.Entity:GetPos() )
    render.ResetModelLighting( self.colAmbientLight.r / 255, self.colAmbientLight.g / 255, self.colAmbientLight.b / 255 )
    render.SetColorModulation( self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255 )
    render.SetBlend( ( self:GetAlpha() / 255 ) * ( self.colColor.a / 255 ) ) -- * surface.GetAlphaMultiplier()

    for i = 0, 6 do
        local col = self.DirectionalLight[ i ]
        if ( col ) then
            render.SetModelLighting( i, col.r / 255, col.g / 255, col.b / 255 )
        end
    end

    self:DrawModel()

    render.SuppressEngineLighting( false )
    cam.End3D()

    self.LastPaint = RealTime()
end

function PANEL:DrawModel()

	local curparent = self
	local leftx, topy = self:LocalToScreen( 0, 0 )
	local rightx, bottomy = self:LocalToScreen( self:GetWide(), self:GetTall() )
	while ( curparent:GetParent() != nil ) do
		curparent = curparent:GetParent()

		local x1, y1 = curparent:LocalToScreen( 0, 0 )
		local x2, y2 = curparent:LocalToScreen( curparent:GetWide(), curparent:GetTall() )

		leftx = max( leftx, x1 )
		topy = max( topy, y1 )
		rightx = min( rightx, x2 )
		bottomy = min( bottomy, y2 )
		previous = curparent
	end

	render.ClearDepth( false )

	render.SetScissorRect( leftx, topy, rightx, bottomy, true )

	local ret = self:PreDrawModel( self.Entity )
	if ( ret != false ) then
		self.Entity:DrawModel()
		self:PostDrawModel( self.Entity )
	end

	render.SetScissorRect( 0, 0, 0, 0, false )
end

function PANEL:EnableMouseDragging(callback)
    local defaultfov = self:GetFOV()
    function self:LayoutEntity(ent)
        if not IsValid(ent) then return end
        if self.mouseinput then
            self:SetCursor("blank")
            local mx,my = input.GetCursorPos()
            local x,y = self:LocalToScreen()
            local w,h = self:GetSize()
            local suspension = self:GetFOV() / defaultfov

            local deltax = self.mousex - mx
            local ang = ent:GetAngles()
            ang.y = ang.y - (deltax*0.2*suspension)
            ent:SetAngles(ang)
            self.mousex = mx

            local deltay = self.mousey - my
            local pos = ent:GetPos()
            pos.z = clamp(pos.z + (deltay*0.05*suspension),-50,50)
            ent:SetPos(pos)
            self.mousey = my

            -- X
            local newx = mx
            if mx > x+w then 
                newx = x
                self.mousex = newx
            elseif mx < x then
                newx = x+w
                self.mousex = newx
            end

            -- Y
            local newy = my
            if my > y+h then
                newy = y
                self.mousey = newy
            elseif my < y then
                newy = y+h
                self.mousey = newy
            end
            input.SetCursorPos(newx,newy)
        else
            self:SetCursor("hand")
        end

        if isfunction(callback) then
            callback(self)
        end
    end
    function self:OnMousePressed()
        local posx,posy = input.GetCursorPos()
        self.mouseinput = true
        self.mousex, self.mousey = posx, posy
        self.startx,self.starty = posx,posy
        self:MouseCapture(true)
    end
    function self:OnMouseReleased()
        self.mouseinput = nil
        self:MouseCapture(false)
        if self.startx and self.starty then
            input.SetCursorPos(self.startx, self.starty)
        end
    end
    function self:OnMouseWheeled(dlta)
        self:SetFOV(clamp(self:GetFOV()-dlta, 1, 90) )
    end
end

vgui.Register("esclib.modelpanel", PANEL, "DModelPanel")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_numslider.lua",[=[
local PANEL = {}

function PANEL:Init()

	self.parent = self:GetParent()
	local clr = esclib.addon:GetColors()
	self:SetMouseInputEnabled(true)

	local textentry = self:Add("DTextEntry")
	self.textentry = textentry
	textentry:SetWidth(60)
	textentry:Dock(RIGHT)
	textentry:SetNumeric(true)
	textentry:SetFont(esclib:AdaptiveFont("esclib", 16, 500))

	local slider = self:Add("esclib.slider")
	self.slider = slider
	slider:Dock(FILL)
	slider:DockMargin(0,0,5,0)

	slider.OnValueChanged = function(pnl,new)
		textentry:SetValue(new)
		self:OnValueChanged(new)
	end
	textentry:SetValue(slider:GetValue())

	function textentry:Paint(w,h)
		draw.RoundedBox(4,0,0,w,h,clr.button.hover)
		self:DrawTextEntryText(clr.button.text,clr.button.apply,clr.button.text_hover)
	end

	textentry.OnChange = function(pnl)
		local new = pnl:GetFloat() or 0
		slider:SetValue(new)

		self:OnValueChanged(slider:GetValue())
	end

	function textentry:OnGetFocus()
		local pnl = self:GetParent()
		if IsValid(pnl.parent) then
			pnl.parent:SetKeyBoardInputEnabled(true)
		end
	end

	function textentry:OnLoseFocus()
		timer.Simple(0, function()
			if not IsValid(textentry) then return end 
			textentry:SetValue(slider:GetValue())
		end)
		local pnl = self:GetParent()
		if IsValid(pnl.parent) then
			pnl.parent:SetKeyBoardInputEnabled(false)
		end
	end

	self:InvalidateParent(true)

end

function PANEL:SetBG(panel)
	if ispanel(panel) then
		self.parent = panel
	end
end

function PANEL:SetValue(num)
	self.slider:SetValue(num)
	self.textentry:SetValue(num)
end

function PANEL:GetValue()
	return self.slider:GetValue()
end

--# SET GET #--
function PANEL:SetMin(num)
	self.slider:SetMin(num)
end

function PANEL:GetMin()
	return self.slider:GetMin()
end

function PANEL:SetMax(num)
	self.slider:SetMax(num)
end

function PANEL:GetMax()
	return self.slider:GetMin()
end

function PANEL:SetDecimals(num)
	self.slider:SetDecimals(num)
end

function PANEL:SetStep(num)
	self.slider:SetScrollStep(num)
end



function PANEL:OnValueChanged(new)
	--override me pls
end

function PANEL:OnSizeChanged( w,h )
	self:InvalidateParent(true)
end


derma.DefineControl("esclib.numslider", "ESClib numslider", PANEL, "EditablePanel")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_plot.lua",[=[
local PANEL = {}

local accessor_fn = esclib.accessor
local masks = esclib.masks
local radial_grad_mat = esclib:GetMaterial("radial_gradient.png")

local esclib = esclib
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawLine = surface.DrawLine
local surface_DrawRect = surface.DrawRect
local draw_SimpleText = draw.SimpleText
local table_IsEmpty = table.IsEmpty
local math_min = math.min
local math_max = math.max
local round = math.Round
local string_format = string.format
local string_sub = string.sub
local math_floor = math.floor
local math_log10 = math.log10
local math_cos = math.cos
local math_sin = math.sin
local math_rad = math.rad
local math_ceil = math.ceil
local math_deg = math.deg
local math_atan2 = math.atan2
local math_sqrt = math.sqrt
local math_huge = math.huge


AccessorFunc(PANEL, "xFormat", "XFormat")
AccessorFunc(PANEL, "yFormat", "YFormat")
AccessorFunc(PANEL, "margin", "Margin")
AccessorFunc(PANEL, "drawPoints", "DrawPoints", FORCE_BOOL)
AccessorFunc(PANEL, "drawGrid", "DrawGrid", FORCE_BOOL)
AccessorFunc(PANEL, "barPadding", "BarPadding")
AccessorFunc(PANEL, "xTicks", "XTicks")
AccessorFunc(PANEL, "yTicks", "YTicks")
AccessorFunc(PANEL, "innerRadius", "InnerRadius")
AccessorFunc(PANEL, "enableTooltip", "EnableTooltip", FORCE_BOOL)
AccessorFunc(PANEL, "showLegend", "ShowLegend", FORCE_BOOL)

local legendPositions = {
    ["topleft"] = true,
    ["topright"] = true,
    ["bottomleft"] = true,
    ["bottomright"] = true,
}   
accessor_fn(PANEL, "legendPosition", "LegendPosition", "topleft", function(val)
    return legendPositions[val]
end)

local displayModes = {
    ["plot"] = true,
    ["histogram"] = true,
    ["pie"] = true
}
accessor_fn(PANEL, "displayMode", "DisplayMode", "plot", function(val)
    return displayModes[val]
end)

-- Default colors for series
local defaultColors = {
    Color(50, 150, 250),   -- Blue
    Color(255, 100, 100),  -- Red
    Color(50, 200, 100),   -- Green
    Color(255, 200, 50),   -- Yellow
    Color(150, 100, 200),  -- Purple
    Color(255, 150, 50),   -- Orange
    Color(100, 200, 200),  -- Teal
    Color(200, 100, 150),  -- Pink
}

function PANEL:Init()
    self.series = {}
    self.margin = esclib:AdaptiveSize(5)
    self.maxMargin = esclib:AdaptiveSize(80)  -- Maximum margin for axis labels
    self.leftMargin = esclib:AdaptiveSize(40) -- Separate margin for the left side
    self.xTicks = 10
    self.yTicks = 10
    self.axisColor = Color(255, 255, 255)
    self.gridColor = Color(70, 70, 70, 100)
    self.pointColor = Color(255, 100, 100)
    self.barPadding = 2
    self.font = esclib:AdaptiveFont("esclib", 14, 500)
    self.legendFont = esclib:AdaptiveFont("esclib", 12, 500)
    self.labelPositions = {}
    
    self.legendPadding = 5
    self.legendItemHeight = draw.GetFontHeight(self.legendFont)+4
    self.legendBoxColor = Color(40, 40, 40, 200)
    self.legendTextColor = Color(255, 255, 255)
    self.legendItemSpacing = 5
    self.legendMarkerSize = 15

    self.minX = 0
    self.maxX = 0
    self.minY = 0
    self.maxY = 0
    self.xRange = 1
    self.yRange = 1

    self:SetXFormat("%.2f")
    self:SetYFormat("%.2f")
    self:SetDrawPoints(true)
    self:SetDisplayMode("plot")
    self:SetDrawGrid(true)
    self:SetEnableTooltip(true)
    self:SetShowLegend(false)
    self:SetLegendPosition("topright")
    self:SetInnerRadius(0.7)

    self.hoverPoint = nil
    self.hoverSeries = nil
    self.hoverX = 0
    self.hoverY = 0
    self.showTooltip = false
    self.tooltipPadding = 5
    self.tooltipColor = Color(40, 40, 40, 240)
    self.tooltipTextColor = Color(255, 255, 255)
    
    self.pieSegmentPoints = {}
    
    -- Кэшированные данные для отрисовки
    self.cachedGridData = {}
    self.cachedHistogramData = {}
    self.cachedLegendData = {}
    self.cachedPlotPoints = {}
end

function PANEL:AddSeries(name, xPoints, yPoints, color)
    if self.displayMode == "pie" then
        local value = xPoints
        if type(value) ~= "number" then return false end
        
        color = color or defaultColors[(#self.series % #defaultColors) + 1]
        
        local seriesData = {
            name = name or string_format("Series %d", #self.series + 1),
            value = value,
            color = color,
            pieColor = color,
            polyPoints = {}
        }
        
        table.insert(self.series, seriesData)
    else
        if not xPoints or #xPoints < 2 or not yPoints or #yPoints < 2 then return false end
        
        color = color or defaultColors[(#self.series % #defaultColors) + 1]
        
        local seriesData = {
            name = name or string_format("Series %d", #self.series + 1),
            xPoints = xPoints,
            yPoints = yPoints,
            color = color,
            pointColor = color,
            barColor = color,
            calculatedPoints = {}
        }
        
        table.insert(self.series, seriesData)
    end
    
    self:RecalculateValues()
    self:InvalidateLayout()
    return true
end

function PANEL:ClearSeries()
    self.series = {}
    self:RecalculateValues()
    self:InvalidateLayout()
end

function PANEL:GetSeries()
    return self.series
end

function PANEL:GetSeriesCount()
    return #self.series
end

function PANEL:GeneratePieSegmentPoints(centerX, centerY, radius, startAngle, endAngle, segments)
    local points = {}
    
    table.insert(points, {x = centerX, y = centerY})
    
    local segmentCount = segments or math_max(4, math_ceil((endAngle - startAngle) / 3))
    
    local sweep = endAngle - startAngle
    if sweep <= 0 then sweep = sweep + 360 end
    
    for i = 0, segmentCount do
        local t = i / segmentCount
        local angle = startAngle + sweep * t
        
        local rad = math_rad(angle - 90)
        
        local x = centerX + math_cos(rad) * radius
        local y = centerY + math_sin(rad) * radius
        
        table.insert(points, {x = x, y = y})
    end
    
    return points
end

function PANEL:CalculateMargins()
    surface.SetFont(self.font)
    local maxWidth = 0
    for i = 0, self.yTicks do
        local valY = self.minY + self.yRange * (1 - i / self.yTicks)
        local text = string_format(self.yFormat, valY)
        local w = surface.GetTextSize(text)
        maxWidth = math_max(maxWidth, w)
    end
    
    self.leftMargin = math_min(self.maxMargin, maxWidth + 15)
    
    self.margin = 40
end

function PANEL:RecalculateValues()
    if #self.series == 0 then return end
    
    local w, h = self:GetSize()
    
    if self.displayMode == "pie" then
        self.pieTotal = 0
        for _, series in ipairs(self.series) do
            self.pieTotal = self.pieTotal + series.value
        end
        
        local startAngle = 0
        for _, series in ipairs(self.series) do
            series.startAngle = startAngle
            series.percentage = series.value / self.pieTotal
            series.sweepAngle = series.percentage * 360
            series.endAngle = startAngle + series.sweepAngle
            startAngle = series.endAngle
        end
        
        -- Calculate polygon points for each segment
        local centerX = w * 0.5
        local centerY = h * 0.5
        local radius = math_min(w, h) * 0.5 - self.margin
        
        for _, series in ipairs(self.series) do
            local segmentPoints = self:GeneratePieSegmentPoints(
                centerX, centerY, radius, 
                series.startAngle, series.endAngle
            )
            
            if #segmentPoints >= 3 then
                series.polyPoints = segmentPoints
            else
                series.polyPoints = {}
            end
        end
    else
        self.minX = math_huge
        self.maxX = -math_huge
        self.minY = math_huge
        self.maxY = -math_huge
        
        for _, series in ipairs(self.series) do
            local xMin = math_min(unpack(series.xPoints))
            local xMax = math_max(unpack(series.xPoints))
            local yMin = math_min(unpack(series.yPoints))
            local yMax = math_max(unpack(series.yPoints))
            
            self.minX = math_min(self.minX, xMin)
            self.maxX = math_max(self.maxX, xMax)
            self.minY = math_min(self.minY, yMin)
            self.maxY = math_max(self.maxY, yMax)
            
            series.calculatedPoints = {}
            for i = 1, math_min(#series.xPoints, #series.yPoints) do
                series.calculatedPoints[i] = {
                    x = series.xPoints[i],
                    y = series.yPoints[i]
                }
            end
        end
        
        self.xRange = self.maxX - self.minX
        self.yRange = self.maxY - self.minY
        self.xRange = self.xRange == 0 and 1 or self.xRange
        self.yRange = self.yRange == 0 and 1 or self.yRange
        
        -- Calculate margins based on text size
        self:CalculateMargins()
    end
    
    -- Calculate data for all modes
    self:CalculateGridData()
    self:CalculateHistogramData()
    self:CalculatePlotPoints()
    self:CalculateLegendData()
end

-- Calculate data for the grid
function PANEL:CalculateGridData()
    local w, h = self:GetSize()
    if w <= 0 or h <= 0 then return end
    
    local plotWidth = w - self.margin - self.leftMargin
    local plotHeight = h - 2 * self.margin
    
    local gridData = {
        xTicks = {},
        yTicks = {}
    }
    
    surface.SetFont(self.font)
    
    -- X axis ticks
    for i = 0, self.xTicks do
        local gx = self.leftMargin + plotWidth * (i / self.xTicks)
        local valX = self.minX + self.xRange * (i / self.xTicks)
        local text = string_format(self.xFormat, valX)
        
        -- Limit text length of X axis labels
        local textWidth = surface.GetTextSize(text)
        local maxWidth = plotWidth / self.xTicks * 0.9
        
        if textWidth > maxWidth and maxWidth > 10 then
            local ratio = maxWidth / textWidth
            local chars = #text
            text = string_sub(text, 1, math_floor(chars * ratio) - 2) .. ".."
        end
        
        table.insert(gridData.xTicks, {
            x = gx,
            y = h - self.margin,
            value = valX,
            text = text
        })
    end
    
    -- Y axis ticks
    for i = 0, self.yTicks do
        local gy = self.margin + plotHeight * (i / self.yTicks)
        local valY = self.minY + self.yRange * (1 - i / self.yTicks)
        local text = string_format(self.yFormat, valY)
        
        -- Limit text length of Y axis labels
        if self.leftMargin < self.maxMargin then
            local textWidth = surface.GetTextSize(text)
            if textWidth > self.leftMargin - 10 and self.leftMargin > 15 then
                local ratio = (self.leftMargin - 10) / textWidth
                local chars = #text
                text = string.sub(text, 1, math.floor(chars * ratio) - 2) .. ".."
            end
        end
        
        table.insert(gridData.yTicks, {
            x = self.leftMargin,
            y = gy,
            value = valY,
            text = text
        })
    end
    
    gridData.bounds = {
        left = self.leftMargin,
        right = w - self.margin,
        top = self.margin,
        bottom = h - self.margin
    }
    
    self.cachedGridData = gridData
end

function PANEL:CalculateHistogramData()
    if #self.series == 0 or self.displayMode ~= "histogram" then return end
    
    local w, h = self:GetSize()
    local plotWidth = w - self.margin - self.leftMargin
    local plotHeight = h - 2 * self.margin
    
    local uniqueX = {}
    local xToIndexMap = {}
    
    -- Collect unique X values
    for _, series in ipairs(self.series) do
        for _, point in ipairs(series.calculatedPoints) do
            local x = point.x
            if not xToIndexMap[x] then
                table.insert(uniqueX, x)
                xToIndexMap[x] = #uniqueX
            end
        end
    end
    
    table.sort(uniqueX)
    
    for i, x in ipairs(uniqueX) do
        xToIndexMap[x] = i
    end
    
    local numGroups = #uniqueX
    local numSeries = #self.series
    local groupWidth = plotWidth / numGroups
    local barWidth = (groupWidth * 0.8) / numSeries
    local groupSpacing = groupWidth * 0.1
    
    local barInfo = {}
    
    for s, series in ipairs(self.series) do
        local xToY = {}
        for _, point in ipairs(series.calculatedPoints) do
            xToY[point.x] = point.y
        end
        
        for i, x in ipairs(uniqueX) do
            local y = xToY[x] or 0
            
            local groupStartX = self.leftMargin + (i - 1) * groupWidth + groupSpacing
            local barX = groupStartX + (s - 1) * barWidth
            local barY = self.margin + plotHeight * (1 - (y - self.minY) / self.yRange)
            
            barY = math_max(barY, self.margin)
            local barHeight = h - self.margin - barY
            
            if barHeight > 0 then
                table.insert(barInfo, {
                    seriesIndex = s,
                    x1 = barX,
                    y1 = barY,
                    x2 = barX + barWidth,
                    y2 = barY + barHeight,
                    valueX = x,
                    valueY = y
                })
            end
        end
    end
    
    self.cachedHistogramData = {
        barInfo = barInfo,
        uniqueX = uniqueX,
        xToIndexMap = xToIndexMap
    }
    
    -- Save for use in the tooltip determination function
    self.barInfo = barInfo
end

-- Calculate points for the line plot
function PANEL:CalculatePlotPoints()
    if #self.series == 0 or self.displayMode ~= "plot" then return end
    
    local w, h = self:GetSize()
    local plotWidth = w - self.margin - self.leftMargin
    local plotHeight = h - 2 * self.margin
    
    local cachedPoints = {}
    
    for s, series in ipairs(self.series) do
        cachedPoints[s] = {}
        
        for i = 1, #series.calculatedPoints do
            local point = series.calculatedPoints[i]
            local px = self.leftMargin + plotWidth * ((point.x - self.minX) / self.xRange)
            local py = self.margin + plotHeight * (1 - (point.y - self.minY) / self.yRange)
            
            cachedPoints[s][i] = {
                x = px,
                y = py,
                originalX = point.x,
                originalY = point.y
            }
        end
    end
    
    self.cachedPlotPoints = cachedPoints
end

-- Calculate data for the legend
function PANEL:CalculateLegendData()
    if not self.showLegend or #self.series == 0 then return end
    
    local w, h = self:GetSize()
    local legendWidth = 0
    local legendHeight = (#self.series * self.legendItemHeight) + (2 * self.legendPadding)
    
    surface.SetFont(self.legendFont)
    for _, series in ipairs(self.series) do
        local displayName = series.name
        if series.percentage then
            displayName = string_format("%s (%.1f%%)", series.name, series.percentage * 100)
        end
        local textW = surface.GetTextSize(displayName)
        legendWidth = math_max(legendWidth, textW + self.legendMarkerSize + 15)
    end
    
    legendWidth = legendWidth + 2 * self.legendPadding
    
    local legendX, legendY
    if self.legendPosition == "topright" then
        legendX = w - self.margin - legendWidth - 5
        legendY = self.margin + 5
    elseif self.legendPosition == "topleft" then
        legendX = self.margin + 5
        legendY = self.margin + 5
    elseif self.legendPosition == "bottomright" then
        legendX = w - self.margin - legendWidth - 5
        legendY = h - self.margin - legendHeight - 5
    elseif self.legendPosition == "right" then
        legendX = w - self.margin - legendWidth - 5
        legendY = (h - legendHeight) * 0.5
    else -- bottomleft
        legendX = self.margin + 5
        legendY = h - self.margin - legendHeight - 5
    end
    
    local items = {}
    for i, series in ipairs(self.series) do
        local itemY = legendY + self.legendPadding + (i-1) * self.legendItemHeight
        local displayName = series.name
        
        if self.displayMode == "pie" and series.percentage then
            displayName = string_format("%s (%.1f%%)", series.name, series.percentage * 100)
        end
        
        items[i] = {
            series = i,
            x = legendX + self.legendPadding,
            y = itemY,
            text = displayName,
            centerY = itemY + self.legendItemHeight/2
        }
    end
    
    self.cachedLegendData = {
        x = legendX,
        y = legendY,
        width = legendWidth,
        height = legendHeight,
        items = items
    }
end

function PANEL:SetXPoints(tbl)
    self:ClearSeries()
    self:AddSeries("Default", tbl, self.yPoints or {}, self.lineColor)
end

function PANEL:SetYPoints(tbl)
    if #self.series == 0 then
        self:AddSeries("Default", self.xPoints or {}, tbl, self.lineColor)
    else
        self.series[1].yPoints = tbl
        self:RecalculateValues()
        self:InvalidateLayout()
    end
end

function PANEL:PaintGrid(w, h)
    if not self.cachedGridData or not self.cachedGridData.bounds then return end
    
    local gridData = self.cachedGridData
    
    -- Рисуем сетку
    for i, tick in ipairs(gridData.xTicks) do
        if i > 1 and i < #gridData.xTicks and self.drawGrid then
            surface_SetDrawColor(self.gridColor)
            surface_DrawLine(tick.x, gridData.bounds.top, tick.x, gridData.bounds.bottom)
        end
        
        draw_SimpleText(tick.text, self.font, tick.x, tick.y + 4, self.axisColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    
    for i, tick in ipairs(gridData.yTicks) do
        if i > 1 and i < #gridData.yTicks and self.drawGrid then
            surface_SetDrawColor(self.gridColor)
            surface_DrawLine(gridData.bounds.left, tick.y, gridData.bounds.right, tick.y)
        end
        
        draw_SimpleText(tick.text, self.font, tick.x - 6, tick.y, self.axisColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    -- Draw borders
    surface_SetDrawColor(self.gridColor)
    surface_DrawLine(gridData.bounds.left, gridData.bounds.top, gridData.bounds.left, gridData.bounds.bottom)
    surface_DrawLine(gridData.bounds.right, gridData.bounds.top, gridData.bounds.right, gridData.bounds.bottom)
    surface_DrawLine(gridData.bounds.left, gridData.bounds.bottom, gridData.bounds.right, gridData.bounds.bottom)
    surface_DrawLine(gridData.bounds.left, gridData.bounds.top, gridData.bounds.right, gridData.bounds.top)
end

function PANEL:PaintHistogram(w, h)
    if #self.series == 0 or not self.cachedHistogramData or #self.cachedHistogramData.barInfo == 0 then return end

    self:PaintGrid(w, h)
    
    for _, barInfo in ipairs(self.cachedHistogramData.barInfo) do
        local series = self.series[barInfo.seriesIndex]
        surface_SetDrawColor(series.barColor)
        
        draw.RoundedBox(4, barInfo.x1, barInfo.y1, barInfo.x2 - barInfo.x1, barInfo.y2 - barInfo.y1, series.barColor)
    end
end

function PANEL:PaintPlot(w, h)
    if #self.series == 0 or not self.cachedPlotPoints then return end

    self:PaintGrid(w, h)
    
    for s, series in ipairs(self.series) do
        local points = self.cachedPlotPoints[s]
        if not points or #points < 2 then continue end
    
        surface_SetDrawColor(series.color)
        
        for i = 2, #points do
            local prev = points[i-1]
            local curr = points[i]
            
            surface_DrawLine(prev.x, prev.y, curr.x, curr.y)

            if self.drawPoints then
                surface_DrawRect(prev.x - 1, prev.y - 1, 4, 4)
            end
        end
    end
end

function PANEL:PaintLegend(w, h)
    if not self.showLegend or #self.series == 0 or not self.cachedLegendData then return end
    
    local legendData = self.cachedLegendData
    
    draw.RoundedBox(4, legendData.x, legendData.y, legendData.width, legendData.height, self.legendBoxColor)
    
    for _, item in ipairs(legendData.items) do
        local series = self.series[item.series]
        
        if self.displayMode == "plot" then
            surface_SetDrawColor(series.color)
            surface_DrawLine(
                item.x, 
                item.centerY,
                item.x + self.legendMarkerSize, 
                item.centerY
            )
            
            if self.drawPoints then
                surface_SetDrawColor(series.pointColor)
                surface_DrawRect(
                    item.x + self.legendMarkerSize/2 - 1.5,
                    item.centerY - 1.5,
                    3, 3
                )
            end
        elseif self.displayMode == "pie" then
            draw.RoundedBox(2,
                item.x,
                item.centerY - (self.legendMarkerSize/3),
                self.legendMarkerSize,
                self.legendMarkerSize/1.5,
                series.pieColor
            )
        else
            draw.RoundedBox(2,
                item.x,
                item.centerY - (self.legendMarkerSize/3),
                self.legendMarkerSize,
                self.legendMarkerSize/1.5,
                series.barColor
            )
        end
        
        draw_SimpleText(
            item.text,
            self.legendFont,
            item.x + self.legendMarkerSize + 5,
            item.centerY,
            self.legendTextColor,
            TEXT_ALIGN_LEFT,
            TEXT_ALIGN_CENTER
        )
    end
end

function PANEL:OnCursorMoved(x, y)
    if not self:IsHovered() then 
        self.showTooltip = false
        return 
    end
    
    local w, h = self:GetSize()
    local mouseX, mouseY = self:ScreenToLocal(gui.MousePos())
    
    self.hoverX = mouseX
    self.hoverY = mouseY
    self.showTooltip = false
    
    if #self.series == 0 then return end
    
    if self.displayMode == "pie" then
        local centerX = w * 0.5
        local centerY = h * 0.5
        local radius = math_min(w, h) * 0.5 - self.margin
        
        local dx = mouseX - centerX
        local dy = mouseY - centerY
        local distance = math_sqrt(dx * dx + dy * dy)
        
        if distance <= radius then
            local angle = math_deg(math_atan2(dy, dx)) + 90
            if angle < 0 then angle = angle + 360 end
            
            for i, series in ipairs(self.series) do
                local startA = series.startAngle
                local endA = series.endAngle
                
                if endA < startA then
                    if angle >= startA or angle <= endA then
                        self.hoverSeries = i
                        self.hoverPoint = {
                            x = mouseX,
                            y = mouseY,
                            valueX = series.value,
                            valueY = series.percentage * 100
                        }
                        self.showTooltip = true
                        break
                    end
                else
                    if angle >= startA and angle <= endA then
                        self.hoverSeries = i
                        self.hoverPoint = {
                            x = mouseX,
                            y = mouseY,
                            valueX = series.value,
                            valueY = series.percentage * 100
                        }
                        self.showTooltip = true
                        break
                    end
                end
            end
        end
    elseif self.displayMode == "histogram" then
        -- Используем предварительно рассчитанные данные о барах
        if self.barInfo then
            for _, barInfo in ipairs(self.barInfo) do
                if mouseX >= barInfo.x1 and mouseX <= barInfo.x2 and
                   mouseY >= barInfo.y1 and mouseY <= barInfo.y2 then
                    self.hoverSeries = barInfo.seriesIndex
                    self.hoverPoint = {
                        x = (barInfo.x1 + barInfo.x2) * 0.5,
                        y = barInfo.y1,
                        valueX = barInfo.valueX,
                        valueY = barInfo.valueY
                    }
                    self.showTooltip = true
                    break
                end
            end
        end
    else
        -- Используем предварительно рассчитанные точки для графика
        local closestDist = math_huge
        local closestPoint = nil
        local closestSeries = nil
        
        for s, points in ipairs(self.cachedPlotPoints) do
            for i, point in ipairs(points) do
                local dist = (mouseX - point.x)^2 + (mouseY - point.y)^2
                
                if dist < closestDist then
                    closestDist = dist
                    closestPoint = {
                        index = i,
                        x = point.x,
                        y = point.y,
                        valueX = point.originalX,
                        valueY = point.originalY
                    }
                    closestSeries = s
                end
            end
        end
        
        if closestDist < 200 then
            self.hoverPoint = closestPoint
            self.hoverSeries = closestSeries
            self.showTooltip = true
        else
            self.hoverPoint = nil
            self.hoverSeries = nil
        end
    end
    
    self:InvalidateLayout()
end

function PANEL:PaintTooltip(w, h)
    if not self.enableTooltip or not self.showTooltip or not self.hoverPoint or not self.hoverSeries then return end
    
    local point = self.hoverPoint
    local series = self.series[self.hoverSeries]
    local text
    
    if self.displayMode == "pie" then
        text = string_format("%s\n%s (%.1f%%)", 
            series.name,
            string_format(self.yFormat, series.value),
            series.percentage * 100)
    else
        text = string_format("%s\nX: %s\nY: %s", 
            series.name,
            string_format(self.xFormat, point.valueX),
            string_format(self.yFormat, point.valueY))
    end
    
    surface.SetFont(self.font)
    local tw, th = surface.GetTextSize(text)
    tw = tw + self.tooltipPadding * 2
    th = th + self.tooltipPadding * 2
    
    local tx = point.x + 10
    local ty = point.y - th/2
    
    if tx + tw > w - self.margin then
        tx = point.x - tw - 10
    end
    if ty + th > h - self.margin then
        ty = h - self.margin - th
    end
    
    local old = DisableClipping( true )
    draw.RoundedBox(4, tx, ty, tw, th, self.tooltipColor)
    
    draw.DrawText(text, self.font, 
        tx + self.tooltipPadding, 
        ty + self.tooltipPadding, 
        self.tooltipTextColor, 
        TEXT_ALIGN_LEFT)
    DisableClipping( old )
end

function PANEL:BeforePaint(w,h)
    --For override
end

function PANEL:Paint(w, h)
    if #self.series == 0 then return end
    self:BeforePaint(w,h)

    if self.displayMode == "pie" then
        self:PaintPie(w, h)
    elseif self.displayMode == "histogram" then
        self:PaintHistogram(w, h)
    else
        self:PaintPlot(w, h)
    end
    
    if self.showLegend then
        self:PaintLegend(w, h)
    end
    
    if self.enableTooltip then
        self:PaintTooltip(w, h)
    end
end

function PANEL:LinearInterpolate(x1, y1, x2, y2, x)
    return y1 + (y2 - y1) * (x - x1) / (x2 - x1)
end

function PANEL:CubicInterpolate(x0, y0, x1, y1, x2, y2, x3, y3, x)
    local t = (x - x1) / (x2 - x1)
    local t2 = t * t
    local t3 = t2 * t
    
    local a = -0.5 * y0 + 1.5 * y1 - 1.5 * y2 + 0.5 * y3
    local b = y0 - 2.5 * y1 + 2 * y2 - 0.5 * y3
    local c = -0.5 * y0 + 0.5 * y2
    local d = y1
    
    return a * t3 + b * t2 + c * t + d
end

function PANEL:InterpolateSeriesPoints(seriesIndex, method, density)
    if not self.series[seriesIndex] then return end
    
    local series = self.series[seriesIndex]
    if #series.xPoints < 2 or #series.yPoints < 2 then return end
    
    local newX = {}
    local newY = {}
    local n = #series.xPoints
    
    for i = 1, n - 1 do
        local x1, y1 = series.xPoints[i], series.yPoints[i]
        local x2, y2 = series.xPoints[i + 1], series.yPoints[i + 1]
        
        table.insert(newX, x1)
        table.insert(newY, y1)
        
        for j = 1, density - 1 do
            local t = j / density
            local x = x1 + (x2 - x1) * t
            
            local y
            if method == "cubic" and i > 1 and i < n - 1 then
                y = self:CubicInterpolate(
                    series.xPoints[i-1], series.yPoints[i-1],
                    x1, y1,
                    x2, y2,
                    series.xPoints[i+2], series.yPoints[i+2],
                    x
                )
            else
                y = self:LinearInterpolate(x1, y1, x2, y2, x)
            end
            
            table.insert(newX, x)
            table.insert(newY, y)
        end
    end
    
    table.insert(newX, series.xPoints[n])
    table.insert(newY, series.yPoints[n])
    
    series.xPoints = newX
    series.yPoints = newY
    self:RecalculateValues()
end

function PANEL:InterpolatePoints(method, density)
    for i = 1, #self.series do
        self:InterpolateSeriesPoints(i, method, density)
    end
end

function PANEL:SetDisplayMode(mode)
    if self.displayMode ~= mode and displayModes[mode] then
        self.displayMode = mode
        self:RecalculateValues()
        self:InvalidateLayout()
    end
    return self
end

function PANEL:PerformLayout(w, h)
    if w <= 0 or h <= 0 then return end
    
    if self.displayMode == "pie" then
        self:RecalculateValues() -- Recalculate polygons when size changes
    else
        self:CalculateGridData()
        self:CalculateHistogramData()
        self:CalculatePlotPoints()
    end
    
    self:CalculateLegendData()
end

function PANEL:PaintPie(w, h)
    if table_IsEmpty(self.series) then return end
    
    local centerX = w * 0.5
    local centerY = h * 0.5
    local radius = math_min(w, h) * 0.5 - self.margin
    
    masks.Start()
    
        for i, series in ipairs(self.series) do
            if #series.polyPoints < 3 then continue end
            local pcolor = series.pieColor or series.color
            
            draw.NoTexture()
            surface.SetDrawColor(pcolor)
            surface.DrawPoly(series.polyPoints)

            if self.drawPoints and series.percentage > 0.05 then
                local text_offset = radius - (radius - (radius*self.innerRadius))*0.5
                local midAngle = math_rad((series.startAngle + series.endAngle) * 0.5 - 90)
                local textX = centerX + math_cos(midAngle) * text_offset
                local textY = centerY + math_sin(midAngle) * text_offset
                
                local percentText = string_format(self.yFormat, series.value)
                --shadow
                draw_SimpleText(
                    percentText, 
                    self.font, 
                    textX+1, 
                    textY+1, 
                    color_black, 
                    TEXT_ALIGN_CENTER, 
                    TEXT_ALIGN_CENTER
                )
                draw_SimpleText(
                    percentText, 
                    self.font, 
                    textX, 
                    textY, 
                    esclib.util:TextOnBG(pcolor, color_black, color_white), 
                    TEXT_ALIGN_CENTER, 
                    TEXT_ALIGN_CENTER
                )
            end
        end

    masks.Source()
        esclib.draw:Circle(w*0.5, h*0.5, radius-2, color_white)
    masks.And(masks.KIND_CUT)
        esclib.draw:Circle(w*0.5, h*0.5, radius*self.innerRadius, color_white)
    masks.End(masks.KIND_STAMP)

    -- esclib.draw:Circle(w*0.5, h*0.5, h*0.35, color_white, 10)
end

vgui.Register("esclib.plot", PANEL, "DPanel")


-- if IsValid(frame) then frame:Remove() end
-- frame = vgui.Create("DFrame")
-- frame:SetSize(400, 400)
-- frame:SetTitle("Pie Chart Example")
-- frame:Center()
-- frame:MakePopup()

-- local piePlot = vgui.Create("esclib.plot", frame)
-- piePlot:SetPos(20, 40)
-- piePlot:SetSize(360, 340)
-- piePlot:SetDisplayMode("pie")

-- piePlot:AddSeries("Segment 1", 155, nil, Color(50, 150, 250))
-- piePlot:AddSeries("Segment 2", 25, nil, Color(255, 100, 100))
-- piePlot:AddSeries("Segment 3", 10, nil, Color(50, 200, 100))
-- piePlot:AddSeries("Segment 4", 25, nil, Color(255, 200, 50))

-- piePlot:SetDrawPoints(true)
-- piePlot:SetShowLegend(true)
-- piePlot:SetLegendPosition("topright")




-- if IsValid(frame2) then frame2:Remove() end
-- frame2 = vgui.Create("DFrame")
-- frame2:SetSize(600, 400)
-- frame2:SetTitle("Normal Plot Example")
-- frame2:Center()
-- frame2:MakePopup()

-- local normPlot = vgui.Create("esclib.plot", frame2)
-- normPlot:SetPos(20, 40)
-- normPlot:SetSize(560, 340)
-- normPlot:SetDisplayMode("plot")

-- local x1, y1 = {}, {}
-- for i = 1, 10 do
--     x1[i] = i
--     y1[i] = i^2
-- end
-- local x2, y2 = {}, {}
-- for i = 1, 10 do
--     x2[i] = i
--     y2[i] = i^3
-- end

-- normPlot:AddSeries("Segment 1", x1, y1, Color(50, 150, 250))
-- normPlot:AddSeries("Segment 2", x2, y2, Color(255, 100, 100))

-- normPlot:SetDrawPoints(true)
-- normPlot:SetShowLegend(true)
-- normPlot:SetLegendPosition("topright")




-- if IsValid(frame3) then frame3:Remove() end
-- frame3 = vgui.Create("DFrame")
-- frame3:SetSize(600, 400)
-- frame3:SetTitle("Histogram Plot Example")
-- frame3:Center()
-- frame3:MakePopup()

-- local histPlot = vgui.Create("esclib.plot", frame3)
-- histPlot:SetPos(20, 40)
-- histPlot:SetSize(560, 340)
-- histPlot:SetDisplayMode("histogram")

-- local x1, y1 = {}, {}
-- for i = 1, 10 do
--     x1[i] = i
--     y1[i] = i^2
-- end
-- local x2, y2 = {}, {}
-- for i = 1, 10 do
--     x2[i] = i
--     y2[i] = i^3
-- end

-- histPlot:AddSeries("Segment 1", x1, y1, Color(50, 150, 250))
-- histPlot:AddSeries("Segment 2", x2, y2, Color(255, 100, 100))

-- histPlot:SetDrawPoints(true)
-- histPlot:SetShowLegend(true)
-- histPlot:SetLegendPosition("topright")

]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_scrollpanel.lua",[=[
local min = math.min
local max = math.max
local PANEL = {}

AccessorFunc( PANEL, "Padding", "Padding" )
AccessorFunc( PANEL, "ScrollSpeed", "ScrollSpeed", FORCE_NUMBER)
AccessorFunc( PANEL, "pnlCanvas", "Canvas" )

function PANEL:Init()
	self.pnlCanvas = vgui.Create( "Panel", self )
	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )
		self:PerformLayoutInternal()
		self:InvalidateParent()
	end

	self.VBar = vgui.Create( "esclib.scrollbar", self )
	self.VBar:Dock( RIGHT )

	self:SetPadding( 0 )
	self:SetMouseInputEnabled( true )
	self:SetScrollSpeed(12)

	self:SetPaintBackgroundEnabled( false )
	self:SetPaintBorderEnabled( false )
	self:SetPaintBackground( false )
end

function PANEL:ScrollToBottom()
	self:GetVBar():ScrollToBottom()
end

function PANEL:SetScrollSpeed(val)
	self.ScrollSpeed = val
	self:GetVBar():SetSpeed(val)
end

function PANEL:AddItem( pnl )
	pnl:SetParent( self:GetCanvas() )
end

function PANEL:OnChildAdded( child )
	self:AddItem( child )
end

function PANEL:SizeToContents()
	self:SetSize( self.pnlCanvas:GetSize() )
end

function PANEL:GetVBar()
	return self.VBar
end

function PANEL:SetScroll(scroll)
	self.VBar:SetScroll(scroll)
end

function PANEL:GetScroll()
	return self.VBar:GetScroll()
end

function PANEL:GetCanvas()
	return self.pnlCanvas
end

function PANEL:InnerWidth()
	return self:GetCanvas():GetWide()
end

function PANEL:Rebuild()
	self:GetCanvas():SizeToChildren( false, true )
	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then
		self:GetCanvas():SetPos( 0, ( self:GetTall() - self:GetCanvas():GetTall() ) * 0.5 )
	end
end

function PANEL:OnMouseWheeled( dlta )
	return self.VBar:OnMouseWheeled( dlta )
end

function PANEL:OnVScroll( iOffset )
	self.pnlCanvas:SetPos( 0, iOffset )
end

function PANEL:ScrollToChild( panel, animate )
	self:InvalidateLayout( true )
	local x, y = self.pnlCanvas:GetChildPosition( panel )
	local w, h = panel:GetSize()
	y = max(y - h, 0)
	if animate then
		self.VBar:AnimateTo( min(y, self.VBar.CanvasSize), 0.2, 0, 0.1 )
	else 
		self.VBar:SetScroll( min(y, self.VBar.CanvasSize) )
	end
end

function PANEL:PerformLayoutInternal()
	local Tall = self.pnlCanvas:GetTall()
	local Wide = self:GetWide()
	local padding = self.VBar:IsVisible() and self.Padding or 0
	local YPos = 0

	self:Rebuild()

	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()

	if ( self.VBar.Enabled ) then Wide = Wide - self.VBar:GetWide() end

	self.pnlCanvas:SetPos( 0, YPos )
	self.pnlCanvas:SetWide( Wide-padding )

	self:Rebuild()

	if ( Tall ~= self.pnlCanvas:GetTall() ) then
		self.VBar:SetScroll( self.VBar:GetScroll() )
	end

end

function PANEL:PerformLayout()
	self:PerformLayoutInternal()
end

function PANEL:Clear()
	return self.pnlCanvas:Clear()
end

derma.DefineControl( "esclib.scrollpanel", "", PANEL, "DPanel" )]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_slider.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "iDecimals", "Decimals", FORCE_NUMBER)
AccessorFunc(PANEL, "iScrollStep", "ScrollStep", FORCE_NUMBER)

function PANEL:Init()
	self:SetMouseInputEnabled(true)
	self:SetCursor("hand")

	local clr = esclib.addon:GetColors()
	self.clr = clr
	self.min = 0
	self.max = 1
	self.iDecimals = 2
	self.iScrollStep = 1
	self.fraction = 0

	self.Font = esclib:AdaptiveFont("esclib", 10, 500)

	local knob = self.Knob
	knob:SetHeight(self:GetTall())
	function knob:Paint(w,h) end

	self.OnCursorMoved = function( panel, x, y )
		if ( not self.Dragging and not self.Knob.Depressed ) then return end

		local oldx, oldy = x,y

		local w, h = self:GetSize()
		local iw, ih = self.Knob:GetSize()

		if ( self.m_bTrappedInside ) then

			w = w - iw
			h = h - ih

			x = x - iw * 0.5
			y = y - ih * 0.5

		end

		x = math.Clamp( x, 0, w ) / w
		y = math.Clamp( y, 0, h ) / h

		if ( self.m_iLockX ) then x = self.m_iLockX end
		if ( self.m_iLockY ) then y = self.m_iLockY end

		x, y = self:TranslateValues( x, y )

		self:SetSlideX( x )
		self:SetSlideY( y )

		if (oldx ~= x) or (oldy ~= y) then
			panel:OnValueChanged(panel:GetValue())
		end
	end
end

--Value manipulation
function PANEL:SetMin(num)
	self.min = math.Clamp(num or 0, -math.huge, self.max)
end

function PANEL:GetMin()
	return self.min
end

function PANEL:SetMax(num)
	self.max = math.Clamp(num or 0, self.min, math.huge)
end

function PANEL:GetMax()
	return self.max
end

function PANEL:SetValue(num)
	self:SetSlideX( math.Clamp( (num - self.min) / (self.max - self.min), 0, 1) )
end

function PANEL:GetValue()
	local val = self:GetSlideX() * (self.max - self.min) + self.min
	return val - val%(1 / math.pow(10, self.iDecimals))
end

function PANEL:OnValueChanged(x)
	-- rewrite me pls
end



function PANEL:Paint(w,h)
	local hovered = self:IsHovered() or self.Knob:IsHovered()
	local editing = self:IsEditing()


	local offy = h*0.2
	draw.RoundedBox(4,0,0,w,h,self.clr.button.hover)

	if hovered then
		local mx, my = input.GetCursorPos()
		mx, my = self:ScreenToLocal(mx,my)

		draw.RoundedBox(0,0,offy,mx,h-offy*2, self.clr.button.main)
	end

	self.fraction = Lerp(0.2, self.fraction, self:GetSlideX())
	draw.RoundedBox(8,0,offy,w*self.fraction,h-offy*2, (hovered or editingww) and self.clr.button.accent_hover or self.clr.button.accent)

	local val = self:GetValue() or 0
	local textw,texth = esclib.util:TextSize(val, self.Font)

	if editing then
		local x = w*self.fraction
		if ((x + textw + 10) > w) then
			draw.RoundedBox(0,x-15-textw,0, textw+10, h, self.clr.frame.bg)
			esclib.draw:ShadowText(val, self.Font, x-10, h*0.5, self.clr.button.text,  TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER,1)
		else
			draw.RoundedBox(0,x+5,0, textw+10, h, self.clr.frame.bg)
			esclib.draw:ShadowText(val, self.Font, x+10, h*0.5, self.clr.button.text,  TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,1)
		end
	end
end

function PANEL:OnMouseWheeled( delta )
	self:SetSlideX(math.Clamp(self:GetSlideX()+(delta*self.iScrollStep / (self.max-self.min)),0,1))
	self:OnValueChanged(self:GetValue())
end

function PANEL:OnSizeChanged(w,h)
	self.Knob:SetHeight(h)
end

derma.DefineControl("esclib.slider", "just a slider", PANEL, "DSlider")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_switch_menu.lua",[=[
local accessor_fn = esclib.accessor
local PANEL={}

local allowed = {
    ["remove"]=true,
    ["hide"]=true
}

-- AccessorFunc(PANEL, "current_panel", "CurrentPanel")
accessor_fn(PANEL, "switch_method", "SwitchMethod", "remove", function(val)
    val = val or ""
    assert(allowed[val], "Wrong switch method provided: '"..val.."' Allowed: 'remove' or 'hide")
    return val
end)

function PANEL:Init()
    self.current_panel = ""
    self.generated_panels = {}
    self.generators = {}
end

function PANEL:AddPage(name, func)
    self.generators[name] = func
    
    -- Queue first switch to happen after layout is complete
    if self.current_panel == "" and not self.pending_switch then
        self.pending_switch = name
    end
end

function PANEL:PerformLayout(w, h)
    -- Switch to first page after layout is applied (sizes are now valid)
    if self.pending_switch and w > 0 and h > 0 then
        local name = self.pending_switch
        self.pending_switch = nil
        timer.Simple(0, function()
            if IsValid(self) and self.current_panel == "" then
                self:Switch(name)
            end
        end)
    end
end

function PANEL:RemovePage(name)
    self.generators[name] = nil
end

function PANEL:HasPage(name)
    return self.generators[name] ~= nil
end

function PANEL:GetActivePage()
    return self.current_panel
end

function PANEL:SetCurrentPanel(name)
    self.current_panel = name
    self:OnChange(name)
end

function PANEL:GetCurrentPanel()
    return self.current_panel
end


function PANEL:OnChange(name)
    -- For override
end

function PANEL:CheckValid()
    local valid = {}
    for _,v in ipairs(self.generated_panels) do
        if IsValid(v) then
            table.insert(valid, v)
        end
    end
    self.generated_panels = valid
end

function PANEL:Switch(name, ...)
    local method = self.switch_method
    name = name or ""

    local need_to_gen = true
    if method == "remove" then
        self:Clear()
        self:CheckValid()
    elseif method == "hide" then
        for _,v in ipairs(self.generated_panels) do
            if v.name ~= name then
                v:Hide()
            else
                v:Show()
                self:SetCurrentPanel(v.name)
                need_to_gen = false
            end
        end
    end

    if not self.generators[name] then return end

    if need_to_gen then
        local generated_bg = self:Add("EditablePanel")
        generated_bg:Dock(FILL)
        generated_bg:InvalidateParent(true)
        generated_bg.name = name
        generated_bg.Paint = nil
        accessor_fn(generated_bg, "name", "Name", name, "string")
        table.insert(self.generated_panels, generated_bg)

        self.generators[name](generated_bg, generated_bg:GetWide(), generated_bg:GetTall(), unpack({...} or {}))
        self:SetCurrentPanel(name)
    end
end

function PANEL:Paint()
    --for override
end

vgui.Register( "esclib.switchmenu", PANEL );]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_textentry.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "placeholder_text", "PlaceholderText")
AccessorFunc(PANEL, "background_color", "BackgroundColor")
AccessorFunc(PANEL, "background_color2", "BackgroundColor2")
AccessorFunc(PANEL, "text_color", "TextColor")
AccessorFunc(PANEL, "text_color_gray", "TextColorGray")
AccessorFunc(PANEL, "text_color_selected", "TextColorSelected")

function PANEL:Init()
    self.clr = esclib.addon:GetColors()
    local clr = self.clr

    --Text Entry
    self.textentry = self:Add("DTextEntry")
    self.textentry:Dock(FILL)
    self.textentry:SetFont(esclib:AdaptiveFont("esclib", 20, 500))

    --Vars
    self:SetCursor("beam")
    self:SetText("")
    self.border = 0
    self:SetBorder(self.border)

    --Colors
    self:SetBackgroundColor(clr.button.main)
    self:SetBackgroundColor2(clr.button.hover)
    self:SetTextColor(clr.button.text)
    self:SetTextColorGray(clr.button.text_gray)
    self:SetTextColorSelected(clr.button.hover)

    function self.textentry.Paint(pnl, w,h)
        local text = pnl:GetText()
        if self.placeholder_text and text=="" then
            draw.SimpleText(self.placeholder_text, pnl:GetFont(), 2,h*0.5-1, self.text_color_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        pnl:DrawTextEntryText(self.text_color, self.text_color_selected, self.text_color)
    end

    local orig_setenabled = self.textentry.SetEnabled
    function self.textentry.SetEnabled(pnl, val)
        if val then
            pnl:SetCursor("beam")
            self:SetCursor("beam")
        else
            pnl:SetCursor("no")
            self:SetCursor("no")
        end
        orig_setenabled(pnl,val)
    end
end

function PANEL:SetInputPanel(pnl)
    if not IsValid(pnl) then return end
    function self.textentry:OnMousePressed()
        if not IsValid(pnl) then return end
        pnl:SetKeyboardInputEnabled(true)
    end
    function self.textentry:OnLoseFocus()
        -- if not IsValid(self.textentry) or vgui.GetKeyboardFocus() == self.textentry then return end
        -- esclib.print("lose focus")
        if not IsValid(pnl) then return end
        pnl:SetKeyboardInputEnabled(false)
    end
end

function PANEL:OnMousePressed(mousecode)
    local te = self.textentry
    if not IsValid(te) then return end
    te:OnMousePressed(mousecode)
    te:RequestFocus()
    te:SetCaretPos(#(te:GetValue() or ""))
end

function PANEL:SetFont(font)
    self.textentry:SetFont(font)
end

function PANEL:GetFont()
    return self.textentry:GetFont()
end

function PANEL:GetText()
    return self.textentry:GetValue()
end

function PANEL:SetText(text)
    self.textentry:SetValue(text)
end

function PANEL:SetBorder(val)
    self.border = val
    self.textentry:DockMargin(val,0,val,0)
end

function PANEL:GetBorder()
    return self.border
end

function PANEL:GetTextEntry()
    return self.textentry
end

function PANEL:Paint(w,h)
    draw.RoundedBox(8, 0, 0, w, h, self.background_color2)
    draw.RoundedBox(6, 2, 2, w-4, h-4, self.background_color)
end

vgui.Register("esclib.textentry", PANEL, "EditablePanel")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esclib_addon_settings_panel.lua",[=[
local masks = esclib.masks
-- Simplified addon settings panel with modular approach
local PANEL = {}

-- Constants
local REALM_CLIENT = "realm_Client"
local REALM_SERVER = "realm_Server"

function PANEL:Init()
	local scrw, scrh = (esclib and esclib.scrw) or ScrW(), (esclib and esclib.scrh) or ScrH()
	self:SetSize(scrw * 0.7, scrh * 0.8)

	self.margin10 = esclib:AdaptiveSize(10)

	self.font_small = esclib:AdaptiveFont("esclib", 18, 500)
	self.font_smedium = esclib:AdaptiveFont("esclib", 20, 500)
	self.font_medium = esclib:AdaptiveFont("esclib", 22, 500)

	-- State management
	self.current_tab = ""
	self.current_realm = ""  -- Will be set when first tab is activated
	self.current_active_tab_id = ""  -- Store currently active tab ID for refresh
	self.settings_changed = false
	self.changed_vars = {}
	self.tab_buttons = {}  -- Store all tab buttons with realm prefixes

	-- Animation
	self:SetAlpha(0)
	self:AlphaTo(255, esclib.addon:GetVar("animtime") or 0.05)
end

function PANEL:SetCloseHandler(fn)
	self.onCloseAny = fn
end

function PANEL:OnClose()
	if self.onCloseAny then
		self.onCloseAny(self)
	end
end

function PANEL:Setup(addon, addon_list, settings_tab)
	self.addon = addon
	self.addon_list = addon_list or {}
	self.bg_root = settings_tab

	self:InitializeUI()
end

-- Initialize the complete UI structure
function PANEL:InitializeUI()
	if not self.addon then return end

	local content = self:GetContent()
	if IsValid(content) then
		content:Clear()
	end

	self:CreateMainContent()
end


function PANEL:GetContent()
	if IsValid(self.content) then return self.content end
	local clr = esclib.addon:GetColors()
	local draw_blur = esclib.addon:GetVar("drawblur")

	self.content = vgui.Create("Panel", self)
	self.content:Dock(FILL)
	self.content:DockMargin(0, 0, 0, 0)
	self.content:InvalidateParent(true)
	function self.content:Paint(w,h)
		masks.Start()
			masks.DrawBlur(self)
			draw.RoundedBox(0, 0, 0, w, h, clr.background.col)
		masks.Source()
			draw.RoundedBox(16, 0, 0, w, h, esclib.white)
		masks.End()
	end

	return self.content
end


-- Refresh panel maintaining current state
function PANEL:RefreshPanel()
	-- Use stored active tab ID
	local current_active_tab = self.current_active_tab_id
	
	timer.Simple(0, function()
		if IsValid(self) then
			self:InitializeUI()
			
			-- Restore active tab after refresh
			timer.Simple(0.1, function()
				if IsValid(self) and current_active_tab ~= "" and self.tab_buttons[current_active_tab] then
					if IsValid(self.content_area) then
						self.content_area:Switch(current_active_tab)
						self:UpdateTabButtonStates(current_active_tab)
						self:ExtractAndSetCurrentState(current_active_tab)
						self.current_active_tab_id = current_active_tab
					end
				end
			end)
		end
	end)
end

-- Create breadcrumbs navigation
function PANEL:CreateBreadcrumbs(content, colors)
	local breadcrumb_height = esclib:AdaptiveSize(35)
	
	self.breadcrumbs = content:Add("Panel")
	self.breadcrumbs:SetTall(breadcrumb_height)
	self.breadcrumbs:Dock(TOP)
	local margin_main = esclib:AdaptiveSizeRound(10)
	local margin_bottom = esclib:AdaptiveSizeRound(5)
	self.breadcrumbs:DockMargin(margin_main, margin_main, margin_main, margin_bottom)
	
	-- Create close button
	self:CreateCloseButton(self.breadcrumbs, colors)
	
	local font_breadcrumb = esclib:AdaptiveFont("esclib", 20, 400)
	local active_text_color = colors.frame.text
	local text_color = colors.frame.text_gray
	local separator_color = colors.frame.text_gray

	local separator_spacing = esclib:AdaptiveSizeRound(15)
	local text_spacing = esclib:AdaptiveSizeRound(10)
	local unsaved_spacing = esclib:AdaptiveSizeRound(15)
	
	self.breadcrumbs.Paint = function(pnl, w, h)
		local addon_name = self.addon.info.name or "Addon"
		local current_tab = self.current_tab or ""
		local current_realm = self.current_realm or ""
		
		local x = unsaved_spacing
		local y = h * 0.5
		
		-- Set font for text size calculations
		surface.SetFont(font_breadcrumb)
		
		-- Show unsaved indicator before addon name
		if self.settings_changed then
			local unsaved_text = esclib.addon:Translate("phrase_Unsaved", self.addon:GetLanguage())
			local unsaved_width, unsaved_height = surface.GetTextSize(unsaved_text .. "!")

			esclib.draw:FullRoundedBox(x-unsaved_spacing, y-unsaved_height*0.5-3, unsaved_width+unsaved_spacing*2, unsaved_height+6, colors.button.discard)
			draw.SimpleText(unsaved_text .. "!", font_breadcrumb, x, y, colors.button.text_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + unsaved_width + unsaved_spacing*2
		end
		
		-- Draw addon name
		draw.SimpleText(addon_name, font_breadcrumb, x, y, text_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local addon_width = surface.GetTextSize(addon_name)
		x = x + addon_width + text_spacing
		
		-- Only show realm and tab if we have an active tab and realm
		if current_tab ~= "" and current_realm ~= "" then
			local realm_name = esclib.addon:Translate(current_realm, self.addon:GetLanguage())
			
			-- Draw separator
			draw.SimpleText("/", font_breadcrumb, x, y, separator_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + separator_spacing
			
			-- Draw realm name
			draw.SimpleText(realm_name, font_breadcrumb, x, y, text_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local realm_width = surface.GetTextSize(realm_name)
			x = x + realm_width + text_spacing
			
			-- Draw separator and current tab
			draw.SimpleText("/", font_breadcrumb, x, y, separator_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + separator_spacing
			draw.SimpleText(current_tab, font_breadcrumb, x, y, active_text_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

-- Create close button
function PANEL:CreateCloseButton(parent, colors)
	local button_size = parent:GetTall() - 4
	
	local close_btn = parent:Add("DButton")
	close_btn:SetSize(button_size, button_size)
	close_btn:SetPos(parent:GetWide() - button_size - 5, 2)
	close_btn:SetText("")
	
	-- Position button on parent resize
	parent.PerformLayout = function(pnl)
		if IsValid(close_btn) then
			close_btn:SetPos(pnl:GetWide() - button_size - 5, 2)
		end
	end
	
	local close_icon = esclib:GetMaterial("cross.png")
	close_btn.Paint = function(btn, w, h)
		local hovered = btn:IsHovered()
		local color = hovered and colors.button.discard_hover or colors.frame.text_gray

		esclib.draw:MaterialCentered(w*0.5, h*0.5, h*0.25, color, close_icon)
	end
	
	close_btn.DoClick = function()
		self:OnClose()
		if IsValid(self.bg_root) then
			self.bg_root:Remove()
		else
			self:Remove()
		end
	end
end

-- Create main content area
function PANEL:CreateMainContent()
	local content = self:GetContent()
	if not IsValid(content) then return end

	local colors = esclib.addon:GetCurrentSkin().colors

	-- Create navigation container
	local nav_container = content:Add("Panel")
	nav_container:SetWide(content:GetWide() * 0.2)
	nav_container:Dock(LEFT)
	local margin = esclib:AdaptiveSizeRound(10)
	nav_container:DockMargin(margin, margin, 0, margin)
	function nav_container:Paint(w,h)
		draw.RoundedBox(16, 0, 0, w, h, colors.frame.bg)
	end

	-- Create addon switch button
	self:CreateAddonSwitch(nav_container, colors)

	-- Create tab navigation scroll panel
	self.tab_scroll = nav_container:Add("esclib.scrollpanel")
	self.tab_scroll:Dock(FILL)
	local margin = esclib:AdaptiveSizeRound(10)
	self.tab_scroll:DockMargin(margin, margin, margin, margin)

	--Add esclib description
	local esc_desc_pnl = nav_container:Add("Panel")
	local font_small = self.font_small
	local font_medium = self.font_medium
	local gradient_text = esclib.draw:GradientText(
		esclib.addon:GetName(), 
		font_medium, 
		Color(111,255,27), 
		Color(0,255,128)
	)
	local version = string.format("%s v%s", esclib.addon:GetBranch() or "", esclib.addon:GetVersion() or "")
	esc_desc_pnl:SetTall(
		draw.GetFontHeight(font_small)+gradient_text["info"]["text_h"] + 6
	)
	esc_desc_pnl:Dock(BOTTOM)
	esc_desc_pnl:DockMargin(0,0,0,esclib:AdaptiveSizeRound(8))
	function esc_desc_pnl:Paint(w,h)
		gradient_text:Draw(w*0.5, h*0.52, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, true)
		draw.SimpleText(version, font_small, w*0.5, h*0.48, colors.frame.text_gray, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	-- Create main content area with breadcrumbs
	local content_wrapper = content:Add("Panel")
	content_wrapper:Dock(FILL)
	
	-- Create breadcrumbs inside content wrapper
	self:CreateBreadcrumbs(content_wrapper, colors)
	
	-- Create main content area
	self.content_area = content_wrapper:Add("esclib.switchmenu")
	self.content_area:Dock(FILL)
	self.content_area:SetSwitchMethod("remove")
	
	-- Override OnChange to update panel state when SwitchMenu automatically switches to first tab
	self.content_area.OnChange = function(switch_menu, tab_name)
		if tab_name and tab_name ~= "" then
			self:UpdateTabButtonStates(tab_name)
			self:ExtractAndSetCurrentState(tab_name)
			self.current_active_tab_id = tab_name
		end
	end

	-- Build unified content structure
	self:BuildUnifiedContent()
end


-- Create addon switch button for switching between addons
function PANEL:CreateAddonSwitch(parent, colors)
	if not self.addon_list or #self.addon_list <= 1 then return end
	local margin = self.margin10
	local padding = esclib:AdaptiveSize(5)

	self.addon_switch = parent:Add("DButton")
	self.addon_switch:SetTall(esclib:AdaptiveSize(60))
	self.addon_switch:Dock(TOP)
	self.addon_switch:DockMargin(margin, margin, margin, 0)
	self.addon_switch:SetText("")

	-- Get current addon info
	local current_addon = self.addon
	local addon_name = current_addon.info.name or "Addon"
	local addon_version = current_addon.info.version or "0.0.0"
	local font_addon = self.font_medium
	local font_version = self.font_small
	local font_hint = self.font_medium
	local text_margin = esclib:AdaptiveSizeRound(15)

	-- Create icon panel
	local icon_panel = self.addon_switch:Add("Panel")
	icon_panel:SetSize(self.addon_switch:GetTall()-padding*2, self.addon_switch:GetTall()-padding*2)
	icon_panel:SetPos(padding, self.addon_switch:GetTall() * 0.5 - icon_panel:GetTall() * 0.5)
	icon_panel:SetMouseInputEnabled(false)
	
	local addon_icon = current_addon.info.thumbnail or esclib:GetMaterial("cog.png")
	local has_icon = type(current_addon.info.thumbnail or "") == "IMaterial"
	
	icon_panel.Paint = function(pnl, w, h)
		local hovered = self.addon_switch:IsHovered()
		local icon_color = hovered and colors.button.text_hover or colors.default.white
		
		if has_icon then
			masks.Start()
				esclib.draw:Material(0, 0, w, h, icon_color, addon_icon)
			masks.Source()
				draw.RoundedBox(8, 0, 0, w, h, esclib.white)
			masks.End()
		end
	end

	local arrow_icon = esclib:GetMaterial("arrow_right.png")
	function self.addon_switch:Paint(w, h)
		local hovered = self:IsHovered()
		
		-- Background
		local border_size = 2
		draw.RoundedBox(16, 0, 0, w, h, colors.button.hover)
		draw.RoundedBox(14, border_size, border_size, w-border_size*2, h-border_size*2, hovered and colors.button.hover or colors.button.main)
		
		-- Addon name
		local text_x = icon_panel:GetX() + icon_panel:GetWide() + text_margin
		local text_color = hovered and colors.button.accent_hover or colors.button.accent
		draw.SimpleText(addon_name, font_addon, text_x, h * 0.52, text_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(addon_version, font_version, text_x, h * 0.5, colors.button.text_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		
		-- Switch arrow
		local arrow_size = h * 0.2
		local arrow_x = w - arrow_size*2
		esclib.draw:MaterialCenteredRotated(arrow_x, h * 0.5, arrow_size, -90, text_color, arrow_icon)
	end

	-- Click handler to show addon selection menu
	self.addon_switch.DoClick = function()
		self:ShowAddonSwitchMenu()
	end
end

-- Show addon selection menu
function PANEL:ShowAddonSwitchMenu()
	if not self.addon_list or #self.addon_list <= 1 then return end

	local colors = esclib.addon:GetCurrentSkin().colors
	local font_menu = esclib:AdaptiveFont("esclib", 18, 400)
	local menu_width = self.addon_switch:GetWide() -- Match button width
	local btn_height = self.addon_switch:GetTall()
	local item_height = esclib:AdaptiveSize(45)
	local max_height = esclib:AdaptiveSize(300) -- Maximum menu height
	local margin = self.margin10
	
	-- Count available addons (excluding current)
	local available_addons = {}
	for _, addon_data in ipairs(self.addon_list) do
		if addon_data.info.uid ~= self.addon.info.uid then
			table.insert(available_addons, addon_data)
		end
	end
	
	if #available_addons == 0 then return end
	
	-- Calculate menu height
	local total_content_height = #available_addons * item_height + margin * 2
	local menu_height = math.min(total_content_height, max_height)
	
	-- Create dropdown menu with background clicker
	local bg_clicker = esclib:GenerateBGClicker()
	bg_clicker.Paint = nil
	local menu = bg_clicker:Add("Panel")
	menu:SetSize(menu_width, menu_height)
	
	-- Position menu above the switch button
	local switch_x, switch_y = self.addon_switch:LocalToScreen(0, 0)
	local screen_x, screen_y = self.bg_root:ScreenToLocal(switch_x, switch_y)
	local menu_offset = esclib:AdaptiveSize(5)
	menu:SetPos(screen_x, screen_y + btn_height + menu_offset)
	
	-- Menu background
	local border_radius = 8
	menu.Paint = function(pnl, w, h)
		draw.RoundedBox(border_radius, 0, 0, w, h, colors.frame.accent)
		draw.RoundedBox(border_radius, 2, 2, w - 4, h - 4, colors.frame.bg)
	end

	-- Create scroll panel
	local scroll = menu:Add("esclib.scrollpanel")
	scroll:SetPos(margin, margin)
	scroll:SetSize(menu_width - margin * 2, menu_height - margin * 2)
	
	-- Add addon items to scroll panel
	local y_pos = 0
	for _, addon_data in ipairs(available_addons) do
		local item = scroll:Add("DButton")
		item:SetPos(0, y_pos)
		item:SetSize(scroll:GetWide(), item_height)
		item:SetText("")
		
		-- Create icon panel for each item
		local icon_panel = item:Add("Panel")
		local icon_size = item_height - self.margin10
		local icon_margin = esclib:AdaptiveSize(8)
		icon_panel:SetSize(icon_size, icon_size)
		icon_panel:SetPos(icon_margin, (item_height - icon_size) * 0.5)
		icon_panel:SetMouseInputEnabled(false)
		
		local has_icon = type(addon_data.info.thumbnail or "") == "IMaterial"
		local item_icon = addon_data.info.thumbnail or esclib:GetMaterial("cog.png")
		
		icon_panel.Paint = function(pnl, w, h)
			local hovered = item:IsHovered()
			local icon_color = hovered and colors.button.text_hover or colors.default.white
			
			if has_icon then
				masks.Start()
					esclib.draw:Material(0, 0, w, h, icon_color, item_icon)
				masks.Source()
					draw.RoundedBox(8, 0, 0, w, h, esclib.white)
				masks.End()
			end
		end
		
		item.Paint = function(btn, w, h)
			local hovered = btn:IsHovered()
			
			if hovered then
				draw.RoundedBox(8, 0, 0, w, h, colors.button.hover)
			end
			
			-- Name
			local text_x = icon_panel:GetX() + icon_panel:GetWide() + esclib:AdaptiveSize(8)
			local text_color = hovered and colors.button.text_hover or colors.button.text
			draw.SimpleText(addon_data.info.name, font_menu, text_x, h * 0.5, text_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		
		item.DoClick = function()
			bg_clicker:Remove()
			esclib:opensettings(addon_data.info.uid, true)
		end
		
		y_pos = y_pos + item_height
	end
end


-- Build unified content with both Client and Server tabs
function PANEL:BuildUnifiedContent()
	if not IsValid(self.content_area) or not IsValid(self.tab_scroll) then return end

	-- Clear existing tabs
	self.tab_scroll:Clear()
	self.tab_buttons = {}

	-- Build Client realm tabs
	self:BuildRealmTabs(REALM_CLIENT)

	-- Build Server realm tabs
	self.addon:RequestServerSettings(function()
		if not IsValid(self) then return end
		
		self:BuildRealmTabs(REALM_SERVER)
	end)
end


-- Get settings data for specific realm
function PANEL:GetRealmSettings(realm)
	local addon = self.addon
	if not addon then return nil end
	
	local data = {
		settings = table.Copy(addon.data.settings) or {},
		vars = table.Copy(addon.data.vars) or {},
		language = addon:GetLanguage(),
		active_skin = addon.info.active_skin,
		changed_vars = {}
	}
	
	if realm == REALM_SERVER then
		if table.IsEmpty(addon.data.server_vars or {}) then 
			return nil
		end
		data.settings = table.Copy(addon.data.server_settings) or {}
		data.vars = table.Copy(addon.data.server_vars) or {}
		
		-- Sync values
		for tab_name, tab in pairs(data.settings) do
			local vars = tab.vars or {}
			for var_name, var in pairs(vars) do
				var.value = data.vars[var_name]
			end
		end
	end

	return data
end

-- Check if realm has any tabs to show (settings, custom, or default)
function PANEL:RealmHasTabs(realm)
	-- Check custom tabs
	for _, tab in pairs(self.addon:GetAllCustomTabs()) do
		if istable(tab) and tab.realm == realm then
			return true
		end
	end
	
	-- Check default tabs
	for _, tab in pairs(esclib:GetAllDefaultTabs()) do
		if tab.realm == realm then
			return true
		end
	end
	
	return false
end

-- Build all tabs for a specific realm
function PANEL:BuildRealmTabs(realm)
	local settings_data = self:GetRealmSettings(realm)
	
	-- If no settings but realm has tabs (custom/default), create empty settings_data
	if not settings_data then
		if not self:RealmHasTabs(realm) then return end
		settings_data = {
			settings = {},
			vars = {},
			language = self.addon:GetLanguage(),
			active_skin = self.addon.info.active_skin,
			changed_vars = {}
		}
	end

	local colors = esclib.addon:GetCurrentSkin().colors
	local realm_display_name = esclib.addon:Translate(realm, self.addon:GetLanguage())
	local realm_icon = realm == REALM_CLIENT and "client.png" or "server.png"
	local realm_icon_material = esclib:GetMaterial(realm_icon)
	local realm_color = realm == REALM_CLIENT and Color(255, 240, 220) or Color(216, 230, 255)
	local font = self.font_small
	local margin_side = esclib:AdaptiveSizeRound(5)
	local margin_top = esclib:AdaptiveSizeRound(10)

	-- Create realm header
	local header = self.tab_scroll:Add("Panel")
	header:SetTall(draw.GetFontHeight(font)+margin_top)
	header:Dock(TOP)
	header:DockMargin(margin_side, margin_top, margin_side, 0)

	local icon_pnl = header:Add("Panel")
	icon_pnl:Dock(LEFT)
	icon_pnl:SetWide(header:GetTall()+margin_side)
	icon_pnl.Paint = function(pnl, w, h)
		esclib.draw:MaterialCentered(w * 0.5, h * 0.5, h * 0.25, realm_color, realm_icon_material)
	end
	
	header.Paint = function(pnl, w, h)
		draw.SimpleText(realm_display_name, font, icon_pnl:GetWide(), h * 0.5, realm_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		--Line
		-- draw.RoundedBox(0, margin_top, h - 2, w - margin_top*2, 2, colors.button.hover)
	end

	-- Get sorted list of tabs for this realm
	local tabs = self:GetTabsList(realm, settings_data)
	
	-- Create tab buttons and content for each tab
	for _, tab_data in ipairs(tabs) do
		if tab_data.stype == "settings" then
			self:CreateSettingsTab(tab_data, settings_data, realm)
		elseif tab_data.stype == "custom" then
			self:CreateCustomTab(tab_data, settings_data, realm)
		elseif tab_data.stype == "default" then
			self:CreateDefaultTab(tab_data, settings_data, realm)
		end
	end
end

-- Get sorted list of tabs for realm
function PANEL:GetTabsList(realm, settings_data)
	local tabs = {}
	
	-- Add settings tabs
	for key, tab in pairs(settings_data.settings) do
		local sort_order = tab.sortOrder or 99
		table.insert(tabs, {stype = "settings", key = key, sortOrder = sort_order})
	end
	
	-- Add custom tabs
	for key, tab in pairs(self.addon:GetAllCustomTabs()) do
		if istable(tab) and tab.realm == realm then
			local sort_order = tab.sortOrder or 99
			table.insert(tabs, {stype = "custom", key = key, sortOrder = sort_order})
		end
	end

	-- Add default tabs
	for key, tab in pairs(esclib:GetAllDefaultTabs()) do
		if tab.realm == realm then
			local sort_order = tab.sortOrder or 99
			table.insert(tabs, {stype = "default", key = key, sortOrder = sort_order})
		end
	end
	
	-- Sort by order
	table.sort(tabs, function(a, b)
		return (a.sortOrder or 99) < (b.sortOrder or 99)
	end)
	
	return tabs
end

-- Create settings tab
function PANEL:CreateSettingsTab(tab_data, settings_data, realm)
	local tab_key = tab_data.key
	local tab_config = settings_data.settings[tab_key]
	if not istable(tab_config) then return end
	
	-- Check custom visibility
	if tab_config.customCheck and isfunction(tab_config.customCheck) then
		if not tab_config.customCheck(tab_config, self.addon) then return end
	end
	
	local tab_name = tab_config.name or 
		(tab_config.name_tr and self.addon:Translate(tab_config.name_tr, self.addon:GetLanguage())) or 
		tab_key
	
	-- Create unique tab identifier with realm prefix
	local unique_tab_id = realm .. "_" .. tab_key
	local display_name = tab_name

	-- Create navigation button
	local nav_btn = self:CreateTabButton(display_name, unique_tab_id)
	
	-- Add page content to main content area
	self.content_area:AddPage(unique_tab_id, function(content)
		return self:CreateSettingsTabContent(content, tab_config, settings_data, realm)
	end)
	
	-- Set up button click handler
	nav_btn.DoClick = function()
		self.content_area:Switch(unique_tab_id)
		self:UpdateTabButtonStates(unique_tab_id)
		self:ExtractAndSetCurrentState(unique_tab_id)
		self.current_active_tab_id = unique_tab_id
	end
end

-- Create settings tab content with action bar
function PANEL:CreateSettingsTabContent(content, tab_config, settings_data, realm)
	-- Create action bar at bottom
	local action_bar = self:CreateActionBar(content, realm, settings_data)
	
	-- Create scroll panel for settings
	local scroll = content:Add("esclib.scrollpanel")
	scroll:SetSize(content:GetWide(), content:GetTall() - action_bar:GetTall())
	scroll:Dock(FILL)

	local list = scroll:Add("esclib.iconlayout")
	list:SetBorder(esclib:AdaptiveSize(15))
	local content_offset = esclib:AdaptiveSizeRound(6)
	list:SetSize(content:GetWide(), content:GetTall() - content_offset)
	local list_spacing = esclib:AdaptiveSizeRound(5)
	list:SetSpaceX(list_spacing)
	list:SetSpaceY(list_spacing)
	
	local button_wide = list:GetColumnSizeFor(2)
	local button_tall = esclib:AdaptiveSize(60)
	
	-- Sort variables by order
	local vars = tab_config.vars or {}
	local sorted_vars = table.GetKeys(vars)
	table.sort(sorted_vars, function(a, b)
		return (vars[a].sortOrder or math.huge) < (vars[b].sortOrder or math.huge)
	end)
	
	-- Create variable controls
	for _, var_id in ipairs(sorted_vars) do
		local var_config = vars[var_id]
		if self:ShouldShowVariable(var_config) then
			self:CreateVariableControl(list, var_id, var_config, settings_data, button_wide, button_tall)
		end
	end
	
	return content
end

-- Create custom tab content
function PANEL:CreateCustomTabContent(content, custom_tab, settings_data, realm)
	-- Custom tabs don't need action bar
	local wrapper = self:CreateTabWrapper(content, function(changed)
		self.settings_changed = changed
	end)
	
	-- Call custom tab function
	custom_tab.func(self.addon, self.bg_root, wrapper, function(changed)
		self.settings_changed = changed
	end)
	
	return content
end

-- Create default tab content  
function PANEL:CreateDefaultTabContent(content, default_tab, settings_data, realm)
	-- Create action bar at bottom for consistency
	local action_bar = self:CreateActionBar(content, realm, settings_data)
	
	-- Create main content area above action bar
	local main_content = content:Add("Panel")
	main_content:SetSize(content:GetWide(), content:GetTall() - action_bar:GetTall())
	main_content:Dock(FILL)
	
	local wrapper = self:CreateTabWrapper(main_content, function(stype, ...)
		local vars = {...}
		if stype == "language" then
			settings_data.language = vars[1]
			-- Mark as changed but don't auto-save
			self.settings_changed = true
		elseif stype == "skin" then
			settings_data.active_skin = vars[1]
			-- Mark as changed but don't auto-save
			self.settings_changed = true
		elseif stype == "custom_skin" then
			self.bg_root.c_themepanel = vars[1]
			if self.onCloseAny then
				self.onCloseAny(self.bg_root.c_themepanel)
			end
		end
	end)
	
	-- Call default tab function
	default_tab.func(self.addon, self.bg_root, wrapper, function(stype, ...)
		local vars = {...}
		if stype == "language" then
			settings_data.language = vars[1]
			-- Mark as changed but don't auto-save
			self.settings_changed = true
		elseif stype == "skin" then
			settings_data.active_skin = vars[1]
			-- Mark as changed but don't auto-save
			self.settings_changed = true
		end
	end)
	
	return content
end

-- Check if variable should be shown
function PANEL:ShouldShowVariable(var_config)
	if var_config.visible == false then return false end
	if var_config.customCheck and isfunction(var_config.customCheck) then
		return var_config.customCheck(var_config, self.addon)
	end
	return true
end

-- Create control for a variable
function PANEL:CreateVariableControl(parent, var_id, var_config, settings_data, width, height)
	if not var_config.name and not var_config.name_tr then
		var_config.name = var_id
	end
	
	local var_type = var_config.type
	if not esclib.allowed_settings_types[var_type] then return end
	
	local settings_type = esclib.allowed_settings_types[var_type]
	if not isfunction(settings_type.Build) then return end
	
	-- Get default value
	local default_val = self.addon.data.default_settings[var_id] or 
		self.addon.data.server_default_settings[var_id]
	
	-- Create base panel
	local base_panel = parent:Add("Panel")
	base_panel:SetSize(width, height)
	base_panel.addon = self.addon
	base_panel.var = var_config
	base_panel.default_value = default_val
	base_panel.var_uid = var_id
	base_panel.initial_values = settings_data.vars
	base_panel.bg = self.bg_root
	base_panel.parent = parent
	base_panel.Paint = nil
	
	-- Set up callbacks
	base_panel.ApplyValue = function()
		self:OnVariableChanged(var_id, var_config.value, settings_data)
	end
	
	base_panel.SaveAll = function()
		self:SaveSettings(settings_data)
	end
	
	-- Build the control
	settings_type:Build(base_panel)
end
-- Create custom tab
function PANEL:CreateCustomTab(tab_data, settings_data, realm)
	local tab_key = tab_data.key
	local custom_tab = self.addon:GetAllCustomTabs()[tab_key]
	if not custom_tab then return end
	
	-- Create unique tab identifier  
	local unique_tab_id = realm .. "_custom_" .. tab_key
	
	-- Extract real tab name first
	local display_name = self:GetCustomTabRealName(custom_tab)
	
	-- Create navigation button with real name
	local nav_btn = self:CreateTabButton(display_name, unique_tab_id)
	
	-- Add page content
	self.content_area:AddPage(unique_tab_id, function(content)
		return self:CreateCustomTabContent(content, custom_tab, settings_data, realm)
	end)
	
	-- Set up button click handler
	nav_btn.DoClick = function()
		self.content_area:Switch(unique_tab_id)
		self:UpdateTabButtonStates(unique_tab_id)
		self:ExtractAndSetCurrentState(unique_tab_id)
		self.current_active_tab_id = unique_tab_id
	end
end

-- Create default tab
function PANEL:CreateDefaultTab(tab_data, settings_data, realm)
	local tab_key = tab_data.key
	local default_tab = esclib:GetAllDefaultTabs()[tab_key]
	if not default_tab then return end
	
	-- Create unique tab identifier
	local unique_tab_id = realm .. "_default_" .. tab_key
	
	-- Extract real tab name first
	local display_name = self:GetDefaultTabRealName(default_tab)

	-- Create navigation button
	local nav_btn = self:CreateTabButton(display_name, unique_tab_id)
	
	-- Add page content
	self.content_area:AddPage(unique_tab_id, function(content)
		return self:CreateDefaultTabContent(content, default_tab, settings_data, realm)
	end)
	
	-- Set up button click handler
	nav_btn.DoClick = function()
		self.content_area:Switch(unique_tab_id)
		self:UpdateTabButtonStates(unique_tab_id)
		self:ExtractAndSetCurrentState(unique_tab_id)
		self.current_active_tab_id = unique_tab_id
	end
end

-- Get real name from tab by calling it with mock wrapper  
function PANEL:GetTabRealName(tab)
	local real_name = tab.name or "Unknown"
	
	-- Create mock wrapper that just captures the tab name
	local mock_wrapper = {
		AddTab = function(_, tab_name, func)
			real_name = tab_name
		end,
		Switch = function() end,
		SetActive = function() end
	}
	
	-- Call tab function safely to extract name
	pcall(tab.func, self.addon, self.bg_root, mock_wrapper, function() end)
	
	return real_name
end

-- Get real name from custom tab
function PANEL:GetCustomTabRealName(custom_tab)
	return self:GetTabRealName(custom_tab)
end

-- Get real name from default tab
function PANEL:GetDefaultTabRealName(default_tab)
	return self:GetTabRealName(default_tab)
end

-- Create wrapper interface for custom/default tabs
function PANEL:CreateTabWrapper(content, callback)
	-- Create internal switch menu for sub-tabs within this tab
	local sub_switcher = content:Add("esclib.switchmenu")
	sub_switcher:Dock(FILL)
	sub_switcher:SetSwitchMethod("remove")
	
	local first_tab_name = nil
	
	return {
		AddTab = function(_, tab_name, func, customCheck)
			if customCheck and isfunction(customCheck) then
				if not customCheck() then return end
			end

			-- Add sub-tab to internal switch menu
			sub_switcher:AddPage(tab_name, func)
			
			-- Remember first tab for auto-activation
			if not first_tab_name then
				first_tab_name = tab_name
				-- Auto-activate first sub-tab after a delay
				timer.Simple(0.01, function()
					if IsValid(sub_switcher) then
						sub_switcher:Switch(tab_name)
					end
				end)
			end
		end,
		
		Switch = function(_, name) 
			if IsValid(sub_switcher) then
				sub_switcher:Switch(name)
			end
		end,
		
		SetActive = function(_, name) 
			if IsValid(sub_switcher) then
				sub_switcher:Switch(name)
			end
		end
	}
end

-- Create action bar with save/reset buttons
function PANEL:CreateActionBar(content, realm, settings_data)
	local colors = esclib.addon:GetCurrentSkin().colors
	local bar_height = content:GetTall() * 0.07
	
	local action_bar = content:Add("Panel")
	action_bar:SetTall(bar_height)
	action_bar:Dock(BOTTOM)
	action_bar:InvalidateParent(true)

	-- Create action buttons
	self:CreateActionButtons(action_bar, realm, settings_data, colors)
	
	return action_bar
end

-- Create action buttons (save, reset, etc.)
function PANEL:CreateActionButtons(parent, realm, settings_data, colors)
	local margin = self.margin10
	local button_tall = parent:GetTall()-margin
	local font_hint = self.font_smedium
	local center_x = parent:GetWide() * 0.5
	
	-- Reset button (left of center)
	local reset_btn = parent:Add("esclib.button")
	local text = esclib.addon:Translate("phrase_ReturnDefault", self.addon:GetLanguage())
	reset_btn:SetTall(button_tall)
	reset_btn:SetFont(font_hint)
	reset_btn:SetButtonText(text)
	reset_btn:SetIconOffset(margin)
	reset_btn:SetIcon(esclib:GetMaterial("revert.png"))
	reset_btn:SetIconColor(colors.button.discard)
	reset_btn:SetIconSize(0.75)
	reset_btn:SetBackgroundHoverColor2(colors.button.discard)
	reset_btn:StretchWidth(margin*3)
	reset_btn:SetPos(center_x - reset_btn:GetWide() - margin*0.5, 0)

	function reset_btn:PaintBackground(w,h)
		local hovered = self:IsHovered()
		esclib.draw:FullRoundedBox(0,0,w,h,hovered and self:GetBackgroundHoverColor2() or self:GetBackgroundColor2())
		esclib.draw:FullRoundedBox(2,2,w-4,h-4,hovered and self:GetBackgroundHoverColor() or self:GetBackgroundColor())
	end

	reset_btn.DoClick = function()
		self:ResetToDefaults(realm)
	end
	
	-- Save button (right of center)
	local save_btn = parent:Add("esclib.button")
	local text = esclib.addon:Translate("phrase_Save", self.addon:GetLanguage())
	save_btn:SetTall(button_tall)
	save_btn:SetFont(font_hint)
	save_btn:SetText(text)
	save_btn:SetIconOffset(margin)
	save_btn:SetIcon(esclib:GetMaterial("save.png"))
	save_btn:SetIconColor(colors.button.apply)
	save_btn:SetIconSize(0.75)
	save_btn:SetBackgroundHoverColor2(colors.button.apply)
	save_btn:StretchWidth(margin*3)
	save_btn:SetPos(center_x, 0)
	
	function save_btn:PaintBackground(w,h)
		local hovered = self:IsHovered()
		esclib.draw:FullRoundedBox(0,0,w,h,hovered and self:GetBackgroundHoverColor2() or self:GetBackgroundColor2())
		esclib.draw:FullRoundedBox(2,2,w-4,h-4,hovered and self:GetBackgroundHoverColor() or self:GetBackgroundColor())
	end

	-- local save_text = esclib.addon:Translate("phrase_Save", self.addon:GetLanguage())
	-- local save_hint = save_btn:eAddHint(save_text, font_hint, TEXT_ALIGN_CENTER, self.bg_root)
	-- save_hint:SetAccentColor(colors.button.apply)
	
	-- save_btn.Paint = function(btn, w, h)
	-- 	draw.RoundedBox(16, 0, 0, w, h, colors.button.apply)
	-- 	draw.SimpleText(save_text, font_hint, w * 0.5, h * 0.5, colors.button.text_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	-- end
	
	save_btn.DoClick = function()
		self:SaveSettings(settings_data, realm)
	end
	
	-- Admin buttons for client realm (positioned on the left)
	if realm == REALM_CLIENT and esclib:HasAdminAccess(LocalPlayer()) then
		self:CreateAdminButtons(parent, colors, font_hint)
	end
end

-- Create admin-only buttons
function PANEL:CreateAdminButtons(parent, colors, font_hint)
	-- local button_size = parent:GetTall()
	-- local x_pos = 5

	local btn = parent:Add("esclib.button")
	btn:SetTall(parent:GetTall()-self.margin10)
	btn:SetText(esclib.addon:Translate("phrase_Admin", self.addon:GetLanguage()))
	btn:SetFont(self.font_medium)
	btn:SetIcon(esclib:GetMaterial("server.png"))
	btn:SetIconSize(0.75)
	btn:SetIconColor(colors.button.accent)
	btn:SetIconOffset(self.margin10)
	btn:StretchWidth(self.margin10*4)
	btn:SetX(self.margin10)
	btn:eAddHint(esclib.addon:Translate("phrase_AdminInfoButtons", self.addon:GetLanguage()), font_hint, TEXT_ALIGN_CENTER, self.bg_root)

	function btn:PaintBackground(w,h)
		local hovered = self:IsHovered()
		esclib.draw:FullRoundedBox(0,0,w,h,self:GetBackgroundColor2())
		esclib.draw:FullRoundedBox(2,2,w-4,h-4,hovered and self:GetBackgroundHoverColor2() or self:GetBackgroundColor())
	end

	btn.DoClick = function(pnl)
		local context = vgui.Create("esclib.contextmenu", self.bg_root)
		context:SetPosClamped(gui.MouseX() + 5, gui.MouseY() + 5)

		local text = esclib.addon:Translate("phrase_SetGlobalDefault", self.addon:GetLanguage())
		local btn = context:AddButton(text, function()
			self:SetGlobalDefaults()
		end)
		btn:SetIcon(esclib:GetMaterial("cloud.png"))

		local text = esclib.addon:Translate("phrase_BackGlobalDefault", self.addon:GetLanguage())
		local btn = context:AddButton(text, function()
			self:ClearGlobalDefaults()
		end)
		btn:SetIcon(esclib:GetMaterial("revert.png"))
	end
end

-- Create tab navigation button
function PANEL:CreateTabButton(display_name, unique_id)
	local colors = esclib.addon:GetColors()
	local margin_horizontal = esclib:AdaptiveSizeRound(10)
	-- local margin_vertical = esclib:AdaptiveSizeRound(2)
	
	local btn = self.tab_scroll:Add("esclib.button")
	btn:SetButtonText(display_name)
	btn:Dock(TOP)
	btn:DockMargin(margin_horizontal, 0, margin_horizontal, 0)
	btn:SetTextAlignX(TEXT_ALIGN_LEFT)
	btn:SetFont(self.font_smedium)
	btn:SetTall(draw.GetFontHeight(btn:GetFont()) + esclib:AdaptiveSizeRound(16))
	btn:SetBorderRadius(8)
	btn:SetTextXOffset(esclib:AdaptiveSizeRound(8))
	
	-- Initialize with inactive (transparent) styling
	btn:SetBackgroundColor(esclib.transparent)
	btn:SetBackgroundColor2(esclib.transparent)
	btn:SetBackgroundHoverColor2(esclib.transparent)
	btn:SetTextColor(colors.button.text)
	
	-- Store button with unique identifier
	self.tab_buttons[unique_id] = btn
	return btn
end

-- Update visual states of tab buttons
function PANEL:UpdateTabButtonStates(active_id)
	local colors = esclib.addon:GetColors()
	
	for tab_id, btn in pairs(self.tab_buttons) do
		if IsValid(btn) then
			if tab_id == active_id then
				-- Active tab styling
				btn:SetBackgroundColor(colors.button.main)
				btn:SetBackgroundColor2(colors.button.hover)
				btn:SetBackgroundHoverColor2(colors.button.hover)
				btn:SetTextColor(colors.button.text_hover)
			else
				-- Inactive tab styling
				btn:SetBackgroundColor(esclib.transparent)
				btn:SetBackgroundColor2(esclib.transparent)
				btn:SetBackgroundHoverColor2(esclib.transparent)
				btn:SetTextColor(colors.button.text)
			end
		end
	end
end


-- Extract realm and tab name from tab_id and set current state
function PANEL:ExtractAndSetCurrentState(tab_id)
	-- Extract realm from different tab_id formats:
	-- Settings: realm_Client_tabname -> realm_Client
	-- Custom: realm_Client_custom_tabname -> realm_Client  
	-- Default: realm_Client_default_tabname -> realm_Client
	local realm = nil
	
	if string.StartsWith(tab_id, REALM_CLIENT) then
		realm = REALM_CLIENT
	elseif string.StartsWith(tab_id, REALM_SERVER) then
		realm = REALM_SERVER
	end
	
	if realm then
		self.current_realm = realm
		
		-- Find the display name from the button
		local btn = self.tab_buttons[tab_id]
		if IsValid(btn) then
			self.current_tab = btn:GetButtonText()
		end
	end
end

-- Handle variable value changes
function PANEL:OnVariableChanged(var_id, value, settings_data)
	if self.current_realm == REALM_CLIENT then
		settings_data.changed_vars[var_id] = value
		self.settings_changed = not table.IsEmpty(settings_data.changed_vars)
	elseif self.current_realm == REALM_SERVER then
		if not esclib.util:IsValuesEqual(settings_data.vars[var_id] or {}, value) then
			self.settings_changed = true
		else
			self.settings_changed = false
		end
		settings_data.changed_vars[var_id] = value
	end
end

-- Save settings
function PANEL:SaveSettings(settings_data, realm)
	realm = realm or self.current_realm
	
	if realm == REALM_CLIENT then
		-- Save settings
		self.addon:ReplaceSettings(settings_data.settings)
		hook.Run(self.addon.info.uid .. "_settings_changed", true, settings_data.changed_vars)
		table.Empty(settings_data.changed_vars)
		
	elseif realm == REALM_SERVER then
		local skin_changed = false
		local lang_changed = false
		
		-- Handle server vars (send to server)
		if not table.IsEmpty(settings_data.changed_vars) then
			net.Start("esclib.SendServerConfig")
				net.WriteString(self.addon.info.uid)
				esclib:NetWriteCompressedTable(settings_data.changed_vars)
			net.SendToServer()
		end
		
		-- Check for language change
		if settings_data.language and self.addon:GetLanguage() ~= settings_data.language then
			lang_changed = true
		end
		
		-- Check for skin change
		if settings_data.active_skin and self.addon.info.active_skin ~= settings_data.active_skin then
			skin_changed = true
		end
		
		-- Handle global lang/skin changes
		if lang_changed or skin_changed then
			-- Apply changes locally FIRST (so CurrentSettingsToGlobal sends correct data)
			if skin_changed then
				self.addon:SetSkin(settings_data.active_skin)
			end
			
			if lang_changed then
				self.addon:SetLanguage(settings_data.language)
			end
			
			-- Now send updated settings to server
			self.addon:CurrentSettingsToGlobal()
			
			-- Update UI
			if skin_changed then
				if IsValid(self.bg_root) then 
					self.bg_root:Remove() 
				end
			end
			
			if lang_changed then
				self:RefreshPanel()
			end
		end
	end
	
	self.settings_changed = false
	table.Empty(settings_data.changed_vars)
	if self.addon:GetLanguage() == settings_data.language then
		-- Only refresh if language didn't change (language change already triggers refresh)
		timer.Simple(0.05, function()
			if IsValid(self) then
				self:RefreshPanel()
			end
		end)
	end
end

-- Reset settings to defaults
function PANEL:ResetToDefaults(realm)
	local confirm_msg = esclib.addon:Translate("phrase_AreYouSure", self.addon:GetLanguage())
	local sure_msg = esclib.addon:Translate("phrase_SureToReturn", self.addon:GetLanguage())
	
	esclib:ConfirmWindow(confirm_msg, sure_msg, function(confirmed)
		if confirmed then
			if realm == REALM_CLIENT then
				-- Reset addon settings
				self.addon:ReturnSettingsToDefault()
				
				-- For default tabs, also reset language and skin to default
				local default_language = self.addon.data.default_settings.language or "english"
				local default_skin = self.addon.data.default_settings.active_skin or "skin_dark"
				
				self.addon:SetLanguage(default_language) 
				self.addon:SaveLanguage()
				
				if self.addon.info.active_skin ~= default_skin then
					if IsValid(self.bg_root) then
						self.bg_root:Remove()
					end
					self.addon:SetSkin(default_skin)
					self.addon:SaveCurrentSkin()
				end
			else
				net.Start("esclib.ClearServerConfig")
					net.WriteString(self.addon.info.uid)
				net.SendToServer()
			end
			self:RefreshPanel()
		end
	end)
end

-- Set global defaults (admin only)
function PANEL:SetGlobalDefaults()
	local confirm_msg = esclib.addon:Translate("phrase_AreYouSure", self.addon:GetLanguage())
	
	esclib:ConfirmWindow(confirm_msg, "", function(confirmed)
		if confirmed then
			self.addon:CurrentSettingsToGlobal()
			if self.onCloseAny then
				self.onCloseAny(self)
			end
		end
	end)
end

-- Clear global defaults (admin only)
function PANEL:ClearGlobalDefaults()
	local confirm_msg = esclib.addon:Translate("phrase_AreYouSure", self.addon:GetLanguage())
	local sure_msg = esclib.addon:Translate("phrase_SureToReturn", self.addon:GetLanguage())
	
	esclib:ConfirmWindow(confirm_msg, sure_msg, function(confirmed)
		if confirmed then
			self.addon:ClearGlobalConfig()
			if self.onCloseAny then
				self.onCloseAny(self)
			end
		end
	end)
end

vgui.Register("esclib.addon_settings_panel", PANEL, "Panel")]=])
A("addons/gms_escore2/lua/","escore2/config/es2_config.lua",[=[
local cfg = escore2.config --Dont change that

--You can change theese values in game
cfg.size_width = 0.8
cfg.default_logo_url = "https://i.imgur.com/uvQEX6m.png"
cfg.logo_w = 400
cfg.logo_h = 85
cfg.interval = 3
cfg.rounding = 8
cfg.toggle_mode = false
cfg.multiopen = false
cfg.mouse_interaction = true
cfg.merge_jobs = true
cfg.animate = true
cfg.blur = true
cfg.enable_effect = true

--Currently supported: "sam", "ulx", "fadmin"
cfg.admin_mod = "sam"

--Currently supported: "dots", "snow", "none"
cfg.effect = "dots"

--Available {online}, {ping}, {time} formats here
cfg.default_subtitle = "Online {online} • Time {time}"]=])
A("addons/gms_escore2/lua/","escore2/config/es2_ingame_cfg.lua",[=[
local cfg = escore2.config
local default_columns = {} --layout

local function AddColumn(default_value)
    table.insert(default_columns, default_value)
end

-------------------------
--# GATHERING COLUMNS #--
-------------------------
local columns = {} -- all available columns
local forbid_columns = {
    ["col_buttons"] = true,
}
for _,tbl in ipairs(table.GetKeys(escore2.columns.list)) do
    if not forbid_columns[tbl] then
        table.insert(columns, tbl)
    end
end

---------------------------------------
--# DEFINING DEFAULT COLUMN LAYOUTS #--
---------------------------------------
AddColumn("col_nickname") --who dont need nicknames by default?
local default_sort = "col_nickname" --also this is sort by default

if DarkRP ~= nil then
    AddColumn("col_job")
    AddColumn("col_rank")
    AddColumn("col_darkrpmoney")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    --empty slots
    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_job"
elseif esclib:IsTTT() then --layout by default for TTT
    AddColumn("col_job")
    AddColumn("col_rank")
    AddColumn("col_ttt_karma")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    --empty slots
    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_job"

else --layout by default
    AddColumn("col_rank")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    --empty slots
    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_nickname"
end

escore2.column_count = #default_columns




local client_settings = esclib:InitSettings("escore2", "client")

local cl_tab = client_settings:AddTab("general") --uid
cl_tab:SetNameTranslateKey("s_tab_general") --key in language file
cl_tab:SetPosition(1) --position

--TIME FORMAT [24h, 12h]
cl_tab:AddVar("timeformat", "choicelist")
:SetNameTranslateKey("s_timeformat_name")
:SetValues({"s_24h_format", "s_12h_format"})
:SetValue({"s_24h_format"})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(1)

--DEFAULT SORT DIRECTION [sort_ascending, sort_descending]
cl_tab:AddVar("default_sort_direction", "choicelist")
:SetNameTranslateKey("s_sort_direction_name")
:SetValues({"sort_ascending", "sort_descending"})
:SetValue({"sort_descending"})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(2)

--ROUNDING SIZE
cl_tab:AddVar("rounding", "numslider")
:SetNameTranslateKey("s_rounding_name")
:SetValue(cfg.rounding)
:SetMin(0)
:SetMax(16)
:SetDecimals(0)
:SetStep(2)
:SetPosition(4)

--WIDTH [0,1]
cl_tab:AddVar("size_w", "numslider")
:SetNameTranslateKey("s_sizew_name")
:SetValue(cfg.size_width)
:SetMin(0.5)
:SetMax(1)
:SetDecimals(2)
:SetPosition(5)

--INTERVAL
cl_tab:AddVar("interval", "float")
:SetNameTranslateKey("s_interval_name")
:SetValue(cfg.interval)
:SetMin(0)
:SetMax(100)
:SetPosition(6)

cl_tab:AddVar("enable_effect", "bool")
:SetNameTranslateKey("s_effect_name")
:SetValue(cfg.enable_effect)
:SetPosition(7)

--OPEN MULTIPLE PLAYER PANELS
cl_tab:AddVar("multi_open", "bool")
:SetNameTranslateKey("s_multiopen_name")
:SetDescTranslateKey("s_multiopen_desc")
:SetValue(cfg.multiopen)
:SetPosition(8)

--MOUSE INTERACTION WITH PARTICLES
cl_tab:AddVar("mouse_interaction", "bool")
:SetNameTranslateKey("s_mouseinteraction_name")
:SetDescTranslateKey("s_mouseinteraction_desc")
:SetValue(cfg.mouse_interaction)
:SetPosition(9)

--MERGE JOBS INTO CATEGORIES
cl_tab:AddVar("merge_jobs", "bool")
:SetNameTranslateKey("s_merge_jobs_name")
:SetDescTranslateKey("s_merge_jobs_desc")
:SetValue(cfg.merge_jobs)
:SetPosition(10)

--TOGGLE MODE
cl_tab:AddVar("toggle_mode", "bool")
:SetNameTranslateKey("s_togglemode_name")
:SetDescTranslateKey("s_togglemode_desc")
:SetValue(cfg.toggle_mode)
:SetPosition(11)

--ANIMATION
cl_tab:AddVar("animate", "bool")
:SetNameTranslateKey("s_animate_name")
:SetValue(cfg.animate)
:SetPosition(12)

--DRAW BLUR?
cl_tab:AddVar("blur", "bool")
:SetNameTranslateKey("s_draw_blur_name")
:SetValue(cfg.blur)
:SetPosition(13)

--DEFAULT SORT BY
local all_columns = table.Copy(columns)
table.RemoveByValue(all_columns, "col_none") --Remove prohibited column
cl_tab:AddVar("default_sort", "choicelist")
:SetNameTranslateKey("s_default_sort_name")
:SetValues(all_columns)
:SetValue({default_sort})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(3)

--end client settings and apply it
client_settings:End()


-----------------------
--# SERVER SETTINGS #--
-----------------------
local server_settings = esclib:InitSettings("escore2", "server")

local sv_tab = server_settings:AddTab("general") --uid
sv_tab:SetNameTranslateKey("s_tab_general") --key in language file
sv_tab:SetPosition(1) --position

--LOGO URL
sv_tab:AddVar("logo_url", "str")
:SetNameTranslateKey("s_logo_url_name")
:SetHintTranslateKey("s_logo_url_hint")
:SetValue(cfg.default_logo_url)
:SetMinimumCharCount(1)
:SetMaximumCharCount(1024)
:SetPosition(1)
:SetShared(true) --make it accessible on client

--LOGO WIDTH
sv_tab:AddVar("logo_w", "float")
:SetNameTranslateKey("s_logo_w_name")
:SetValue(cfg.logo_w)
:SetPosition(2)
:SetShared(true) --make it accessible on client

--LOGO HEIGHT
sv_tab:AddVar("logo_h", "float")
:SetNameTranslateKey("s_logo_h_name")
:SetValue(cfg.logo_h)
:SetPosition(3)
:SetShared(true) --make it accessible on client

--SUBTITLE
sv_tab:AddVar("subtitle", "str")
:SetNameTranslateKey("s_subtitle_name")
:SetValue(cfg.default_subtitle)
:SetMinimumCharCount(1)
:SetMaximumCharCount(255)
:SetHintTranslateKey("s_subtitle_hint")
:SetShared(true) --make it accessible on client

--ADMIN MOD
local allowed_mods = {
    ["fadmin"] = true,
    ["ulx"] = true,
    ["sam"] = true,
    ["sadmin"] = true,
}
local admin_mod = string.lower(cfg.admin_mod)
if not allowed_mods[admin_mod] then --throw error
    error("Admin mod ["..tostring(admin_mod).."] not supported!") 
end
sv_tab:AddVar("admin_mod", "choicelist")
:SetNameTranslateKey("s_admin_mod_name")
:SetDescTranslateKey("s_admin_mod_desc")
:SetValues(table.GetKeys(allowed_mods))
:SetValue({admin_mod})
:SetSelectableCount(1)
:SetSearchEnabled(false)
:SetShared(true)


--BACKGROUND EFFECT
local allowed_effects = {
    ["snow"] = true,
    ["dots"] = true,
    ["none"] = true,
}
local effect = string.lower(cfg.effect)
if not allowed_effects[effect] then --throw error
    error("Effect mod ["..tostring(effect).."] not supported!") 
end
sv_tab:AddVar("effect", "choicelist")
:SetNameTranslateKey("s_effect_name")
:SetTranslateValues(true)
:SetValues(table.GetKeys(allowed_effects))
:SetValue({effect})
:SetSelectableCount(1)
:SetSearchEnabled(false)
:SetShared(true)


-- New tab (ranks)
sv_tab = server_settings:AddTab("ranks") --uid
sv_tab:SetNameTranslateKey("s_tab_ranks") --key in language file
sv_tab:SetPosition(2) --postion

--RANK CUSTOMIZATION
sv_tab:AddVar("rank_form", "form")
:SetNameTranslateKey("s_rank_name")
:SetDescTranslateKey("s_rank_desc")
:SetHintTranslateKey("s_rank_hint")
:SetShared(true)
:SetValue({
    ["superadmin"] = {
        ["rank_draw"] = true,
        ["rank_name"] = "superadmin",
        ["rank_color1"] = Color(220,27,255),
        ["rank_color2"] = Color(255,0,150),
        ["rank_glow"] = true,
        ["rank_admin_cmds"] = true,
    },
    ["user"] = {
        ["rank_draw"] = false,
        ["rank_name"] = "user",
        ["rank_color1"] = Color(255,255,255),
        ["rank_color2"] = Color(255,255,255),
        ["rank_glow"] = false,
        ["rank_admin_cmds"] = false,
    },
}) -- by default
:SetFormFields({
    {
        ["uid"] = "rank_draw",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_draw",
        ["value"] = true,
        ["form_display"] = true,
    },
    {
        ["uid"] = "rank_name",
        ["type"] = "str",
        ["name_tr"] = "form_rank_name",
        ["MinimumCharCount"] = 1,
        ["MaximumCharCount"] = 255,
        ["value"] = "change_me",
        ["form_display"] = true,
    },
    {
        ["uid"] = "rank_color1",
        ["type"] = "clr",
        ["name_tr"] = "form_rank_color1",
        ["value"] = Color(255,255,255),
    },
    {
        ["uid"] = "rank_color2",
        ["type"] = "clr",
        ["name_tr"] = "form_rank_color2",
        ["value"] = Color(255,255,255),
    },
    {
        ["uid"] = "rank_glow",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_glow",
        ["value"] = false,
    },
    {
        ["uid"] = "rank_admin_cmds",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_admin_cmds",
        ["value"] = false,
    },
})

--COLUMNS TAB
sv_tab = server_settings:AddTab("columns") --uid
sv_tab:SetNameTranslateKey("s_tab_columns") --key in language file
sv_tab:SetPosition(3) --postion

--COLUMN CUSTOMIZATION
local col_copy = table.Copy(columns)
table.insert(col_copy, "col_none") --add none column to all values
for col_num, default_value in ipairs(default_columns) do
    sv_tab:AddVar("col"..col_num, "choicelist")
        :SetName("№"..col_num)
        :SetDescTranslateKey("s_columns_desc")
        :SetValues(col_copy)
        :SetValue({default_value})
        :SetSelectableCount(1)
        :SetTranslateValues(true)
        :SetSearchEnabled(false)
        :SetShared(true)
        :SetPosition(col_num)
end

--end server settings and apply it
server_settings:End()]=])
A("addons/gms_escore2/lua/","escore2/config/es2_languages.lua",[=[
local langs = {
	---------------
	--# ENGLISH #--
	---------------
	["en"] = {
		__name__ = "English", --name in game
		__code__ = "US", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "General",
			s_logo_url_name = "Logo url",
			s_logo_url_hint = "Url for image. Recommended size - 400x85 pixels",
			s_logo_w_name = "Logo width",
			s_logo_h_name = "Logo height",
			s_subtitle_name = "Subtitle",
			s_subtitle_hint = "Available fields: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Width",
			s_timeformat_name = "Time format",
			s_24h_format = "24 hours",
			s_12h_format = "12 hours",
			s_togglemode_name = "Toggle mode",
			s_togglemode_desc = "Scoreboard will remain open until you press TAB again",
			s_multiopen_name = "Multiple open",
			s_multiopen_desc = "Allows multiple windows to be open at once in player panels, instead of just one",
			s_mouseinteraction_name = "Effect interaction",
			s_mouseinteraction_desc = "Mouse interaction with background particles. ~5-10 fps cost",
			s_default_sort_name = "Default sort",
			s_sort_direction_name = "Sort direction",
			s_merge_jobs_name = "Merge jobs",
			s_merge_jobs_desc = "Merge jobs into categories",
			s_interval_name = "Interval",
			s_rounding_name = "Rounding",
			s_animate_name = "Animation",
			s_draw_blur_name = "Blur background",
			s_admin_mod_name = "Admin Mod",
			s_admin_mod_desc = "Select the admin mod that is installed on your server",
			s_effect_name = "Background effect",


		s_tab_ranks = "Ranks",
			s_rank_name = "Rank",
			s_rank_desc = "Add new usergroup rank configuration",
			s_rank_hint = "Enter the exact name of the user group / SteamID here",
			form_rank_draw = "Show",
			form_rank_name = "Displayed name",
			form_rank_color1 = "Rank color 1",
			form_rank_color2 = "Rank color 2",
			form_rank_glow = "Glow effect",
			form_rank_admin_cmds = "Admin commands",

		s_tab_columns = "Columns",
			s_columns_desc = "This is a column slot. If you set None, the slot is considered empty and is not displayed in the menu. Note that some columns will not work on other game modes.",
			col_none = "None",
			col_nickname = "Nickname",
			col_job = "Job",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rank",
			col_darkrpmoney = "Money",
			col_frags = "Kills",
			col_deaths = "Deaths",
			col_time = "Time",
			col_level = "Level",
			col_ttt_karma = "Karma",

		action_open_profile = "Open profile",
		action_unmute_cl = "Enable voice",
		action_mute_cl = "Disable voice",
		action_copy_profile = "Copy steam URL",
		action_goto = "Goto",
		action_bring = "Bring",
		action_return = "Return",
		action_freeze = "Freeze",
		action_unfreeze = "Unfreeze",
		action_copy_steamid = "Copy SteamID",
		action_copy_steamid64 = "Copy SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Nickname / SteamID",
		sort_ascending = "Ascending",
		sort_descending = "Descending",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Copy",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (You)",
		friend_format = "%s (Friend)",
		button_settings = "Open settings",
		button_search = "Search player",
		category_common = "Common",
		category_admin = "Admin",
		dots = "Dots", -- dots effect
		snow = "Snow",  -- snow effect
		none = "None",
	},

	---------------
	--# RUSSIAN #--
	---------------
	["ru"] = {
		__name__ = "Русский", --name in game
		__code__ = "RU", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Основные",
			s_logo_url_name = "Ссылка на лого",
			s_logo_url_hint = "Ссылка на картинку. Рекомендованный размер - 400x85 пикселей",
			s_logo_w_name = "Ширина лого",
			s_logo_h_name = "Высота лого",
			s_subtitle_name = "Подзаголовок",
			s_subtitle_hint = "Доступные поля: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Ширина",
			s_timeformat_name = "Формат времени",
			s_24h_format = "24-х часовой формат",
			s_12h_format = "12-и часовой формат",
			s_togglemode_name = "Переключаемый режим",
			s_togglemode_desc = "Панель будет открыта до тех пор, пока вы снова не нажмёте клавишу TAB",
			s_multiopen_name = "Несколько открытых",
			s_multiopen_desc = "Позволяет открывать сразу несколько окон у игроков, а не только одно",
			s_mouseinteraction_name = "Взаимодействие с эффектом",
			s_mouseinteraction_desc = "Взаимодействие мыши с эффектом на заднем плане. ~5-10 fps",
			s_default_sort_name = "Сортировка по умолчанию",
			s_sort_direction_name = "Направление сортировки",
			s_merge_jobs_name = "Объединять работы",
			s_merge_jobs_desc = "Объединять работы в категории",
			s_interval_name = "Интервал",
			s_rounding_name = "Закругление",
			s_animate_name = "Анимация",
			s_draw_blur_name = "Размытие фона",
			s_admin_mod_name = "Админ мод",
			s_admin_mod_desc = "Выберите админ мод, который установлен на вашем сервере",
			s_effect_name = "Эффект частиц",

		s_tab_ranks = "Ранги",
			s_rank_name = "Ранг",
			s_rank_desc = "Добавьте конфигурацию для нового ранга",
			s_rank_hint = "Введите точное название ранга / SteamID",
			form_rank_draw = "Показывать",
			form_rank_name = "Отображаемое имя",
			form_rank_color1 = "Цвет ранга 1",
			form_rank_color2 = "Цвет ранга 2",
			form_rank_glow = "Эффект свечения",
			form_rank_admin_cmds = "Админ команды",

		s_tab_columns = "Столбцы",
			s_columns_desc = "Это слот для столбца. Если вы выставляете Пусто, то слот считается пустым и не отображается в меню. Учитывайте, что некоторые столбцы не будут работать на других игровых режимах.",
			col_none = "Пусто",
			col_nickname = "Никнейм",
			col_job = "Работа",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Ранк",
			col_darkrpmoney = "Деньги",
			col_frags = "Убийства",
			col_deaths = "Смерти",
			col_time = "Время",
			col_level = "Уровень",
			col_ttt_karma = "Карма",

		action_open_profile = "Профиль",
		action_unmute_cl = "Звук вкл",
		action_mute_cl = "Звук выкл",
		action_copy_profile = "Профиль url",
		action_goto = "Телепорт",
		action_bring = "Тп к себе",
		action_return = "Вернуть",
		action_freeze = "Заморозить",
		action_unfreeze = "Разморозить",
		action_copy_steamid = "Скопировать SteamID",
		action_copy_steamid64 = "Скопировать SteamID64",
		action_kick = "Кик",
		action_ban = "Бан",
		action_spectate = "Следить",
		
		enter_duration = "Введите длительность",
		enter_reason = "Введите причину",
		search_placeholder = "Никнейм / SteamID",
		sort_ascending = "По возрастанию",
		sort_descending = "По убыванию",
		ping_postfix = "мс",
		copy_phrase = "Скопировать",
		--(DONT CHANGE %s - The value of money is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%s тыс", -- Money > 10.000
		money_format_m = "%s млн",  -- Money > 1.000.000
		money_format_b = "%s млрд",  -- Money > 1.000.000.000
		you_format = "%s (Вы)",
		friend_format = "%s (Друг)",
		button_settings = "Открыть настройки",
		button_search = "Поиск игрока",
		category_common = "Главное",
		category_admin = "Администратор",
		dots = "Точки", -- dots effect
		snow = "Снег",  -- snow effect
		none = "Ничего",
	},

	---------------
	--# TURKISH #--
	---------------
	--by https://www.gmodstore.com/users/ShaZzam
	["tr"] = {
		__name__ = "Türkçe", --oyundaki isim
		__code__ = "TR", --Dil kodu: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--OYUN İÇİ AYARLAR
		s_tab_general = "Genel",
			s_logo_url_name = "Logo URL'si",
			s_logo_url_hint = "Resim URL'si. Önerilen boyut - 400x85 piksel",
			s_logo_w_name = "Logo genişliği",
			s_logo_h_name = "Logo yüksekliği",
			s_subtitle_name = "Alt başlık",
			s_subtitle_hint = "Kullanılabilir alanlar: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Genişlik",
			s_timeformat_name = "Zaman formatı",
			s_24h_format = "24 saat",
			s_12h_format = "12 saat",
			s_togglemode_name = "Geçiş modu",
			s_togglemode_desc = "Skorbord, TAB tuşuna tekrar basana kadar açık kalır",
			s_multiopen_name = "Çoklu açma",
			s_multiopen_desc = "Oyuncu panellerinde birden fazla pencerenin aynı anda açık olmasına izin verir",
			s_mouseinteraction_name = "Efekt etkileşimi",
			s_mouseinteraction_desc = "Arka plan parçacıkları ile fare etkileşimi. ~5-10 fps maliyeti",
			s_default_sort_name = "Varsayılan sıralama",
			s_sort_direction_name = "Sıralama yönü",
			s_merge_jobs_name = "İşleri birleştir",
			s_merge_jobs_desc = "İşleri kategorilere birleştir",
			s_interval_name = "Aralık",
			s_rounding_name = "Yuvarlama",
			s_animate_name = "Animasyon",
			s_draw_blur_name = "Arka plan bulanıklığı",
			s_admin_mod_name = "Admin Modu",
			s_admin_mod_desc = "Sunucunuzda yüklü olan admin modunu seçin",
			s_effect_name = "Arka plan efekti",


		s_tab_ranks = "Rütbeler",
			s_rank_name = "Rütbe",
			s_rank_desc = "Yeni kullanıcı grubu rütbesi yapılandırması ekle",
			s_rank_hint = "Kullanıcı grubunun veya SteamID'nin tam adını buraya girin",
			form_rank_draw = "Göster",
			form_rank_name = "Görünen isim",
			form_rank_color1 = "Rütbe rengi 1",
			form_rank_color2 = "Rütbe rengi 2",
			form_rank_glow = "Parlama efekti",
			form_rank_admin_cmds = "Admin komutları",

		s_tab_columns = "Sütunlar",
			s_columns_desc = "Bu bir sütun slotudur. 'Hiçbiri' olarak ayarlarsanız, slot boş olarak kabul edilir ve menüde görüntülenmez. Bazı sütunlar diğer oyun modlarında çalışmaz.",
			col_none = "Hiçbiri",
			col_nickname = "Takma ad",
			col_job = "İş",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rütbe",
			col_darkrpmoney = "Para",
			col_frags = "Öldürme",
			col_deaths = "Ölüm",
			col_time = "Zaman",
			col_level = "Seviye",
			col_ttt_karma = "Karma",

		action_open_profile = "Profili aç",
		action_unmute_cl = "Sesi etkinleştir",
		action_mute_cl = "Sesi devre dışı bırak",
		action_copy_profile = "Steam URL'sini kopyala",
		action_goto = "Git",
		action_bring = "Getir",
		action_return = "Geri dön",
		action_freeze = "Dondur",
		action_unfreeze = "Çöz",
		action_copy_steamid = "SteamID'yi kopyala",
		action_copy_steamid64 = "SteamID64'ü kopyala",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Takma ad / SteamID",
		sort_ascending = "Artan",
		sort_descending = "Azalan",
		ping_postfix = "ms", --milisaniye
		copy_phrase = "Kopyala",
		--(%s'i DEĞİŞTİRME - Değer %s yerine eklenir)
		--Bir oyuncunun parası > 10000 olduğunda, değer 1000'e bölünür ve bu format kullanılır.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Sen)",
		friend_format = "%s (Arkadaş)",
		button_settings = "Ayarları aç",
		button_search = "Oyuncu ara",
		category_common = "Genel",
		category_admin = "Admin",
		dots = "Nokta", -- nokta efekti
		snow = "Kar",  -- kar efekti
		none = "Hiçbiri",
	},

	---------------
	--# French #--
	---------------
	--by https://www.gmodstore.com/users/76561198851619334
	["fr"] = {
		__name__ = "French", --name in game
		__code__ = "FR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Général",
			s_logo_url_name = "Lien logo",
			s_logo_url_hint = "Lien de l'image. Taille recommandée - 400x85 pixels",
			s_logo_w_name = "Largeur logo",
			s_logo_h_name = "Hauteur logo",
			s_subtitle_name = "Sous-titre",
			s_subtitle_hint = "Champs disponible: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Largeur",
			s_timeformat_name = "Format du temps",
			s_24h_format = "24 heures",
			s_12h_format = "12 heures",
			s_togglemode_name = "Mode actif",
			s_togglemode_desc = "Le panneau restera ouvert jusqu'à ce que vous appuyiez à nouveau sur la touche TAB",
			s_multiopen_name = "Ouverture multiple",
			s_multiopen_desc = "Autoriser l'ouverture de plusieurs fenêtres de joueurs en même temps,au lieu d'une seule",
			s_mouseinteraction_name = "Effect d'interaction",
			s_mouseinteraction_desc = "Interaction de la souris avec l'effet de fond. Perte de ~5-10 fps",
			s_default_sort_name = "Tri par défaut",
			s_sort_direction_name = "Direction de tri",
			s_merge_jobs_name = "Fusionner les emplois",
			s_merge_jobs_desc = "Fusionner les emplois dans les catégories",
			s_interval_name = "Intervale",
			s_rounding_name = "Arrondi",
			s_animate_name = "Animation",
			s_draw_blur_name = "Font flou",
			s_admin_mod_name = "Mode Admin",
			s_admin_mod_desc = "Choisissez le mode admin installé sur votre serveur",
			s_effect_name = "Effet de fond",


		s_tab_ranks = "Rangs",
			s_rank_name = "Rangs",
			s_rank_desc = "Ajouter une configuration pour un nouveau rang",
			s_rank_hint = "Entrer le nom exact du rang / SteamID",
			form_rank_draw = "Afficher",
			form_rank_name = "Nom affiché",
			form_rank_color1 = "Couleur rang 1",
			form_rank_color2 = "Couleur rang 2",
			form_rank_glow = "Effet lumineux",
			form_rank_admin_cmds = "Commandes Admin",

		s_tab_columns = "Colonnes",
			s_columns_desc = "Ceci est un emplacement pour une colonne. Si vous définissez Vide, l'emplacement est considéré comme vide et n'apparaît pas dans le menu. Notez que certaines colonnes ne fonctionneront pas sur d'autres modes de jeu.",
			col_none = "Vide",
			col_nickname = "Pseudo",
			col_job = "Métier",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rang",
			col_darkrpmoney = "Argent",
			col_frags = "Tués",
			col_deaths = "Morts",
			col_time = "Temps",
			col_level = "Niveau",
			col_ttt_karma = "Karma",

		action_open_profile = "Ouvrir le profil",
		action_unmute_cl = "Activer la voix",
		action_mute_cl = "Désactiver la voix",
		action_copy_profile = "Copier le profil",
		action_goto = "Aller",
		action_bring = "Amener",
		action_return = "Retourner",
		action_freeze = "Geler",
		action_unfreeze = "Dégeler",
		action_copy_steamid = "Copier SteamID",
		action_copy_steamid64 = "Copier SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Pseudo / SteamID",
		sort_ascending = "Ascendant",
		sort_descending = "Descendant",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Copier",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Vous)",
		friend_format = "%s (Ami)",
		button_settings = "Ouvrir les paramètres",
		button_search = "Chercher un joueur",
		category_common = "Commun",
		category_admin = "Admin",
		dots = "Points", -- dots effect
		snow = "Neige",  -- snow effect
		none = "Aucun",
	},

	--------------
	--# GERMAN #--
	--------------
	--by https://www.gmodstore.com/users/lumamarius
	["de"] = {
		__name__ = "German", --name in game
		__code__ = "DE", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Allgemein",
			s_logo_url_name = "Link vom Logo",
			s_logo_url_hint = "Der Link von deinem Logo, Empfohlene Größe - 400x85 Pixel",
			s_logo_w_name = "Breite des Logos",
			s_logo_h_name = "Höhe des Logos",
			s_subtitle_name = "Untertitel",
			s_subtitle_hint = "Verfügbare Felder: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Breite",
			s_timeformat_name = "Zeitformat",
			s_24h_format = "24 Stunden",
			s_12h_format = "12 Stunden",
			s_togglemode_name = "Modus umschalten",
			s_togglemode_desc = "Das Scoreboard bleibt geöffnet, bis du wieder TAB drückst.",
			s_multiopen_name = "Mehrere Fenster",
			s_multiopen_desc = "Ermöglicht das Öffnen mehrerer Fenster im Scoreboard.",
			s_mouseinteraction_name = "Effekt Interaktion",
			s_mouseinteraction_desc = "Maus-Interaktion mit den Hintergrundpartikeln. Verbraucht ungefähr 5-10 FPS.",
			s_default_sort_name = "Standard Sortierung",
			s_sort_direction_name = "Sortierung",
			s_merge_jobs_name = "Berufe zusammenfügen",
			s_merge_jobs_desc = "Füge Berufe in Kategorien zusammen.",
			s_interval_name = "Interval",
			s_rounding_name = "Rundung",
			s_animate_name = "Animation",
			s_draw_blur_name = "Hintergrund verwischen",
			s_admin_mod_name = "Administrationssystem",
			s_admin_mod_desc = "Wähle das System, welches auf deinem Server installiert ist.",
			s_effect_name = "Hintergrundeffekt",


		s_tab_ranks = "Ränge",
			s_rank_name = "Rang",
			s_rank_desc = "Füge eine neue Usergroup zum Scoreboard hinzu.",
			s_rank_hint = "Schreibe den EXAKTEN Namen der Usergroup / SteamID hier rein.",
			form_rank_draw = "Anzeigen",
			form_rank_name = "Anzeigename",
			form_rank_color1 = "Rangfarbe 1",
			form_rank_color2 = "Rangfarbe 2",
			form_rank_glow = "Leuchteffekt",
			form_rank_admin_cmds = "Adminbefehle",

		s_tab_columns = "Spalten",
			s_columns_desc = "Dies ist ein Spaltenplatz. Wenn du 'Keine' einstellst, gilt der Slot als leer und wird nicht im Menü angezeigt. Beachte, dass einige Spalten in anderen Spielmodi nicht funktionieren.",
			col_none = "Keine",
			col_nickname = "Nickname",
			col_job = "Job",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rang",
			col_darkrpmoney = "Geld",
			col_frags = "Kills",
			col_deaths = "Tode",
			col_time = "Spielzeit",
			col_level = "Level",
			col_ttt_karma = "Karma",

		action_open_profile = "Profil öffnen",
		action_unmute_cl = "Unmuten",
		action_mute_cl = "Muten",
		action_copy_profile = "Steam Link kopieren",
		action_goto = "Goto",
		action_bring = "Bring",
		action_return = "Return",
		action_freeze = "Freeze",
		action_unfreeze = "Unfreeze",
		action_copy_steamid = "SteamID kopieren",
		action_copy_steamid64 = "SteamID64 kopieren",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Nickname / SteamID",
		sort_ascending = "Aufsteigend",
		sort_descending = "Absteigend",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Kopieren",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Du)",
		friend_format = "%s (Freund)",
		button_settings = "Einstellungen öffnen",
		button_search = "Spieler suchen",
		category_common = "Allgemein",
		category_admin = "Admin",
		dots = "Punkte",  -- dots effect
		snow = "Schnee",  -- snow effect
		none = "Keiner",  -- None effect
	},

	--------------
	--# POLISH #--
	--------------
	--by https://www.gmodstore.com/users/nafik
	["pl"] = {
        __name__ = "Polish", --name in game
        __code__ = "PL", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

        --IN GAME SETTINGS
        s_tab_general = "Generalne",
        s_logo_url_name = "URL loga",
        s_logo_url_hint = "Adres URL loga. Zalecany rozmiar - 400x85 px",
            s_logo_w_name = "Szerokość logo",
            s_logo_h_name = "Wysokość logo",
            s_subtitle_name = "Podtytuł",
            s_subtitle_hint = "Dostępne pola: {online}, {ping}, {time}, {nick}, {usergroup}",
            s_sizew_name = "Szerokość",
            s_timeformat_name = "Format czasu",
            s_24h_format = "24 godzinowy",
            s_12h_format = "12 godzinowy",
            s_togglemode_name = "Przełącz tryb",
            s_togglemode_desc = "Tablica pozostanie otwarta do momentu ponownego naciśnięcia klawisza TAB",
            s_multiopen_name = "Wielokrotne otwarcie",
            s_multiopen_desc = "Umożliwia jednoczesne otwieranie wielu okien, zamiast tylko jednego",
            s_mouseinteraction_name = "Interakcja z efektem",
            s_mouseinteraction_desc = "Interakcja myszy z efektem w tle. ~5-10 fps",
            s_default_sort_name = "Domyślne sortowanie",
            s_sort_direction_name = "Kierunek sortowania",
            s_merge_jobs_name = "Łączenie prac",
            s_merge_jobs_desc = "Łączenie graczy w kategorie, bazując na pracy",
            s_interval_name = "Interwał",
            s_rounding_name = "Zaokrąglenie",
            s_animate_name = "Animacja",
            s_draw_blur_name = "Rozmycie tła",
            s_admin_mod_name = "Admin mod",
            s_admin_mod_desc = "Wybierz Admin mod'a, który jest zainstalowany na serwerze",
            s_effect_name = "Efekt cząsteczkowy",


        s_tab_ranks = "Rangi",
            s_rank_name = "Ranga",
            s_rank_desc = "Dodaj nową konfigurację rangi grupy użytkowników",
            s_rank_hint = "Wprowadź tutaj dokładną nazwę grupy",
            form_rank_draw = "Pokaż",
            form_rank_name = "Wyświetlana nazwa",
            form_rank_color1 = "Kolor rangi 1",
            form_rank_color2 = "Kolor rangi 2",
            form_rank_glow = "Efekt świetlny",
            form_rank_admin_cmds = "Komendy admina",

        s_tab_columns = "Kolumny",
            s_columns_desc = "To jest slot kolumny. Jeśli ustawisz Nic, slot jest uważany za pusty i nie jest wyświetlany w menu. Należy pamiętać, że niektóre kolumny nie będą działać w innych trybach gry.",
            col_none = "Nic",
            col_nickname = "Nazwa",
            col_job = "Praca",
			col_role = "Role", -- "Job" column for TTT
            col_rank = "Ranga",
            col_darkrpmoney = "Pieniądze",
            col_frags = "Zabójstwa",
            col_deaths = "Śmierci",
            col_time = "Czas",
            col_level = "Poziom",
			col_ttt_karma = "Karma",

        action_open_profile = "Profil",
        action_unmute_cl = "Włącz głos",
        action_mute_cl = "Wyłącz głos",
        action_copy_profile = "URL profilu",
        action_goto = "Goto",
        action_bring = "Bring",
        action_return = "Return",
        action_freeze = "Freeze",
        action_unfreeze = "Unfreeze",
        action_copy_steamid = "Kopiuj SteamID",
        action_copy_steamid64 = "Kopiuj SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
        search_placeholder = "Nazwa / SteamID",
        sort_ascending = "Rosnąco",
        sort_descending = "Malejąco",
        ping_postfix = "ms", --milliseconds
        copy_phrase = "Kopiuj",
        --(DONT CHANGE %s - The value is added in place of %s) 
        --When a player has > 10000 money, the value is divided by 1000 and this format is used.
        money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
        you_format = "%s (Ty)",
        friend_format = "%s (Znajomy)",
        button_settings = "Otowórz ustawienia",
        button_search = "Wyszukaj gracza",
        category_common = "Ogólne",
        category_admin = "Administracyjne",
        dots = "Dots", -- dots effect
        snow = "Snow",  -- snow effect
        none = "None", 
	},

	----------------------------
    --# BRAZILIAN PORTUGUESE #--
    ----------------------------
    --by https://www.gmodstore.com/users/metzy
    ["pt-br"] = {
        __name__ = "Português", --name in game
        __code__ = "BR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2
 
        --IN GAME SETTINGS
        s_tab_general = "Geral",
        s_logo_url_name = "URL do logo",
        s_logo_url_hint = "URL da imagem. Tamanho recomendado - 400x85 pixels",
        s_logo_w_name = "Largura do logo",
        s_logo_h_name = "Altura do logo",
        s_subtitle_name = "Subtítulo",
        s_subtitle_hint = "Campos disponíveis: {online}, {ping}, {time}, {nick}, {usergroup}",
        s_sizew_name = "Largura",
        s_timeformat_name = "Formato de hora",
        s_24h_format = "24 horas",
        s_12h_format = "12 horas",
        s_togglemode_name = "Modo de alternância",
        s_togglemode_desc = "O placar permanecerá aberto até que você pressione TAB novamente",
        s_multiopen_name = "Múltiplas aberturas",
        s_multiopen_desc = "Permite abrir várias janelas ao mesmo tempo nos painéis de jogadores",
        s_mouseinteraction_name = "Interação com efeito",
        s_mouseinteraction_desc = "Interação do mouse com partículas de fundo. Custa cerca de 5-10 fps",
        s_default_sort_name = "Ordenação padrão",
        s_sort_direction_name = "Direção da ordenação",
        s_merge_jobs_name = "Agrupar cargos",
        s_merge_jobs_desc = "Agrupar cargos em categorias",
        s_interval_name = "Intervalo",
        s_rounding_name = "Arredondamento",
        s_animate_name = "Animação",
        s_draw_blur_name = "Desfoque de fundo",
        s_admin_mod_name = "Módulo de Administração",
        s_admin_mod_desc = "Selecione o módulo de administração instalado no seu servidor",
        s_effect_name = "Efeito de fundo",
 
 
        s_tab_ranks = "Cargos",
        s_rank_name = "Cargo",
        s_rank_desc = "Adicionar nova configuração de grupo de usuário",
        s_rank_hint = "Digite o nome exato do grupo de usuário / SteamID",
        form_rank_draw = "Exibir",
        form_rank_name = "Nome exibido",
        form_rank_color1 = "Cor do cargo 1",
        form_rank_color2 = "Cor do cargo 2",
        form_rank_glow = "Efeito de brilho",
        form_rank_admin_cmds = "Comandos de admin",
 
        s_tab_columns = "Colunas",
        s_columns_desc = "Este é um slot de coluna. Se definido como Nenhum, o slot é considerado vazio e não é exibido no menu. Algumas colunas podem não funcionar em outros modos de jogo.",
        col_none = "Nenhum",
        col_nickname = "Nome",
        col_job = "Trabalho",
        col_role = "Cargo", -- "Job" column for TTT
        col_rank = "Cargo",
        col_darkrpmoney = "Dinheiro",
        col_frags = "Abates",
        col_deaths = "Mortes",
        col_time = "Tempo",
        col_level = "Nível",
        col_ttt_karma = "Karma",
 
        action_open_profile = "Abrir perfil",
        action_unmute_cl = "Ativar voz",
        action_mute_cl = "Desativar voz",
        action_copy_profile = "Copiar URL Steam",
        action_goto = "Ir até",
        action_bring = "Trazer",
        action_return = "Retornar",
        action_freeze = "Congelar",
        action_unfreeze = "Descongelar",
        action_copy_steamid = "Copiar SteamID",
        action_copy_steamid64 = "Copiar SteamID64",
        action_kick = "Expulsar",
        action_ban = "Banir",
        action_spectate = "Espectar",
 
        enter_duration = "Digite a duração",
        enter_reason = "Digite o motivo",
        search_placeholder = "Nome / SteamID",
        sort_ascending = "Crescente",
        sort_descending = "Decrescente",
        ping_postfix = "ms", --milliseconds
        copy_phrase = "Copiar",
        --(DONT CHANGE %s - The value is added in place of %s) 
        --When a player has > 10000 money, the value is divided by 1000 and this format is used.
        money_format_k = "%smil", -- Money > 10.000
        money_format_m = "%smi", -- Money > 1.000.000
        money_format_b = "%sbi", -- Money > 1.000.000.000
        you_format = "%s (Você)",
        friend_format = "%s (Amigo)",
        button_settings = "Abrir configurações",
        button_search = "Pesquisar jogador",
        category_common = "Comum",
        category_admin = "Admin",
        dots = "Pontos", -- dots effect
        snow = "Neve", -- snow effect
        none = "Nenhum",
    },

	---------------
	--# Chinese #--
	---------------
	--by https://www.gmodstore.com/users/qwertyuiop
	["cn"] = { -- 游戏内语言代码
		__name__ = "Chinese", -- 游戏内显示的名称
		__code__ = "CN", -- 语言代码: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		-- 游戏内设置
		s_tab_general = "常规",
			s_logo_url_name = "Logo链接",
			s_logo_url_hint = "图片URL。推荐尺寸 - 400x85像素",
			s_logo_w_name = "Logo宽度",
			s_logo_h_name = "Logo高度",
			s_subtitle_name = "副标题",
			s_subtitle_hint = "可用字段: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "宽度",
			s_timeformat_name = "时间格式",
			s_24h_format = "24小时制",
			s_12h_format = "12小时制",
			s_togglemode_name = "切换模式",
			s_togglemode_desc = "记分牌将保持打开状态直到再次按下TAB键",
			s_multiopen_name = "多开窗口",
			s_multiopen_desc = "允许在玩家面板中同时打开多个窗口",
			s_mouseinteraction_name = "特效交互",
			s_mouseinteraction_desc = "允许鼠标与背景粒子交互。约消耗5-10帧",
			s_default_sort_name = "默认排序",
			s_sort_direction_name = "排序方向",
			s_merge_jobs_name = "合并职业",
			s_merge_jobs_desc = "将职业合并到分类中",
			s_interval_name = "间隔",
			s_rounding_name = "圆角",
			s_animate_name = "动画效果",
			s_draw_blur_name = "背景模糊",
			s_admin_mod_name = "管理插件",
			s_admin_mod_desc = "选择服务器安装的管理插件",
			s_effect_name = "背景特效",

		s_tab_ranks = "等级",
			s_rank_name = "等级",
			s_rank_desc = "添加新用户组等级配置",
			s_rank_hint = "在此输入用户组/SteamID的精确名称",
			form_rank_draw = "显示",
			form_rank_name = "显示名称",
			form_rank_color1 = "等级颜色1",
			form_rank_color2 = "等级颜色2",
			form_rank_glow = "发光效果",
			form_rank_admin_cmds = "管理员命令",

		s_tab_columns = "列设置",
			s_columns_desc = "这是列槽位。设为'无'时该槽位不显示。注意：部分列在其他游戏模式中可能无效。",
			col_none = "无",
			col_nickname = "昵称",
			col_job = "职业",
			col_role = "角色", -- TTT模式的"职业"列
			col_rank = "等级",
			col_darkrpmoney = "金钱",
			col_frags = "击杀",
			col_deaths = "死亡",
			col_time = "时间",
			col_level = "等级",
			col_ttt_karma = "人品值",

		action_open_profile = "打开资料",
		action_unmute_cl = "启用语音",
		action_mute_cl = "禁用语音",
		action_copy_profile = "复制Steam链接",
		action_goto = "传送至",
		action_bring = "传送过来",
		action_return = "返回",
		action_freeze = "冻结",
		action_unfreeze = "解冻",
		action_copy_steamid = "复制SteamID",
		action_copy_steamid64 = "复制SteamID64",
		action_kick = "踢出",
		action_ban = "封禁",
		action_spectate = "旁观",
		
		enter_duration = "输入时长",
		enter_reason = "输入原因",
		search_placeholder = "昵称 / SteamID",
		sort_ascending = "升序",
		sort_descending = "降序",
		ping_postfix = "ms", --毫秒
		copy_phrase = "复制",
		--(请勿修改 %s - 该值将替换%s位置) 
		--玩家金钱>10000时，除以1000并使用此格式
		money_format_k = "%s千", -- 金钱 > 10,000
		money_format_m = "%s百万",  -- 金钱 > 1,000,000
		money_format_b = "%s十亿",  -- 金钱 > 1,000,000,000
		you_format = "%s (你)",
		friend_format = "%s (好友)",
		button_settings = "打开设置",
		button_search = "搜索玩家",
		category_common = "常用",
		category_admin = "管理",
		dots = "点状", -- 点状特效
		snow = "雪花",  -- 雪特效
		none = "无",
	},

}

escore2.addon:RegisterLanguages(langs)

-- if GetConVar("gmod_language") not in languages table, sets this language
escore2.addon:SetDefaultLanguage("en")


--Dont edit this
if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/config/es2_meta.lua",[=[
escore2.addon = esclib:Addon("escore2")
escore2.addon:SetName("escoreboard2")
escore2.addon:SetBranch("release")
escore2.addon:SetVersion("1.1.6")
escore2.addon:SetDescription("Reimagined scoreboard for Gmod")
escore2.addon:SetColor(Color(255,0,200))

if CLIENT then
	escore2.addon:SetThumbnail(escore2:GetMaterial("escore2_logo.png"))
end]=])
A("addons/gms_escore2/lua/","escore2/config/es2_themes.lua",[=[
local skin = {}
skin.name = "Dark"
skin.color = Color(13,13,13)
skin.colors = {}
skin.colors.main = {
	bg = Color(26, 27, 30, 200),
	bg2 = Color(26, 27, 30, 200),
	text = Color(255,255,255),
	icon = Color(210,170,220),
	text_hover = Color(206, 169, 255),
	sub_title = Color(233,233,233),
}
skin.colors.player = {
	bg = Color(26, 27, 30, 230),
	bg_hover = Color(43, 40, 47),
	bg2 = Color(26, 27, 30),
	text = Color(220,220,220),
	text_hover = Color(255,255,255),
	text_gray = Color(150, 150, 152),
	money = Color(80, 255, 140),
	me = Color(255, 240, 105),
	friend = Color(172, 255, 214),
	time = Color(80, 220, 255),
}
skin.colors.ping = {
	bg = Color(100,100,100),
	text = Color(120,120,120),
	good = Color(80, 255, 140),
	medium = Color(255,255,0),
	bad = Color(255,30,0)
}
skin.colors.search = {
	bg = Color(26, 27, 30, 230),
	text = Color(255,255,255),
	text_gray = Color(150,150,150),
	highlight = Color(80, 255, 140),
}

escore2.addon:RegisterSkin("dark", skin)
escore2.addon:SetDefaultSkin("dark")]=])
A("addons/gms_escore2/lua/","escore2/core/common/es2_button_meta.lua",[=[
escore2.bottom_buttons = escore2.bottom_buttons or {}
escore2.actions = escore2.actions or {}


--Useful function
local function checktype(val, lua_type)
    if isfunction(lua_type) then
        if not lua_type(val) then 
            error("Customcheck failed. Maybe wrong lua type provided?")
        end
    elseif type(val) ~= lua_type then
        error("Wrong lua type or value is empty")
    end
end

local accessor_fn = function(tbl, key, name, default_val, lua_type)
    if lua_type and default_val ~= nil then 
        checktype(default_val, lua_type)
    end
    tbl[key] = default_val
    
    local set_name = string.format("Set%s", name)
    local get_name = string.format("Get%s", name)
    tbl[set_name] = function(self, val)
        if lua_type and val ~= nil then
            checktype(val, lua_type)
        end
        self[key] = val
        return self
    end
    tbl[get_name] = function(self, val)
        return self[key]
    end
end

local function color_check(val)
    if val == nil then return true end
    return IsColor(val) 
end


---------------------------
--# BOTTOM BUTTONS META #--
---------------------------
local BOTTOM_BUTTONS_META = {}
BOTTOM_BUTTONS_META.__index = BOTTOM_BUTTONS_META
local errorMat = Material("error")
local empty_fn = function() end --empty function

BOTTOM_BUTTONS_META.icon = errorMat
BOTTOM_BUTTONS_META.OnClick = empty_fn --to replace
BOTTOM_BUTTONS_META.position = 1000
BOTTOM_BUTTONS_META.color = Color(255,255,255)
BOTTOM_BUTTONS_META.hover_color = Color(255,255,255)

function BOTTOM_BUTTONS_META:SetIcon(material)
    self.icon = material
    return self
end

function BOTTOM_BUTTONS_META:SetIconURL(url)
    self.icon = errorMat

    escore2.addon:DownloadMaterial(url, -- AddonMeta:DownloadMaterial(url, on_succ, on_err, retry_count, additional_path)
        function(material)
            self.icon = material
        end,
        function(errMsg)
            --nothing todo
        end
    )

    return self
end

function BOTTOM_BUTTONS_META:SetIconColor(r,g,b,a)
    self.color = Color(r,g,b,a)
end

function BOTTOM_BUTTONS_META:SetIconHoverColor(r,g,b,a)
    self.hover_color = Color(r,g,b,a)
end


function BOTTOM_BUTTONS_META:SetName(name)
    self.name = name
    return self
end

function BOTTOM_BUTTONS_META:SetTranslatedName(translate_key)
    self:SetName(escore2.addon:Translate(translate_key))
    return self
end

function BOTTOM_BUTTONS_META:SetPosition(pos)
    self.position = pos
    return self
end


function escore2:NewBottomButton(name)
    local new_btn = {}

    setmetatable(new_btn, BOTTOM_BUTTONS_META)
    new_btn:SetName(name)
    self.bottom_buttons[name] = new_btn

    return new_btn
end

function escore2:GetBottomButtons()
    return self.bottom_buttons
end

function escore2:GetBottomButton(name)
    return self.bottom_buttons[name]
end


---------------------------
--# ACTION BUTTONS META #--
---------------------------
--category meta
local ACTION_CATEGORY_META = {}
ACTION_CATEGORY_META.__index = ACTION_CATEGORY_META
accessor_fn(ACTION_CATEGORY_META, "name", "Name")
accessor_fn(ACTION_CATEGORY_META, "name_tr", "NameTranslateKey")
accessor_fn(ACTION_CATEGORY_META, "check_func", "CheckFunc", empty_fn, "function")
accessor_fn(ACTION_CATEGORY_META, "color", "Color", Color(150,150,150), color_check)
accessor_fn(ACTION_CATEGORY_META, "position", "Position", 1, "number")

function ACTION_CATEGORY_META:GetButtons()
    return self.buttons
end

function ACTION_CATEGORY_META:GetButtonCount()
    return #self.buttons
end


--button meta
local ACTION_BUTTON_META = {}
ACTION_BUTTON_META.__index = ACTION_BUTTON_META
accessor_fn(ACTION_BUTTON_META, "name", "Name")
accessor_fn(ACTION_BUTTON_META, "name_tr", "NameTranslateKey")
accessor_fn(ACTION_BUTTON_META, "init_func", "InitFunc", empty_fn, "function")
accessor_fn(ACTION_BUTTON_META, "func", "Func", empty_fn, "function")
accessor_fn(ACTION_BUTTON_META, "check_func", "CheckFunc", empty_fn, "function")
accessor_fn(ACTION_BUTTON_META, "icon", "Icon", nil, "IMaterial")
accessor_fn(ACTION_BUTTON_META, "color", "Color", nil, color_check)
accessor_fn(ACTION_BUTTON_META, "position", "Position", 1, "number")


--Add button to category
function ACTION_CATEGORY_META:AddButton(uid)
    local btn = {}
    setmetatable(btn, ACTION_BUTTON_META)
    btn:SetName(uid)
    btn:SetNameTranslateKey(uid)
    btn:SetPosition(self:GetButtonCount()+1)

    table.insert(self.buttons, btn)
    return btn
end


--Add new action button category
function escore2:NewActionButtonCategory(uid)
    local new_category = {}
    new_category.buttons = {}

    setmetatable(new_category, ACTION_CATEGORY_META)
    new_category:SetName(uid)
    new_category:SetNameTranslateKey(uid)
    self.actions[uid] = new_category

    return new_category
end

function escore2:GetActionCategories()
    return escore2.actions
end

function escore2:GetActionCategory(uid)
    return escore2.actions[uid]
end



--Lua refresh
if IsValid(escore2.bg) then escore2:Build() end]=])
A("addons/gms_escore2/lua/","escore2/core/common/es2_column_meta.lua",[=[
escore2.columns = escore2.columns or {}
escore2.columns.list = escore2.columns.list or {}
escore2.columns.width = escore2.columns.width or 1

local COLUMN_META = {}
COLUMN_META.__index = COLUMN_META

function COLUMN_META:SetName(name)
    self.column_name = name
end

function COLUMN_META:SetInitTopbarFunc(fn)
    self.init_topbar = fn
    return self
end

function COLUMN_META:InitTopbar(...)
    self.init_topbar(...)
end

function COLUMN_META:SetInitPlayerbarFunc(fn)
    self.init_playerbar = fn
    return self
end

function COLUMN_META:SetSortFunc(fn)
    self.sort_func = fn
    return self
end

function COLUMN_META:SetCategoryNameFunc(fn)
    self.category_name_func = fn
    return self
end

function COLUMN_META:GetCategoryNameFunc()
    return self.category_name_func
end

function COLUMN_META:SetInitCategoryFunc(fn)
    self.init_category_func = fn
    return self
end

function COLUMN_META:GetInitCategoryFunc(fn)
    return self.init_category_func
end

function COLUMN_META:SetCustomCheckFunc(fn)
    self.custom_check = fn
    return self
end

function COLUMN_META:SetFixedWide(width)
    self.fixed_width = true
    self.width = width
end

function COLUMN_META:GetWide()
    if not self.width then error("Column sizes not calculated! Do it with escore2:CalculateColumnWidths() before calling this function.") end
    return self.width
end

--ONLY AFFECTS ICON!!! YOU MUST EDIT YOUR SORT FUNCTION
function COLUMN_META:SetInversedSort(bol)
    self.inversed_sort = bol
end

function COLUMN_META:SetIcon(icon_mat)
    self.icon = icon_mat
end


function escore2:NewColumn(name, parent_classname)
    local new_column = {}
    setmetatable(new_column, COLUMN_META)

    if self.columns.list[parent_classname] then
        --lets copy parent panel
        esclib:SafeMerge(new_column, self.columns.list[parent_classname], true)
    else
        new_column:SetName(name)
    end

    new_column.name = name
    self.columns.list[name] = new_column

    return new_column
end

function escore2:GetAllColumns()
    return self.columns.list
end

function escore2:GetColumn(name)
    return self.columns.list[name]
end

function escore2:GetAvailableColumns()
    local columns = {}
	for i = 1, escore2.column_count do
		local val = escore2.addon:GetVar("col"..i)
		if istable(val) and val[1] ~= "col_none" then
            val = val[1]
			local col_value = escore2:GetColumn(val)
			if not col_value then continue end

			if col_value.custom_check(col_value) ~= true then
				print("[escore2] Column "..val.." custom check returned False. Maybe column isn't compatible with your server!")
				continue 
			end

			table.insert(columns, val)
		end
	end
    table.insert(columns, "col_buttons") --by default
    return columns
end

function escore2:CalculateColumnWidths()

    local width = 1
    local count = 0
    local cols = escore2:GetAvailableColumns()
    for _,col_name in pairs(escore2:GetAvailableColumns()) do
        local col = escore2:GetColumn(col_name)
        if not col.fixed_width then
            count = count + 1
        else
            width = width - col.width
        end
    end
    if width <= 0 then
        esclib.print("[escore2][warning] The width of the columns is out of bounds.")
    end

    local single_width = width / count
    for _,col_name in pairs(escore2:GetAvailableColumns()) do
        local col = escore2:GetColumn(col_name)
        if not col.fixed_width then
            col.width = single_width
        end
    end

    escore2.columns.width = width
end

if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/core/common/es2_sort_meta.lua",[=[
local convert_from_cfg = {
    ["sort_ascending"] = "ascending",
    ["sort_descending"] = "descending"
}

function escore2:SetSortFunc(fn)
    self.sort_fn = fn
    self:SortPanels()
end

function escore2:SortByCol(column_name)
    if not self.sorts[column_name] then
        column_name = "col_nickname"
    end

    if self.sort_column ~= column_name then
        self.sort_column = column_name
        self.sort_order = convert_from_cfg[self.addon:GetVar("default_sort_direction")[1]] or "ascending"
    else
        self.sort_order = (self.sort_order == "ascending") and "descending" or "ascending"
    end

    self:SetSortFunc(self.sorts[self.sort_column])
end

-- SUNSET PERF 22/12/2026 : demandes regroupées, une seule fois à l'image suivante
function escore2:QueueSort()
    if self.sort_queued then return end
    self.sort_queued = true
    timer.Simple(0, function()
        escore2.sort_queued = false
        if escore2:IsValid() then escore2:SortPanels() end
    end)
end

function escore2:QueueUpdate()
    if self.update_queued then return end
    self.update_queued = true
    timer.Simple(0, function()
        escore2.update_queued = false
        if escore2:IsValid() then escore2:Update() end
    end)
end

-- Distance entre la recherche et un pseudo, gardée tant que le texte cherché ne change pas
-- (avant : recalculée 2 fois à chaque comparaison du tri)
local dist_text, dist_cache
function escore2:SearchDistance(nick)
    if dist_text ~= self.search_text then
        dist_text, dist_cache = self.search_text, {}
    end
    local d = dist_cache[nick]
    if not d then
        d = esclib.text.distance(dist_text, nick)
        dist_cache[nick] = d
    end
    return d
end

function escore2:SortPanels()
    local player_base_panel = self.player_base_panel
    if not IsValid(player_base_panel) then return end

    -- SUNSET PERF 22/12/2026 : menu fermé (connexion d'un joueur...) : trié à la prochaine ouverture
    if not IsValid(self.bg) or not self.bg:IsVisible() then
        self.sort_dirty = true
        return
    end
    self.sort_dirty = false

    -- Lignes des joueurs partis (menu fermé, elles ne se retirent pas seules) : le tri échouerait
    local ply_child = player_base_panel.ply_child
    for i = #ply_child, 1, -1 do
        local pnl = ply_child[i]
        if not IsValid(pnl) or not IsValid(pnl:GetPlayer()) then table.remove(ply_child, i) end
    end

    local inverse = (self.sort_order ~= "ascending")
    local succ, err = pcall(function() 
        table.sort(player_base_panel.ply_child, function(a, b)
            a = a:GetPlayer()
            b = b:GetPlayer()
            return self.sort_fn(a, b, inverse)
        end)
    end)
    if err then
        print("[escoreboard2] Warning: sort function was bad. Error: "..(err or ""))
    end
    self:Update()
end

function escore2:InitSorts()
    escore2.sorts = {}

    self.sorts["col_nickname"] = function(ply1, ply2, inverse)
        if escore2.search_text ~= "" then
            --levenshtein distance
            local d1 = escore2:SearchDistance(ply1:Nick())
            local d2 = escore2:SearchDistance(ply2:Nick())
    
            if d1 ~= d2 then
                return d1 > d2
            end
        end

        if inverse then
            return ply1:Nick() > ply2:Nick()
        else
            return ply1:Nick() < ply2:Nick()
        end
    end

    local columns = self:GetAvailableColumns()
    for _, column_name in ipairs(columns) do
        local column = self:GetColumn(column_name)
        if column and isfunction(column.sort_func) then
            self.sorts[column_name] = column.sort_func
        end
    end

    self.default_sort = self.addon:GetVar("default_sort")[1] or "col_nickname"
    self.sort_column = nil
    self.sort_order = convert_from_cfg[self.addon:GetVar("default_sort_direction")[1]] or "ascending"
    self.sort_fn = nil

    self:SortByCol(self.default_sort)
    -- self:SetSortFunc(self.sorts[self.sort_column])

    -- self:SortByCol(self.sort_column)
end

function escore2:GetSortColumn()
    return self.sort_column
end


if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])

