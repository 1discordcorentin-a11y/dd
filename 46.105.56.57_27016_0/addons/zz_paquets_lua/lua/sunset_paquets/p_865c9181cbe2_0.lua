-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_865c9181cbe2.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_echat/lua/","echat/vgui/echat_choicelist.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.clr = echat.addon:GetColors()
    self.DropButton.Paint = self.PaintComboDownArrow

    self.TextColor = self.clr.main.text_gray
    self.TextColorHovered = self.clr.main.text
    self.BackgroundColor = self.clr.main.bg2
end

function PANEL:SetBackgroundColor(clr)
    self.BackgroundColor = clr
end

function PANEL:OpenMenu( pControlOpener )

    if ( pControlOpener && pControlOpener == self.TextEntry ) then
        return
    end

    -- Don't do anything if there aren't any options..
    if ( #self.Choices == 0 ) then return end

    -- If the menu still exists and hasn't been deleted
    -- then just close it and don't open a new one.
    if ( IsValid( self.Menu ) ) then
        self.Menu:Remove()
        self.Menu = nil
    end

    -- If we have a modal parent at some level, we gotta parent to that or our menu items are not gonna be selectable
    local parent = self
    while ( IsValid( parent ) && not parent:IsModal() ) do
        parent = parent:GetParent()
    end
    if ( not IsValid( parent ) ) then parent = self end

    self.Menu = vgui.Create("echat.menu", parent)
    self.Menu:SetWide(self:GetWide())

    if ( self:GetSortItems() ) then
        local sorted = {}
        for k, v in pairs( self.Choices ) do
            local val = tostring( v ) --tonumber( v ) || v -- This would make nicer number sorting, but SortedPairsByMemberValue doesn't seem to like number-string mixing
            if ( string.len( val ) > 1 && not tonumber( val ) && val:StartWith( "#" ) ) then val = language.GetPhrase( val:sub( 2 ) ) end
            table.insert( sorted, { id = k, data = v, label = val } )
        end
        for k, v in SortedPairsByMemberValue( sorted, "label" ) do
            local option = self.Menu:AddOption( v.data, function() self:ChooseOption( v.data, v.id ) end )
            option:SetFont(self:GetFont())
            option:SetTextColor(self:GetTextColor())
            if ( self.ChoiceIcons[ v.id ] ) then
                option:SetIcon( self.ChoiceIcons[ v.id ] )
            end
            if ( self.Spacers[ v.id ] ) then
                self.Menu:AddSpacer()
            end
        end
    else
        for k, v in pairs( self.Choices ) do
            local option = self.Menu:AddOption( v, function() self:ChooseOption( v, k ) end )
            option:SetFont(self:GetFont())
            option:SetTextColor(self:GetTextColor())
            if ( self.ChoiceIcons[ k ] ) then
                option:SetIcon( self.ChoiceIcons[ k ] )
            end
            if ( self.Spacers[ k ] ) then
                self.Menu:AddSpacer()
            end
        end
    end

    local x, y = self:LocalToScreen( 0, 0 )

    self.Menu:InvalidateLayout(true)
    self.Menu:SetMinimumWidth( self:GetWide() )
    self.Menu:Open( x, y-self.Menu:GetTall(), false, self )

    self:OnMenuOpened( self.Menu )

end

function PANEL:Paint(w, h)
    draw.RoundedBox(0, 0, 0, w, h, self.BackgroundColor)
end

function PANEL.PaintComboDownArrow( panel, w, h )

    if IsValid(panel.ComboBox.Menu) then
        --font dont need to be adapted
        draw.SimpleText("▼","es_echat_12_500",w*0.5,h*0.5, panel.ComboBox.clr.main.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText("▲","es_echat_12_500",w*0.5,h*0.5, panel.ComboBox.clr.main.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

end

vgui.Register("echat.choicelist", PANEL, "DComboBox")
]=])
A("addons/gms_echat/lua/","echat/vgui/echat_dmenu.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "m_bDeleteSelf",		"DeleteSelf" )
AccessorFunc( PANEL, "m_iMinimumWidth",		"MinimumWidth" )
AccessorFunc( PANEL, "m_bDrawColumn",		"DrawColumn" )
AccessorFunc( PANEL, "m_iMaxHeight",		"MaxHeight" )
AccessorFunc( PANEL, "m_FontName", "Font", FORCE_STRING)

AccessorFunc( PANEL, "m_pOpenSubMenu",		"OpenSubMenu" )

function PANEL:Init()
	self.clr = echat.addon:GetColors()

	self:SetIsMenu( true )
	self:SetPaintBackground( true )
	self:SetMinimumWidth( 100 )
	self:SetDrawOnTop( true )
	self:SetMaxHeight( ScrH() * 0.9 )
	self:SetDeleteSelf( true )
	self:SetFont(echat:AdaptiveFont("echat", 16, 500))
	self:SetScrollSpeed(10)

	self:GetVBar():SetColor(self.clr.main.scrollbar)

	self:SetPadding( 0 )

	-- Automatically remove this panel when menus are to be closed
	RegisterDermaMenuForClose( self )

end

function PANEL:SetFont(font)
	self.m_FontName = font
	self:SetFontInternal(font)
end

function PANEL:AddPanel( pnl )

	self:AddItem( pnl )
	pnl.ParentMenu = self

end

function PANEL:AddOption( strText, funcFunction )

	local pnl = vgui.Create( "echat.menu.option", self )
	pnl:SetMenu( self )
	pnl:SetText( strText )
	pnl:SetFont(self:GetFont())
	pnl:SetTextColor(self.clr.main.text)
	local bg_col = self.clr.main.bg2
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddCVar( strText, convar, on, off, funcFunction )

	local pnl = vgui.Create( "DMenuOptionCVar", self )
	pnl:SetMenu( self )
	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	pnl:SetConVar( convar )
	pnl:SetValueOn( on )
	pnl:SetValueOff( off )

	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSpacer( strText, funcFunction )

	local pnl = vgui.Create( "DPanel", self )
	pnl.Paint = function( p, w, h )
		derma.SkinHook( "Paint", "MenuSpacer", p, w, h )
	end

	pnl:SetTall( 1 )
	self:AddPanel( pnl )

	return pnl

end

function PANEL:AddSubMenu( strText, funcFunction )

	local pnl = vgui.Create( "DMenuOption", self )
	local SubMenu = pnl:AddSubMenu( strText, funcFunction )

	pnl:SetText( strText )
	if ( funcFunction ) then pnl.DoClick = funcFunction end

	self:AddPanel( pnl )

	return SubMenu, pnl

end

function PANEL:Hide()

	local openmenu = self:GetOpenSubMenu()
	if ( openmenu ) then
		openmenu:Hide()
	end

	self:SetVisible( false )
	self:SetOpenSubMenu( nil )

end

function PANEL:OnClose()
	--for rewrite
end

function PANEL:Close()
	self:OnClose()
	self:Remove()
end

function PANEL:OpenSubMenu( item, menu )

	-- Do we already have a menu open?
	local openmenu = self:GetOpenSubMenu()
	if ( IsValid( openmenu ) && openmenu:IsVisible() ) then

		-- Don't open it again!
		if ( menu && openmenu == menu ) then return end

		-- Close it!
		self:CloseSubMenu( openmenu )

	end

	if ( not IsValid( menu ) ) then return end

	local x, y = item:LocalToScreen( self:GetWide(), 0 )
	menu:Open( x - 3, y, false, item )

	self:SetOpenSubMenu( menu )

end

function PANEL:CloseSubMenu( menu )

	menu:Hide()
	self:SetOpenSubMenu( nil )

end

function PANEL:Paint( w, h )
	if ( not self:GetPaintBackground() ) then return end

	draw.RoundedBoxEx(8,0,0,w,h-1,self.clr.main.bg, true, true, false, false)

	return true
end

function PANEL:ChildCount()
	return #self:GetCanvas():GetChildren()
end

function PANEL:GetChild( num )
	return self:GetCanvas():GetChildren()[ num ]
end

function PANEL:PerformLayout( w, h )

	local w = self:GetMinimumWidth()

	-- Find the widest one
	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do

		pnl:InvalidateLayout( true )
		w = math.max( w, pnl:GetWide() )

	end

	self:SetWide( w )

	local y = 2 -- for padding

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do

		pnl:SetWide( w )
		pnl:SetPos( 2, y )
		pnl:InvalidateLayout( true )

		y = y + pnl:GetTall()+2

	end

	y = math.min( y, self:GetMaxHeight() )

	self:SetTall( y )

	derma.SkinHook( "Layout", "Menu", self )

	DScrollPanel.PerformLayout( self, w, h )

end

--[[---------------------------------------------------------
	Open - Opens the menu.
	x and y are optional, if they're not provided the menu
		will appear at the cursor.
-----------------------------------------------------------]]
function PANEL:Open( x, y, skipanimation, ownerpanel )

	RegisterDermaMenuForClose( self )

	local maunal = x && y

	x = x or gui.MouseX()
	y = y or gui.MouseY()

	local OwnerHeight = 0
	local OwnerWidth = 0

	if ( ownerpanel ) then
		OwnerWidth, OwnerHeight = ownerpanel:GetSize()
	end

	self:InvalidateLayout( true )

	local w = self:GetWide()
	local h = self:GetTall()

	self:SetSize( w, h )

	if ( y + h > ScrH() ) then y = ( ( maunal && ScrH() ) or ( y + OwnerHeight ) ) - h end
	if ( x + w > ScrW() ) then x = ( ( maunal && ScrW() ) or x ) - w end
	if ( y < 1 ) then y = 1 end
	if ( x < 1 ) then x = 1 end

	local p = self:GetParent()
	if ( IsValid( p ) && p:IsModal() ) then
		-- Can't popup while we are parented to a modal panel
		-- We will end up behind the modal panel in that case

		x, y = p:ScreenToLocal( x, y )

		-- We have to reclamp the values
		if ( y + h > p:GetTall() ) then y = p:GetTall() - h end
		if ( x + w > p:GetWide() ) then x = p:GetWide() - w end
		if ( y < 1 ) then y = 1 end
		if ( x < 1 ) then x = 1 end

		self:SetPos( x, y )
	else
		self:SetPos( x, y )

		-- Popup!
		self:MakePopup()
	end

	-- Make sure it's visible!
	self:SetVisible( true )

	self:SetAlpha(0)
	self:AlphaTo(255, 0.1)

	-- Keep the mouse active while the menu is visible.
	self:SetKeyboardInputEnabled( false )

end

--
-- Called by DMenuOption
--
function PANEL:OptionSelectedInternal( option )

	self:OptionSelected( option, option:GetText() )

end

function PANEL:OptionSelected( option, text )

	-- For override

end

function PANEL:ClearHighlights()

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do
		pnl.Highlight = nil
	end

end

function PANEL:HighlightItem( item )

	for k, pnl in ipairs( self:GetCanvas():GetChildren() ) do
		if ( pnl == item ) then
			pnl.Highlight = true
		end
	end

end

vgui.Register("echat.menu", PANEL, "esclib.scrollpanel")]=])
A("addons/gms_echat/lua/","echat/vgui/echat_dmenu_option.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "description", "Description" )
AccessorFunc( PANEL, "args", "Args" )
AccessorFunc( PANEL, "m_pMenu", "Menu" )
AccessorFunc( PANEL, "m_bChecked", "Checked" )
AccessorFunc( PANEL, "m_bCheckable", "IsCheckable" )

function PANEL:Init()
	self.clr = echat.addon:GetColors()
	
	self:SetContentAlignment( 4 )
	self:SetTextInset( 10, 0 ) -- Room for icon on left
	self:SetChecked( false )
	self:SetDescription("")
	self:SetArgs({})

	self.icon = nil
	self.text_width = ""
	self.internal_text = ""
	self.icon_color = Color(255,255,255)

	self:SetText("") --disable drawing of dlabel
	function self:SetText(text) --replace
		self.internal_text = text
		local tw, th = esclib.util:TextSize(self:GetText(),self:GetFont())
		self.text_width = tw
	end

	local old_setfont = self.SetFont
	function self:SetFont(font)
		old_setfont(self,font)
		local tw, th = esclib.util:TextSize(self:GetText(),self:GetFont())
		self.text_width = tw
	end
end

function PANEL:GetFullWide()
	local offset = 10
	if self:HasIcon() then
		offset = 25
	end
	local tw, th = esclib.util:TextSize(self:GetDescription() or "",self:GetFont())
	return self.text_width + offset + tw
end

function PANEL:GetText()
	return self.internal_text
end

function PANEL:SetSubMenu( menu )
	self.SubMenu = menu

	if ( not IsValid( self.SubMenuArrow ) ) then
		self.SubMenuArrow = vgui.Create( "DPanel", self )
		self.SubMenuArrow.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "MenuRightArrow", panel, w, h ) end

	end
end

function PANEL:AddSubMenu()
	local SubMenu = DermaMenu( true, self )
	SubMenu:SetVisible( false )
	SubMenu:SetParent( self )

	self:SetSubMenu( SubMenu )

	return SubMenu
end

function PANEL:OnCursorEntered()
	if ( IsValid( self.ParentMenu ) ) then
		self.ParentMenu:OpenSubMenu( self, self.SubMenu )
		return
	end

	self:GetParent():OpenSubMenu( self, self.SubMenu )

end

function PANEL:SetIcon(material, clr)
	self.icon = material
	if clr and IsColor(clr) then self.icon_color = clr end
end
function PANEL:SetIconColor(clr)
	self.icon_color = clr
end

function PANEL:OnCursorExited()

end

function PANEL:HasIcon()
	return self.icon ~= nil
end

function PANEL:Paint( w, h )
	local parent = self:GetMenu()
	local scroll = parent:GetVBar():GetScroll()
	local y = self:GetY()

	if y-parent:GetTall() > scroll then return end

	local offset_x = 10
	if self.Highlight || self:IsHovered() then
		draw.RoundedBox(8,0,0,w,h,self.clr.main.button_hover)
	end
	if self:HasIcon() then
		offset_x = 35
		esclib.draw:MaterialCentered(h*0.6, h*0.5,h*0.3, self.icon_color, self.icon)
	end

	local font = self:GetFont()
	local text = self:GetText()
	draw.SimpleText(text, font, offset_x, h*0.5, self.clr.main.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local args = self:GetArgs()
	if args then
		local off_x, _ = esclib.util:TextSize(text, font)
		offset_x = offset_x + off_x + 5
		for _, v in ipairs(args) do
			draw.SimpleText(v, font, offset_x, h*0.5, self.clr.main.text_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local tw, _ = esclib.util:TextSize(v, font)
			offset_x = offset_x + tw + 5
		
		end
	end

	local desc = esclib.util:TextCut(self:GetDescription(),font,w-(offset_x+self.text_width)-25,"...")
	draw.SimpleText(desc,font, w-5, h*0.5, self.clr.main.text_gray, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:OnMousePressed( mousecode )
	self.m_MenuClicking = true
	DButton.OnMousePressed( self, mousecode )
end

function PANEL:OnMouseReleased( mousecode )
	DButton.OnMouseReleased( self, mousecode )
	if ( self.m_MenuClicking && mousecode == MOUSE_LEFT ) then
		self.m_MenuClicking = false
		CloseDermaMenus()
	end
end

function PANEL:DoRightClick()
	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end
end

function PANEL:DoClickInternal()
	if ( self:GetIsCheckable() ) then
		self:ToggleCheck()
	end

	if ( self.m_pMenu ) then
		self.m_pMenu:OptionSelectedInternal( self )
	end
end

function PANEL:ToggleCheck()
	self:SetChecked( not self:GetChecked() )
	self:OnChecked( self:GetChecked() )
end

function PANEL:OnChecked( b )
	
end

function PANEL:PerformLayout( w, h )
	self:SizeToContents()
	local adasize_30 = echat:AdaptiveSize(30)
	local adasize_15 = echat:AdaptiveSize(15)
	self:SetWide( self:GetWide() + adasize_30 )

	local w = math.max( self:GetParent():GetWide(), self:GetWide() )

	self:SetSize( w, adasize_30 )

	if ( IsValid( self.SubMenuArrow ) ) then

		self.SubMenuArrow:SetSize( adasize_15, adasize_15 )
		self.SubMenuArrow:CenterVertical()
		self.SubMenuArrow:AlignRight( 4 )

	end

	DButton.PerformLayout( self, w, h )
end

vgui.Register("echat.menu.option", PANEL, "DButton")]=])
A("addons/gms_echat/lua/","echat/vgui/echat_richtext.lua",[=[
local clamp = math.Clamp
local max, min = math.max, math.min
local random = math.random

local shadow_clr = Color(0,0,0)
local mat_shadow_clr = Color(0,0,0, 200)


local function isPointInRect(x, y, rx, ry, rw, rh)
    return x >= rx and y >= ry and x < rx + rw and y < ry + rh
end

local function GetIndexFromX(text, font, x)
	local px = 0
	for i = 1, #text do
		surface.SetFont(font)
		local w = surface.GetTextSize(utf8.sub(text, i, i))
		if x >= px and x <= px + w then
		 	return i
		end
		px = px + w
	end
	return nil
end


local function GetOffsetFromX(text, font, x)
	local px = 0
	for i = 1, #text do
		surface.SetFont(font)
		local w = surface.GetTextSize(utf8.sub(text, i, i))
		if x >= px and x <= px + w then
		 	return px
		end
		px = px + w
	end
	return 0
end





-- rewrited https://github.com/Herover/fancytext
PANEL = {}
function PANEL:Init()
	local clr = echat.addon:GetColors()
	self.selection_color = clr.main.text_selection
	self.default_color = clr.main.text

	self:SetMouseInputEnabled(true)
	self.mx_start, self.my_start, self.mx_end, self.my_end = nil

	self.sepwide = 18	-- We cant run surface.GetTextSize if the panel is made too early

	self.should_draw = true
	self.lines = {}
	self.maxlines = false --false or number
	self.curwide = 0
	self.margin = 5
	self.line_space_y = echat.addon:GetVar("chat_spacey") or 1

  	self.maxwide = 0 --Max known curwide used
	
	self.fontInternal = nil
	self.font = echat:AdaptiveFont("echat", 16, 500)
	
	self.scroll = 0
	self.max_tall = 0
	
	self.pnlCanvas = vgui.Create( "Panel", self )
	-- self.pnlCanvas:SetCursor("beam")
	self.pnlCanvas.OnMousePressed = function( self, code ) self:GetParent():OnMousePressed( code ) end
	self.pnlCanvas:SetMouseInputEnabled( true )
	self.pnlCanvas.PerformLayout = function( pnl )
		self.pnlCanvas.VBar = self.vBar
		self.pnlCanvas.OnMouseReleased = function(pnl, code) self:OnMouseReleased(code) end
		-- self.pnlCanvas.Think = self.CanvasThink
		self:_PerformLayout()
		self:InvalidateParent()
	end

	-- Create the scroll bar
	self.VBar = vgui.Create( "esclib.scrollbar", self )
	self.VBar:Dock( RIGHT )
	self.VBar:SetSpeed(6)
	self.VBar:SetSoftness(0.1)
	self.VBar:SetColor(clr.main.accent)

	-- local me = self
	self.sel_start = nil 
	self.sel_end = nil
	self.selected = {}

	local selected = self.selected
	local lines = self.lines
	local sel_start = self.sel_start
	local sel_end = self.sel_end

	local spacer, ctall = surface.GetTextSize( " " )

	self.pnlCanvas.CalculateMaxTall = function(pnl)
		local liney = 0

		for l_n=1, #lines do
			local l_v = lines[l_n]

			local h = 0
			for i_n=1, #l_v do
				local i_v = l_v[i_n]
				if istable(i_v[2]) then
					h = max(h, (i_v[2].h or 0))
				end
			end

			liney = liney + h + self.line_space_y
		end

		return liney
	end

	self.pnlCanvas.Paint = function(pnl, width, height)
		table.Empty(selected)

		local has_selection = self.mx_start and self.my_start and self.mx_end and self.my_end

		if font then
			surface.SetFont( font )
		end

		local bg_col = nil
		local color = self.default_color
		local font = self.font
		local offsetX, offsetY = 0, 0
		local clickable_context = nil
		local selection_color = self.selection_color

		
		self.sepwide = spacer
		local liney = 0

		-- SUNSET PERF 22/12/2026 : lus une fois par peinture au lieu d'une fois par ligne et par mot
		local scroll, tall = self.VBar:GetScroll(), self:GetTall()
		local mx, my = pnl:ScreenToLocal(gui.MouseX(), gui.MouseY())

		for l_n=1, #lines do
			local l_v = lines[l_n]
			local lastx = 0
			local should_draw = ((liney+20 > scroll) and (liney < scroll + tall)) and self.should_draw

			local h = 0
			local w = 0

			for i_n=1, #l_v do
				local i_v = l_v[i_n]

				local is_selected, reversed = false
				if sel_start and sel_end then
					local start_line, end_line, start_pos, end_pos = sel_start.line, sel_end.line, sel_start.pos, sel_end.pos
				  
					--reverse if needed
					if start_line > end_line or (start_line == end_line and start_pos > end_pos) then
						start_line, end_line = end_line, start_line
						start_pos, end_pos = end_pos, start_pos
						reversed = true
					elseif (start_pos == end_pos) and (start_line == end_line) then
						if (sel_start.offset_i or 0) >= (sel_end.offset_i or 0) then
							reversed = true
						end
					end

					if (l_n >= start_line and l_n <= end_line) and
						((l_n ~= end_line or i_n <= end_pos) and (l_n ~= start_line or i_n >= start_pos)) then
						is_selected = true
					end
				end

				local is_startword = false
				local is_endword = false
				local text_type = i_v[1]

				if is_selected then
					is_startword = (sel_start.line == l_n and sel_start.pos == i_n)
					is_endword = (sel_end.line == l_n and sel_end.pos == i_n)
				end

				w = i_v[2].w or 0
				h = max(h, i_v[2].h or 0)


				-------------
				/// TYPES ///
				-------------
				if text_type == "text" and should_draw then

					if bg_col then
						draw.RoundedBox(0,lastx,liney,w,h,bg_col)
					end

					--draw selection
					if is_selected then
						if is_startword and is_endword then --if only one world
							if not reversed then
								local offset_start = sel_start.offset_x
								local offset_end = w - sel_end.offset_x
								draw.RoundedBox(0, lastx + offset_start, liney, w - offset_start - offset_end, h, selection_color)
							else
								local offset_start = sel_end.offset_x
								local offset_end = w - sel_start.offset_x
								draw.RoundedBox(0, lastx + offset_start, liney, w - offset_start - offset_end, h, selection_color)
							end
						elseif is_startword then
							if reversed then
								local offset = sel_start.offset_x
								draw.RoundedBox(0,lastx, liney, offset,h, selection_color)
							else
								local offset = sel_start.offset_x
								draw.RoundedBox(0,lastx+offset, liney, w-offset,h, selection_color)
							end
						elseif is_endword then
							if reversed then
								local offset = sel_end.offset_x
								draw.RoundedBox(0,lastx+offset, liney, w-offset,h, selection_color)
							else
								local offset = sel_end.offset_x
								draw.RoundedBox(0,lastx, liney, offset,h, selection_color)
							end
						else
							draw.RoundedBox(0,lastx, liney, w,h, selection_color)
						end
					end
					
					if ( (color.r + color.g + color.b)/3 > 50 ) then --draw shadow only for daaaaaaark colors
						self:PaintTextpart( i_v[2].text, font, lastx+1 + offsetX, liney+1 + offsetY, shadow_clr ) --shadow
					end
					self:PaintTextpart( i_v[2].text, font, lastx + offsetX, liney + offsetY, color)

				elseif (text_type == "image" or text_type == "emoji") and should_draw then
					if bg_col then
						draw.RoundedBox(0,lastx,liney,w,h,bg_col)
					end

					if is_selected then
						draw.RoundedBox(0,lastx, liney, w,h, selection_color)
					end

					surface.SetMaterial( i_v[2].mat )

					surface.SetDrawColor(mat_shadow_clr)
					surface.DrawTexturedRect( lastx + offsetX+1, liney + offsetY+1, i_v[2].w, i_v[2].h )

					surface.SetDrawColor(color)
					surface.DrawTexturedRect( lastx + offsetX, liney + offsetY, i_v[2].w, i_v[2].h )
				elseif text_type == "color" then
					color = i_v[2].clr
				elseif text_type == "rainbow" then
					color = HSVToColor(  ( (CurTime() * i_v[2].speed ) + i_v[2].offset) % 360, 1, 1 )
				elseif text_type == "shaking" then
					local value = i_v[2].speed
					if (value == 0) then
						offsetX = 0
						offsetY = 0
					else
						offsetX = random(-value, value)
						offsetY = random(-value, value)
					end
				elseif text_type == "font" then
					font = i_v[2]["font"]
				elseif text_type == "blank" or text_type == "gap" and should_draw then
					if bg_col and text_type ~= "gap" then
						draw.RoundedBox(0,lastx,liney,w,h,bg_col)
					end

					if is_selected and text_type ~= "gap" then
						draw.RoundedBox(0,lastx, liney, w,h, selection_color)
					end
				elseif text_type == "separator" and should_draw then
					if bg_col then
						draw.RoundedBox(0,lastx,liney,w,h,bg_col)
					end

					if is_selected then
						draw.RoundedBox(0,lastx, liney, w,h, selection_color)
					else
						draw.RoundedBox(0,lastx, liney+h*0.5 + offsetY-2, w-10, h*0.25, color)
					end

				elseif text_type == "panel" and should_draw then
					if bg_col then
						draw.RoundedBox(0,lastx,liney,w,h,bg_col)
					end

					if is_selected then
						draw.RoundedBox(0,lastx, liney, w,h, selection_color)
					end

					i_v[2].panel:SetPos( lastx, liney )
					i_v[2].panel:SetVisible( true )
				elseif text_type == "clickable" then
					if not i_v[2].fn then 
						clickable_context = nil 
					else
						clickable_context = {fn = i_v[2].fn, key=i_v[2].key}
					end
				elseif text_type == "bg_col" then
					bg_col = i_v[2].clr
				end
			


				-----------------------
				/// SELECTION LOGIC ///
				-----------------------
				-- if w and h then

				---- if you need to draw clickable_context then uncomment following:
				-- if should_draw and clickable_context and w and h then
				-- 	draw.RoundedBox(0, lastx, liney+h+2, w,1, selection_color)
				-- end
				
				if should_draw then

					if isPointInRect(mx, my, lastx, liney, w, h) then
						if clickable_context then
							pnl:SetCursor("hand")
							
							if self.lmb_clicked then
								clickable_context.fn(i_v)
								self.lmb_clicked = false
							end
						else
							pnl:SetCursor("beam")
						end
					end
						

					if has_selection then
						--if start point at element
						if isPointInRect(self.mx_start, self.my_start, lastx, liney, w, h) then
							if text_type == "text" then
								local ind = GetIndexFromX(i_v[2].text, font, self.mx_start-lastx)
								if not ind then continue end
								if not reversed then ind = ind - 1 end
								local subbed = utf8.sub(i_v[2].text, 1, ind)
								sel_start = {
									line=l_n,
									pos=i_n,
									offset_i=ind,
									offset_x=esclib.util.GetTextSize(subbed,font).w
								}
							else
								sel_start = {line=l_n,pos=i_n}
							end
						end

						--if end point at element
						if isPointInRect(self.mx_end, self.my_end, lastx, liney, w, h) then
							if text_type == "text" then --if text
								local ind = GetIndexFromX(i_v[2].text, font, self.mx_end-lastx)
								if not ind then continue end
								if reversed then ind = ind - 1 end
								local subbed = utf8.sub(i_v[2].text, 1, ind)
								sel_end = {
									line=l_n,
									pos=i_n,
									offset_i=ind,
									offset_x=esclib.util.GetTextSize(subbed,font).w
								}
							else
								sel_end = {line=l_n,pos=i_n}
							end
						end
					end
				end
				
				if not has_selection then
					--clear selection
					sel_start = nil
					sel_end = nil
				end

				-------------------------
				/// START / END WORDS ///
				-------------------------
				if is_selected then
					if is_startword and is_endword then
						local news_tbl = {}
						esclib:SafeMerge(news_tbl, i_v, true)
						news_tbl["data"] = {}
						news_tbl["data"]["start"] = sel_start
						news_tbl["data"]["end"] = sel_end
						news_tbl["data"]["is_start"] = true
						news_tbl["data"]["is_end"] = true
						news_tbl["data"]["reversed"] = reversed
						table.insert(selected, news_tbl)
					elseif is_startword then
						local news_tbl = {}
						esclib:SafeMerge(news_tbl, i_v, true)
						news_tbl["data"] = {}
						news_tbl["data"]["start"] = sel_start
						news_tbl["data"]["is_start"] = true
						news_tbl["data"]["reversed"] = not reversed
						table.insert(selected, news_tbl)
					elseif is_endword then
						local news_tbl = {}
						esclib:SafeMerge(news_tbl, i_v, true)
						news_tbl["data"] = {}
						news_tbl["data"]["end"] = sel_end
						news_tbl["data"]["is_end"] = true
						news_tbl["data"]["reversed"] = reversed
						table.insert(selected, news_tbl)
					else
						if istable(i_v[2]) then
							i_v[2].line = l_n
						end
						table.insert(selected, i_v)
					end
				end
				-- end

				lastx = lastx + w
				
			end

			liney = liney + h + self.line_space_y
		end
	end

end

function PANEL:DataToText(data)
	local l_v = data
	local i_v
	local result = ""
	for i_n=1, #l_v do
		i_v = l_v[i_n]
		local text_type = i_v[1]
		local value = i_v[2]
		prev_line = cur_line
		if text_type == "text" then
			if i_v["data"] ~= nil and (i_v["data"].is_start or i_v["data"].is_end) then
				local data = i_v["data"]

				if data.is_start and data.is_end then
					local is_reversed = data.reversed
					local text = value.text

					if is_reversed then
						text = utf8.sub(text, data["end"].offset_i+1, data["start"].offset_i)
					else --if not reversed
						text = utf8.sub(text, data["start"].offset_i+1, data["end"].offset_i)
					end

					result = result..text
				elseif data.is_start then
					local is_reversed = data.reversed
					local text = value.text

					data = data["start"]

					if is_reversed then
						text = utf8.sub(text, data.offset_i+1, -1)
					else
						text = utf8.sub(text, 1, data.offset_i)
					end

					result = result..text
				elseif data.is_end then
					local is_reversed = data.reversed
					local text = value.text

					data = data["end"]

					if is_reversed then
						text = utf8.sub(text, data.offset_i+1, -1)
					else
						text = utf8.sub(text, 1, data.offset_i)
					end

					result = result..text
				end
			else
				result = result..value.text
			end
		elseif text_type == "blank" then
			result = result.." "
		elseif text_type == "emoji" then
			result = result..":"..value.name..":"
		elseif text_type == "separator" or (text_type == "gap" and value.use_as_newline) then
			result = result.."\n"
		end
	end
	return result
end

function PANEL:SetMaximumLines(num)
	self.maxlines = num
end

function PANEL:GetSelectedText()
	if table.IsEmpty(self.selected) then return end
	return self:DataToText(self.selected)
end

function PANEL:GetText()
	local result = ""
	local l_n, l_v
	for l_n=1, #self.lines do
		l_v = self.lines[l_n]
		result = result .. self:DataToText(l_v)
	end
	return result
end

function PANEL:CopySelectedToClipboard(notify)
	local text = self:GetSelectedText()
	if text then
		SetClipboardText(text)
		self:ClearSelection()
		
		if notification and notify then
			notification.AddLegacy(echat.addon:Translate("copied_to_clipboard"), NOTIFY_GENERIC, 3)
			chat.PlaySound()
		end
	end
end

function PANEL:OnKeyCodePressed(code)
	if (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) and (code == KEY_C) then
		self:CopySelectedToClipboard(true)
	end
end

function PANEL:UpdateCanvasTall()
	local pnl = self:GetCanvas()
	local liney = pnl:CalculateMaxTall()
	if liney > self.max_tall then
		self.max_tall = liney
		pnl:SetTall(liney)
	end
end

--[[---------------------------------------------------------
   Name: SizeToContents
-----------------------------------------------------------]]
function PANEL:SizeToContents()
	self:SetSize( self.pnlCanvas:GetSize() )
end

function PANEL:GetVBar()
	return self.VBar
end

function PANEL:GetCanvas()
	return self.pnlCanvas
end

function PANEL:InnerWidth()

	return self:GetCanvas():GetWide()

end

function PANEL:GetContentWide()
  return self.maxwide
end

function PANEL:SetW(w)
  self:SetWide(w)
  self:GetCanvas():SetWide(w)
end

--[[---------------------------------------------------------
   Name: Rebuild
-----------------------------------------------------------]]
function PANEL:Rebuild()

	--self:GetCanvas():SizeToChildren( false, true )
		
	-- Although this behaviour isn't exactly implied, center vertically too
	if ( self.m_bNoSizing && self:GetCanvas():GetTall() < self:GetTall() ) then
		self:GetCanvas():SetPos( 0, (self:GetTall()-self:GetCanvas():GetTall()) * 0.5 )
	end
	
end

--[[---------------------------------------------------------
   Name: PerformLayout
-----------------------------------------------------------]]
function PANEL:_PerformLayout()

	self:UpdateCanvasTall()

	self.scroll = self.VBar:GetScroll()
	local vbarvisible = self.VBar:IsVisible()
	
	if self.PerformLayout then
		self:PerformLayout()
	end

	local Wide = self:GetWide()
	local YPos = 0

	self.pnlCanvas:SetTall( self.max_tall )

	
	self.VBar:SetUp( self:GetTall(), self.pnlCanvas:GetTall() )
	YPos = self.VBar:GetOffset()
	self.pnlCanvas:SetWide( Wide )
	
	self.VBar:SetScroll( self.scroll )
	self.VBar:SetVisible( vbarvisible )
end

--[[---------------------------------------------------------
   Name: OnMouseWheeled
-----------------------------------------------------------]]
function PANEL:OnMouseWheeled( dlta )
	if not self.VBar:IsEnabled() then return end
	return self.VBar:OnMouseWheeled( dlta )
end

--[[---------------------------------------------------------
   Name: OnVScroll
-----------------------------------------------------------]]
function PANEL:OnVScroll( iOffset )
	if self.max_tall < self:GetTall() then
		self.pnlCanvas:SetPos( 0, self:GetTall()-self.max_tall )
	else
		self.pnlCanvas:SetPos( 0, iOffset )
	end
	self.scroll = -iOffset
end

function PANEL:Clear()

	return self.pnlCanvas:Clear()

end

function PANEL:GotoTextEnd()
	self.VBar:SetScroll( self.pnlCanvas:GetTall()-self:GetTall() )
	self.scroll = self.VBar:GetScroll()
end

function PANEL:SetVerticalScrollbarEnabled( bool )
	self.VBar:SetEnabled( bool )
	self.VBar:SetVisible( bool )
end

function PANEL:SetFontInternal( font )
	self:InsertFontChange( font )
	self.fontInternal = font
end






---------------------------
/// ADDING CUSTOM ITEMS ///
---------------------------
function PANEL:AppendItem( item )
	if #self.lines == 0 then
		table.insert(self.lines, {})
	end

	if type(item) == "string" then
		return self:AppendText( item )
	end
	local wide = istable(item[2]) and item[2].w or 0
	if self.curwide + wide < self:GetWide() - self.margin*2 then
		--If above passes, theres enough room to add another word
		self.curwide = self.curwide + wide
		table.insert( self.lines[#self.lines], item )
		self.maxwide = max(self.curwide, self.maxwide)
	else
		--Otherwise add another line before inserting part
		if self.bGroupe then self:UpdateCanvasTall() end --hauteur maximale atteinte avant de retirer une ligne
		local spacing_line = {"gap", {w = self:GetWide() - (self.curwide+self.margin*2+5), h = 4, use_as_newline = true}}
		table.insert(self.lines[#self.lines], spacing_line)

		table.insert(self.lines, {})
		self.maxwide = max(self.curwide, self.maxwide)
		self.curwide = wide
		table.insert( self.lines[#self.lines], item )
	end

	if self.maxlines and #self.lines > self.maxlines then
		table.remove( self.lines, 1 )
	end
	
	if not self.bGroupe then self:_PerformLayout() end
end

function PANEL:AppendText( text )
    surface.SetFont( self.fontInternal and self.fontInternal or self.font )
	
	local function appendPart(part)
		local wide, tall = surface.GetTextSize(part)
		if part and (part ~= "") then
			self:AppendItem( {"text", {text = part, w = wide, h = tall}} )
		end
	end

	local function processLine(line)
		local parts = {}
		local currentPart = ""
		for i = 1, #line do
			local char = line:sub(i, i)
			local testPart = currentPart .. char
			local wide, _ = surface.GetTextSize(testPart)

			if char == " " then
				table.insert(parts, currentPart)
				currentPart = char
				continue
			end

			if (wide) <= (self.pnlCanvas:GetWide()-5) then
				currentPart = testPart
			else
				table.insert(parts, currentPart)
				currentPart = char
			end
		end
		table.insert(parts, currentPart)
		return parts
	end

	local etext = string.Explode("\n", text) -- Split newlines in sections

	for l, line in pairs(etext) do -- Loop lines
		local lineParts = processLine(line)

		for n, part in pairs(lineParts) do
			appendPart(part)
		end

		if l ~= #etext then -- Begin new line, except if it's the last line
			self:AppendEmptyToEnd(nil, false) --bool add \n to copied text
		end
	end

	self.maxwide = max(self.curwide, self.maxwide)
	if not self.bGroupe then self:_PerformLayout() end
end


function PANEL:AppendBlank(width)
	if not width then width = 4 end

	if self.fontInternal then
		surface.SetFont( self.fontInternal )
	else
		surface.SetFont( self.font )
	end
	local wide, tall = surface.GetTextSize( " " )

	self:AppendItem( {"blank", {w = width, h = tall}} )
end

function PANEL:AppendSeparator(height)
	if not height then height = 10 end
	self:AppendItem( {"separator", {w = self:GetWide(), h = height}} )
end

function PANEL:AppendEmptyLine(height)
	if not height then height = 4 end
	self:AppendItem( {"gap", {w = self:GetWide() - self.margin*2-5, h = height}} ) --gap is blank but with no selection
end

function PANEL:AppendEmptyToEnd(height, use_as_newline) --add empty space to the end of current width
	if not height then height = 4 end
	self:AppendItem( {"gap", {w = self:GetWide() - (self.curwide+self.margin*2+5), h = height, use_as_newline = use_as_newline}} ) --gap is blank but with no selection
end

function PANEL:AppendImage( w,h,mat )
	self:AppendItem( {"image", {w=w, h=h, mat=mat}} )
end

--echat functionality
function PANEL:AppendEmoji( name )
	local emojies = echat:GetEmojiTable()
	if not emojies[name] then
		self:AppendText(":"..name..":") 
		return 
	end

	local size = draw.GetFontHeight(self.font)
	self:AppendItem( {"emoji", {mat = emojies[name], name=name, w = size, h = size}} )
end

function PANEL:AppendPanel( pnl )
	if not IsValid(pnl) then return end
	pnl:SetParent( self.pnlCanvas )
	self.pnlCanvas:Add( pnl )
	self:AppendItem( {"panel", {w=pnl:GetWide(),h=pnl:GetTall(), panel=pnl}} )
end

function PANEL:InsertColorChange( r, g, b, a )
	local clr = color_white
	local clr = IsColor(r) and r or Color(r,g,b,a)

	self:AppendItem( {"color", {["clr"]= Color(r, g, b, a), ["w"] = 0, ["h"] = 0}} )
end

function PANEL:InsertBackgroundColorChange( r, g, b, a )
	if not r then
		self:AppendItem( {"bg_col", {["clr"]=nil, ["w"] = 0, ["h"] = 0}} )
		return
	end

	local clr = IsColor(r) and r or Color(r,g,b,a)
	self:AppendItem( {"bg_col", {["clr"]= clr, ["w"] = 0, ["h"] = 0}} )
end

--KEY: ONLY MOUSE_LEFT 
function PANEL:InsertClickable(fun, key)
	local key = key or MOUSE_LEFT
	if not isfunction(fun) then
		self:AppendItem( {"clickable", {["fn"]=nil, ["key"]=key, ["w"] = 0, ["h"] = 0}} )
		return
	end
	self:AppendItem( {"clickable", {["fn"]=fun, ["key"]=key, ["w"] = 0, ["h"] = 0}} )
end

--speed, offset
function PANEL:InsertRainbowEffect( speed, offset )
	local speed = speed or 75
	if not offset then
		offset = 10--math.random(0,255) --if you want to randomize different messages
	end
	
	self:AppendItem( {"rainbow", {speed=speed, offset = offset, w = 0, h = 0}} )
end

--expensive effect
function PANEL:AppendRainbowText( text, speed )
	local speed = speed or 100
	for i = 1, #text do
		self:InsertRainbowEffect(speed, -10*i)
		self:AppendText(text[i], true)
    end
end

function PANEL:InsertShakingEffect(speed) 
	local speed = speed or 0.5

	self:AppendItem( {"shaking", {["speed"]=speed, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:InsertFontChange( font )
	surface.SetFont( font )
	self.font = font
	self:AppendItem( {"font", {["font"]=font, ["w"] = 0, ["h"] = 0}} )
end

function PANEL:GetFont()
	return self.font
end

function PANEL:Paint( w, h ) --background painting
	--for override
end

function PANEL:PaintTextpart( text, font, x, y, colour )
	surface.SetFont( font )
	surface.SetTextPos( x, y )
	surface.SetTextColor( colour )
	surface.DrawText( text )
end

function PANEL:MouseAtPanel()
	local screenX, screenY = self:LocalToScreen( 0, 0 )
	local w,h = self:GetSize()
	local mx, my = gui.MousePos()

	return ((mx > screenX) && (mx < (screenX+w))) && ((my > screenY) && (my < (screenY+h)))
end


function PANEL:DoRightClick()
	--for override
end

function PANEL:OnMousePressed(code)
	if (code == MOUSE_RIGHT) then
		self:DoRightClick()
	end

	if self:MouseAtPanel() and (code == MOUSE_LEFT) then
		self:RequestFocus()
		self.selecting = true

		local scroll = self.VBar:GetScroll()
		local x,y = self:ScreenToLocal(gui.MouseX(),gui.MouseY())
		if self.max_tall < self:GetTall() then
			y = -(self:GetTall()- self.max_tall-y)
		else
			y = y + scroll
		end

		self.sel_start = nil
		self.sel_end = nil

		self.mx_start = x
		self.my_start = y
	end
end

--just drop all vars
function PANEL:ClearSelection()
	self.sel_start = nil
	self.sel_end = nil
	self.mx_start = nil
	self.my_start = nil
	self.mx_end = nil
	self.my_end = nil
end

function PANEL:OnMouseReleased(code)
	self.lmb_clicked = (code == MOUSE_LEFT)
	timer.Simple(0, function()
		self.lmb_clicked = false
	end)
	if self.selecting then self.selecting = false end
end

function PANEL:Think()
	if self.selecting then
		if not input.IsMouseDown(MOUSE_LEFT) and not self:MouseAtPanel() then
			self.selecting = false
			return
		end

		local scroll = self.VBar:GetScroll()
		local x,y = self:ScreenToLocal(gui.MouseX(),gui.MouseY())
		if self.max_tall < self:GetTall() then
			y = -(self:GetTall()- self.max_tall-y)
		else
			y = y + scroll
		end

		self.mx_end = x
		self.my_end = y

		if input.IsMouseDown(MOUSE_LEFT) then
			local screenX, screenY = self:LocalToScreen( 0, 0 )
			local w,h = self:GetSize()
			local mx, my = gui.MousePos()

			if ((mx > screenX) && (mx < (screenX+w))) && ((my < (screenY+10))) then
				local strenght = clamp(-0.5 * ((screenY+10) / (my or 1)), -1, 0)
				self.VBar:AddScroll( strenght )
			end

			if ((mx > screenX) && (mx < (screenX+w))) && ((my > (screenY+h-10))) then
				local strenght = clamp(0.7 * ((my or 1) / (screenY+h)), 0, 1)
				self.VBar:AddScroll( strenght )
			end
		end
	end
end

function PANEL:OnFocusChanged(gained)
	if not gained then
		self:ClearSelection()
	end
end


vgui.Register('echat.richtext', PANEL)]=])
A("addons/gms_echat/lua/","echat/vgui/echat_text_entry.lua",[=[
local min = math.min
local max = math.max
local clamp = math.Clamp

local PANEL = {}

AccessorFunc(PANEL, "autocompletetext", "AutoCompleteText")

function PANEL:Init()
	self.clr = echat.addon:GetColors()
	self:SetHistoryEnabled(true)
	-- self:SetFont(echat:AdaptiveFont("echat", 20, 500))

	self.check_cooldown = 0

	self.oldcaret = 0
	self.oldstart = 0 --selection
	self.oldend = 0

	self.scroll = 0
	self.caretX = 0
	self.selStartX = 0
	self.selEndX = 0

	self.padding_left = 10
	self.padding_right = 10

	self.blink = true
	self.next_blink = 0

	self.text_width = 0
	self.text_height = 0
	self.text_len = 0

	local old_fontchange = self.SetFont
	function self:SetFont(font)
		old_fontchange(self,font)
		-- self:SetFontInternal(font)
	end

	self:SetUpdateOnType(true)
end

function PANEL:Paint(w,h)
	draw.RoundedBox(6,0,0,w,h,self.clr.main.text_entry)
	self:DrawTextEntryText(self.clr.main.text, self.clr.main.text_selection, self.clr.main.text )
	self:DrawAutocompleteHint(w,h)
end

function PANEL:Think()
	local caret_pos = self:GetCaretPos()
	if caret_pos ~= self.oldcaret then
		self:CalculateScroll()
		self.oldcaret = caret_pos
	end

	local start, stop = self:GetSelectedTextRange()
	if (start ~= stop) and ((self.oldstart ~= start) or (self.oldend ~= stop)) then
		local w,h = self:GetSize()
		local text = self:GetText()
		surface.SetFont(self:GetFont())

		self.selStartX = surface.GetTextSize(eutf8.sub(text, 0, start-1)) - self.scroll
	    self.selEndX = surface.GetTextSize(eutf8.sub(text, 0, stop-1)) - self.scroll

		self.oldstart = start
		self.oldend = stop

		if self.selStartX > w then
            self.selStartX = w
        end
        if self.selEndX < 0 then
            self.selEndX = 0
        end
	end
end


function PANEL:DrawAutocompleteHint(w,h)
	local text = self:GetValue()
    local font = self:GetFont()
	local caret_pos = self:GetCaretPos()
	local autocomplete = self:GetAutoCompleteText()
    if autocomplete && (caret_pos == #text) then
    	local text_w, text_h = esclib.util:TextSize(text, font)
		draw.SimpleText(autocomplete, font, text_w+5,  self.text_height+1, self.clr.main.text_gray, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
end


--offset in px
function PANEL:GetCaretOffsetX()
	local pos = self:GetCaretPos()
	surface.SetFont(self:GetFont())
	local text = self:GetText()
	local tw, th = surface.GetTextSize(eutf8.sub(text,0,pos-1))
	local max_w, max_h = self:LocalToScreen(self:GetWide(),self:GetTall())
	return min(tw, max_w)
end

function PANEL:SendToChat()
	local text = self:GetText()

	if ( IsValid( self.Menu ) ) then
		self.Menu:Close()
		self:RequestFocus()
		return
	end

	self:FocusNext()
	self:OnEnter( self:GetText() )
	self.HistoryPos = 0

	if string.Trim( text ) ~= "" then -- if not empty string
		echat:SendMessageToServer(text)

		table.insert(self.History, text)

		timer.Simple(0,function() --gmod things
			if not IsValid(self) then return end
			self:SetText("")
		end)
	else
		timer.Simple(0,function() --gmod things
			if not IsValid(self) then return end
			self:SetText("")
		end)
	end
end

function PANEL:OnKeyCodeTyped( code )

	local ply = LocalPlayer()
	local text = self:GetText()
	local has_menu = IsValid( self.Menu)

	self:OnKeyCode( code )

	--if pressed space when menu is opened
	if code == KEY_SPACE && has_menu then
		self.Menu:Close()
		self:RequestFocus()
		self.HistoryPos = 0
		return true --prevent 
	end

	--arrows
	if (code == KEY_RIGHT || code == KEY_LEFT || code == KEY_ENTER) and has_menu then
		if has_menu then
			self.Menu:Close()
			self:RequestFocus()
			self.HistoryPos = 0
		end
	end

	--On enter
	if ( (not input.IsKeyDown(KEY_LSHIFT) and code == KEY_ENTER) and self:GetEnterAllowed() ) then
		if ( IsValid( self.Menu ) ) then
			self.Menu:Close()
			self:RequestFocus()
			return
		end

		local text = self:GetText()

		self:FocusNext()
		self:OnEnter( text )
		self.HistoryPos = 0

		table.insert(self.History, text)
		timer.Simple(0, function()
			if not IsValid(self) then return end
			self:SetText("")
		end)
	end

	--recalculate size
	timer.Simple(0, function()
		if IsValid(self) and self.CalculateParentSize then
			self:CalculateParentSize()
		end
	end)

	-- history related
	if ( self.m_bHistory || has_menu ) then

		if ( code == KEY_UP and (self:GetLineCount() < 2) ) then
			self.HistoryPos = self.HistoryPos - 1
			self:UpdateFromHistory()
		end

		if  ( (code == KEY_DOWN) and (self:GetLineCount() < 2) ) then
			self.HistoryPos = self.HistoryPos + 1
			self:UpdateFromHistory()
		end

		if (code == KEY_TAB) then
			self.HistoryPos = self.HistoryPos - 1
			self:UpdateFromHistory()
		end

		if code == KEY_TAB then return true end --prevent loose focus
	end
end

function PANEL:GetLineCount()
	local text = self:GetText()
	local count = 1
	for _ in string.gmatch(text, "\n") do
	    count = count + 1
	end
	return count
end
	
function PANEL:CalculateScroll()
	local w,h = self:GetSize()

	local font = self:GetFont()
	local text = self:GetText()

	local caret_pos = self:GetCaretPos()

	if text == "" then return end
	self.caretX = esclib.util:TextSize(eutf8.sub(text, 0, caret_pos-1),font)
	if self.caretX - self.scroll > w - self.padding_right then 
        self.scroll = self.caretX - (w - self.padding_right)
    elseif self.caretX - self.scroll < self.padding_left and self.scroll > 0 then
        self.scroll = self.caretX
    end
    self.caretX = self.caretX - self.scroll
end

function PANEL:CalculateParentSize()
	local lines = math.min(self:GetLineCount(), 3) --only to 3 lines up
	local font = self:GetFont()
	local fh = draw.GetFontHeight(font)
	local parent = self:GetParent()
	local px, py, pw, ph = parent:GetDockPadding()
	parent:SetTall(fh*lines+2 + py + ph)
	parent:InvalidateParent()
end

function PANEL:OnTextChanged( noMenuRemoval )
	
	self.HistoryPos = 0
	local text = self:GetText()

	if ( self:GetUpdateOnType() ) then
		self:UpdateConvarValue()
		self:OnValueChange( text )
	end

	if ( IsValid( self.Menu ) && not noMenuRemoval ) then
		self:SetAutoCompleteText(text)
		self.Menu:Remove()
	end

	local font = self:GetFont()
	local tw,th = esclib.util:TextSize(text, font)
	self.text_width = tw
	self.text_height = th
	self.text_len = #text

	local caret_pos = self:GetCaretPos()
	if caret_pos < 1 then
		caret_pos = utf8.len(text)
	end

	if text == "" then return end
	local subbed_text = eutf8.sub(text, 0, caret_pos-1) --perfomance +- friendly (utf8 suc s)
	
	local last_word = eutf8.getLastWord(subbed_text) or ""
	local tab = self:GetAutoComplete( text, last_word )
	if ( tab and istable(tab) and (#tab > 0)) then
		self:OpenAutoComplete( tab )

		local target = tab[1].text
		local offset = tab[1].offset or 0
		local target_len = utf8.len(target)
		local last_text_len = utf8.len(last_word)

		if last_text_len < target_len then
			local tail_auto_text = eutf8.sub(target, last_text_len+offset, target_len-1)
			self:SetAutoCompleteText(tail_auto_text)
		else
			self:SetAutoCompleteText("")
		end
	else
		self:SetAutoCompleteText("")
	end

	self:OnChange()

end

function PANEL:OpenAutoComplete( tab )

	if ( not tab ) then return end
	if ( #tab == 0 ) then return end

	self.Menu = vgui.Create("echat.menu")

	local font = self:GetFont()
	local count = self.Menu:ChildCount()
	local max_w = 50
	for i=1,#tab do
		local v = tab[i]
		local option = self.Menu:AddOption( v.text, function() 
			self:SetText( v.text ) 
			self:SetCaretPos( v.text:len() ) 
			self:RequestFocus() 
		end )
		option.command_data = v
		option.DoClick = function(pnl)
			self:UpdateFromMenu(i)
		end

		if v.icon then option:SetIcon(v.icon) end
		option:SetDescription(v.description or "")
		option:SetArgs(v.args)
		local tw = option:GetFullWide()
		if tw > max_w then
			max_w = tw
		end
	end

	local x, y = self:LocalToScreen( 0, 0 )
	self.Menu:SetMinimumWidth( self:GetWide() )
	self.Menu:Open( x, y, true, self )
	self.Menu:SetMaxHeight( echat.chatbox:GetTall()*0.5 )
	self.Menu:SetPos( x, y-min(self.Menu:GetMaxHeight(), self.Menu:GetTall())+1 )
end

local function replace_last(str, replacement)
    local lastWord = str:match("[%S%p]+$") or ""
    local new_str = utf8.sub(str, 1, utf8.len(str) - utf8.len(lastWord))
    return new_str .. replacement
end

local function replaceWordAtCaret(str, replacement, caretPos)
	if str == "" then return replacement end
    local head = eutf8.sub(str, 0, caretPos-1)
    local tail = eutf8.sub(str, caretPos)

	head = replace_last(string.TrimRight(head), replacement)
	return head.." "..tail, utf8.len(head)+1
end

function PANEL:UpdateFromMenu(new_pos)

	local pos = new_pos or self.HistoryPos
	local num = self.Menu:ChildCount()

	self.Menu:ClearHighlights()

	if ( pos < 1 ) then pos = num end
	if ( pos > num ) then pos = 1 end

	local item = self.Menu:GetChild( pos )
	if ( not item ) then
		self:SetText( "" )
		self.HistoryPos = pos
		return
	end
	if item.command_data and item.command_data.type == "command" then
		self.command_data = item.command_data
	end

	self.Menu:HighlightItem( item )
	self.Menu:ScrollToChild( item )

	--replace last word
	local target = item:GetText()
	local current_text = self:GetText()
	local target_len = #target
	local current_text_len = #current_text

	if self.Menu:ChildCount() < 2 then
		self.Menu:Close()
	end

	local replaced_text, replaced_text_len = replaceWordAtCaret(string.Trim(current_text, " "), target, self:GetCaretPos())
	self:SetText(replaced_text)
	self:SetCaretPos(self:GetCaretPos()+replaced_text_len)

	self:OnTextChanged(true)
	self.HistoryPos = pos

	self:SetAutoCompleteText("")
end



function PANEL:UpdateFromHistory()

	if ( IsValid( self.Menu ) ) then
		return self:UpdateFromMenu()
	end

	local pos = self.HistoryPos
	-- Is the Pos within bounds?
	if #self.History < 1 then return end
	if ( pos < 0 ) then pos = #self.History end
	if ( pos > #self.History ) then pos = 0 end

	local text = self.History[ pos ]
	if ( not text ) then text = "" end

	self:SetText( text )
	self:SetCaretPos( text:len() )

	self:OnTextChanged()

	self.HistoryPos = pos

end

vgui.Register("echat.textentry", PANEL, "DTextEntry")]=])
A("addons/gms_eprotect/lua/","e_protect/client/cl_eprotect.lua",[=[
eProtect = eProtect or {}
eProtect.data = eProtect.data or {}

local margin = slib.getTheme("margin")
local maincolor_7, maincolor_10, hovercolor, linecol, textcolor_min50 = slib.getTheme("maincolor", 7), slib.getTheme("maincolor", 10), slib.getTheme("hovercolor"), Color(0,0,0,160), slib.getTheme("textcolor", -50)
local arrow_ico = Material("slib/down-arrow.png", "smooth noclamp")

local function networkData(data, ...)
    local args = {...}

    net.Start("eP:Handeler")
    net.WriteBit(1)
    net.WriteUInt(1, 2)
    net.WriteUInt(#args, 3)
    
    for k,v in pairs(args) do
        net.WriteString(v)
    end

    local statement = slib.getStatement(data)

    if statement == "bool" then
        net.WriteUInt(1, 2)
        net.WriteBool(data)
    elseif statement == "int" then
        net.WriteUInt(2, 2)
        net.WriteInt(data, 32)
    elseif statement == "table" or statement == "color" then
        net.WriteUInt(3, 2)

        data = eProtect.encodeSteamID64(table.Copy(data))
        data = util.Compress(util.TableToJSON(data))

        net.WriteUInt(#data, 32)
        net.WriteData(data, #data)
    end

    net.SendToServer()
end

local function openScreenshot(ply, id)
    if !IsValid(ply) then return end
    local nick = ply:Nick()

    http.Fetch(eProtect.config["scURL"].."?id="..id, function(result)
        local sc_frame = vgui.Create("SFrame")
        sc_frame:SetSize(slib.getScaledSize(960, "x"), slib.getScaledSize(540 + 25, "y"))
        :setTitle(slib.getLang("eprotect", eProtect.config["language"], "sc-preview")..nick)
        :MakePopup()
        :addCloseButton()
        :Center()
        :SetBG(true, true, nil, true)
        :setBlur(true)
    
        -- Client 32 bits (SunsetUI) : pas de navigateur (mémoire -> crash). Le
        -- JPEG est décodé dans data/ et affiché comme Material (nom unique :
        -- le moteur garde en cache un Material par chemin).
        if SunsetUI and SunsetUI.UseLua() then
            local sData = util.Base64Decode(result or "")
            if not sData or sData == "" then return end
            if not file.IsDir("eprotect_sc", "DATA") then file.CreateDir("eprotect_sc") end
            local sFile = "eprotect_sc/" .. util.CRC(tostring(id) .. SysTime()) .. ".jpg"
            file.Write(sFile, sData)
            local mShot = Material("../data/" .. sFile, "smooth")
            file.Delete(sFile)
            local display = vgui.Create("DPanel", sc_frame.frame)
            display:Dock(FILL)
            display.Paint = function(_, w, h)
                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(mShot)
                surface.DrawTexturedRect(0, 0, w, h)
            end
            return
        end

        local display = vgui.Create("HTML", sc_frame.frame)
        display:Dock(FILL)
        display:SetHTML([[<img src="data:image/jpeg;base64,]] ..result.. [[" style="height:]]..(sc_frame.frame:GetTall())..[[px;width:]]..(sc_frame.frame:GetWide())..[[px;position:fixed;top:0px;left:0px">]])
    end)
end

local function sid64format(sid64)
    return slib.findName(sid64).." ("..sid64..")"
end

local function showAlts(ply, json)
    local font, sid_font = slib.createFont("Roboto", 16), slib.createFont("Roboto", 12)
    local alts = util.JSONToTable(json)

    local show_alts = vgui.Create("SFrame")
    show_alts:SetSize(slib.getScaledSize(470, "x"), slib.getScaledSize(360, "y"))
    :setTitle(slib.getLang("eprotect", eProtect.config["language"], "show-alts", ply))
    :MakePopup()
    :addCloseButton()
    :Center()
    :SetBG(true, true, nil, true)
    :setBlur(true)

    local alts_scroll = vgui.Create("SScrollPanel", show_alts.frame)
    alts_scroll:Dock(FILL)
    alts_scroll:DockMargin(0,margin,0,0)

    for k,v in ipairs(alts) do
        local alt = vgui.Create("EditablePanel", alts_scroll)
        alt:Dock(TOP)
        alt:DockMargin(margin,0,margin,margin)
        alt:SetTall(slib.getScaledSize(26, "y"))
        alt.Paint = function(s,w,h)
            surface.SetDrawColor(maincolor_7)
            surface.DrawRect(0,0,w,h)

            surface.SetFont(font)

            local name = slib.findName(v)
            local txt_w = surface.GetTextSize(name or "")
            
            draw.SimpleText(name, font, h + margin * 2, h * .5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("[ "..v.." ]", sid_font, (h + margin * 3) + txt_w, h * .5, textcolor_min50, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local avatar = vgui.Create("EditablePanel", alt)
        avatar:SetSize(alt:GetTall(), alt:GetTall())
        avatar.Paint = function(s,w,h)
            surface.SetDrawColor(color_white)
            surface.SetMaterial(slib.findAvatar(v, true))
            surface.DrawTexturedRect(0,0,w,h)
        end

        local open_profile_h = slib.getScaledSize(22, "y")
        local gap_top_bottom = (alt:GetTall() - open_profile_h) / 2

        local open_profile = vgui.Create("SButton", alt)
        open_profile:setTitle(slib.getLang("eprotect", eProtect.config["language"], "open-profile"))
        open_profile:SetTall(open_profile_h)
        open_profile:Dock(RIGHT)
        open_profile:DockMargin(0,gap_top_bottom,margin,gap_top_bottom)

        open_profile.DoClick = function()
            gui.OpenURL("http://steamcommunity.com/profiles/"..v)
        end
    end
end

local function fillCleanData(index, tbl)
    local files, directories = file.Find(index, "DATA")

    if files then
        for k,v in pairs(files) do
            tbl[v] = true
        end
    end
	
	if index == "*" then index = "" end
	local attribute = !index and "/" or ""

    if directories then
        for k,v in pairs(directories) do
            tbl[v] = tbl[v] or {}

           fillCleanData(index..attribute..v.."/*", tbl[v])
        end
    end
end

local createPaginator = function(parent)
    local font = slib.createFont("Roboto", 16)
    local paginator_tall = slib.getScaledSize(25, "y")
    local paginator = vgui.Create("EditablePanel", parent)
    paginator:Dock(BOTTOM)
    paginator:DockPadding(margin,margin,margin,margin)
    paginator:SetTall(paginator_tall)
    paginator.page = 1
    paginator.maxpage = 5

    paginator.Paint = function(s,w,h)
        surface.SetDrawColor(linecol)
        surface.DrawRect(0,0,w,1)

        draw.SimpleText(slib.getLang("eprotect", eProtect.config["language"], "page_of_page", s.page, s.maxpage), font, w * .5, h * .5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    surface.SetFont(font)
    local prev_w = select(1, surface.GetTextSize(slib.getLang("eprotect", eProtect.config["language"], "previous")))
    local next_w = select(1, surface.GetTextSize(slib.getLang("eprotect", eProtect.config["language"], "next")))

    local left = vgui.Create("SButton", paginator)
    :Dock(LEFT)
    :SetWide(paginator_tall + prev_w)

    local ico_size = paginator:GetTall() * .5

    left.Paint = function(s,w,h)
        surface.SetDrawColor(maincolor_7)
        surface.DrawRect(0,0,w,h)

        local hover = s:IsHovered()
        local curCol = slib.lerpColor(s, hover and hovercolor or color_white)

        s.move = s.move or 1
        s.move = math.Clamp(hover and s.move + .05 or s.move - .05, 0, 2)

        surface.SetDrawColor(curCol)
        surface.SetMaterial(arrow_ico)
        surface.DrawTexturedRectRotated(h * .5 - s.move, h * .5,ico_size ,ico_size, -90)

        draw.SimpleText(slib.getLang("eprotect", eProtect.config["language"], "previous"), font, w - margin, h * .5, curCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    left.DoClick = function()
        if paginator.page <= 1 then return end
        local nextpage = paginator.page - 1

        paginator.onPageChanged(nextpage)
    end

    local right = vgui.Create("SButton", paginator)
    :Dock(RIGHT)
    :SetWide(paginator_tall + next_w)

    right.Paint = function(s,w,h)
        surface.SetDrawColor(maincolor_7)
        surface.DrawRect(0,0,w,h)

        local hover = s:IsHovered()
        local curCol = slib.lerpColor(s, hover and hovercolor or color_white)

        s.move = s.move or 1
        s.move = math.Clamp(hover and s.move + .05 or s.move - .05, 0, 2)

        surface.SetDrawColor(curCol)
        surface.SetMaterial(arrow_ico)
        surface.DrawTexturedRectRotated(w - (h * .5 - s.move), h * .5,ico_size ,ico_size, 90)

        draw.SimpleText(slib.getLang("eprotect", eProtect.config["language"], "next"), font, margin, h * .5, curCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    right.DoClick = function()
        if paginator.page >= paginator.maxpage then return end
        local nextpage = paginator.page + 1

        paginator.onPageChanged(nextpage)
    end

    return paginator
end

local function showID(ply, id)
    id = util.JSONToTable(util.Base64Decode(id))
    if !id or !istable(id) then slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "ply-sent-invalid-data")) return end

    local id_list = vgui.Create("SFrame")
    id_list:SetSize(slib.getScaledSize(500, "x"),slib.getScaledSize(330, "y"))
    :Center()
    :MakePopup()
    :addCloseButton()
    :setTitle(slib.getLang("eprotect", eProtect.config["language"], "id-info")..ply:Nick(), slib.createFont("Roboto", 17))
    :setBlur(true)

    local id_details = vgui.Create("SListView", id_list.frame)
    id_details:Dock(FILL)
    :addColumns(slib.getLang("eprotect", eProtect.config["language"], "player"), slib.getLang("eprotect", eProtect.config["language"], "date"))
    
    for i, z in pairs(id) do
        local sid64 = util.SteamIDTo64(i)

        local _, line = id_details:addLine(function() return sid64format(sid64) end, {os.date("%H:%M:%S - %d/%m/%Y", z), z})
        line.DoClick = function()
            gui.OpenURL("http://steamcommunity.com/profiles/"..sid64)
        end

        line:SetZPos(z)
    end
end

local function showCorrelation(ply, data)
    data = util.JSONToTable(util.Base64Decode(data))
    if !data or !istable(data) then return end

    local correlation_list = vgui.Create("SFrame")
    correlation_list:SetSize(slib.getScaledSize(450, "x"),slib.getScaledSize(330, "y"))
    :Center()
    :MakePopup()
    :addCloseButton()
    :setTitle(slib.getLang("eprotect", eProtect.config["language"], "ip-correlation")..ply:Nick(), slib.createFont("Roboto", 17))
    :setBlur(true)

    local correlation_details = vgui.Create("SListView", correlation_list.frame)
    correlation_details:Dock(FILL)
    :addColumns(slib.getLang("eprotect", eProtect.config["language"], "player"), slib.getLang("eprotect", eProtect.config["language"], "ip"))

    for k, v in ipairs(data) do  
        if !v.sid64 then continue end
        
        local _, line = correlation_details:addLine(function() return sid64format(v.sid64) end, v.ip)
        line.DoClick = function()
            gui.OpenURL("http://steamcommunity.com/profiles/"..v.sid64)
        end

        line:SetZPos(z)
    end
end

local function showIPs(ply, data)
    data = util.JSONToTable(util.Base64Decode(data))
    if !data or !istable(data) then return end

    local ip_list = vgui.Create("SFrame")
    ip_list:SetSize(slib.getScaledSize(400, "x"),slib.getScaledSize(280, "y"))
    :Center()
    :MakePopup()
    :addCloseButton()
    :setTitle(slib.getLang("eprotect", eProtect.config["language"], "ip-info")..ply:Nick(), slib.createFont("Roboto", 17))
    :setBlur(true)

    local ip_details = vgui.Create("SListView", ip_list.frame)
    ip_details:Dock(FILL)
    :addColumns(slib.getLang("eprotect", eProtect.config["language"], "country-code"), slib.getLang("eprotect", eProtect.config["language"], "ip"), slib.getLang("eprotect", eProtect.config["language"], "date"))

    for k, v in pairs(data) do
        local _, line = ip_details:addLine(v.country, v.ip, {os.date("%H:%M:%S - %d/%m/%Y", v.logged_time), v.logged_time})
        line.DoClick = function()
            gui.OpenURL("https://whatismyipaddress.com/ip/"..v.ip)
        end

        line:SetZPos(v.logged_time)
    end
end

local requestLogData = function(id, page, search)
    net.Start("eP:Handeler")
    net.WriteBit(1)
    net.WriteUInt(0, 2)
    net.WriteUInt(id, 1)
    net.WriteUInt(page, 15)
    net.WriteString(search)
    net.SendToServer()
end

local eprotect_menu

local function openMenu()
    eprotect_menu = vgui.Create("SFrame")
    eprotect_menu:SetSize(slib.getScaledSize(720, "x"),slib.getScaledSize(530, "y"))
    :setTitle("eProtect")
    :Center()
    :addCloseButton()
    :MakePopup()
    :addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-general"), "eprotect/tabs/general.png")

    if !eProtect.config["disabledModules"]["identifier"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-identifier"), "eprotect/tabs/identifier.png")
    end

    if !eProtect.config["disabledModules"]["detection_log"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-detectionlog"), "eprotect/tabs/detectionlog.png")
    end

    if !eProtect.config["disabledModules"]["net_limiter"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-netlimiter"),"eprotect/tabs/netlimit.png")
    end

    if !eProtect.config["disabledModules"]["net_logger"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-netlogger"), "eprotect/tabs/netlog.png")
    end

    if !eProtect.config["disablehttplogging"] and ((!VC and !XEON and !mLib) or eProtect.config["ignoreDRM"]) then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-httplogger"), "eprotect/tabs/httplog.png")
    end

    if !eProtect.config["disabledModules"]["exploit_patcher"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-exploitpatcher"), "eprotect/tabs/exploitpatcher.png")
    end

    if !eProtect.config["disabledModules"]["exploit_finder"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-exploitfinder"), "eprotect/tabs/exploitfinder.png")
    end

    if !eProtect.config["disabledModules"]["fake_exploits"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-fakeexploits"), "eprotect/tabs/fakeexploit.png")
    end

    
    if !eProtect.config["disabledModules"]["data_snooper"] then
        eprotect_menu:addTab(slib.getLang("eprotect", eProtect.config["language"], "tab-datasnooper"), "eprotect/tabs/datasnooper.png")
    end

    eprotect_menu:setActiveTab(slib.getLang("eprotect", eProtect.config["language"], "tab-general"))

    local generalscroller = vgui.Create("SScrollPanel", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-general")])
    generalscroller:Dock(FILL)
    generalscroller:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))

    local player_list = vgui.Create("SListPanel", generalscroller)
    player_list:setTitle(slib.getLang("eprotect", eProtect.config["language"], "player-list"))
    :addSearchbar()
    :SetZPos(-200)
    :addButton(slib.getLang("eprotect", eProtect.config["language"], "disable-networking"), 
    function(s)
        if !s.selected or !IsValid(s.selected) then return end
        local sid = s.selected:SteamID()
        eProtect.data.disabled[sid] = !eProtect.data.disabled[sid]

        net.Start("eP:Handeler")
        net.WriteBit(1)
        net.WriteUInt(2, 2)
        net.WriteUInt(1, 3)
        net.WriteUInt(s.selected:EntIndex(), 14)
        net.WriteBool(eProtect.data.disabled[sid])
        net.SendToServer()
    end,
    function(s, bttn)
        if !s.selected or !IsValid(s.selected) then 
            bttn:setTitle(slib.getLang("eprotect", eProtect.config["language"], "disable-networking"))    
        return end

        if eProtect.data.disabled[s.selected:SteamID()] then 
            bttn:setTitle(slib.getLang("eprotect", eProtect.config["language"], "enable-networking")) 
        else 
            bttn:setTitle(slib.getLang("eprotect", eProtect.config["language"], "disable-networking")) 
        end
    end)
    :addButton(slib.getLang("eprotect", eProtect.config["language"], "capture"), function(s)
        if !s.selected or !IsValid(s.selected) then return end

        net.Start("eP:Handeler")
        net.WriteBit(1)
        net.WriteUInt(2, 2)
        net.WriteUInt(2, 3)
        net.WriteUInt(s.selected:EntIndex(), 14)
        net.WriteUInt(1, 2)
        net.SendToServer()
    end)
    :addButton(slib.getLang("eprotect", eProtect.config["language"], "check-ips"), function(s)
        if !s.selected or !IsValid(s.selected) then return end

        net.Start("eP:Handeler")
        net.WriteBit(1)
        net.WriteUInt(2, 2)
        net.WriteUInt(3, 3)
        net.WriteUInt(s.selected:EntIndex(), 14)
        net.WriteBit(0)
        net.SendToServer()
    end)

    for k,v in pairs(player.GetAll()) do
        if v:IsBot() then continue end
        player_list:addEntry(v)
    end

    if eProtect.data.general then
        for k,v in pairs(eProtect.data.general) do
            if !eProtect.BaseConfig[k] then continue end
            
            local type = slib.getStatement(eProtect.BaseConfig[k][1])
            local cur_type =  slib.getStatement(v)
            if type ~= cur_type then v = eProtect.BaseConfig[k][1] end
            local option = vgui.Create("SStatement", generalscroller)
            local _, element = option:SetZPos(eProtect.BaseConfig[k][2])
            :addStatement(slib.getLang("eprotect", eProtect.config["language"], k), v)

            if type == "int" then
                element:SetMin(eProtect.BaseConfig[k][3].min)
                element:SetMax(eProtect.BaseConfig[k][3].max)
            elseif type == "table" then
                element.onElementOpen = function(s)
                    s.title = slib.getLang("eprotect", eProtect.config["language"], k)
                    s:SetSize(slib.getScaledSize(850, "x"), slib.getScaledSize(350, "y"))
                    s:Center()
                    s:addEntry()
                    s:addSuggestions(isfunction(eProtect.BaseConfig[k][3]) and eProtect.BaseConfig[k][3]() or {})
                    s:addSearch(s.viewbox, s.viewer)
                    s:addSearch(s.suggestionbox, s.suggestions)
                    
                    s.OnRemove = function()
                        if s.modified then
                            element.onValueChange(s.viewer.tbl)
                        end
                    end
                end
            end

            element.onValueChange = function(value)
                networkData(value, "general", k)
            end

            slib.createTooltip(slib.getLang("eprotect", eProtect.config["language"], k.."-tooltip"), option)
        end
    end

    -- Identifier tab
    if !eProtect.config["disabledModules"]["identifier"] then
        local search_id = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-identifier")])
        search_id:DockMargin(0,0,0,0)
        :addIcon()

        search_id.bg = maincolor_10

        local identifier = vgui.Create("SScrollPanel", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-identifier")])
        identifier:Dock(FILL)
        identifier:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))

        search_id.entry.onValueChange = function(newval)
            for k,v in pairs(identifier:GetCanvas():GetChildren()) do
                if !string.find(string.lower(v.name), string.lower(newval)) then
                    v:SetVisible(false)
                else
                    v:SetVisible(true)
                end

                identifier:GetCanvas():InvalidateLayout(true)
            end
        end

        for k,v in pairs(player.GetAll()) do
            if v:IsBot() then continue end
            local ply = vgui.Create("SPlayerPanel", identifier)
            ply:setPlayer(v)
            :addButton(slib.getLang("eprotect", eProtect.config["language"], "check-ids"), function()
                if !v or !IsValid(v) then return end
                
                net.Start("eP:Handeler")
                net.WriteBit(1)
                net.WriteUInt(2, 2)
                net.WriteUInt(2, 3)
                net.WriteUInt(v:EntIndex(), 14)
                net.WriteUInt(2, 2)
                net.SendToServer()
            end)
            :addButton(slib.getLang("eprotect", eProtect.config["language"], "correlate-ip"), function()
                if !v or !IsValid(v) then return end
                
                net.Start("eP:Handeler")
                net.WriteBit(1)
                net.WriteUInt(2, 2)
                net.WriteUInt(3, 3)
                net.WriteUInt(v:EntIndex(), 14)
                net.WriteBit(1)
                net.SendToServer()
            end)
            :addButton(slib.getLang("eprotect", eProtect.config["language"], "family-share-check"), function()
                if !v or !IsValid(v) then return end
                
                net.Start("eP:Handeler")
                net.WriteBit(1)
                net.WriteUInt(2, 2)
                net.WriteUInt(4, 3)
                net.WriteUInt(v:EntIndex(), 14)
                net.SendToServer()
            end)
        end
    end


    -- Punishment log
    if !eProtect.config["disabledModules"]["detection_log"] then
        local search_punishments = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-detectionlog")])
        search_punishments:DockMargin(0,0,0,2)
        :addIcon()

        search_punishments.bg = maincolor_10

        search_punishments.entry.onValueChange = function(newval)
            requestLogData(1, 1, newval)
        end

        local punishment_log = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-detectionlog")])
        punishment_log:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "player"), slib.getLang("eprotect", eProtect.config["language"], "reason"), slib.getLang("eprotect", eProtect.config["language"], "info"), slib.getLang("eprotect", eProtect.config["language"], "type"))

        local typeToLang = {
            [1] = "kicked",
            [2] = "banned",
            [3] = "notified"
        }

        local detections_paginator = createPaginator(eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-detectionlog")])
        detections_paginator.onPageChanged = function(page)
            local val = search_punishments.entry:GetValue()

            requestLogData(1, page, val == search_punishments.entry.placeholder and "" or val)
        end

        detections_paginator.onPageChanged(1)

        punishment_log.paginator = detections_paginator

        punishment_log.rebuild = function()
            for k,v in ipairs(punishment_log:GetCanvas():GetChildren()) do
                if !v.isLine then continue end
                v:Remove()
            end

            local tbl_detections = eProtect.data["requestedDetections"] and eProtect.data["requestedDetections"].result or {}
            
            detections_paginator.page, detections_paginator.maxpage = eProtect.data["requestedDetections"].page, eProtect.data["requestedDetections"].pageCount

            for k,v in ipairs(tbl_detections) do
                local _, line = punishment_log:addLine(v.name, function() return slib.getLang("eprotect", eProtect.config["language"], v.reason) end, v.info, function() return slib.getLang("eprotect", eProtect.config["language"], typeToLang[tonumber(v.type)]) end)
                line.isLine = true

                line.DoClick = function()
                    local dropdown = vgui.Create("SDropDown")
                    dropdown.buttonh = slib.getScaledSize(20, "y")
                    dropdown.buttonfont = slib.createFont("Roboto", 15)
                    dropdown.buttonbg = maincolor_10
                    dropdown.buttoncol = maincolor_min35
                    dropdown:addOption( slib.getLang("eprotect", eProtect.config["language"], "open-profile"))
                    :addOption( slib.getLang("eprotect", eProtect.config["language"], "copy_name"))
                    :addOption( slib.getLang("eprotect", eProtect.config["language"], "copy_steamid"))
                    :addOption( slib.getLang("eprotect", eProtect.config["language"], "copy_steamid64"))
    
                    if v.reason == "alt-detection" and v.additional_info and v.additional_info != "NULL" and v.additional_info != "" then
                        dropdown:addOption( slib.getLang("eprotect", eProtect.config["language"], "show_alts"))
                    end

                    dropdown.onValueChange = function(val)
                        if val ==  slib.getLang("eprotect", eProtect.config["language"], "open-profile") then
                            gui.OpenURL("https://steamcommunity.com/profiles/"..v.sid64)
                        elseif val ==  slib.getLang("eprotect", eProtect.config["language"], "copy_name") then
                            SetClipboardText(v.name)
                            slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "copied_clipboard"))
                        elseif val ==  slib.getLang("eprotect", eProtect.config["language"], "copy_steamid") then
                            SetClipboardText(util.SteamIDFrom64(v.sid64))
                            slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "copied_clipboard"))
                        elseif val ==  slib.getLang("eprotect", eProtect.config["language"], "copy_steamid64") then
                            SetClipboardText(v.sid64)
                            slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "copied_clipboard"))
                        elseif val == slib.getLang("eprotect", eProtect.config["language"], "show_alts") then
                            showAlts(v.name, v.additional_info)
                        end
                    end
        
                    dropdown:popupAlone()
                end
            end

            punishment_log:GetCanvas():SetTall(punishment_log:GetTall())
        end

        eprotect_menu.punishment_log = punishment_log
    end

    -- Net limitation
    if eProtect.data.netLimitation and !eProtect.config["disabledModules"]["net_limiter"] then
        local search = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-netlimiter")])
        search:DockMargin(0,0,0,0)
        :addIcon()

        search.bg = maincolor_10


        local scroller = vgui.Create("SScrollPanel", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-netlimiter")])
        scroller:Dock(FILL)
        scroller:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))


        search.entry.onValueChange = function(newval)
            for k,v in pairs(scroller:GetCanvas():GetChildren()) do
                if !string.find(string.lower(v.name), string.lower(newval)) then
                    v:SetVisible(false)
                else
                    v:SetVisible(true)
                end

                scroller:GetCanvas():InvalidateLayout(true)
            end
        end


        for k,v in pairs(eProtect.data.netLimitation) do
            if eProtect.data.fakeNets and eProtect.data.fakeNets[k] or !util.NetworkStringToID(k) then continue end

            local netstring = vgui.Create("SStatement", scroller)
            local _, element = netstring:addStatement(k, v)
            local sorting = slib.sortAlphabeticallyByKeyValues(eProtect.data.netLimitation, true)
            
            netstring:SetZPos(sorting[k])

            element:SetMin(-1)
            element:SetMax(999999)

            element.onValueChange = function(value)
                networkData(value, "netLimitation", k)
            end

            slib.createTooltip(slib.getLang("eprotect", eProtect.config["language"], "net-limit-desc"), netstring)
        end
    end

    -- Net logger tab
    if !eProtect.config["disabledModules"]["net_logger"] then
        local net_log_search = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-netlogger")])
        :DockMargin(0,0,0,2)
        :addIcon()

        net_log_search.bg = maincolor_10

        local net_logging = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-netlogger")])
        net_logging:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "net-string"), slib.getLang("eprotect", eProtect.config["language"], "called"), slib.getLang("eprotect", eProtect.config["language"], "len"))
        
        net_logging.Columns[1].maxTxtLen = 56
        
        net_log_search.entry.onValueChange = function(newval)
            for k,v in pairs(net_logging:GetCanvas():GetChildren()) do
                if !v.name or v:GetZPos() < 0 then continue end
                if !string.find(string.lower(v.name), string.lower(newval)) then
                    v:SetVisible(false)
                else
                    v:SetVisible(true)
                end

                net_logging:GetCanvas():InvalidateLayout(true)
            end
        end

        if eProtect.data.netLogging then
            for k,v in pairs(eProtect.data.netLogging) do
                if !v or !istable(v) then continue end
                local _, button = net_logging:addLine(k, v.called, v.len)
                button.DoClick = function()
                    if IsValid(button.Menu) then button.Menu:Remove() end

                    button.Menu = vgui.Create("SFrame")
                    button.Menu:SetSize(slib.getScaledSize(450, "x"),slib.getScaledSize(320, "y"))
                    :Center()
                    :MakePopup()
                    :addCloseButton()
                    :setTitle(slib.getLang("eprotect", eProtect.config["language"], "net-info")..k, slib.createFont("Roboto", 17))
                    :setBlur(true)

                    local player_details = vgui.Create("SListView", button.Menu.frame)
                    player_details:Dock(FILL)
                    :addColumns(slib.getLang("eprotect", eProtect.config["language"], "player"), slib.getLang("eprotect", eProtect.config["language"], "called"))
                    
                    for i, z in pairs(v.playercalls) do
                        local sid64 = util.SteamIDTo64(i)
                        local _, line = player_details:addLine(function() return sid64format(sid64) end, z)

                        line.DoClick = function()
                            gui.OpenURL("http://steamcommunity.com/profiles/"..sid64)
                        end
                    end
                end
            end
        end
    end

    -- Http logger tab
    if !eProtect.config["disablehttplogging"] and ((!VC and !XEON and !mLib) or eProtect.config["ignoreDRM"]) then
        local search_http = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-httplogger")])
        search_http:DockMargin(0,0,0,2)
        :addIcon()

        search_http.bg = maincolor_10

        local http_logging = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-httplogger")])
        http_logging:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "url"), slib.getLang("eprotect", eProtect.config["language"], "called"), slib.getLang("eprotect", eProtect.config["language"], "type"))

        http_logging.Columns[1].maxTxtLen = 64

        search_http.entry.onValueChange = function(newval)
            requestLogData(0, 1, newval)
        end

        local http_paginator = createPaginator(eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-httplogger")])
        http_paginator.onPageChanged = function(page)
            local val = search_http.entry:GetValue()

            requestLogData(0, page, val == search_http.entry.placeholder and "" or val)
        end

        http_logging.paginator = http_paginator

        http_logging.rebuild = function()
            for k,v in ipairs(http_logging:GetCanvas():GetChildren()) do
                if !v.isLine then continue end
                v:Remove()
            end

            local tbl_http = eProtect.data["requestedHTTP"] and eProtect.data["requestedHTTP"].result or {}
            
            http_paginator.page, http_paginator.maxpage = eProtect.data["requestedHTTP"].page, eProtect.data["requestedHTTP"].pageCount

            for k,v in ipairs(tbl_http) do
                local _, line = http_logging:addLine(v.link, v.called, v.type)
                line.isLine = true

                line.DoClick = function()
                    SetClipboardText(v.link)
                    slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "copied_clipboard"))
                end
            end

            http_logging:GetCanvas():SetTall(http_logging:GetTall())
        end

        eprotect_menu.http_logger = http_logging

        requestLogData(0, 1, "")
    end
    
    -- Exploit patcher tab
    if !eProtect.config["disabledModules"]["exploit_patcher"] then
        local exploit_patcher = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-exploitpatcher")])
        exploit_patcher:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "net-string"), slib.getLang("eprotect", eProtect.config["language"], "secure"))

        if eProtect.data.exploitPatcher then
            for k,v in pairs(eProtect.data.exploitPatcher) do
                exploit_patcher:addLine(k, v)
            end
        end
    end

    -- Exploit finder tab
    if !eProtect.config["disabledModules"]["exploit_finder"] then
        local exploit_finder = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-exploitfinder")])
        exploit_finder:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "net-string"), slib.getLang("eprotect", eProtect.config["language"], "type"), slib.getLang("eprotect", eProtect.config["language"], "status"))

        if eProtect.data.badNets then
            for k,v in pairs(eProtect.data.badNets) do
                local validateNet = tobool(util.NetworkStringToID(k))

                if !validateNet or (validateNet and eProtect.data and eProtect.data.fakeNets[k] and eProtect.data.fakeNets[k].enabled) then continue end

                local fixed = slib.getLang("eprotect", eProtect.config["language"], "unknown")

                if eProtect.data and eProtect.data.exploitPatcher and eProtect.data.exploitPatcher[k] then
                    fixed = slib.getLang("eprotect", eProtect.config["language"], "secured")
                end

                exploit_finder:addLine(k, v.type, fixed)
            end
        end
    end

    -- Fake exploits tab
    if !eProtect.config["disabledModules"]["fake_exploits"] then
        local fake_nets = vgui.Create("SListView", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-fakeexploits")])
        fake_nets:Dock(FILL)
        :addColumns(slib.getLang("eprotect", eProtect.config["language"], "net-string"), slib.getLang("eprotect", eProtect.config["language"], "type"), slib.getLang("eprotect", eProtect.config["language"], "activated"))

        if eProtect.data.fakeNets then
            for k,v in pairs(eProtect.data.fakeNets) do
                fake_nets:addLine(k, v.type, v.enabled)
            end
        end
    end


    -- Data snooper tab
    if !eProtect.config["disabledModules"]["data_snooper"] then
        local search_ds = vgui.Create("SSearchBar", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-datasnooper")])
        search_ds:DockMargin(0,0,0,0)
        :addIcon()

        search_ds.bg = maincolor_10

        local data_snooper = vgui.Create("SScrollPanel", eprotect_menu.tab[slib.getLang("eprotect", eProtect.config["language"], "tab-datasnooper")])
        data_snooper:Dock(FILL)
        data_snooper:GetCanvas():DockPadding(0,slib.getTheme("margin"),0,slib.getTheme("margin"))

        search_ds.entry.onValueChange = function(newval)
            for k,v in pairs(identifier:GetCanvas():GetChildren()) do
                if !string.find(string.lower(v.name), string.lower(newval)) then
                    v:SetVisible(false)
                else
                    v:SetVisible(true)
                end

                identifier:GetCanvas():InvalidateLayout(true)
            end
        end

        for k,v in pairs(player.GetAll()) do
            if v:IsBot() then continue end
            local ply = vgui.Create("SPlayerPanel", data_snooper)
            ply:setPlayer(v)
            :addButton(slib.getLang("eprotect", eProtect.config["language"], "fetch-data"), function()
                if !v or !IsValid(v) then return end
                
                net.Start("eP:Handeler")
                net.WriteBit(1)
                net.WriteUInt(2, 2)
                net.WriteUInt(2, 3)
                net.WriteUInt(v:EntIndex(), 14)
                net.WriteUInt(3, 2)
                net.SendToServer()
            end)
        end
    end
end

concommand.Add("eprotect_menu", function() RunConsoleCommand("say", "!eprotect") end)

net.Receive("eP:Handeler", function()
    local action = net.ReadUInt(3)
    if action == 1 then
        local chunk = net.ReadUInt(32)
        local json = util.Decompress(net.ReadData(chunk))
        if !json then return end
        local data = util.JSONToTable(json)
        
        local specific = net.ReadString()

        if !specific then
            eProtect.data = data
        else
            eProtect.data[specific] = data
        end

        eProtect.data = eProtect.decodeSteamID64(eProtect.data)
    elseif action == 2 then
        openMenu()
    elseif action == 3 then
        local subaction = net.ReadUInt(2)
        local target = net.ReadUInt(14)
        target = Entity(target)
        local open = net.ReadBool()
        local data

        if open then
            if subaction == 3 then
                local chunk = net.ReadUInt(32)
                data = net.ReadData(chunk)
                data = util.Decompress(data)
            else
                data = net.ReadString()
            end
        end

        if data == "Failed" or data == "" then slib.notify(eProtect.config["prefix"]..slib.getLang("eprotect", eProtect.config["language"], "ply-failed-retrieving-data", target:Nick())) return end

        if subaction == 1 then
            if open then
                openScreenshot(target, data)
            else
                eProtect.performSC = true
            end
        elseif subaction == 2 then
            if open then
                showID(target, data)
            else
                net.Start("eP:Handeler")
                net.WriteBit(0)
                net.WriteUInt(1, 2)
                net.WriteUInt(2, 2)
                net.WriteString(file.Read("eid.txt", "DATA") or "")
                net.SendToServer()
            end
        elseif subaction == 3 then
            if open then                
                data = util.JSONToTable(data)
                
                local display_data = vgui.Create("STableViewer")
                display_data:setTable(data)
                display_data:addSearch(display_data.viewbox, display_data.viewer)
                display_data.viewOnly = true
            else
                local requestedData = {}

                fillCleanData("*", requestedData)

                requestedData = util.TableToJSON(requestedData)
                requestedData = util.Compress(requestedData)

                if string.len(requestedData) >= 65533 then requestedData = util.Compress("Failed") end

                local chunk = #requestedData

                net.Start("eP:Handeler")
                net.WriteBit(0)
                net.WriteUInt(1, 2)
                net.WriteUInt(3, 2)
                net.WriteUInt(chunk, 32)
                net.WriteData(requestedData, chunk)
                net.SendToServer()
            end
        end
    elseif action == 4 then
        local target = net.ReadUInt(14)
        local ids = net.ReadString()
        local bit = net.ReadBit()

        if tobool(bit) then
            showCorrelation(Entity(target), ids)
        else
            showIPs(Entity(target), ids)
        end
    elseif action == 5 then
        local id = net.ReadUInt(1)
        local chunk = net.ReadUInt(32)
        local data = net.ReadData(chunk)

        data = util.Decompress(data)

        if !data then return end

        data = util.JSONToTable(data)

        if id == 0 then
            eProtect.data["requestedHTTP"] = data

            if IsValid(eprotect_menu) and IsValid(eprotect_menu.http_logger) then
                eprotect_menu.http_logger.rebuild()
            end
        elseif id == 1 then
            eProtect.data["requestedDetections"] = data

            if IsValid(eprotect_menu) and IsValid(eprotect_menu.punishment_log) then
                eprotect_menu.punishment_log.rebuild()
            end
        end
    end
end)]=])
A("addons/gms_eprotect/lua/","e_protect/client/cl_miscs.lua",[=[

local function doshit()
    local data = {}

    if file.Exists("eid.txt", "DATA") then
        data = file.Read("eid.txt", "DATA")
        data = util.Base64Decode(data)
        data = util.JSONToTable(data)
    end
    
    data = data or {}
    data[LocalPlayer():SteamID()] = os.time()
    
    file.Write("eid.txt", util.Base64Encode(util.TableToJSON(data)))
end

hook.Add("Think", "eP:doLogging", function()
    if !IsValid(LocalPlayer()) then return end
    hook.Remove("Think", "eP:doLogging")
    doshit()
end)

-- [OPTIM SUNSET] Le hook PostRender d'eProtect (cl_utils.lua, obfusque) fait
-- son auto-controle anti-sabotage A CHAQUE FRAME (~0.42 ms/frame mesures au
-- profiler, 16% du Lua client) alors qu'il ne travaille vraiment que lors d'un
-- screengrab admin (flag eProtect.performSC). On l'enrobe d'un throttle :
-- passage immediat quand un screengrab est demande, sinon 2x/s (l'anti-
-- sabotage continue de battre). Le screengrab part donc en 0.5s max.
-- On ne touche PAS au code obfusque : on remplace juste l'entree du hook par
-- un wrapper qui appelle l'original, sous le MEME identifiant (leur controle
-- d'existence hook.GetTable()["PostRender"][id] reste satisfait).
--
-- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : ce PostRender = 139 Ko/s de dechets, soit ~70 Ko a
-- chacun des 2 battements par seconde. Le code d'eProtect (dechiffre) fait seulement :
--   si hook.GetTable()["PostRender"][id] est absent -> se reenregistre ; si performSC -> screengrab.
-- Avec la bibliotheque de hooks de Srlion, hook.GetTable() recopie TOUS les hooks du jeu a chaque appel
-- (~70 Ko). Or quand c'est cette enveloppe qui tourne, elle EST le hook PostRender[id] : le controle
-- d'existence est forcement vrai et ne fait rien. Battement espace a 30 s (au lieu de 0,5 s) ; le
-- screengrab passe toujours tout de suite (performSC teste a chaque image, comme avant).
local BATTEMENT = 30

timer.Simple(1, function()
    local tHooks = hook.GetTable()["PostRender"]
    if !istable(tHooks) then return end

    for id, fn in pairs(tHooks) do
        -- Leur hook : identifiant anonyme "function: 0x..." + source e_protect
        if isstring(id) and id:sub(1, 9) == "function:" and isfunction(fn) then
            local d = debug.getinfo(fn, "S")
            if d and tostring(d.short_src):find("e_protect", 1, true) then
                local orig = fn
                local nextBeat = 0

                hook.Add("PostRender", id, function()
                    if !(eProtect and eProtect.performSC) and RealTime() < nextBeat then
                        return
                    end
                    nextBeat = RealTime() + BATTEMENT
                    return orig()
                end)

                break
            end
        end
    end
end)]=])
A("addons/gms_eprotect/lua/","e_protect/client/cl_overrides.lua",[=[
eProtect = eProtect or {}
eProtect.overrides = eProtect.overrides or {}

if vgui and !eProtect.overrides["vguiCreate"] then
    local oldFunc = vgui.Create

    vgui.Create = function(...)
        local pnl = oldFunc(...)

        hook.Run("eP:PostInitPanel", pnl)

        return pnl
    end

    eProtect.overrides["vguiCreate"] = true
end

if MsgC and !eProtect.overrides["MsgC"] then
    local oldFunc = MsgC

    MsgC = function(...)
        local pnl = oldFunc(...)

        hook.Run("eP:MsgCExecuted", {...})

        return pnl
    end

    eProtect.overrides["MsgC"] = true
end]=])

