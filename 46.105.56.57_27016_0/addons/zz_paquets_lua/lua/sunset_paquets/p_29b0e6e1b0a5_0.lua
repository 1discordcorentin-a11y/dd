-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_29b0e6e1b0a5.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/util/cl_editor.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Editor = zgo2.Editor or {}

local UpdateTracker = {
	//[pnl] = default
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Updates every single slider / ComboBox / colormixer to dislay the current data values
*/
function zgo2.Editor.UpdateControlls()
	local delay = 0
	for k,v in pairs(UpdateTracker) do
		if not IsValid(k) then continue end

		timer.Simple(delay,function()
			if IsValid(k) then
				k:OnUpdate()
			end
		end)
		delay = delay + 0.005
	end
	return table.Count(UpdateTracker) * 0.005
end

/*
    Creates a CategoryBox
*/
function zgo2.Editor.CategoryBox(list,name,content)

    local cat_itm = list:Add( name )
    cat_itm:SetTall( 100 )
    cat_itm:SetHeaderHeight(30 * zclib.hM)
    cat_itm.Header:SetTextColor(zclib.colors["orange01"])
    cat_itm.Header:SetFont(zclib.GetFont("zclib_font_mediumsmall"))
    cat_itm:SetExpanded(false)
    cat_itm.Paint = function(s, w, h)
        draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
    end
	cat_itm:DockMargin(0 * zclib.wM, 5 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

    local container = vgui.Create("DPanel", list)
    container.Paint = function(s, w, h) end
    container:DockPadding(0, 0 * zclib.hM, 0, 10 * zclib.hM)
    list:AddItem(container)

    pcall(content,container,cat_itm)

    // Add DPanelList to our Collapsible Category
    cat_itm:SetContents( container )

    container:InvalidateLayout(true)
    container:SizeToChildren(false,true)
end

/*
    Creates a ColorMixer
*/
function zgo2.Editor.ColorMixer(parent,default,title,alpha,OnChange,OnUpdate)
    local pnl = zclib.vgui.Panel(parent, title)
    pnl:SetSize(245 * zclib.wM, 110 * zclib.hM)
    pnl:Dock(TOP)
    pnl:DockMargin(10 * zclib.wM,0 * zclib.hM,10 * zclib.wM,10 * zclib.hM)
    pnl:DockPadding(0, -5 * zclib.hM, 0, 10 * zclib.hM)

    pnl.Title_font = zclib.GetFont("zclib_font_small")
    pnl.Title_color = zclib.colors["text01"]
    pnl.BG_color = zclib.colors["black_a100"]

	local paint_color

	local tpnl = vgui.Create("DPanel",pnl)
	tpnl:Dock(RIGHT)
	tpnl:SetSize(80 * zclib.wM, 200 * zclib.hM)
	tpnl:DockMargin(10 * zclib.wM,40 * zclib.hM,10 * zclib.wM,0 * zclib.hM)
	tpnl.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, paint_color:GetColor())
	end

    paint_color = zclib.vgui.Colormixer(pnl,default,function(col)
    end,function(col,s)
        pcall(OnChange,col)
    end)

    paint_color:Dock(FILL)
    paint_color:SetWangs(true)
    paint_color:SetAlphaBar(alpha)

	paint_color.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end

	UpdateTracker[paint_color] = true
	return pnl
end

/*
	Creates a Numslider
*/
function zgo2.Editor.Numslider(parent, default, title, OnChange, Min, Max, Decimal,OnUpdate)

	local slider = zgo2.vgui.NumSlider(parent, default,title, function(val,pnl)
		pcall(OnChange,val,pnl)
	end,  Min, Max, Decimal)

	slider.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end

	UpdateTracker[slider] = true

	return slider
end

/*
	Creates a CheckBox
*/
function zgo2.Editor.CheckBox(parent,default,title,OnChange,OnUpdate)

	local pnl = vgui.Create("DPanel", parent)
    pnl:SetTall(30 * zclib.hM)
    pnl:Dock(TOP)
    pnl:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
    pnl:DockPadding(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
    pnl.Paint = function(s, w, h)
        draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
    end

    local lbl = vgui.Create("DLabel", pnl)
	lbl:SetWide(300 * zclib.wM)
    lbl:Dock(LEFT)
    lbl:SetMouseInputEnabled(true)
    lbl:SetFont(zclib.GetFont("zclib_font_small"))
    lbl:SetTextColor(zclib.colors["text01"])
    lbl:SetText(title)

    local p = vgui.Create("DButton", pnl)
    p:Dock(FILL)
	p:DockMargin(5 * zclib.wM, 5 * zclib.hM, 5 * zclib.wM, 5 * zclib.hM)
    p.locked = false
    p.state = default
    p.slideValue = 0
    p:SetAutoDelete(true)
    p:SetText("")
    p.Paint = function(s, w, h)

        local BoxWidth = w
        local BoxHeight = h
        local BoxPosY = 0
        local BoxPosX = 0

        draw.RoundedBox(4, BoxPosX, BoxPosY, BoxWidth, BoxHeight, zclib.colors["black_a100"])

        if s.state then
            s.slideValue = Lerp(5 * FrameTime(), s.slideValue, 1)
        else
            s.slideValue = Lerp(5 * FrameTime(), s.slideValue, 0)
        end

        local col = zclib.util.LerpColor(s.slideValue, zclib.colors["red01"], zclib.colors["green01"])
        draw.RoundedBox(4, BoxPosX + (BoxWidth - BoxHeight) * s.slideValue, BoxPosY, BoxHeight, BoxHeight, col)

        if p.locked == true then
            draw.RoundedBox(4, BoxPosX, BoxPosY, BoxWidth, BoxHeight, zclib.colors["black_a100"])
        end
    end
    p.DoClick = function(s)
        if p.locked == true then return end
        zclib.vgui.PlaySound("UI/buttonclick.wav")
        s.state = not s.state
        pcall(OnChange,s.state)
    end

	p.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end
	UpdateTracker[p] = true

    return p , pnl , lbl
end

/*
	Creates a ComboBox
*/
function zgo2.Editor.ComboBox(parent, default, OnChange, OnUpdate)
	local cbox = zclib.vgui.ComboBox(parent, default, function(index, value, pnl)
		pcall(OnChange, index, value, pnl)
	end)

	cbox:SetTall(40 * zclib.hM)
	cbox:SetSortItems(false)
	cbox:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	cbox:Dock(TOP)

	cbox.Paint = function(s, w, h)
		draw.RoundedBox(4, 0, 0, w, h, zclib.colors[ "black_a100" ])
	end

	cbox.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end

	UpdateTracker[ cbox ] = true

	return cbox
end

/*
	Creates a category seperator line
*/
function zgo2.Editor.CategorySeperator(parent)
	local container = vgui.Create("DPanel", parent)
	container:SetTall(4)
	container:Dock(TOP)
	container:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
    container.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, zclib.colors["ui02"])
	end
end

/*
	Creates a TextBox Entry
*/
function zgo2.Editor.TextEntry(parent, title, default, OnChange , OnUpdate)

    local pnl = vgui.Create("DPanel", parent)
    pnl:SetTall(30 * zclib.hM)
    pnl:Dock(TOP)
    pnl:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
    pnl:DockPadding(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
    pnl.Paint = function(s, w, h)
        draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a100"])
    end

    local lbl = vgui.Create("DLabel", pnl)
    lbl:Dock(LEFT)
    lbl:SetMouseInputEnabled(true)
    lbl:SetFont(zclib.GetFont("zclib_font_small"))
    lbl:SetTextColor(zclib.colors["text01"])
    lbl:SetText(title)

    local entry = zclib.vgui.TextEntry(pnl, default, OnChange, false)
    entry:Dock(FILL)
    entry.font = zclib.GetFont("zclib_font_small")
    entry.bg_color = zclib.colors["black_a100"]
    entry:SetValue(default)

    pnl.PerformLayout = function(self)
        lbl:SetWide(self:GetWide() / 3)
    end

	entry.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end

	UpdateTracker[entry] = true

	return entry
end

/*
	Creates a image gallery
*/
function zgo2.Editor.ImageGallery(parent,default,OnChange,OnUpdate,width,height)
	local Entry = zgo2.vgui.ImgurEntry(parent,zgo2.language["ImgurID"],function(val,txt)
		pcall(OnChange,val,txt)
	end,width,height)

	Entry.OnUpdate = function(s)
		pcall(OnUpdate,s)
	end

	UpdateTracker[Entry] = true

	if default then Entry:SetValue(default) end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
    Creates a ComboBox to select a Image Processing Blendmode
*/
function zgo2.Editor.BlendMode(parent,default,OnChange)
    local pnl = zclib.vgui.Panel(parent,zgo2.language[ "BlendMode" ])
    pnl:SetSize(245 * zclib.wM, 70 * zclib.hM)
    pnl:Dock(TOP)
    pnl:DockMargin(10 * zclib.wM,0 * zclib.hM,10 * zclib.wM,10 * zclib.hM)
    pnl:DockPadding(0, 10 * zclib.hM, 0, 10 * zclib.hM)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

    pnl.Title_font = zclib.GetFont("zclib_font_small")
    pnl.Title_color = zclib.colors["text01"]
    pnl.BG_color = zclib.colors["black_a50"]

    local blendmode_DComboBox = zclib.vgui.ComboBox(pnl,zclib.Blendmodes.List[default].name,function(index, value,apnl)
        pcall(OnChange,index, value,apnl)
    end)
    blendmode_DComboBox:SetTall(30 * zclib.hM)
    blendmode_DComboBox:SetSortItems( false )
    blendmode_DComboBox:DockMargin(10 * zclib.wM,20 * zclib.hM,10 * zclib.wM,10 * zclib.hM)
    blendmode_DComboBox:Dock(TOP)

    for k,v in pairs(zclib.Blendmodes.List) do blendmode_DComboBox:AddChoice(v.name, k) end
end


local function BuildValue(key,val)

	if isbool(val) then
		return [[ ["]] .. tostring(key) .. [["] ]] .. [[ = ]] .. tostring(val) .. [[,
		]]
	end

	if isangle( val ) and val.p then
		return tostring(key) .. [[ = Angle( ]] .. math.Round(val.p,2) .. [[ , ]] .. math.Round(val.y,2) .. [[ , ]] .. math.Round(val.r,2) .. [[ ),
		]]
	end

	if istable( val ) and val.r then
		return tostring(key) .. [[ = Color( ]] .. math.Round(val.r) .. [[ , ]] .. math.Round(val.g) .. [[ , ]] .. math.Round(val.b) .. [[ , ]] .. math.Round(val.a or 255) .. [[ ),
		]]
	end

	if isstring(val) then
		return tostring(key) .. [[ = "]] .. tostring(val) .. [[",
		]]
	end

	if istable(val) then
		if table.Count(val) <= 0 then
			return tostring(key) .. [[ = {},
	]]
		end
		local txt = tostring(key) .. [[ = {
		]]
			for k, v in pairs(val) do
				if not v then continue end
				txt = txt .. BuildValue(k,v)
			end
		txt = txt .. [[
			},
	]]
		return txt
	end

	return tostring(key) .. [[= ]] .. tostring(math.Round(val,2)) .. [[,
	]]
end

/*
	Builds the config data and stores it in the clipboard
*/
function zgo2.Editor.BuildClipboard(dat,name)
	if dat == nil then return end

	local text = name .. [[({
	]]

	for k,v in pairs(dat) do
		if not v then continue end
		text = text .. BuildValue(k,v)
	end

	text = text .. [[
})
]]
	text = string.Replace(text,[[\]],[[/]])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	return text
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/cl_settings.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if SERVER then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

hook.Add("AddToolMenuCategories", "zgo2_CreateCategories", function()
	spawnmenu.AddToolCategory("Options", "zgo2_options", "GrowOP 2")
end)

local PrimaryColor = Color(82, 117, 71)
local SecondaryColor = Color(54, 77, 47) // zclib.colors[ "ui02" ]

hook.Add("PopulateToolMenu", "zgo2_PopulateMenus", function()
	spawnmenu.AddToolMenuOption("Options", "zgo2_options", "zgo2_Admin_Settings", "Admin Settings", "", "", function(CPanel)
		zclib.Settings.OptionPanel("Public Grow Setup", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Save",
				class = "DButton",
				cmd = "zgo2_public_save",
			},
			[ 2 ] = {
				name = "Remove",
				class = "DButton",
				cmd = "zgo2_public_remove",
			},
		})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

		zclib.Settings.OptionPanel("Plant", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Open Editor",
				class = "DButton",
				cmd = "zgo2_plant_editor",
			},
			[ 2 ] = {
				name = "Factory Reset Config",
				class = "DButton",
				cmd = "zgo2_plant_factory_reset",
			},
		})

		zclib.Settings.OptionPanel("Bong", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Open Editor",
				class = "DButton",
				cmd = "zgo2_bong_editor",
			},
			[ 2 ] = {
				name = "Factory Reset Config",
				class = "DButton",
				cmd = "zgo2_bong_factory_reset",
			},
		})

		zclib.Settings.OptionPanel("Pot", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Open Editor",
				class = "DButton",
				cmd = "zgo2_pot_editor",
			},
			[ 2 ] = {
				name = "Factory Reset Config",
				class = "DButton",
				cmd = "zgo2_pot_factory_reset",
			},
		})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

		zclib.Settings.OptionPanel("NPC", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Save",
				class = "DButton",
				cmd = "zgo2_npc_save",
			},
			[ 2 ] = {
				name = "Remove",
				class = "DButton",
				cmd = "zgo2_npc_remove",
			},
			[ 3 ] = {
				name = "Remove all DropZones",
				class = "DButton",
				cmd = "zgo2_DropZone_remove",
			},
		})

		zclib.Settings.OptionPanel("Commands", nil, PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Spawn Seeds",
				class = "DButton",
				cmd = "zgo2_spawn_seed",
			},
			[ 2 ] = {
				name = "Spawn Plants",
				class = "DButton",
				cmd = "zgo2_spawn_plants",
			},
			[ 3 ] = {
				name = "Spawn Weedbranches",
				class = "DButton",
				cmd = "zgo2_spawn_weedbranch",
			},
			[ 4 ] = {
				name = "Spawn Jars",
				class = "DButton",
				cmd = "zgo2_spawn_jars",
			},
			[ 5 ] = {
				name = "Spawn Baggies",
				class = "DButton",
				cmd = "zgo2_spawn_baggies",
			},
			[ 6 ] = {
				name = "Spawn Joints",
				class = "DButton",
				cmd = "zgo2_spawn_joints",
			},
			[ 7 ] = {
				name = "Spawn Weedblocks",
				class = "DButton",
				cmd = "zgo2_spawn_weedblocks",
			},
			[ 8 ] = {
				name = "Spawn Contract",
				class = "DButton",
				cmd = "zgo2_spawn_contract",
			},
			[ 9 ] = {
				name = "Spawn Edibles",
				class = "DButton",
				cmd = "zgo2_spawn_edibles",
			},
		})
	end)


	spawnmenu.AddToolMenuOption("Options", "zgo2_options", "zgo2_Client_Settings", "Client Settings", "", "", function(CPanel)
		zclib.Settings.OptionPanel("Lamp", "", PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "DynamicLight",
				class = "DCheckBoxLabel",
				cmd = "zgo2_cl_dynlight",
			},
			[ 2 ] = {
				name = "Light Sprites",
				class = "DCheckBoxLabel",
				cmd = "zgo2_cl_lightsprite",
			},
			[ 3 ] = {
				name = "Light Beams",
				class = "DCheckBoxLabel",
				cmd = "zgo2_cl_lightbeam",
			},
		})

		zclib.Settings.OptionPanel("Plant", "", PrimaryColor, SecondaryColor, CPanel, {
			[ 1 ] = {
				name = "Smooth Grow",
				class = "DCheckBoxLabel",
				cmd = "zgo2_cl_smoothgrow",
				desc = "Makes the plants grow smoothly."
			},
			[ 2 ] = {
				name = "Skank Effect",
				class = "DCheckBoxLabel",
				cmd = "zgo2_cl_drawskank",
				desc = "Draws the Skank Effect when the plant is harvest ready."
			},
		})
	end)
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/cl_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.vgui = zgo2.vgui or {}

/*
	Creates a progress bar
*/
function zgo2.vgui.ProgressBar(w, h, x, y, fract, color01, color02)
	local barW = w
	barW = math.Clamp(barW * fract, 0, barW)
	draw.RoundedBox(0, x + 4, y + 4, math.Clamp(barW - 8, 0, w), h - 8, color01)
	zclib.util.DrawOutlinedBox(x, y, w, h, 2, color02)
end

/*
	Creates a simple text button
*/
function zgo2.vgui.Button(parent, text, font, color, OnClick)
	local btn = vgui.Create("DButton", parent)
	btn:SetTall(30 * zclib.hM)
	btn:Dock(TOP)
	btn:DockMargin(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 0 * zclib.hM)
	btn.MainColor = color
	btn.HighlightColor = Color(color.r * 1.5, color.g * 1.5, color.b * 1.5)
	btn.IsLocked = false

	function btn:Lock(UnlockTime,Duration)
		btn.MainColor = zclib.colors[ "ui02_grey" ]
		btn:SetTextColor(zclib.colors[ "ui02_grey" ])
		btn.IsLocked = true
		btn.UnlockTime = UnlockTime
		btn.Duration = Duration
	end

	function btn:Unlock()
		btn.MainColor = color
		btn.IsLocked = false
		btn:SetTextColor(color)
		btn.UnlockTime = nil
		btn.Duration = nil
	end

	function btn:SetSelected(state)
		btn.m_IsSelected = state
		if btn.m_IsSelected then
			btn:SetTextColor(btn.HighlightColor)
		else
			btn:SetTextColor(btn.MainColor)
		end
	end

	btn:SetText(text)
	btn:SetFont(font)
	btn:SetTextColor(btn.IsLocked and zclib.colors[ "ui02_grey" ] or color)
	btn:SizeToContentsX(30 * zclib.wM)

	btn.Paint = function(s, w, h)
		zclib.util.DrawOutlinedBox(0 * zclib.wM, 0 * zclib.hM, w, h, 2,s.m_IsSelected and s.HighlightColor or s.MainColor)

		if s.UnlockTime and s.Duration then
			if CurTime() > s.UnlockTime then s:Unlock() end

			if s.UnlockTime and s.Duration then
				local diff = math.Clamp(s.UnlockTime - CurTime(), 0, s.Duration)
				draw.RoundedBox(0, 0, 0, w / s.Duration * diff, h, zclib.colors[ "black_a100" ])
			end
		end

		if not s.UnlockTime and s:IsHovered() then
			draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "white_a15" ])
		end
	end

	btn.DoClick = function(s)
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		pcall(OnClick, s)
	end

	return btn
end

/*
	Adds a simple seperator panel
*/
function zgo2.vgui.AddTopSepeartor(top)
	local seperator = zclib.vgui.AddSeperator(top)
	seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
	seperator:Dock(RIGHT)
	seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
end

/*
	Creates a nummeric slider
*/
function zgo2.vgui.NumSlider(parent, default, title, OnChange, Min, Max, Decimal)
	local DermaNumSlider = vgui.Create("DNumSlider", parent)
	DermaNumSlider:SetPos(50, 50)
	DermaNumSlider:SetSize(300, 30 * zclib.hM)
	DermaNumSlider:SetMin(Min)
	DermaNumSlider:SetMax(Max)
	DermaNumSlider:SetDecimals(Decimal)
	DermaNumSlider:SetValue(default)
	DermaNumSlider:DockPadding(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

	DermaNumSlider.Paint = function(s, w, h)
		draw.RoundedBox(4, 0, 0, w, h, zclib.colors[ "black_a100" ])
	end

	DermaNumSlider:DockMargin(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
	DermaNumSlider:Dock(TOP)

	DermaNumSlider.OnValueChanged = function(self, value)
		pcall(OnChange, value,DermaNumSlider)
	end

	DermaNumSlider.Label:SetFont(zclib.GetFont("zclib_font_small"))
	DermaNumSlider.Label:SetTextColor(zclib.colors[ "text01" ])
	DermaNumSlider:SetText(title)

	DermaNumSlider.PerformLayout = function(self)
		self.Label:SetWide(self:GetWide() / 3)
	end

	DermaNumSlider.TextArea:SetDrawLanguageID(false)

	DermaNumSlider.TextArea.Paint = function(s, w, h)
		if s:GetText() == "" and not s:IsEditing() then
			draw.SimpleText(emptytext, zclib.GetFont("zclib_font_small"), 5 * zclib.wM, h / 2, zclib.colors[ "white_a15" ], 0, 1)
		end

		s:DrawTextEntryText(color_white, zclib.colors[ "textentry" ], color_white)
	end

	DermaNumSlider.TextArea.PerformLayout = function(s, width, height)
		s:SetFontInternal(zclib.GetFont("zclib_font_small"))
	end

	return DermaNumSlider
end

/*
    Creates a quick confirmation window
*/
function zgo2.vgui.ConfirmationWindow(Question, OnAccept, OnDecline)
	local main = vgui.Create("DPanel")
	main:MakePopup()
	main:SetSize(zclib_main_panel:GetWide(), zclib_main_panel:GetTall())
	local pnlX,pnlY = zclib_main_panel:GetPos()
    main:SetPos(pnlX,pnlY)
	main.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a200"])

		if input.IsKeyDown(KEY_ESCAPE) and IsValid(s) then
			s:Remove()
		end
	end

	local window = vgui.Create("DPanel", main)
	window:SetSize(500 * zclib.wM, 200 * zclib.hM)
	window:Center()
	window.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors["ui02"])
		draw.SimpleText(Question, zclib.GetFont("zclib_font_big"), w / 2, 30 * zclib.hM, zclib.colors["text01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local yes = zgo2.vgui.Button(window,zgo2.language[ "Yes" ], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["green01"], function()
		pcall(OnAccept)
		main:Remove()
	end)
	yes:Dock(NODOCK)
	yes:SetPos(50 * zclib.wM, 120 * zclib.hM)
	yes:SetSize(160 * zclib.wM, 50 * zclib.hM)

	local No = zgo2.vgui.Button(window,zgo2.language[ "No" ], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["red01"], function()
		if OnDecline then
			pcall(OnDecline)
		end

		main:Remove()
	end)
	No:Dock(NODOCK)
	No:SetPos(290 * zclib.wM, 120 * zclib.hM)
	No:SetSize(160 * zclib.wM, 50 * zclib.hM)
end

/*
    Creates a button with a image
*/
function zgo2.vgui.ImageButton(parent, image, color, OnClick,IsLocked,tooltip)
    local btn = zclib.vgui.ImageButton(0, 0, 50 * zclib.wM, 50 * zclib.hM, parent, image, function(s)
        pcall(OnClick,s)
    end,function()
        return IsLocked()
    end)
    btn:Dock(RIGHT)
    btn:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
    btn.IconColor = color
    btn:SetTooltip(tooltip)
    return btn
end

/*
    Creates a TextEntry with a Button to open a list of cached Imgur images
*/
local OptionPanel
local function ImageGallery(parent,width,height,OnImageSelected,txt)

    if IsValid(OptionPanel) then OptionPanel:Remove() end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

    local main = vgui.Create( "DPanel" )
    main:MakePopup()
    main:SetSize(width,height)
    main:Center()

	parent.OnRemove = function()
		main:Remove()
	end

    local title_font = zclib.GetFont("zclib_font_big")
    local txtW = zclib.util.GetTextSize(zgo2.language[ "Cached Images" ],title_font)
    if txtW >= (480 * zclib.wM) then
        title_font = zclib.GetFont("zclib_font_medium")
    end

    main.Paint = function(s, w, h)

		local x,y = s:LocalToScreen(0,0)
		BSHADOWS.BeginShadow()
		surface.SetDrawColor(255, 255,255)
		surface.DrawRect(x, y, w, h)
		BSHADOWS.EndShadow(1,15,5,255,0,0,true)

        draw.RoundedBox(5, 0, 0, w, h, zclib.colors["ui02"])
        draw.RoundedBox(10, 50 * zclib.wM,70 * zclib.hM, w, 5 * zclib.hM, zclib.colors["ui01"])
        draw.SimpleText(zgo2.language[ "Cached Images" ], title_font, 50 * zclib.wM,15 * zclib.hM,zclib.colors["text01"], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    OptionPanel = main

    local back_btn = zclib.vgui.ImageButton(width - 60 * zclib.wM,10 * zclib.hM,50 * zclib.wM, 50 * zclib.hM,main,zclib.Materials.Get("back"),function()
        main:Remove()
    end,false)
    back_btn.IconColor = zclib.colors["red01"]

    local list,scroll = zclib.vgui.List(main)
    scroll:DockMargin(50 * zclib.wM,90 * zclib.hM,50 * zclib.wM,10 * zclib.hM)
    list:DockMargin(0 * zclib.wM,0 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
    list:SetSpaceY( 10 * zclib.hM)
    list:SetSpaceX( 10 * zclib.wM)
    scroll.Paint = function(s, w, h)
        draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"])
    end

    local itmSize = (width - 100 * zclib.wM) / 6
    itmSize = itmSize - 28 * zclib.wM
    for imgurid,img_mat in pairs(zclib.Imgur.CachedMaterials) do
        if img_mat == nil then continue end
        if imgurid == nil then continue end
        local b = vgui.Create("DButton",list)
        list:Add(b)
        b:SetText("")
        b:SetSize(itmSize * zclib.wM, itmSize * zclib.hM )
        b.DoClick = function()
            OnImageSelected(imgurid,txt)
            main:Remove()
        end
        b.mat = img_mat
        b.Paint = function(s, w, h)
            if s.mat then
                surface.SetDrawColor(color_white)
                surface.SetMaterial(s.mat)
                surface.DrawTexturedRect(0,0,w,h)
            end
        end
    end
end
function zgo2.vgui.ImgurEntry(parent,default,OnImageSelected,width,height)
    local txt = zclib.vgui.TextEntry(parent,default,OnImageSelected,false)
    txt:Dock(TOP)
    txt:DockMargin(10 * zclib.wM,0 * zclib.hM,10 * zclib.wM,10 * zclib.hM)
    txt.bg_color = zclib.colors["black_a100"]

    local gallery_btn = zgo2.vgui.ImageButton(txt, zclib.Materials.Get("image"), zclib.colors["blue01"], function()
        ImageGallery(parent,width or zclib_main_panel:GetWide(),height or zclib_main_panel:GetTall(),OnImageSelected,txt)
    end,function() return false end, "" )
    gallery_btn.IconColor = zclib.colors["blue01"]
    gallery_btn.NoneHover_IconColor = zclib.colors["text01"]
    gallery_btn:Dock(RIGHT)
    gallery_btn:DockMargin(10 * zclib.wM,0 * zclib.hM,0 * zclib.wM,0 * zclib.hM)

    return txt
end

function zgo2.vgui.SongLibary(parent, OnSongSelected,OnClose)
	if IsValid(parent.SongLibary) then
		parent.SongLibary:Remove()
	end

	local MainContainer = vgui.Create("DPanel", parent)
	MainContainer:SetAutoDelete(true)
	MainContainer:SetSize(500 * zclib.wM, 750 * zclib.hM)
	MainContainer:SetPos((parent:GetWide() / 2) - 250 * zclib.wM, (parent:GetTall() / 2) - 350 * zclib.hM)
	MainContainer.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, zclib.colors["ui02"])

		if s.Loading == true then

			draw.SimpleText(zgo2.language[ "Loading" ], zclib.GetFont("zclib_font_medium"), w / 2, (h / 2) - (50 * zclib.hM), zclib.colors["text01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			surface.SetDrawColor(zclib.colors["text01"])
			surface.SetMaterial(zclib.Materials.Get("icon_loading"))
			surface.DrawTexturedRectRotated(w / 2, (h / 2) + 25,50, 50, CurTime() * -90)
		end
	end
	parent.SongLibary = MainContainer
	MainContainer.IsPlaying = false
	MainContainer.PlayMusicPreview = function(s,play)

		MainContainer.IsPlaying = play

		if IsValid(MainContainer.AudioSource) then
			MainContainer.AudioSource:Stop()
			return
		end

		if play == true and MainContainer.SelectedPath and file.Exists(MainContainer.SelectedPath,"GAME") then
			sound.PlayFile(MainContainer.SelectedPath, "mono", function(source, err, errname)
				if IsValid(source) then
					MainContainer.AudioSource = source
					source:SetTime(0)
					source:Play()
					source:SetPlaybackRate(1)
					source:SetVolume(1)
				end
			end)
		end
	end

	local TopContainer = vgui.Create("DPanel", MainContainer)
	TopContainer:SetAutoDelete(true)
	TopContainer:SetSize(500 * zclib.wM, 50 * zclib.hM)
	TopContainer:Dock(TOP)
	TopContainer.Paint = function(s, w, h)
		draw.SimpleText(zgo2.language[ "Music Libary" ], zclib.GetFont("zclib_font_medium"), 10 * zclib.wM, 25 * zclib.hM, zclib.colors["text01"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local close_btn = zgo2.vgui.ImageButton(TopContainer, zclib.Materials.Get("close"), zclib.colors["red01"], function()
		// Stop any music
		MainContainer:PlayMusicPreview(false)

        OnClose()
	end,function() return false end,zgo2.language["Close"])
	close_btn.Think = function(s)
		if input.IsKeyDown(KEY_ESCAPE) ~= s.State then
			s.State = input.IsKeyDown(KEY_ESCAPE)

			if s.State == true then
				// Stop any music
				MainContainer:PlayMusicPreview(false)

				OnClose()
			end
		end
	end
	MainContainer.close_btn = close_btn

	zgo2.vgui.ImageButton(TopContainer, zclib.Materials.Get("audio_play"), zclib.colors["green01"], function(s)
		MainContainer.IsPlaying = not MainContainer.IsPlaying
		MainContainer:PlayMusicPreview(MainContainer.IsPlaying)

		s.IconImage = MainContainer.IsPlaying and zclib.Materials.Get("audio_stop") or zclib.Materials.Get("audio_play")

	end,function() return MainContainer.SelectedPath == nil end,zgo2.language[ "Play" ])

	local TreeContainer = vgui.Create("DPanel", MainContainer)
	TreeContainer:SetAutoDelete(true)
	TreeContainer:SetSize(500 * zclib.wM,640 * zclib.hM)
	TreeContainer.Paint = function(s, w, h)
		draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a50"])
	end
	TreeContainer:Dock(TOP)
	TreeContainer:DockMargin(5,5,5,5)
	MainContainer.TreeContainer = TreeContainer

	local Tree = vgui.Create("DTree", TreeContainer)
	Tree:Dock(FILL)
	Tree:DockMargin(5,5,5,5)
	Tree:SetClickOnDragHover(false)
	Tree.Paint = function(s, w, h) end
	Tree.OnNodeSelected = function(_, node)

		// Stop any music
		MainContainer:PlayMusicPreview(false)

		parent.SongLibary.SelectedPath = node:GetFileName()
	end
	MainContainer.Tree = Tree

	local anode = Tree:AddNode("sound","zerochain/zerolib/ui/icon_volume.png")
	anode:MakeFolder("sound", "GAME", true,"*",true)

	local sbar = Tree:GetVBar()
	sbar:SetHideButtons( true )
	function sbar:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a100"]) end
	function sbar.btnUp:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors["text01"]) end
	function sbar.btnDown:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors["text01"]) end
	function sbar.btnGrip:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, zclib.colors["text01"]) end

	local select_btn = zgo2.vgui.Button(MainContainer, zgo2.language[ "Choose" ], zclib.GetFont("zclib_font_medium"), zclib.colors["text01"], function()
		if parent.SongLibary.SelectedPath then

			// Stop any music
			MainContainer:PlayMusicPreview(false)

			TreeContainer:Remove()
			TopContainer:Remove()
			MainContainer.Loading = true

			pcall(OnSongSelected, parent.SongLibary.SelectedPath)
		else
			zclib.Notify(LocalPlayer(), zgo2.language[ "Invalid File" ], 1)
		end
	end)
	select_btn:SetAutoDelete(true)
	select_btn:SetSize(parent:GetWide(), 50 * zclib.hM)
	select_btn:Dock(BOTTOM)
	select_btn:DockMargin(5,5,5,5)

	return MainContainer
end

local SpliceBG = Color(152, 86, 194,8)
function zgo2.vgui.PlantPanel(list, PnlSize, PlantID, PlantData, IsSelected, OnClick, IsLocked)
	local pnlHeight = PnlSize + 50

	local itm = vgui.Create("DPanel")
	itm:SetSize(PnlSize * zclib.wM, pnlHeight * zclib.hM)
	itm.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui00" ])
		if PlantData.SplicedConfig then draw.RoundedBox(5, 0, 0, w, h, SpliceBG) end

		if PlantData.SplicedConfig then
			surface.SetDrawColor(zclib.colors[ "black_a50" ])
			surface.SetMaterial(zclib.Materials.Get("zgo2_icon_splice"))
			surface.DrawTexturedRectRotated(w/2,h/2,h,h,0)
		end

		if IsSelected() then
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end
	end
	list:Add(itm)

	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:SetSize(PnlSize * zclib.wM, PnlSize * zclib.hM)

	local img = zclib.Snapshoter.Get({
		class = "zgo2_plant",
		model = "models/zerochain/props_growop2/zgo2_plant_root.mdl",
		PlantID = PlantData.uniqueid,
	}, imgpnl)

	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	imgpnl:Dock(FILL)

	local btnpnl = vgui.Create("DButton", itm)
	btnpnl:SetTall(itm:GetTall())
	btnpnl:SetWide(itm:GetWide())
	btnpnl:SetText("")
	btnpnl.Paint = function(s, w, h)

		surface.SetDrawColor(zclib.colors[ "black_a100" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h / 2 + 50 * zclib.hM, w, h, -90)

		surface.SetDrawColor(color_black)
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, 15 * zclib.hM, w,30 * zclib.hM, 180)

		surface.SetDrawColor(color_black)
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h - 20 * zclib.hM, w,40 * zclib.hM, 0)
	end

	btnpnl.PaintOver = function(s,w,h)
		if not IsLocked and s:IsHovered() then
			draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end

		if IsLocked then
			zclib.util.DrawBlur(s, 1, 5)
			draw.RoundedBox(0, 0, 0, w, h, zclib.colors[ "black_a200" ])
			local size = w * 0.7
			surface.SetDrawColor(zclib.colors[ "white_a50" ])
			surface.SetMaterial(zclib.Materials.Get("icon_locked"))
			surface.DrawTexturedRectRotated(w / 2, h / 2, size, size, 0)
		end
	end

	if not IsLocked then
		local name_font = zclib.util.FontSwitch(PlantData.name, itm:GetWide() - 10 * zclib.wM, zclib.GetFont("zclib_font_mediumsmall"), zclib.GetFont("zclib_font_small"))
		name_font = zclib.util.FontSwitch(PlantData.name, itm:GetWide() - 10 * zclib.wM, name_font, zclib.GetFont("zclib_font_tiny"))

		local lbl = vgui.Create("DLabel", btnpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(TOP)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(name_font)
		lbl:SetTextColor(zclib.colors[ "orange01" ])
		lbl:SetText(PlantData.name)
		lbl:SetContentAlignment(7)
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)

		if PlantData.SplicedConfig then
			local lbl = vgui.Create("DLabel", btnpnl)
			lbl:SetSize(500, 30 * zclib.hM)
			lbl:Dock(TOP)
			lbl:DockMargin(5, 3, 5, 2)
			lbl:SetFont(zclib.GetFont("zclib_font_tiny"))
			lbl:SetTextColor(color_white)
			lbl:SetText(zgo2.language[ "Created by" ] .. " " .. tostring(PlantData.creator_name))
			lbl:SetContentAlignment(7)
			lbl:SetWrap(true)
			lbl:SetAutoStretchVertical(true)


			local SecondsLeft = ((PlantData.Activity or 0) + zgo2.Plant.GetLifeTime(PlantID)) - os.time()
			SecondsLeft = string.FormattedTime( SecondsLeft )
			local hours,minutes,seconds = SecondsLeft.h,SecondsLeft.m,SecondsLeft.s
			if hours < 10 then hours = "0"..hours end
			if minutes < 10 then minutes = "0"..minutes end
			if seconds < 10 then seconds = "0"..seconds end

			local lbl = vgui.Create("DLabel", btnpnl)
			lbl:SetSize(500, 30 * zclib.hM)
			lbl:Dock(TOP)
			lbl:DockMargin(5, 3, 5, 2)
			lbl:SetFont(zclib.GetFont("zclib_font_tiny"))
			lbl:SetTextColor(color_white)
			lbl:SetText(zgo2.language[ "Deletion" ] .. ": " .. hours .. ":" .. minutes .. ":" .. seconds)
			lbl:SetContentAlignment(7)
			lbl:SetWrap(true)
			lbl:SetAutoStretchVertical(true)
		end

		local lbl = vgui.Create("DLabel", btnpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(BOTTOM)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(zclib.GetFont("zclib_font_medium"))
		lbl:SetTextColor(zclib.colors[ "green01" ])
		lbl:SetText(zclib.Money.Display(zgo2.Plant.GetTotalMoney(PlantData.uniqueid)))
		lbl:SetContentAlignment(3)
		lbl:SetAutoStretchVertical(true)
	end

	btnpnl.DoClick = function(s)
		if IsLocked then return end
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		pcall(OnClick, PlantID)
	end

	local restriction

	if PlantData.ranks and table.Count(PlantData.ranks) > 0 then
		restriction = zgo2.language[ "Ranks" ] .. ": " .. zclib.table.ToString(PlantData.ranks)
	end

	if PlantData.jobs and table.Count(PlantData.jobs) > 0 then
		if restriction then
			restriction = restriction .. "\n"
		end

		restriction = (restriction or "") .. zgo2.language[ "Jobs" ] .. ": " .. zclib.table.ToString(PlantData.jobs)
	end

	if restriction then
		btnpnl:SetTooltip(restriction)
	end
end

function zgo2.vgui.BongPanel(list, PnlSize, BongID, BongData, IsSelected, OnClick, IsLocked)
	local pnlHeight = PnlSize + 50

	local itm = vgui.Create("DPanel")
	itm:SetSize(PnlSize * zclib.wM, pnlHeight * zclib.hM)
	itm.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui00" ])
		if IsSelected() then
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end

		surface.SetDrawColor(zclib.colors[ "black_a100" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h / 2 + 50 * zclib.hM, w, h, -90)

		surface.SetDrawColor(zclib.colors[ "black_a200" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, 15 * zclib.hM, w,30 * zclib.hM, 180)

		surface.SetDrawColor(zclib.colors[ "black_a200" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h - 20 * zclib.hM, w,40 * zclib.hM, 0)
	end
	list:Add(itm)

	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:SetSize(PnlSize * zclib.wM, PnlSize * zclib.hM)

	local BongType = zgo2.Bong.Types[BongData.type]

	local img = zclib.Snapshoter.Get({
		class = "zgo2_bong",
		model = BongType.wm,
		BongID = BongData.uniqueid,
	}, imgpnl)
	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	imgpnl:Dock(FILL)

	if not IsLocked then
		local name_font = zclib.util.FontSwitch(BongData.name, itm:GetWide() - 10 * zclib.wM, zclib.GetFont("zclib_font_mediumsmall"), zclib.GetFont("zclib_font_small"))
		name_font = zclib.util.FontSwitch(BongData.name, itm:GetWide() - 10 * zclib.wM, name_font, zclib.GetFont("zclib_font_tiny"))

		local lbl = vgui.Create("DLabel", imgpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(TOP)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(name_font)
		lbl:SetTextColor(zclib.colors[ "orange01" ])
		lbl:SetText(BongData.name)
		lbl:SetContentAlignment(7)
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)

		local lbl = vgui.Create("DLabel", imgpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(BOTTOM)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(zclib.GetFont("zclib_font_medium"))
		lbl:SetTextColor(zclib.colors[ "green01" ])
		lbl:SetText(zclib.Money.Display(BongData.price))
		lbl:SetContentAlignment(3)
		lbl:SetAutoStretchVertical(true)
	end

	local btnpnl = vgui.Create("DButton", itm)
	btnpnl:SetTall(itm:GetTall())
	btnpnl:SetWide(itm:GetWide())
	btnpnl:SetText("")
	btnpnl.Paint = function(s, w, h)

		if not IsLocked and s:IsHovered() then
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end

		if IsLocked then
			zclib.util.DrawBlur(s, 1, 5)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a200" ])
			local size = w * 0.7
			surface.SetDrawColor(zclib.colors[ "white_a50" ])
			surface.SetMaterial(zclib.Materials.Get("icon_locked"))
			surface.DrawTexturedRectRotated(w / 2, h / 2, size, size, 0)
		end
	end
	btnpnl.DoClick = function(s)
		if IsLocked then return end
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		pcall(OnClick, BongID)
	end

	return itm
end

function zgo2.vgui.PotPanel(list, PnlSize, PotID, PotData, IsSelected, OnClick, IsLocked)
	local pnlHeight = PnlSize + 50

	local itm = vgui.Create("DPanel")
	itm:SetSize(PnlSize * zclib.wM, pnlHeight * zclib.hM)
	itm.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui00" ])
		if IsSelected() then
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end

		surface.SetDrawColor(zclib.colors[ "black_a100" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h / 2 + 50 * zclib.hM, w, h, -90)

		surface.SetDrawColor(zclib.colors[ "black_a200" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, 15 * zclib.hM, w,30 * zclib.hM, 180)

		surface.SetDrawColor(zclib.colors[ "black_a200" ])
		surface.SetMaterial(zclib.Materials.Get("linear_gradient"))
		surface.DrawTexturedRectRotated(w / 2, h - 20 * zclib.hM, w,40 * zclib.hM, 0)
	end
	list:Add(itm)

	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:SetSize(PnlSize * zclib.wM, PnlSize * zclib.hM)

	local PotType = zgo2.Pot.Types[PotData.type]

	local img = zclib.Snapshoter.Get({
		class = "zgo2_pot",
		model = PotType.mdl,
		PotID = PotData.uniqueid,
	}, imgpnl)
	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	imgpnl:Dock(FILL)


	if not IsLocked then
		local name_font = zclib.util.FontSwitch(PotData.name, itm:GetWide() - 10 * zclib.wM, zclib.GetFont("zclib_font_mediumsmall"), zclib.GetFont("zclib_font_small"))
		name_font = zclib.util.FontSwitch(PotData.name, itm:GetWide() - 10 * zclib.wM, name_font, zclib.GetFont("zclib_font_tiny"))

		local lbl = vgui.Create("DLabel", imgpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(TOP)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(name_font)
		lbl:SetTextColor(zclib.colors[ "orange01" ])
		lbl:SetText(PotData.name)
		lbl:SetContentAlignment(7)
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)

		local lbl = vgui.Create("DLabel", imgpnl)
		lbl:SetSize(500, 30 * zclib.hM)
		lbl:Dock(BOTTOM)
		lbl:DockMargin(5, 3, 5, 2)
		lbl:SetFont(zclib.GetFont("zclib_font_medium"))
		lbl:SetTextColor(zclib.colors[ "green01" ])
		lbl:SetText(zclib.Money.Display(PotData.price))
		lbl:SetContentAlignment(3)
		lbl:SetAutoStretchVertical(true)
	end

	local btnpnl = vgui.Create("DButton", itm)
	btnpnl:SetTall(itm:GetTall())
	btnpnl:SetWide(itm:GetWide())
	btnpnl:SetText("")
	btnpnl.Paint = function(s, w, h)

		if not IsLocked and s:IsHovered() then
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "white_a5" ])
		end

		if IsLocked then
			zclib.util.DrawBlur(s, 1, 5)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a200" ])
			local size = w * 0.7
			surface.SetDrawColor(zclib.colors[ "white_a50" ])
			surface.SetMaterial(zclib.Materials.Get("icon_locked"))
			surface.DrawTexturedRectRotated(w / 2, h / 2, size, size, 0)
		end
	end
	btnpnl.DoClick = function(s)
		if IsLocked then return end
		zclib.vgui.PlaySound("UI/buttonclick.wav")
		pcall(OnClick, PotID)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	return itm
end

/*
	Lets us edit a list of jobs or ranks
*/
function zgo2.vgui.ListEditor(data,title,key,color,OnBack,OnRebuild)
	zclib.vgui.Page("       " .. title, function(main, top)

		main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
		main:SetDraggable(true)
		main:Center()

		local suggestions = {}
		for _, v in pairs(zgo2.config.Bongs) do
			if v and v[key] then
				for itm, _ in pairs(v[key]) do
					suggestions[itm] = true
				end
			end
		end

		for _, v in pairs(zgo2.Plant.GetAll()) do
			if v and v[key] then
				for itm, _ in pairs(v[key]) do
					suggestions[itm] = true
				end
			end
		end

		for _, v in pairs(zgo2.config.Pots) do
			if v and v[key] then
				for itm, _ in pairs(v[key]) do
					suggestions[itm] = true
				end
			end
		end

		if key == "ranks" then
			for k, v in pairs(zclib.config.AdminRanks) do
				suggestions[k] = true
			end
		end

		// Get all the jobs from ExtraTeams and add their name too
		if key == "jobs" then
			for jobid, v in pairs(team.GetAllTeams()) do
				if v then
					suggestions[jobid] = true
				end
			end
		end

		local back = zgo2.vgui.ImageButton(top, zclib.Materials.Get("back"), zclib.colors["orange01"], function()
			pcall(OnBack)
		end, function() return false end, zgo2.language["Back"])
		back:Dock(LEFT)
		back:DockMargin(40 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		local parent = vgui.Create("DPanel", main)
		parent:SetSize(1000 * zclib.wM, 1000 * zclib.hM)
		parent:Dock(FILL)
		parent:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
		parent.Paint = function(s, w, h) end

		local content
		local function RebuildList()
			if IsValid(content) then content:Remove() end
			content = vgui.Create("DPanel", parent)
			content:Dock(FILL)
			content.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
				draw.RoundedBox(5, w - 15 * zclib.wM, 0, 15 * zclib.wM, h, zclib.colors["black_a50"])
			end

			local list, scroll = zclib.vgui.List(content)
			scroll:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
			list:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
			list:SetSpaceY(10 * zclib.hM)
			list:SetSpaceX(10 * zclib.wM)

			local function AddButton(id,rcolor, OnClick)

				local txt = id
				local teamList = team.GetAllTeams()
				if key == "jobs" and teamList[id] then
					txt = teamList[id].Name
				end

				local btnpnl = zgo2.vgui.Button(scroll, txt, zclib.GetFont("zclib_font_medium"), rcolor, function()
					pcall(OnClick, id)
				end)
				btnpnl:Dock(NODOCK)
				btnpnl:SetSize(100 * zclib.wM, 50 * zclib.hM)
				btnpnl:SizeToContentsX(10)
				list:Add(btnpnl)
			end

			if data[key] == nil then data[key] = {} end

			for k, v in pairs(data[key]) do
				AddButton(k,color, function(val)
					data[key][val] = nil
					RebuildList()
				end)
			end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

			for k,v in pairs(suggestions) do
				if data[key][k] == nil then

					// Adds the suggestion and rebuilds the list
					AddButton(k,zclib.colors["ui02_grey"], function(val)
						data[key][k] = true
						RebuildList()
					end)
				end
			end

			pcall(OnRebuild,data)
		end
		RebuildList()

		if key == "ranks" then
			local txt = zclib.vgui.TextEntry(top, "", function(val) end, false)
			txt:Dock(RIGHT)
			txt:SetWide(300)
			txt:DockMargin(10 * zclib.wM, 0 * zclib.hM, 40 * zclib.wM, 0 * zclib.hM)
			txt.bg_color = zclib.colors["black_a100"]
			txt.font = zclib.GetFont("zclib_font_medium")

			zgo2.vgui.ImageButton(top, zclib.Materials.Get("plus"), zclib.colors["green01"], function()
				local val = txt:GetValue()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

				if val and val ~= "" and val ~= " " then
					if data[key] == nil then data[key] = {} end
					data[key][val] = true
					RebuildList()
					txt:SetValue("")
				end
			end, function() return false end, zgo2.language["Add Item"])
		end
	end)
end

/*
    Creates a page which display a loading symbol
*/
function zgo2.vgui.Wait(title,OnComplete)
    zclib.vgui.Page(title, function(main, top)
        main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)

        local ImgurImagePreview = vgui.Create("DPanel", main)
        ImgurImagePreview:Dock(FILL)
        ImgurImagePreview:DockMargin(50 * zclib.wM,10 * zclib.hM,50 * zclib.wM,10 * zclib.hM)
        ImgurImagePreview.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])

            surface.SetDrawColor(zclib.colors["text01"])
            surface.SetMaterial(zclib.Materials.Get("icon_loading"))
            surface.DrawTexturedRectRotated(w / 2, h / 2, 300 * zclib.wM,300 * zclib.hM, zclib.util.SnapValue(36, CurTime() * -700))
        end

        timer.Simple(1.25,function()
			pcall(OnComplete)
        end)
    end)
end

/*
	Displays a restriction info on the 3d preview of the editor
*/
function zgo2.vgui.Restriction(parent,data)
	// Display the job restriction
	if data.jobs then
		local jobs = {}

		local teamList = team.GetAllTeams()

		for k,v in pairs(data.jobs) do
			if not teamList[k] or not teamList[k].Name then continue end
			table.insert(jobs,teamList[k].Name)
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

		local lbl = vgui.Create("DLabel", parent)
		lbl:SetSize(500,100)
		lbl:Dock(BOTTOM)
		lbl:DockMargin(10,5,0,5)
		lbl:SetFont(zclib.GetFont("zclib_font_mediumsmall"))
		lbl:SetTextColor(zclib.colors["blue02"])
		lbl:SetText(zgo2.language["Jobs"] .. ": " .. table.concat( jobs, ", " ))
		lbl:SetContentAlignment(7)
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)
		lbl.Paint = function(s,w,h)
			if Randomizing then return true end
		end
	end

	// Display the ranks restriction
	if data.ranks then
		local lbl = vgui.Create("DLabel", parent)
		lbl:SetSize(500,100)
		lbl:Dock(BOTTOM)
		lbl:DockMargin(10,5,0,5)
		lbl:SetFont(zclib.GetFont("zclib_font_mediumsmall"))
		lbl:SetTextColor(zclib.colors["orange01"])
		lbl:SetText(zgo2.language["Ranks"] .. ": " .. zclib.table.ToString(data.ranks))
		lbl:SetContentAlignment(7)
		lbl:SetWrap(true)
		lbl:SetAutoStretchVertical(true)
		lbl.Paint = function(s)
			if Randomizing then return true end
		end
	end
end

/*
	Creates a interface that lets you select a piece or all of the provided c_amount
*/
local OptionWindow
function zgo2.vgui.AmountSelector(text,c_amount, OnConfirm, OnDecline,Default,AllowEmpty)
	if IsValid(OptionWindow) then OptionWindow:Remove() end

	local AmountSlider
	local AmountTextArea
	OptionWindow = vgui.Create("EditablePanel")
	OptionWindow:MakePopup()
	OptionWindow:SetText("")
	OptionWindow:SetSize(zclib_main_panel:GetWide(), zclib_main_panel:GetTall())
	local pnlX,pnlY = zclib_main_panel:GetPos()
	OptionWindow:SetPos(pnlX,pnlY)
	OptionWindow.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a200" ])

		if input.IsKeyDown(KEY_ESCAPE) and IsValid(s) then
			s:Remove()
		end

		if s:IsHovered() and IsValid(AmountSlider) and not AmountSlider:IsEditing() and IsValid(AmountTextArea) and not AmountTextArea:IsEditing() then
			s:SetCursor("hand")

			if input.IsMouseDown(MOUSE_LEFT) then
				if s.LeftClicked == nil then
					s.LeftClicked = true
					s:DoClick()
				end
			else
				s.LeftClicked = nil
			end
		end
	end
	OptionWindow.DoClick = function() OptionWindow:Remove() end

	local parentwindow = vgui.Create("DPanel", OptionWindow)
	parentwindow:SetSize(600 * zclib.wM, 300 * zclib.hM)
	parentwindow:Center()
	parentwindow.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui02" ])

		draw.SimpleText(text, zclib.GetFont("zclib_font_big"), w / 2, 30 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local selectedAmount = 0

	AmountSlider = zgo2.vgui.NumSlider(parentwindow, selectedAmount, zgo2.language[ "Amount" ] .. ":", function(val)
		selectedAmount = val
		if not AmountTextArea:IsEditing() then AmountTextArea:SetText(math.Round(selectedAmount)) end
	end, 0, c_amount, 0)
	AmountSlider:Dock(TOP)
	AmountSlider:SetTall(40* zclib.hM)
	AmountSlider:DockMargin(20 * zclib.wM, 90 * zclib.hM, 20 * zclib.wM, 0 * zclib.hM)
	AmountSlider.PerformLayout = function(self) self.Label:SetWide(self:GetWide() / 6.5) end
	AmountSlider:DockPadding(10 * zclib.wM, 0 * zclib.hM, 10 * zclib.wM, 0 * zclib.hM)
	AmountSlider.TextArea:SetNumeric(true)
	AmountSlider.TextArea.PerformLayout = function(s, width, height)
		s:SetWide(56 * zclib.wM)
		s:SetFontInternal(zclib.GetFont("zclib_font_small"))
	end

	// Sets the money amount of the text entry to this default value
	if Default then AmountSlider:SetValue(Default) end

	local MainTextArea = vgui.Create("DPanel", parentwindow)
	MainTextArea:Dock(TOP)
	MainTextArea:SetTall(40* zclib.hM)
	MainTextArea:DockMargin(20 * zclib.wM, 20 * zclib.hM, 20 * zclib.wM, 0 * zclib.hM)
	MainTextArea.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a50" ])
		draw.SimpleText(zgo2.language[ "Amount" ], zclib.GetFont("zclib_font_small"), 5 * zclib.wM, h / 2, zclib.colors[ "text01" ], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	AmountTextArea = vgui.Create("DTextEntry", MainTextArea)
	AmountTextArea:Dock(FILL)
	AmountTextArea:DockMargin(100 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	AmountTextArea:SetPaintBackground(false)
	AmountTextArea:SetNumeric(true)
	AmountTextArea:SetDrawLanguageID(false)

	AmountTextArea.Paint = function(s, w, h)
		if s:GetText() == "" and not s:IsEditing() then
			draw.SimpleText(zclib.Money.Display(0), zclib.GetFont("zclib_font_medium"), 5 * zclib.wM, h / 2, zclib.colors[ "white_a15" ], 0, 1)
		end

		s:DrawTextEntryText(color_white, zclib.colors[ "textentry" ], color_white)
	end

	AmountTextArea.PerformLayout = function(s, width, height)
		s:SetFontInternal(zclib.GetFont("zclib_font_medium"))
	end

	AmountTextArea.OnChange = function()
		local val = AmountTextArea:GetValue()
		if val == nil then return end
		val = tonumber(val, 10)
		if val == nil then return end
		val = math.Round(val)
		selectedAmount = val

		if not AmountSlider:IsEditing() then
			AmountSlider:SetValue(val)
		end
	end

	// Sets the money amount of the text entry to this default value
	if Default then AmountTextArea:SetValue(Default) end

	local yes = zgo2.vgui.Button(parentwindow, zgo2.language[ "Confirm" ], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "green01" ], function()
		if not AllowEmpty and selectedAmount <= 0 then return end

		// You cant select more then what you got
		if selectedAmount > c_amount then return end

		pcall(OnConfirm, selectedAmount)
		OptionWindow:Remove()
	end)
	yes:Dock(LEFT)
	yes:SetWide(200 * zclib.wM)
	yes:DockMargin(20 * zclib.wM, 20 * zclib.hM, 0 * zclib.wM, 20 * zclib.hM)

	local No = zgo2.vgui.Button(parentwindow, zgo2.language["Cancel"], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "red01" ], function()
		if OnDecline then
			pcall(OnDecline)
		end

		OptionWindow:Remove()
	end)
	No:Dock(RIGHT)
	No:SetWide(200 * zclib.wM)
	No:DockMargin(10 * zclib.wM, 20 * zclib.hM, 20 * zclib.wM, 20 * zclib.hM)
end

/*
	Allows to input a name
*/
function zgo2.vgui.TextInput(text, OnConfirm, OnDecline,Default)

	local InputString = Default
	local AmountTextArea

	local main = vgui.Create("EditablePanel")
	main:MakePopup()
	main:SetText("")
	main:SetSize(zclib_main_panel:GetWide(), zclib_main_panel:GetTall())
	main:Center()
	main.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a200" ])

		if input.IsKeyDown(KEY_ESCAPE) and IsValid(s) then
			s:Remove()
		end

		if s:IsHovered() and IsValid(AmountTextArea) and not AmountTextArea:IsEditing() then
			s:SetCursor("hand")

			if input.IsMouseDown(MOUSE_LEFT) then
				if s.LeftClicked == nil then
					s.LeftClicked = true
					s:DoClick()
				end
			else
				s.LeftClicked = nil
			end
		end
	end
	main.DoClick = function() main:Remove() end

	local parentwindow = vgui.Create("DPanel", main)
	parentwindow:SetSize(600 * zclib.wM, 250 * zclib.hM)
	parentwindow:Center()
	parentwindow.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "ui02" ])

		draw.SimpleText(text, zclib.GetFont("zclib_font_big"), w / 2, 30 * zclib.hM, zclib.colors[ "text01" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local MainTextArea = vgui.Create("DPanel", parentwindow)
	MainTextArea:Dock(TOP)
	MainTextArea:SetTall(40* zclib.hM)
	MainTextArea:DockMargin(20 * zclib.wM, 90 * zclib.hM, 20 * zclib.wM, 0 * zclib.hM)
	MainTextArea.Paint = function(s, w, h)
		draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a50" ])
	end

	AmountTextArea = vgui.Create("DTextEntry", MainTextArea)
	AmountTextArea:Dock(FILL)
	AmountTextArea:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
	AmountTextArea:SetPaintBackground(false)
	AmountTextArea:SetDrawLanguageID(false)

	AmountTextArea.Paint = function(s, w, h)
		s:DrawTextEntryText(color_white, zclib.colors[ "textentry" ], color_white)
	end

	AmountTextArea.PerformLayout = function(s, width, height)
		s:SetFontInternal(zclib.GetFont("zclib_font_medium"))
	end

	AmountTextArea.OnChange = function()
		InputString = AmountTextArea:GetValue()
	end

	// Sets the money amount of the text entry to this default value
	if Default then AmountTextArea:SetValue(Default) end

	local yes = zgo2.vgui.Button(parentwindow, zgo2.language[ "Confirm" ], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "green01" ], function()
		pcall(OnConfirm, InputString)
		main:Remove()
	end)
	yes:Dock(LEFT)
	yes:SetWide(200 * zclib.wM)
	yes:DockMargin(20 * zclib.wM, 20 * zclib.hM, 0 * zclib.wM, 20 * zclib.hM)

	local No = zgo2.vgui.Button(parentwindow, zgo2.language["Cancel"], zclib.GetFont("zclib_font_mediumsmall"), zclib.colors[ "red01" ], function()
		if OnDecline then pcall(OnDecline) end
		main:Remove()
	end)
	No:Dock(RIGHT)
	No:SetWide(200 * zclib.wM)
	No:DockMargin(10 * zclib.wM, 20 * zclib.hM, 20 * zclib.wM, 20 * zclib.hM)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/player/cl_player.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

zclib.Hook.Add("zclib_PlayerInitialized", "zgo2_zclib_PlayerInitialized", function()

	// NOTE This is really important since we only can build the materials once the draw function of the client is running
	timer.Simple(1,function()

		// Lets preload some fancy images which can be used for the ScreenEffect later
		zclib.Imgur.GetMaterial("7MWdbsI", function(result) end)
		zclib.Imgur.GetMaterial("a28XrS6", function(result) end)
		zclib.Imgur.GetMaterial("qlBMyAB", function(result) end)
		zclib.Imgur.GetMaterial("dD44NaU", function(result) end)
		zclib.Imgur.GetMaterial("SJNDvNB", function(result) end)
		zclib.Imgur.GetMaterial("8SXjP1Y", function(result) end)
		zclib.Imgur.GetMaterial("6QtEPYP", function(result) end)
		zclib.Imgur.GetMaterial("Xvd21ZO", function(result) end)
		zclib.Imgur.GetMaterial("TMbL3hA", function(result) end)
		zclib.Imgur.GetMaterial("9vesYIc", function(result) end)
		zclib.Imgur.GetMaterial("p8hx90B", function(result) end)
		zclib.Imgur.GetMaterial("7BKe2Tt", function(result) end)
		zclib.Imgur.GetMaterial("xizvhL7", function(result) end)
		zclib.Imgur.GetMaterial("kX4KPrQ", function(result) end)

		zgo2.Print("PreBuild Bong Skins")

		local keyId = 1
		timer.Create("zclib_load_bongs_materials", 0.3, table.Count(zgo2.config.Bongs), function()
			local key = table.GetKeys(zgo2.config.Bongs)[keyId]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

			local bongTable = zgo2.config.Bongs[key]

			if istable(bongTable) then
				local data = zgo2.Bong.VerifyData(bongTable)
				zgo2.config.Bongs[key] = data

				// Predownload the imgur images
				zclib.Imgur.GetMaterial(tostring(data.style.url), function(result)
					zgo2.Bong.RebuildMaterial(data)
				end)
			end

			keyId = keyId + 1
		end)

		-- timer.Simple(0.2,function()
		-- 	for k, v in pairs(zgo2.config.Bongs) do
		-- 		local data = zgo2.Bong.VerifyData(v)
		-- 		zgo2.config.Bongs[k] = data

		-- 		// Predownload the imgur images
		-- 		zclib.Imgur.GetMaterial(tostring(data.style.url), function(result)
		-- 			zgo2.Bong.RebuildMaterial(data)
		-- 		end)
		-- 	end
		-- end)

		-- timer.Simple(0.4,function()
		-- 	// Send the player the default plants
		-- 	for k, v in pairs(zgo2.Plant.GetAll()) do

		-- 		local data = zgo2.Plant.VerifyData(v)

		-- 		// Build normal plant materials
		-- 		zgo2.Plant.RebuildMaterial(data)

		-- 		timer.Simple(0, function()
		-- 			// Build dried plant materials
		-- 			zgo2.Plant.RebuildMaterial(data,false,true)
		-- 		end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		-- 		// Download ScreenEffect BaseTexture
		-- 		zclib.Imgur.GetMaterial(tostring(data.screeneffect.basetexture_url), function()

		-- 			// Download ScreenEffect refract texture
		-- 			zclib.Imgur.GetMaterial(tostring(data.screeneffect.refract_url), function()

		-- 				zgo2.ScreenEffect.RebuildMaterial(data)
		-- 			end)
		-- 		end)

		-- 		if data.screeneffect.audio_music and data.screeneffect.audio_music ~= "" then
		-- 			zgo2.ScreenEffect.SetMusic(data,data.screeneffect.audio_music)
		-- 		end
		-- 	end
		-- end)

		// SUNSET PERF 22/12/2026 : boucle "zclib_load_pots_materials" retiree. Elle lisait zgo2.config.Bongs avec les cles des
		// plantes : 10 textures de plante par bong, que rien n'utilise. Les vraies plantes sont faites par LoadPlantData (sh_plant.lua).

		timer.Simple(0.6, function()
			for k, v in pairs(zgo2.config.Pots) do

				local data = zgo2.Pot.VerifyData(v)

				zgo2.config.Pots[k] = data

				// Predownload the imgur images
				zclib.Imgur.GetMaterial(tostring(data.style.url), function(result)
					zgo2.Pot.RebuildMaterial(data)
				end)
			end
		end)

		timer.Simple(10, function()
			LocalPlayer().zgo2_Initialized = true
			zgo2.Print("Fully Initialized!")
		end)
	end)
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/player/sh_player.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Player = zgo2.Player or {}

/*
	Checks if the player is a weed grower
*/
function zgo2.Player.IsWeedGrower(ply)
	local job = zclib.Player.GetJob(ply)
	local CorrectJob = true
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	if (zgo2.config.Jobs.Pro and table.Count(zgo2.config.Jobs.Pro) > 0 and zgo2.config.Jobs.Pro[ job ] ~= true) and (zgo2.config.Jobs.Basic and table.Count(zgo2.config.Jobs.Basic) > 0 and zgo2.config.Jobs.Basic[ job ] ~= true) and (zgo2.config.Jobs.Amateur and table.Count(zgo2.config.Jobs.Amateur) > 0 and zgo2.config.Jobs.Amateur[ job ] ~= true) then
		CorrectJob = false
	end

	return CorrectJob
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

/*
	Performs a rank and job check for the provided player and data
*/
function zgo2.Player.CanUse(ply,data)

	// Does the player have the correct job to buy this item?
	if data.jobs and table.Count(data.jobs) > 0 and not data.jobs[zclib.Player.GetJob(ply)] then return false , true , false end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	// Does the player have the correct rank to buy this item?
	if data.ranks and table.Count(data.ranks) > 0 and not zclib.Player.RankCheck(ply, data.ranks) then return false , false ,true end
	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_convar.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if CLIENT then
    zclib.Convar.Create("zgo2_cl_smoothgrow", "1", {FCVAR_ARCHIVE})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	zclib.Convar.Create("zgo2_cl_dynlight", "0", {FCVAR_ARCHIVE})
	zclib.Convar.Create("zgo2_cl_lightsprite", "1", {FCVAR_ARCHIVE})
	zclib.Convar.Create("zgo2_cl_lightbeam", "1", {FCVAR_ARCHIVE})
	zclib.Convar.Create("zgo2_cl_drawskank", "1", {FCVAR_ARCHIVE})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962


else
	zclib.Convar.Create("zgo2_sv_growspeed", "1", {FCVAR_ARCHIVE})
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_effects.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


zclib.NetEvent.AddDefinition("zgo2_clipper_play", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	if not ent:IsValid() then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	zgo2.Plant.UpdateMaterial(ent,zgo2.Plant.GetData(ent:GetWeedID()))

	ent:SetBodygroup(4,1)

	zclib.Animation.PlayTransition(ent,"output", 1,"idle",1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	// PLay weed bud fall sound effect
	ent:EmitSound("zgo2_clipper_weed_output")
end)

zclib.NetEvent.AddDefinition("zgo2_pot_adddirt", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	if not ent:IsValid() then return end

	zclib.Effect.ParticleEffect("zgo2_dirt_fill", ent:GetPos(), ent:GetAngles(), ent)
end)

zclib.NetEvent.AddDefinition("zgo2_pot_expodedirt", {
	[1] = {
		type = "vector"
	}
}, function(received)
	local pos = received[1]
	if not pos then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	zclib.Effect.ParticleEffect("zgo2_dirt_explo", pos, angle_zero, nil)
end)

zclib.NetEvent.AddDefinition("zgo2_plant_leafexplode", {
	[1] = {
		type = "vector"
	},
	[2] = {
		type = "uiint"
	},
	[3] = {
		type = "uiint"
	},
}, function(received)
	local pos = received[1]
	if not pos then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	local PlantID = received[2]
	if not PlantID then return end

	local scale = (received[3] or 100) / 100

	zclib.Sound.EmitFromPosition(pos,"zgo2_plant_cut")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

	local PlantData = zgo2.Plant.GetData(PlantID)
	if not PlantData then return end

	zgo2.util.ParticleExplosion(pos,5,math.Round(10 * scale),1,function()
		return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid
	end)
end)

zclib.NetEvent.AddDefinition("zgo2_plant_leafrushling", {
	[1] = {
		type = "entity"
	},
	[2] = {
		type = "vector"
	},
}, function(received)

	local Plant = received[1]
	if not IsValid(Plant) then return end
	if not Plant:IsValid() then return end

	local AttackerPos = received[2]

	local pos = Plant:LocalToWorld(Plant:OBBCenter())
	if not pos then return end

	local PlantID = Plant:GetPlantID()
	if not PlantID then return end

	local scale = Plant:GetModelScale()

	zclib.Sound.EmitFromPosition(pos,"zgo2_leaf_rustling")

	// Causes the entity to jiggle
	Plant.JiggleDirection = Plant:GetPos() - AttackerPos
	Plant.JiggleStrength = 1

	local PlantData = zgo2.Plant.GetData(PlantID)
	if not PlantData then return end

	zgo2.util.ParticleExplosion(pos,3 * scale,math.Round(10 * scale),1,function()
		return "!zgo2_plant_leaf0" .. math.random(1, 2) .. "_dried_" .. PlantData.uniqueid
	end)
end)

zclib.NetEvent.AddDefinition("zgo2_buy", {
	[1] = {
		type = "vector"
	}
}, function(received)
	local pos = received[1]
	if pos == nil then return end
	zclib.Effect.ParticleEffect("zgo2_buy", pos, angle_zero, LocalPlayer())
	zclib.Sound.EmitFromPosition(pos,"cash")
end)

zclib.NetEvent.AddDefinition("zgo2_destruction", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	local effect = zgo2.Destruction.Effects[ent:GetClass()]
	if effect then effect(ent) end
end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_materials.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.colors = zgo2.colors or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

zgo2.colors[ "green01" ] = Color(103, 140, 77, 255)
zgo2.colors[ "orange01" ] = Color(243, 116, 53, 50)
zgo2.colors[ "orange02" ] = Color(243, 116, 53)
zgo2.colors[ "orange03" ] = Color(247, 147, 26)
zgo2.colors[ "violett01" ] = Color(152, 86, 194)

-- SUNSET PERF 17/12/2026 : images chargees a la premiere utilisation (zclib.Materials.Get) et plus
-- pendant l'ecran de connexion : 1,2 s de blocage en moins pour chaque joueur qui arrive.
-- Cote serveur rien ne change. Le registre vient du pack Workshop de Zero : on l'enveloppe ici.
local Material = Material
if CLIENT then
	local fMaterial = Material
	Material = function(sChemin, sOptions) return { bDiffere = true, sChemin, sOptions } end
	if zclib.Materials.Get ~= zclib.Materials.SunsetGet then
		local fGet = zclib.Materials.Get
		function zclib.Materials.Get(index)
			local m = fGet(index)
			if istable(m) and m.bDiffere then
				m = fMaterial(m[1], m[2])
				zclib.Materials.Add(index, m)
			end
			return m
		end
		zclib.Materials.SunsetGet = zclib.Materials.Get
	end
end

zclib.Materials.Add("zgo2_editor_bg",Material("materials/zerochain/zgo2/editor_bg.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_stats",Material("materials/zerochain/zgo2/stats_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_weed",Material("materials/zerochain/zgo2/leaf_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_seed",Material("materials/zerochain/zgo2/seed_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_screeneffect",Material("materials/zerochain/zgo2/screeneffect_icon.png", "noclamp smooth"))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

zclib.Materials.Add("zgo2_icon_light",Material("materials/zerochain/zgo2/light_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_water",Material("materials/zerochain/zgo2/water_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_power",Material("materials/zerochain/zgo2/power_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_scissor",Material("materials/zerochain/zgo2/scissor_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_pot",Material("materials/zerochain/zgo2/pot_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_tent",Material("materials/zerochain/zgo2/tent_icon.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_icon_seedbox_uv",Material("materials/zerochain/zgo2/seedbox_uv.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_map",Material("materials/zerochain/zgo2/map.jpg", "noclamp smooth"))
zclib.Materials.Add("zgo2_map_night",Material("materials/zerochain/zgo2/map_night.jpg", "noclamp smooth"))
zclib.Materials.Add("zgo2_map_timezone",Material("materials/zerochain/zgo2/map_timezone.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_map_clouds",Material("materials/zerochain/zgo2/map_clouds.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_icon_plane",Material("materials/zerochain/zgo2/plane_icon.png", "noclamp smooth"))
zclib.Materials.Add("zgo2_icon_cargo",Material("materials/zerochain/zgo2/map_icons/cargo.png", "noclamp smooth"))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

zclib.Materials.Add("zgo2_sun_mask",Material("materials/zerochain/zgo2/sun_mask.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_hexagon",Material("materials/zerochain/zgo2/hexagon.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_pot_proximity",Material("materials/zerochain/zgo2/pot_proximity.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_icon_splice",Material("materials/zerochain/zgo2/splice_icon.png", "noclamp smooth"))

zclib.Materials.Add("zgo2_icon_illegal",Material("materials/zerochain/zgo2/zgo2_illegal_indicator.png", "noclamp smooth"))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_precache.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

game.AddParticles("particles/zgo2_water_vfx.pcf")
PrecacheParticleSystem("zgo2_water_tail")
PrecacheParticleSystem("zgo2_water_explosion")

game.AddParticles("particles/zgo2_dirt_vfx.pcf")
PrecacheParticleSystem("zgo2_dirt_fill")
PrecacheParticleSystem("zgo2_dirt_explo")

game.AddParticles("particles/zgo2_bong_vfx.pcf")
PrecacheParticleSystem("zgo2_vm_fire")
PrecacheParticleSystem("zgo2_ent_fire")

game.AddParticles("particles/zgo2_lighter_vfx.pcf")
PrecacheParticleSystem("zgo2_lighter_flame")

game.AddParticles("particles/zgo2_buy_vfx.pcf")
PrecacheParticleSystem("zgo2_buy")

game.AddParticles("particles/zgo2_generator_vfx.pcf")
PrecacheParticleSystem("zgo2_damaged")
PrecacheParticleSystem("zgo2_exaust")
PrecacheParticleSystem("zgo2_electro")

game.AddParticles("particles/zgo2_splice_vfx.pcf")
PrecacheParticleSystem("zgo2_scan")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

timer.Simple(1,function()

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_lightray01.mdl")

	for k,v in pairs(zgo2.Plant.Shapes) do zclib.CacheModel(v) end

	zclib.CacheModel("models/hunter/misc/sphere025x025.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_plant_root.mdl")

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_photowall.mdl")

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_weedstick.mdl")

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_weedblock.mdl")

	/*
		Precache Shop Item Models
	*/
	for _, v in pairs(zgo2.Shop.List) do
		if v.items then
			for _, data in pairs(v.items) do
				if data and data.mdl then
					zclib.CacheModel(data.mdl)
				end
			end
		end
	end

	/*
		Precache Bong Models
	*/
	for k,v in pairs(zgo2.Bong.Types) do
		zclib.CacheModel(v.wm)
	end

	// Precache any model which is used in the cargo Thumbnail for the Snapshoter system
	for k,v in pairs(zgo2.Cargo.List) do
		if v and v.GetThumbnailData then
			local dat = v.GetThumbnailData()
			if dat and dat.model then
				zclib.CacheModel(dat.model)
			end
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break01.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break02.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break03.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break04.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break05.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break06.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break07.mdl")
	zclib.CacheModel("models/zerochain/props_growop2/zgo2_doobytable_break08.mdl")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3
]=])
A("addons/gms_zero_weed/lua/","zgo2/util/sh_snapshoter.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/


/*

	The plant images

*/
zclib.RenderData.Add("zgo2_plant", {
	ang = Angle(0, 0, 0),
	FOV = 10,
	CamPosOverwrite = Vector(-1200, 0, 50),
	EyeAngOverwrite = Angle(0, 0, 0),
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_plant",function(ItemData)
		if ItemData.PlantID then
			return "zgo2/plant_" .. ItemData.PlantID
		end
	end)

	zclib.Hook.Add("zclib_Snapshoter_Overwrite_FOV","zclib_Snapshoter_Overwrite_FOV_ZerosGrowOP2", function( ItemData)
		if ItemData and ItemData.class == "zgo2_plant" and ItemData.PlantID then
			return 12
		end
	end)

	zclib.Hook.Add("zclib_Snapshoter_Overwrite_CamPos","zclib_Snapshoter_Overwrite_CamPos_ZerosGrowOP2", function( ItemData)
		if ItemData and ItemData.class == "zgo2_plant" and ItemData.PlantID then
			return Vector(-700, 0,55 )
		end
	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Plant", function(PlantRoot, ItemData)
		if ItemData and ItemData.class == "zgo2_plant" and ItemData.PlantID then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			local PlantData = zgo2.Plant.GetData(ItemData.PlantID)

			PlantRoot.IsEditor = true

			// Update the plants root model
			zgo2.Plant.Update(PlantRoot,PlantData,1)

			// Draw pot
			if not IsValid(PlantRoot.PotModel) then
				PlantRoot.PotModel = zclib.ClientModel.Add("models/zerochain/props_growop2/zgo2_pot01.mdl", RENDERGROUP_OTHER)
				PlantRoot.PotModel:SetLOD( 0 )
				PlantRoot.PotModel:SetBodygroup(1,1)
				PlantRoot.PotModel:SetSkin(1)
			end
			if IsValid(PlantRoot.PotModel) then
				render.Model({
					model = PlantRoot.PotModel:GetModel(),
					pos = Vector(0,0,-15),
					angle = Angle(0,0,0)
				}, PlantRoot.PotModel)
			end

			// Apply the plant material
			zgo2.Plant.UpdateMaterial(PlantRoot, PlantData)

			// Remove any existing 3d models
			PlantRoot:CallOnRemove("zgo2_plant_mat_" .. ItemData.PlantID, function(ent)
				if IsValid(PlantRoot.PotModel) then PlantRoot.PotModel:Remove() end
			end)
		end
	end)
end

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	The jar images

*/
zclib.RenderData.Add("zgo2_jar", {
	ang = Angle(0, 0, 0),
	FOV = 11,
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_jar",function(ItemData)
		if ItemData.PlantID then
			return "zgo2/jar_" .. ItemData.PlantID
		end
	end)

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Jar", function(JarEntity, ItemData)
		if ItemData and ItemData.class == "zgo2_jar" and ItemData.PlantID then
			JarEntity:SetBodygroup(0, 1)
			JarEntity:SetBodygroup(1, 1)
			JarEntity:SetBodygroup(2, 1)
			JarEntity:SetBodygroup(3, 1)
			JarEntity:SetBodygroup(4, 1)
			zgo2.Plant.UpdateMaterial(JarEntity, zgo2.Plant.GetData(ItemData.PlantID))
		end
	end)
end


/*

	The jar images

*/
zclib.RenderData.Add("zgo2_weedblock", {
	ang = Angle(0, 0, 0),
	FOV = 11,
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_weedblock",function(ItemData)
		if ItemData.PlantID then
			return "zgo2/weedblock_" .. ItemData.PlantID
		end
	end)

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Weedblock", function(JarEntity, ItemData)
		if ItemData and ItemData.class == "zgo2_weedblock" and ItemData.PlantID then
			zgo2.Plant.UpdateMaterial(JarEntity, zgo2.Plant.GetData(ItemData.PlantID))
		end
	end)
end

/*

	The bong images

*/
zclib.RenderData.Add("zgo2_bong", {
	ang = Angle(0, 45, 0),
	FOV = 11,
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_bong",function(ItemData)
		if ItemData.BongID then
			return "zgo2/bong_" .. ItemData.BongID
		end
	end)

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Bong", function(BongEntity, ItemData)
		if ItemData and ItemData.class == "zgo2_bong" and ItemData.BongID then
			zgo2.Bong.ApplyMaterial(BongEntity,zgo2.Bong.GetData(ItemData.BongID))
		end
	end)

	zclib.Hook.Add("zclib_PreRenderStartProductImage", "zclib_PreRenderStartProductImage_ZerosGrowOP2_Bong", function(ItemData)
		if ItemData and ItemData.class == "zgo2_bong" and ItemData.BongID then
			zgo2.Bong.RebuildMaterial(zgo2.Bong.GetData(ItemData.BongID))
		end
	end)
end

/*

	The pot images

*/
zclib.RenderData.Add("zgo2_pot", {
	ang = Angle(0, 180, 0),
	FOV = 10,
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_pot",function(ItemData)
		if ItemData.PotID then
			return "zgo2/pot_" .. ItemData.PotID
		end
	end)

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Pot", function(PotEntity, ItemData)
		if ItemData and ItemData.class == "zgo2_pot" and ItemData.PotID then
			local data = zgo2.Pot.GetData(ItemData.PotID)

			if data then
				PotEntity:SetModelScale(data.scale or 1, 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

				if data.hose then
					PotEntity:SetBodygroup(2, 1)
				end

				zgo2.Pot.ApplyMaterial(PotEntity, data)
			end
		end
	end)

	zclib.Hook.Add("zclib_PreRenderStartProductImage", "zclib_PreRenderStartProductImage_ZerosGrowOP2_Pot", function(ItemData)
		if ItemData and ItemData.class == "zgo2_pot" and ItemData.PotID then
			zgo2.Pot.RebuildMaterial(zgo2.Pot.GetData(ItemData.PotID))
		end
	end)
end


zclib.RenderData.Add("zgo2_backmix", {
	ang = Angle(0, 180, 0),
	FOV = 10,
})

zclib.RenderData.Add("zgo2_mixer", {
	ang = Angle(0, -90, 0),
	FOV = 10,
})

zclib.RenderData.Add("zgo2_doobytable", {
	ang = Angle(0, 180, 0),
	FOV = 10,
})

zclib.RenderData.Add("zgo2_oven", {
	ang = Angle(0, -90, 0),
	FOV = 10,
})

zclib.RenderData.Add("zgo2_splicer", {
	ang = Angle(0, -90, 0),
	FOV = 10,
})

zclib.RenderData.Add("zgo2_seedlibary", {
	ang = Angle(0, 180, 0),
	FOV = 10,
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*

	The seed images

*/
zclib.RenderData.Add("zgo2_seed", {
	ang = Angle(0, 90, -90),
	CamPosOverwrite = Vector(-20, 0,0 ),
	EyeAngOverwrite = Angle(0, 0, 0),
	FOV = 30
})
if CLIENT then

	zclib.Snapshoter.SetPath("zgo2_seed",function(ItemData)
		if ItemData.PlantID then
			return "zgo2/seed_" .. ItemData.PlantID
		end
	end)

	zclib.Hook.Add("zclib_PreRenderStartProductImage", "zclib_PreRenderStartProductImage_ZerosGrowOP2_Seed", function(ItemData)
		if ItemData and ItemData.class == "zgo2_seed" and ItemData.PlantID then
			zgo2.Seed.RebuildMaterial(zgo2.Plant.GetData(ItemData.PlantID), false)
		end
	end)

	zclib.Hook.Add("zclib_RenderProductImage", "zclib_RenderProductImage_ZerosGrowOP2_Seed", function(ent, ItemData)
		if ItemData and ItemData.class == "zgo2_seed" and ItemData.PlantID then
			local PlantData = zgo2.Plant.GetData(ItemData.PlantID)
			ent:SetSubMaterial(0, "!zgo2_seedbox_" .. PlantData.uniqueid)
			ent:SetSubMaterial(2, "!zgo2_plant_bud_dried_" .. PlantData.uniqueid)
		end
	end)
end
]=])

