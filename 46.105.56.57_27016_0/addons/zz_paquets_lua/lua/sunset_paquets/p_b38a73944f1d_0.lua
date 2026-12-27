-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_b38a73944f1d.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_escore2/lua/","escore2/core/es2_build.lua",[=[
local format = string.format
local clamp = math.Clamp	

--Register new fonts
esclib:SetFontName("escore2")
esclib:SetFont("Montserrat")
esclib:RegisterAdaptiveFont("escore2")

esclib:SetFontName("escore2_alt")
esclib:SetFont("Preview")
esclib:RegisterAdaptiveFont("escore2_alt")


local function empty_fn() end

escore2.is_opened = false
escore2.EndAnim = empty_fn

local function format_time(time_format)
	local currentTime = os.date("*t")

	local hour = currentTime.hour
	local hours12 = hour
    local suffix = "AM"

    if hours12 >= 12 then
        suffix = "PM"
        if hours12 > 12 then
            hours12 = hours12 - 12
        end
    elseif hours12 == 0 then
        hours12 = 12
    end

	-- {hour}:{minute}:{second} --24 time format
	-- {hour12}:{minute}:{second} {am_pm} --12 hours format
	-- {time}, 24 hours time format
	-- {time12}, 12 hours time format
	local final_str = esclib.text:KeyFormat(time_format, {
		["hour"] = format("%02d", hour),
		["minute"] = format("%02d", currentTime.min),
		["second"] = format("%02d", currentTime.sec),
		["hour12"] = format("%02d", hours12),
		["am_pm"] = suffix,
	})

	return final_str
end


function escore2:Build()
	if not escore2.addon:GetVar("subtitle") then 
		print("[escore2][warning] Var from server isn't recieved.")
	end --When addon doesn't recieved data from server

	if self:IsValid() then escore2.bg:Remove() end
	local clr = escore2.addon:GetColors()
	local lply = LocalPlayer()

	local bg = vgui.Create("EditablePanel")
	bg:SetAlpha(0)
	bg:SetSize(esclib.scrw, esclib.scrh)
	bg:Hide()
	bg.MousePos = {["x"]=esclib.scrw*0.5, ["y"]=esclib.scrh*0.5}
	local draw_blur = escore2.addon:GetVar("blur")
	function bg:Paint(w,h)
		if draw_blur then
			esclib.draw:Blur(self,4)
		end

		draw.RoundedBox(0,0,0,w,h,clr.main.bg)
	end

	local particle_pnl = bg:Add("escore2.particle_panel")
	particle_pnl:SetSize(bg:GetWide(),bg:GetTall())

	if escore2.addon:GetVar("enable_effect") then
		local effect = (escore2.addon:GetVar("effect") or {})[1]
		if effect == "dots" then
			particle_pnl:SetEffectClass(escore2.DotsParticle)
			particle_pnl:CreateParticles(esclib:AdaptiveSize(100))
		elseif effect == "snow" then
			particle_pnl:SetEffectClass(escore2.SnowParticle)
			particle_pnl:CreateParticles(esclib:AdaptiveSize(100))
		end
	end

	local base_panel = bg:Add("DPanel")
	base_panel:SetSize(bg:GetWide()*escore2.addon:GetVar("size_w"), bg:GetTall())
	base_panel:SetX(bg:GetWide()*0.5 - base_panel:GetWide()*0.5)
	base_panel.Paint = nil


	local logo_mat = Material("error")
	local logo_w, logo_h = esclib:AdaptiveSize(escore2.addon:GetVar("logo_w")), esclib:AdaptiveSize(escore2.addon:GetVar("logo_h"))
	local clr_red = Color(255,0,0)
	local logo_url = escore2.addon:GetVar("logo_url") or ""
	escore2.addon:DownloadMaterial(logo_url, function(mat)
		logo_mat = mat or logo_mat
	end, function(errMsg)
		print("[escore2] Failed to download material <link:"..logo_url.."> Error message: ["..errMsg.."]")
	end)


	local font = esclib:AdaptiveFont("escore2", 26, 500)
	local title_pnl = base_panel:Add("DPanel")
	title_pnl:SetTall(draw.GetFontHeight(font)+logo_h)
	title_pnl:DockMargin(0,10,0,0)
	title_pnl:Dock(TOP)

	local time_fmt = (escore2.addon:GetVar("timeformat") or {})[1]
	if time_fmt == "s_12h_format" then
		time_fmt = "{hour12}:{minute} {am_pm}"
	else
		time_fmt = "{hour}:{minute}"
	end

	local format = escore2.addon:GetVar("subtitle") or ""

	local next_draw = 0
	local formatted_str = ""
	function title_pnl:Paint(w,h) 

		if next_draw < RealTime() then
			formated_str = esclib.text:KeyFormat(format, {
				["ping"] = tostring(lply:Ping()),
				["nick"] = tostring(lply:Nick()),
				["usergroup"] = tostring(lply:GetUserGroup()),
				["online"] = tostring(player.GetCount()) or "0",
				["time"] = format_time(time_fmt)
			})
			next_draw = RealTime()+1
		end
		esclib.draw:ShadowText(formated_str, font, w*0.5, h-5, clr.main.sub_title, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1)

		esclib.draw:Material(w*0.5-logo_w*0.5,0,logo_w,logo_h,clr.default.white,logo_mat)
	end


	local topbar_font = esclib:AdaptiveFont("escore2", 26, 500)
	local topbar_pnl = base_panel:Add("DPanel")
	topbar_pnl:SetTall(draw.GetFontHeight(topbar_font)+10)
	topbar_pnl:DockMargin(0,10,8,0)
	topbar_pnl:Dock(TOP)
	topbar_pnl:InvalidateParent(true)
	topbar_pnl.Paint = function(self,w,h)
		-- draw.RoundedBox(8,0,0,w,h,clr.main.bg2)
	end
	

	escore2:CalculateColumnWidths()
	local columns = escore2:GetAvailableColumns()
	local column_count = #columns


	---------------
	--# COLUMNS #--
	---------------
	for _, col_name in ipairs(columns) do
		local col_value = escore2:GetColumn(col_name)
		if not col_value then continue end
		if not col_value.init_topbar then continue end
		
		local middle_topbar = topbar_pnl:Add("DButton")
		middle_topbar:Dock(LEFT)
		middle_topbar:SetWide(topbar_pnl:GetWide() * col_value:GetWide())
		middle_topbar:SetText("")
		middle_topbar:SetFont(topbar_font)
		middle_topbar.name = col_name

		col_value.init_topbar(col_value, middle_topbar) --init panel values

		middle_topbar.DoClick = function(self) escore2:SortByCol(self.name) end
	end

	local player_base_panel = base_panel:Add("esclib.scrollpanel")
	escore2.player_base_panel = player_base_panel
	player_base_panel:Dock(FILL)
	player_base_panel:SetScrollSpeed(16)
	player_base_panel.VBar.btnGrip:Hide()
	-- player_base_panel.VBar.btnGrip.Paint = function(self, w,h)
	-- 	draw.RoundedBox(0,0,0,w,h,clr.player.bg)
	-- end
	player_base_panel:PerformLayout()
	player_base_panel:InvalidateParent(true)
	player_base_panel.ply_child = {}
	player_base_panel.Paint = function(self,w,h)
		-- draw.RoundedBox(0,0,0,w,h,Color(255,0,0))
	end


	--Populate category functions
	local categoryFunctions = {}
	for column_name,column_values in pairs(escore2:GetAllColumns()) do
		if isfunction(column_values["category_name_func"]) then
			categoryFunctions[column_name] = column_values["category_name_func"]
		end
	end

	function escore2:ClearCategories()
		if not IsValid(player_base_panel) then return end
		for _, pnl in pairs(player_base_panel.category_panels or {}) do
			if IsValid(pnl) then
				pnl:Remove()
			end
		end
		player_base_panel.category_panels = {}
	end

	function escore2:Update()

		-- SUNSET PERF 22/12/2026 : les en-têtes de catégorie sont réutilisés d'un Update à l'autre
		-- (avant : tous détruits puis recréés, même à chaque image de l'ouverture d'une ligne).
		-- Tout ce qui les décrit est remis plus bas ; ceux qui ne servent plus sont retirés à la fin.
		local old_categories = player_base_panel.category_panels or {}
		player_base_panel.category_panels = {}

		for i = #player_base_panel.ply_child, 1, -1 do
			local pnl = player_base_panel.ply_child[i]
			if not IsValid(pnl) or not IsValid(pnl:GetPlayer()) then
				table.remove(player_base_panel.ply_child, i)
			else
				if hook.Run("escore2.player_filter", pnl:GetPlayer()) then
					pnl:Hide()
				else
					pnl:Show()
				end
			end
		end
	
		local pos_y = 0
		local last_category = nil
		
		local category_font = esclib:AdaptiveFont("escore2", 30, 500)
		local list_material = escore2:GetMaterial("list.png")
		local interval = escore2.addon:GetVar("interval") or 3
		for k, v in ipairs(player_base_panel.ply_child) do
			if not v:IsVisible() then continue end
			if not IsValid(v:GetPlayer()) then continue end
			
			local sort_column = escore2.sort_column
			local column = escore2:GetColumn(sort_column)
			if not column then continue end

			local category = column:GetCategoryNameFunc() or ""
			if isfunction(category) then category = category(v:GetPlayer()) end
	
			if category ~= "" and category ~= last_category then
				last_category = category
	
				if not player_base_panel.category_panels then
					player_base_panel.category_panels = {}
				end
	
				if not player_base_panel.category_panels[category] then
					local cat_panel = old_categories[category]
					old_categories[category] = nil
					if not IsValid(cat_panel) then
						cat_panel = player_base_panel:Add("escore2.category_pnl")
					end
					
					cat_panel:SetSize(player_base_panel:GetWide()-8, draw.GetFontHeight(category_font) + 2)
					cat_panel:SetPos(cat_panel:GetX(), pos_y)
					cat_panel:SetText(category)
					cat_panel:SetFont(category_font)
					cat_panel:SetIcon(list_material)
					cat_panel:SetColor(clr.main.text)
					cat_panel:SetIconColor(clr.main.text)
					cat_panel:SetPlayer(v:GetPlayer())
					
					local init_fn = column:GetInitCategoryFunc()
					if isfunction(init_fn) then init_fn(column, cat_panel) end
					
					player_base_panel.category_panels[category] = cat_panel
					pos_y = pos_y + cat_panel:GetTall() + interval
				end
			end
	
			v:SetY(pos_y)
			pos_y = pos_y + v:GetTall() + interval
		end
		for _, pnl in pairs(old_categories) do
			if IsValid(pnl) then pnl:Remove() end
		end
		player_base_panel:Rebuild()
	end

	local player_panel_font = esclib:AdaptiveFont("escore2", 24, 500)
	local ply_panel_tall = draw.GetFontHeight(player_panel_font)+16

	-- SUNSET PERF 22/12/2026 : colonnes de 25 lignes par image au plus, de haut en bas (avant : toutes les lignes
	-- dans la même image). La suite est programmée avant de travailler : une ligne en erreur ne bloque pas les autres.
	local rows_waiting = 0
	local function FillColumns()
		if not IsValid(player_base_panel) then return end
		local left = 25
		for _, pnl in ipairs(player_base_panel.ply_child) do
			if IsValid(pnl) and not pnl.has_columns then
				if left == 25 then timer.Simple(0, FillColumns) end
				pnl.has_columns = true
				pnl:GenerateColumns(columns)
				left = left - 1
				if left == 0 then return end
			end
		end
	end

	function escore2:AddPlayerPanel(ply)
		if not IsValid(player_base_panel) then return end
		
		local ply_panel = player_base_panel:Add("escore2.player_bar")
		ply_panel:SetWide(player_base_panel:GetWide()-8)
		ply_panel:SetTall(ply_panel_tall)
		ply_panel:SetPlayer(ply)
		ply_panel:SetFont(player_panel_font)
		-- image suivante, après la mise à la taille faite par Init dans chaque ligne ; la dernière ligne lance le tout
		rows_waiting = rows_waiting + 1
		timer.Simple(0, function()
			rows_waiting = rows_waiting - 1
			if rows_waiting == 0 then FillColumns() end
		end)
	
		function ply_panel:OnOpen()
			if not escore2.addon:GetVar("multi_open") and IsValid(player_base_panel.opened_panel) then
				player_base_panel.opened_panel:Close()
			end
			player_base_panel.opened_panel = self

			-- player_base_panel:ScrollToChild(self, true)
		end
	
		function ply_panel:OnClose()
			player_base_panel.opened_panel = nil
		end
	
		function ply_panel:OnRemove()
			self:Hide() -- to properly edit positions
		end

		function ply_panel:AnimTick()
			escore2:Update()
		end
	
		-- SUNSET PERF 22/12/2026 : pas d'Update ici (coût au carré à l'ouverture), celui qui ajoute
		-- des lignes appelle ensuite SortPanels, qui trie puis refait toute la mise en page.
		table.insert(player_base_panel.ply_child, ply_panel)
	end

	function escore2:InitPlayers()
		player_base_panel:Clear()
		player_base_panel.ply_child = {}
		player_base_panel.opened_panel = nil
		player_base_panel.category_panels = {}
	
		for _, ply in ipairs(player.GetAll()) do
			escore2:AddPlayerPanel(ply)
		end
	end

	local bottom_panel = base_panel:Add("DPanel")
	bottom_panel:SetTall(base_panel:GetTall()*0.055)
	bottom_panel:Dock(BOTTOM)
	bottom_panel:InvalidateParent(true)
	bottom_panel.Paint = nil

	local layout = bottom_panel:Add("DIconLayout")
	layout:SetTall(bottom_panel:GetTall()-15)
	layout:SetY(10)
	layout:SetStretchWidth(true)
	layout:SetSpaceX(esclib:AdaptiveSize(15))
	layout:SetLayoutDir(LEFT)
	layout.Paint = nil

	local buttons = escore2:GetBottomButtons()
	local function compare(a,b)
		return a.position < b.position
	end
	local buttons_sorted = {}
	for _,btn in pairs(buttons) do
		table.insert(buttons_sorted, btn)
	end
	table.sort(buttons_sorted, compare)


	local white = Color(255,255,255)
	for _,v in ipairs(buttons_sorted) do
		local btn = layout:Add("DButton")
		btn:SetSize(layout:GetTall(), layout:GetTall())
		btn:SetText("")

		local hint_pnl = btn:eAddHint(v.name, nil, TEXT_ALIGN_TOP, bg)
		hint_pnl:SetTextColor(clr.main.text)
		hint_pnl:SetColor(color_transparent)
		hint_pnl:SetAccentColor(color_transparent)

		function btn:Paint(w,h)
			local hovered = self:IsHovered()
			esclib.draw:MaterialCenteredShadowed(w*0.5,h*0.5,h*0.48, hovered and v.hover_color or v.color, v.icon)
		end
		function btn:DoClick()
			v:OnClick()
		end
	end

	layout:SetX(bottom_panel:GetWide()*0.5 - layout:GetWide()*0.5)

	local search_base = bg:Add("EditablePanel")
	search_base:SetSize(bg:GetWide()*0.4, ply_panel_tall)
	search_base:SetPos(bg:GetWide()*0.5 - search_base:GetWide()*0.5, bottom_panel:GetY()+bottom_panel:GetTall()*0.5-search_base:GetTall()*0.5)
	search_base.opened = false
	search_base.busy = false
	search_base:Hide()
	search_base:SetKeyboardInputEnabled(true)
	function search_base:Paint(w,h)
		draw.RoundedBox(8,0,0,w,h,clr.search.bg)
	end
	escore2.search_base = search_base
	escore2.search_text = ""

	function search_base:OnKeyCodePressed(key)
		if key == KEY_TAB or key == KEY_ENTER then
			escore2:ToggleSearch()
			return true
		end

		if key == KEY_ESCAPE then
			escore2:ToggleSearch()
			escore2:Close()
			return true
		end
	end

	local close_btn = search_base:Add("DButton")
	close_btn:Dock(LEFT)
	close_btn:SetWidth(search_base:GetTall())
	close_btn:SetText("")
	local search_btn = escore2:GetBottomButton("search")
	local mat = search_btn.icon
	function close_btn:Paint(w,h)
		local hovered = self:IsHovered()
		esclib.draw:MaterialCenteredShadowed(h*0.5,h*0.5, h*0.35, hovered and search_btn.hover_color or search_btn.color, mat)
	end
	function close_btn:DoClick()
		escore2:ToggleSearch()
	end

	local font = esclib:AdaptiveFont("escore2", 26, 500)
	local tentry = search_base:Add("DTextEntry")
	tentry:Dock(FILL)
	tentry:Hide()
	tentry:SetText("")
	tentry:SetFont(font)
	local text = escore2.addon:Translate("search_placeholder")
	function tentry:Paint(w,h)
		if tentry:GetText() == "" then
			draw.SimpleText(text,font,5,h*0.5-2,clr.search.text_gray,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
			draw.SimpleText("Enter / Tab",font,w-20,h*0.5-1,clr.search.text,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		end

		self:DrawTextEntryText( clr.search.text, clr.search.highlight, clr.search.text )
	end


	function tentry:OnChange()
		escore2.search_text = tentry:GetText()
		escore2:SortPanels()
	end

	hook.Remove("escore2.player_filter", "escore2.search_hook")
	hook.Add("escore2.player_filter", "escore2.search_hook", function(ply)
		if not IsValid(tentry) then
			hook.Remove("escore2.player_filter", "escore2.search_hook")
			return
		end

		local value = tentry:GetText():lower()
		if value == "" then return end
		if not string.find(ply:Nick():lower(), value, nil, true) then

			if string.StartsWith(ply:SteamID():lower(), value) then
				return false
			end

			if string.StartsWith(ply:SteamID64(), value) then
				return false
			end

			return true
		end
	end)

	function tentry:AllowInput( char )
		if char == "`" then return true end
		return false
	end

	function tentry:OnKeyCode(key)
		if not search_base.busy then
			search_base:OnKeyCodePressed(key)
		end
	end

	function escore2:ToggleSearch()
		if search_base.opened then
			search_base.busy = true
			bottom_panel:Show()
			search_base.opened = false
			
			tentry:Hide()
			tentry:SetText("")
			tentry:OnChange()
			bg:SetKeyboardInputEnabled(false)

			search_base:SetAlpha(255)
			search_base:AlphaTo(0,0.1, 0, function()
				search_base.busy = false
				search_base:Hide()
			end)

			close_btn:Dock(NODOCK)
			close_btn:SetX(0)
			close_btn:MoveTo(search_base:GetWide()*0.5 - close_btn:GetWide()*0.5, 0, 0.1, 0, -1, function()
				close_btn:Dock(LEFT)
			end)
		else
			search_base.busy = true
			bottom_panel:Hide()
			search_base.opened = true
			
			tentry:Show()
			tentry:RequestFocus()

			tentry:SetParent(search_base)
			tentry:SetPos(500,500)

			search_base:SetKeyboardInputEnabled(true)
			search_base:MakePopup()
			search_base:SetPopupStayAtBack( true )

			close_btn:Dock(NODOCK)
			close_btn:SetX(search_base:GetWide()*0.5 - close_btn:GetWide()*0.5)
			close_btn:MoveTo(0, 0, 0.1, 0, -1, function()
				close_btn:Dock(LEFT)
			end)

			search_base:Show()
			search_base:SetAlpha(0)
			search_base:AlphaTo(255,0.1, 0, function()
				search_base.busy = false
			end)
		end
	end

	self:InitPlayers()
	self:InitSorts()

	escore2.bg = bg
	escore2.is_opened = false
	return bg
end

function escore2:IsValid()
	return IsValid(escore2.bg)
end

function escore2:IsOpened()
	return escore2.is_opened
end

function escore2:Open()
	if self.addon:GetVar("toggle_mode") and self:IsOpened() then
		self:Close()
		return
	end

	self:EndAnim()

	if not self:IsValid() then escore2:Build() end
	escore2.bg:Show()
	if escore2.sort_dirty then
		escore2:SortPanels() -- tri demandé menu fermé (il finit par un Update)
	else
		escore2:Update()
	end
	gui.EnableScreenClicker( true )
	input.SetCursorPos( escore2.bg.MousePos["x"], escore2.bg.MousePos["y"] )

	escore2.EndAnim = esclib:NewAnimation(0.1, 0, 0.9, function()
		escore2.is_opened = true
		escore2.EndAnim = empty_fn
		escore2.bg:SetAlpha(255)
	end, function(frac)
		if not IsValid(escore2.bg) then return 1 end

		escore2.bg:SetAlpha(clamp(255*frac, 0, 255))
	end)
end

function escore2:Close()
    if not IsValid(escore2.bg) then return end
	if IsValid(escore2.search_base) and escore2.search_base.opened then 
		return 
	end

	self:EndAnim()
	
	--save cursor pos
	local mx, my = input.GetCursorPos()
	escore2.bg.MousePos["x"] = mx
	escore2.bg.MousePos["y"] = my
	gui.EnableScreenClicker( false )

	escore2.EndAnim = esclib:NewAnimation(0.05, 0, -1, function()
		escore2.is_opened = false
		escore2.bg:Hide()
		escore2.EndAnim = empty_fn
		escore2.bg:SetAlpha(0)
	end, function(frac)
		if not IsValid(escore2.bg) then return 1 end

		escore2.bg:SetAlpha(clamp(255*(1-frac), 0, 255))
	end)
end

concommand.Add("escore2_open", function()
	escore2:Open()
end)

concommand.Add("escore2_close", function()
	escore2:Close()
end)

concommand.Add("escore2_rebuild", function()
	escore2:Build()
end)

concommand.Add("escore2_clear_cache", function()
	escore2.addon:ClearDownloadCache()
	escore2:Build()
end)


--REMOVE STANDART GAMEMODE HOOKS
hook.Add("InitPostEntity", "escore2.removehooks", function()
	timer.Simple(0,function()
		GAMEMODE.ScoreboardShow = nil
		GAMEMODE.ScoreboardHide = nil

		hook.Remove("ScoreboardHide", "FAdmin_scoreboard")
		hook.Remove("ScoreboardShow", "FAdmin_scoreboard")
	end)
end)

hook.Add( "ScoreboardShow", "escore2.show", function()
	hook.Remove("ScoreboardHide", "FAdmin_scoreboard")
	hook.Remove("ScoreboardShow", "FAdmin_scoreboard")
	
	escore2:Open()
end )

hook.Add( "ScoreboardHide", "escore2.hide", function()
	if escore2.addon:GetVar("toggle_mode") then return end
	escore2:Close()
end )


hook.Add("escore2_skin_changed","escore2.skin_changed_reload",function(skin_name)
	if escore2:IsValid() then
		escore2:Build()
	end
end)

hook.Add("escore2_settings_changed","escore2.onsettings_change",function(needrestart, changed_vars)
	if escore2:IsValid() then
		timer.Simple(0,function()
			escore2:Build()
		end)
	end
end)

--Remove default scoreboard show after reload
hook.Add("OnReloaded","escore2.on_gm_reload",function()
	timer.Simple(0,function()
		GAMEMODE.ScoreboardShow = nil
		GAMEMODE.ScoreboardHide = nil
	end)
end)

--On resolution change
hook.Add( "OnScreenSizeChanged", "escore2.onscreenchange", function(oldw,oldh)
	
	if escore2:IsValid() then
		escore2.bg:Remove() --Need to rebuild panel
	end
	-- escore2:Build()
end)

function escore2:GetCurrentPlayerList()
	local player_list = {}
	if not IsValid(escore2.player_base_panel) then return player_list end -- menu retiré (changement de résolution)

	for _,pnl in ipairs(escore2.player_base_panel.ply_child or {}) do
		local ply = pnl:GetPlayer()
		if not IsValid(ply) then continue end
		player_list[ply:SteamID64()] = true
	end

	return player_list
end

--Not Stable
gameevent.Listen("player_connect_client")
hook.Add( "player_connect_client", "escore2.on_player_connected", function( data )
	if escore2.AddPlayerPanel then
		if data and data.index then
			
			timer.Simple(1, function() --wait when entity is created
				local ply = Entity( data.index+1 )
				if not IsValid(ply) then return end

				local player_list = escore2:GetCurrentPlayerList()
				
				if not player_list[ply:SteamID64()] then
					escore2:AddPlayerPanel(ply)
					escore2:SortPanels()
				end
			end)
		end
	end
end)

function escore2:UpdateLoop()
	if not escore2:IsValid() then return end

	local player_list = escore2:GetCurrentPlayerList()

	local added = false
	for _,ply in ipairs(player.GetAll()) do
		if not player_list[ply:SteamID64()] then
			escore2:AddPlayerPanel(ply)
			added = true
		end
	end
	if added then escore2:SortPanels() end
end

timer.Remove("es2.update_loop")
timer.Create("es2.update_loop", 10, -1, function() 
	escore2:UpdateLoop()
end)


--lua refresh
if escore2:IsValid() then
	escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/core/es2_buttons.lua",[=[
local function get_admin_mod()
    return (escore2.addon:GetVar("admin_mod") or {})[1]
end

local function rank_access_check()
    local ranks = escore2.addon:GetVar("rank_form")
    local user_group = LocalPlayer():GetUserGroup() or ""

    local rank = ranks[user_group] or {}
    if rank["rank_admin_cmds"] then
        return true --return any value here
    end
end

----------------------
--# BOTTOM BUTTONS #--
----------------------
-- You can see available methods in file 
-- escore2\lua\escore2\core\common\es2_button_meta.lua
local search_btn = escore2:NewBottomButton("search")
search_btn:SetIcon(escore2:GetMaterial("search.png"))
search_btn:SetIconColor(175, 232, 255)
search_btn:SetPosition(1)
search_btn:SetTranslatedName("button_search")
function search_btn:OnClick()
    escore2:ToggleSearch()
end

local settings_btn = escore2:NewBottomButton("settings")
settings_btn:SetIcon(escore2:GetMaterial("cog.png"))
settings_btn:SetIconColor(163, 175, 179)
settings_btn:SetPosition(2)
settings_btn:SetTranslatedName("button_settings")
function settings_btn:OnClick()
    RunConsoleCommand("esettings", "escore2")
    escore2:Close()
end



----------------------
--# ACTION BUTTONS #--
----------------------
-- You can see available methods in file 
-- escore2\lua\escore2\core\common\es2_button_meta.lua

--GENERAL CATEGORY
local category = escore2:NewActionButtonCategory("category_common")
category:SetColor(Color(63, 86, 107)) --Buttons inherit this

-- Open profile
category:AddButton("action_open_profile")
:SetIcon(escore2:GetMaterial("steam.png"))
:SetFunc(function(self, ply, button_panel)
    ply:ShowProfile()
end)

-- Copy profile link
category:AddButton("action_copy_profile")
:SetIcon(escore2:GetMaterial("link.png"))
:SetFunc(function(self, ply, button_panel)
    local steam_url = string.format("http://steamcommunity.com/profiles/%s", ply:SteamID64())
    SetClipboardText(steam_url)
end)

-- Mute / Unmute
local muted_icon = escore2:GetMaterial("muted.png")
local unmuted_icon = escore2:GetMaterial("unmuted.png")
category:AddButton("action_mute")
:SetNameTranslateKey(escore2.addon:Translate("action_mute"))
:SetIcon(unmuted_icon)
:SetInitFunc(function(self, ply, button_panel) --invokes multiple times! (on update and change size)
    self:SetIcon(ply:IsMuted() and muted_icon or unmuted_icon)
    self:SetNameTranslateKey(ply:IsMuted() and "action_unmute_cl" or "action_mute_cl")
end)
:SetFunc(function(self, ply, button_panel)
    ply:SetMuted(not ply:IsMuted()) --switch
    self:Update()
end)


-- Copy SteamID
category:AddButton("action_copy_steamid")
:SetIcon(escore2:GetMaterial("copy.png"))
:SetFunc(function(self, ply, button_panel)
    SetClipboardText(ply:SteamID())
end)
:SetCheckFunc(function(self, target, ply) 
    if target ~= "context" then return false end
end)

-- Copy SteamID64
category:AddButton("action_copy_steamid64")
:SetIcon(escore2:GetMaterial("copy.png"))
:SetFunc(function(self, ply, button_panel)
    SetClipboardText(ply:SteamID64())
end)
:SetCheckFunc(function(self, target, ply) 
    if target ~= "context" then return false end
end)



--ADMIN CATEGORY
local category = escore2:NewActionButtonCategory("category_admin")
category:SetPosition(2)
category:SetColor(Color(196, 187, 64)) --Buttons inherit this
category:SetCheckFunc(function(self, target, ply) --target: ["player", "context"]
    local count = 0
    local buttons = self:GetButtons()
    for _,button_info in ipairs(buttons) do
        if button_info:GetCheckFunc()(button_info, target, ply) == false then continue end
        count = count + 1
    end

    if count < 1 then return false end
end)


--Goto command
category:AddButton("action_goto")
:SetIcon(escore2:GetMaterial("goto.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    if admin_mod == "sam" then
        RunConsoleCommand("sam", "goto", target:SteamID64())
    elseif admin_mod == "ulx" then
        RunConsoleCommand("ulx", "goto", target:Nick())
    elseif admin_mod == "fadmin" then
        RunConsoleCommand("fadmin", "goto", target:Nick())
    elseif admin_mod == "sadmin" then
        RunConsoleCommand("sa", "goto", target:SteamID64())
    end
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if ply == LocalPlayer() then return false end
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)
    

--Bring command
category:AddButton("action_bring")
:SetIcon(escore2:GetMaterial("bring.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    if admin_mod == "sam" then
        RunConsoleCommand("sam", "bring", target:SteamID64())
    elseif admin_mod == "ulx" then
        RunConsoleCommand("ulx", "bring", target:Nick())
    elseif admin_mod == "fadmin" then
        RunConsoleCommand("fadmin", "bring", target:Nick())
    elseif admin_mod == "sadmin" then
        RunConsoleCommand("sa", "bring", target:SteamID64())
    end
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if ply == LocalPlayer() then return false end
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)


--Return command
category:AddButton("action_return")
:SetIcon(escore2:GetMaterial("return.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    if admin_mod == "sam" then
        RunConsoleCommand("sam", "return", target:SteamID64())
    elseif admin_mod == "ulx" then
        RunConsoleCommand("ulx", "return", target:Nick())
    elseif admin_mod == "sadmin" then
        RunConsoleCommand("sa", "return", target:SteamID64())
    end
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    local forbidden_admin_mods = {
        ["fadmin"] = true --no return command for fadmin
    }

    if rank_access_check() and not forbidden_admin_mods[get_admin_mod()] then return true end --allow
    return false --prevent to be visible
end)


--Freeze command
category:AddButton("action_freeze")
:SetIcon(escore2:GetMaterial("freeze.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    if admin_mod == "sam" then
        RunConsoleCommand("sam", "freeze", target:SteamID64())
    elseif admin_mod == "ulx" then
        RunConsoleCommand("ulx", "freeze", target:Nick())
    elseif admin_mod == "fadmin" then
        RunConsoleCommand("fadmin", "freeze", target:Nick())
    elseif admin_mod == "sadmin" then
        RunConsoleCommand("sa", "freeze", target:SteamID64())
    end
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)


--Unfreeze command
category:AddButton("action_unfreeze")
:SetIcon(escore2:GetMaterial("unfreeze.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    if admin_mod == "sam" then
        RunConsoleCommand("sam", "unfreeze", target:SteamID64())
    elseif admin_mod == "ulx" then
        RunConsoleCommand("ulx", "unfreeze", target:Nick())
    elseif admin_mod == "fadmin" then
        RunConsoleCommand("fadmin", "unfreeze", target:Nick())
    elseif admin_mod == "sadmin" then
        RunConsoleCommand("sa", "unfreeze", target:SteamID64())
    end
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)
    

--Kick button
category:AddButton("action_kick")
:SetIcon(escore2:GetMaterial("kick.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    esclib:TextInputWindow(escore2.addon:Translate("enter_reason"), "", false, false, function(reason)
        if admin_mod == "sam" then
            RunConsoleCommand("sam", "kick", target:SteamID64(), reason)
        elseif admin_mod == "ulx" then
            RunConsoleCommand("ulx", "kick", target:Nick(), reason)
        elseif admin_mod == "fadmin" then
            RunConsoleCommand("fadmin", "kick", target:Nick(), reason)
        elseif admin_mod == "sadmin" then
            RunConsoleCommand("sa", "kick", target:SteamID64(), reason)
        end
    end, nil, escore2.addon:GetLanguage())
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)


--Ban button
category:AddButton("action_ban")
:SetIcon(escore2:GetMaterial("ban.png"))
:SetFunc(function(self, target, button_panel)
    local admin_mod = get_admin_mod()

    esclib:TextInputWindow(escore2.addon:Translate("enter_duration"), "", false, false, function(duration)
        if not duration or duration == "" then return end

        esclib:TextInputWindow(escore2.addon:Translate("enter_reason"), "", false, false, function(reason)
            if not reason or reason == "" then return end

            if admin_mod == "sam" then
                RunConsoleCommand("sam", "ban", target:SteamID64(), duration, reason)
            elseif admin_mod == "ulx" then
                RunConsoleCommand("ulx", "ban", target:Nick(), duration, reason)
            elseif admin_mod == "fadmin" then
                RunConsoleCommand("fadmin", "ban", target:Nick(), duration, reason)
            elseif admin_mod == "sadmin" then
                RunConsoleCommand("sa", "ban", target:SteamID64(), duration, reason)
            end
        end, nil, escore2.addon:GetLanguage())

    end, nil, escore2.addon:GetLanguage())
end)
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if rank_access_check() then return true end --allow
    return false --prevent to be visible
end)


--FSpectate
category:AddButton("action_spectate")
:SetIcon(escore2:GetMaterial("ghost.png"))
:SetFunc(function(self, target, button_panel)
    RunConsoleCommand("FSpectate", target:Nick())
end)   
:SetCheckFunc(function(self, target, ply)--target: ["player", "context"]
    if rank_access_check() and FSpectate ~= nil then return true end --allow
    return false --prevent to be visible
end)
    








if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/core/es2_columns.lua",[=[
local floor, clamp, ceil, round, max = math.floor, math.Clamp, math.ceil, math.Round, math.max
local GetLang = LANG and LANG.GetUnsafeLanguageTable or nil

------------------------
--# SHARED FUNCTIONS #--
------------------------
function round_decimals(num, num_decimal_places)
    local mult = 10^(num_decimal_places or 0)
    return floor(num * mult + 0.5) / mult
end

--Get lighter color by amount
local function lighter(clr, amount)
    amount = amount or 50
    clr.r = clamp(clr.r+amount, 0, 255)
    clr.g = clamp(clr.g+amount, 0, 255)
    clr.b = clamp(clr.b+amount, 0, 255)
end

local function default_sort(v1, v2, inverse)
    if inverse then
        return v1 > v2
    else
        return v1 < v2
    end
end

local function default_custom_check(self)
    return true
end

local function darkrp_custom_check(self)
    return DarkRP ~= nil
end

local function shared_topbar_func(self, pnl)
    local clr = escore2.addon:GetColors()
    local font = pnl:GetFont()
    local text = self.column_name and escore2.addon:Translate(self.column_name) or ""

    local function getArrow()
        if escore2.sort_column == self.name then
            if self.inversed_sort then
                return escore2.sort_order == "ascending" and " [↑]" or " [↓]"
            else
                return escore2.sort_order == "ascending" and " [↓]" or " [↑]"
            end
        end
        return ""
    end

    if text == "" then
        local hint_pnl = pnl:eAddHint(escore2.addon:Translate(pnl.name))
        hint_pnl:SetTextColor(clr.main.text)
        hint_pnl:SetColor(color_transparent)
        hint_pnl:SetAccentColor(color_transparent)
    end


    local shadow_clr = Color(0,0,0, 100)
    local icon = self.icon
    pnl.Paint = function(self,w,h)
        local hovered = self:IsHovered()
        local arrow = getArrow()
        local hw = w*0.5
        local hh = h*0.5
        
        local full_text = text .. arrow
        if text ~= "" then
            esclib.draw:ShadowText(full_text, font, hw, hh, hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
        end

        if icon then
            local icon_size = h*0.25
            if text ~= "" then
                local tw, th = esclib.util:TextSize(full_text, font)
                esclib.draw:MaterialCenteredShadowed(hw - tw*0.5 - icon_size - 7, hh+1, icon_size, hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
            else
                esclib.draw:MaterialCenteredShadowed(hw, hh+1, icon_size, hovered and clr.main.text_hover or clr.main.icon, icon, 1, shadow_clr)
                esclib.draw:ShadowText(arrow, font, hw + icon_size*2 + 5, hh, hovered and clr.main.text_hover or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
            end
        end
    end
end

local function UpdateIf(self, condition)
    if escore2.sort_column == self.name and condition then
        escore2:QueueSort() -- SUNSET PERF 22/12/2026 : un seul tri par image, pas un par ligne
    end
end






-------------------------------------
--# TAGS STAFF (BAN / JAIL / AFK) #--
-------------------------------------
-- Inscriptions en couleur a droite du nom RP, visibles uniquement par le staff.
-- L'ordre de la table est l'ordre d'affichage.
local staff_tags = {
    { text = "BAN",  color = Color(235, 60, 60),  nwvar = "SBan:Banned" },       -- sunseteasy_ban
    { text = "JAIL", color = Color(255, 150, 0),  nwvar = "SJail:InJail" },      -- opti_sunset_jailsys
    { text = "AFK",  color = Color(70, 165, 255), nwvar = "SunsetAFK:InAFK" },   -- opti_sunset_afk_v2
}
for _, tag in ipairs(staff_tags) do
    tag.bg = Color(tag.color.r, tag.color.g, tag.color.b, 35)
end

-- Repli si SAdmin n'est pas charge (copie de SAdmin.Config.AdminRanks)
local fallback_staff_ranks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true
}

local function is_staff(ply)
    if not IsValid(ply) then return false end
    local ranks = SAdmin and SAdmin.Config and SAdmin.Config.AdminRanks or fallback_staff_ranks
    return ranks[ply:GetUserGroup()] == true
end

-- Tags actifs de ply, vide si le joueur local n'est pas staff
local function get_staff_tags(ply)
    local active = {}
    if not IsValid(ply) or not is_staff(LocalPlayer()) then return active end

    for _, tag in ipairs(staff_tags) do
        if ply:GetNWBool(tag.nwvar, false) then
            active[#active + 1] = tag
        end
    end
    return active
end

----------------
--# NICKNAME #--
----------------
local column = escore2:NewColumn("col_nickname")
column:SetFixedWide(0.28)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("user.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local clr = escore2.addon:GetColors()
    local l_ply = LocalPlayer()
    local ply = main_pnl:GetPlayer()
    local dock_margin = floor(pnl:GetTall()*0.12)

    local is_me = l_ply == ply
    local is_friend = ply:GetFriendStatus() == "friend"

    local avatar = pnl:Add("esclib.circle_avatar")
    avatar:SetSize(main_pnl:GetTall()-dock_margin*2, main_pnl:GetTall()-dock_margin*2)
    avatar:SetPlayer(ply, 128)
    avatar:DockMargin(dock_margin,dock_margin,dock_margin,dock_margin)
    avatar:Dock(LEFT)

    local nickname_pnl = pnl:Add("DPanel")
    nickname_pnl:Dock(FILL)

    local next_draw = 0
    local val = ""
    local tags = {}
    local tag_font = esclib:AdaptiveFont("escore2", 18, 700)
    local you_format = escore2.addon:Translate("you_format") or "%s"
    local friend_format = escore2.addon:Translate("friend_format") or "%s"
    nickname_pnl.Paint = function(_, w,h)

        if next_draw < RealTime() then
            val = ply:Nick()
            tags = get_staff_tags(ply)
            next_draw = RealTime()+1
        end
        
        -- grad_text:Draw(5,h*0.5-1, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local text_clr = clr.player.text
        local text = val
        if is_me then
            text_clr = clr.player.me
            text = string.format(you_format, text)
        elseif is_friend then
            text_clr = clr.player.friend
            text = string.format(friend_format, text)
        end
        local font = pnl:GetFont()
        draw.SimpleText(text, font, 5 ,h*0.5-1, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if #tags == 0 then return end

        -- Tags BAN / JAIL / AFK a droite du nom (staff uniquement)
        surface.SetFont(font)
        local x = 5 + surface.GetTextSize(text) + 8

        surface.SetFont(tag_font)
        local _, th = surface.GetTextSize("A")
        local pad = 6
        local tag_h = th + 4
        local tag_y = floor(h*0.5 - tag_h*0.5)

        for _, tag in ipairs(tags) do
            local tag_w = surface.GetTextSize(tag.text) + pad*2
            draw.RoundedBox(4, x, tag_y, tag_w, tag_h, tag.bg)
            draw.SimpleText(tag.text, tag_font, x + tag_w*0.5, h*0.5-1, tag.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            x = x + tag_w + 4
        end
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1, ply2, inverse)
    if escore2.search_text ~= "" then
        --levenshtein distance
        local d1 = escore2:SearchDistance(ply1:Nick())
        local d2 = escore2:SearchDistance(ply2:Nick())

        if d1 ~= d2 then
            return d1 > d2
        end
    end

    if not inverse then
        return ply1:Nick() > ply2:Nick()
    else
        return ply1:Nick() < ply2:Nick()
    end
end)

--------------------------
--# DARKRP JOBS COLUMN #--
--------------------------
local column = escore2:NewColumn("col_job")
if CLIENT and esclib:IsTTT() then column:SetName("col_role") end
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("job.png"))

local function ttt_isbody_found(ply)
    return ply:GetNWBool("body_found", false)
end

--if player dead and body is found or player not dead and he is spectator
local function is_founded_dead_or_spec(ply)
    return (ply:IsDeadTerror() and ttt_isbody_found(ply)) or (not ply:IsDeadTerror() and ply:IsSpec())
end

local function GetJobValue(ply)
    if esclib:IsTTT() then
        local L = GetLang()

        if (ply:IsDeadTerror() and ttt_isbody_found(ply)) then
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        elseif (not ply:IsDeadTerror() and ply:IsSpec()) then
            return L["spectators"] or "n/a"
        else
            local role = ply:GetRoleStringRaw()
            return role and L[role]
        end
    elseif DarkRP ~= nil then
        return ply:getDarkRPVar("job")
    else
        return "?"
    end
end

local role_colors = {
    traitor = Color(255, 45, 45, 255),
    innocent = Color(45, 255, 45, 255),
    detective = Color(93, 93, 255),
    dead = Color(100,100,100)
};

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()

    local next_draw = 0
    local job = GetJobValue(ply)
    local jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
    pnl.Paint = function(pnl, w,h)

        if next_draw < RealTime() then
            local newjob = GetJobValue(ply)
            UpdateIf(self, job ~= newjob)
            job = newjob

            if esclib:IsTTT() then
                jobcolor = role_colors.innocent
                --if player dead and body is found or player not dead and he is spectator
                if (is_founded_dead_or_spec(ply)) then
                    jobcolor = role_colors.dead
                elseif ply:GetTraitor() then
                    jobcolor = role_colors.traitor
                elseif ply:GetDetective() then
                    jobcolor = role_colors.detective
                end
            else
                jobcolor = team.GetColor(ply:Team()) or main_pnl.clr.player.text
                lighter(jobcolor)
            end

            next_draw = RealTime()+1
        end

        if job then
            esclib.draw:ShadowText(job, main_pnl.font, w*0.5, h*0.5, jobcolor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)

column:SetInversedSort(true)
column:SetSortFunc(function(ply1,ply2, inverse)
    if escore2.search_text ~= "" then
        --levenshtein distance
        local d1 = escore2:SearchDistance(ply1:Nick())
        local d2 = escore2:SearchDistance(ply2:Nick())

        if d1 ~= d2 then
            return default_sort(d1, d2, true)
        end
    end

    if esclib:IsTTT() then
        local category1 = GetJobValue(ply1) or ""
        local category2 = GetJobValue(ply2) or ""
        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        --alive sort
        local category1 = is_founded_dead_or_spec(ply1) and 1 or 2
        local category2 = is_founded_dead_or_spec(ply2) and 1 or 2

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end
    elseif DarkRP then
        local category1 = "1"
        local category2 = "2"
        if DarkRP ~= nil then
            category1 = ply1:getJobTable()["category"]
            category2 = ply2:getJobTable()["category"]
        end

        if category1 ~= category2 then
            return default_sort(category1, category2, not inverse)
        end

        local job1 = GetJobValue(ply1) or "1"
        local job2 = GetJobValue(ply2) or "2"

        if job1 ~= job2 then
            return default_sort(job1, job2, not inverse)
        end
    end

    local nick1 = ply1:Nick() or "1"
    local nick2 = ply2:Nick() or "2"

    if nick1 ~= nick2 then
        return default_sort(nick1, nick2, not inverse)
    end

    return default_sort(ply1:SteamID64(), ply2:SteamID64(), not inverse) --we need to be stable there 
end)

column:SetCategoryNameFunc(function(ply)
    if not IsValid(ply) then return end
    
    if esclib:IsTTT() then
        return GetJobValue(ply) or "n/a"
    elseif DarkRP ~= nil then
        if escore2.addon:GetVar("merge_jobs") then
            local job_table = (ply.getJobTable and ply:getJobTable()) or {}
            return job_table["category"] or ""
        else
            return GetJobValue(ply) or ""
        end
    end
end)

local category_colors = {}
if DarkRP then
    for k,v in ipairs(DarkRP.getCategories().jobs) do
        local clr = v["color"]
        if clr then
            clr = table.Copy(clr)
            lighter(clr, 120)
            category_colors[v["name"]] = clr
        end
    end
end

column:SetInitCategoryFunc(function(self, panel)
    local ply = panel:GetPlayer()
    local skin_clr = escore2.addon:GetColors()
    if escore2.addon:GetVar("merge_jobs") then
        local clr = category_colors[panel:GetText()]

        if esclib:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        end

        if clr then 
            panel:SetColor(clr)
            panel:SetIconColor(clr)
        end
    else
        if not IsValid(ply) then return end

        local clr = skin_clr.player.text
        if esclib:IsTTT() then
            clr = role_colors.innocent
            if is_founded_dead_or_spec(ply) then
                clr = role_colors.dead
            elseif ply:GetTraitor() then
                clr = role_colors.traitor
            elseif ply:GetDetective() then
                clr = role_colors.detective
            end
        else
            clr = team.GetColor(ply:Team()) or skin_clr.player.text
            lighter(clr, 120)
        end

        panel:SetColor(clr)
        panel:SetIconColor(clr)
    end
    panel:SetIcon(self.icon)
end)


------------------------
--# USERGROUP COLUMN #--
------------------------
local column = escore2:NewColumn("col_rank")
column:SetFixedWide(0.25) -- Sunset (15/12/2026) : « grade · VIP » sur une ligne ; la place vient de la colonne Argent
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetIcon(escore2:GetMaterial("star.png"))

-- Sunset (14/12/2026) : le VIP est à part du grade SAM (addon sunseteasy_vip). Un staff VIP affiche ses deux
-- grades (« Modo Confirmé · VIP OR »), un joueur VIP seulement son VIP. Toujours sur une seule ligne : si ça ne
-- tient pas dans la colonne, le texte est réduit juste ce qu'il faut (RANG_TAILLE_MIN au plus petit).
-- Le grade qui classe un joueur (tri et catégories) : son grade SAM, ou son VIP pour un simple joueur.
local RANG_TAILLE = 24       -- la taille du texte des lignes (player_panel_font, es2_build.lua)
local RANG_TAILLE_MIN = 10

local function sunset_rang(ply)
    local g = ply:GetUserGroup() or "user"
    if g == "user" and SunsetVIP then
        local v = SunsetVIP.Grade(ply)
        if v then return v end
    end
    return g
end

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text

    local ug_settings = escore2.addon:GetVar("rank_form")

    local next_draw = 0
    local last_w = 0
    local group = ""
    local vip = ""
    local font = main_pnl.font

    local group_gradient = nil   -- grade SAM (ou VIP seul pour un joueur)
    local vip_gradient = nil     -- VIP d'un staff
    local sep_gradient = nil
    local radial_mat = esclib:GetMaterial("radial_gradient.png")
    local radial_color = false

    -- Le texte d'un grade d'après les réglages du scoreboard (nom, couleurs, lueur) ; nil si le grade est masqué
    local function rank_text(key, steam_id, f)
        local set = ug_settings[key]
        if steam_id and ug_settings[steam_id] then set = ug_settings[steam_id] end
        if set then
            if set["rank_draw"] == false then return nil, false end
            local col1 = set["rank_color1"] or color_white
            local col2 = set["rank_color2"] or color_white
            local glow = false
            if set["rank_glow"] then
                glow = esclib.util:ColorMean(col1, col2)
                glow.a = 20
            end
            return esclib.draw:GradientText(set["rank_name"] or key, f, col1, col2), glow
        end
        -- VIP pas réglé dans le scoreboard : nom et couleur de sunseteasy_vip
        local g = SunsetVIP and SunsetVIP.Grades and SunsetVIP.Grades[key]
        if g then
            local c = g.couleur or color_white
            return esclib.draw:GradientText(g.nom or key, f, c, c), false
        end
        return esclib.draw:GradientText(key, f, color_white, color_white), false
    end

    local function build(f)
        local steam_id = ply:SteamID() or "?"
        group_gradient, vip_gradient, sep_gradient, radial_color = nil, nil, nil, false
        local joueur = group == "user" and not ug_settings[steam_id]
        if vip == "" then
            group_gradient, radial_color = rank_text(group, steam_id, f)
        elseif joueur then
            group_gradient, radial_color = rank_text(vip, nil, f)
        else
            group_gradient, radial_color = rank_text(group, steam_id, f)
            local glow
            vip_gradient, glow = rank_text(vip, nil, f)
            if not group_gradient then
                group_gradient, vip_gradient, radial_color = vip_gradient, nil, glow
            elseif vip_gradient then
                sep_gradient = esclib.draw:GradientText("  ·  ", f, clr, clr)
            end
        end
    end

    local function text_wide()
        if not group_gradient then return 0 end
        if not vip_gradient then return group_gradient.info.text_w end
        return group_gradient.info.text_w + sep_gradient.info.text_w + vip_gradient.info.text_w
    end

    -- Le texte à sa taille normale, ou plus petit s'il dépasse la place (en pixels)
    local function build_fit(place)
        build(font)
        local wide = text_wide()
        if wide <= place or place <= 0 then return end
        local size = max(RANG_TAILLE_MIN, floor(RANG_TAILLE * place / wide))
        while true do
            build(esclib:AdaptiveFont("escore2", size, 500) or font)
            if size <= RANG_TAILLE_MIN or text_wide() <= place then return end
            size = size - 1
        end
    end

    pnl.Paint = function(pnl, w,h)

        if next_draw < RealTime() or last_w ~= w then
            last_w = w
            local new_group = ply:GetUserGroup() or "?"
            local new_vip = SunsetVIP and SunsetVIP.Grade(ply) or ""
            if new_vip == new_group then new_vip = "" end   -- ancien grade SAM VIP (avant la bascule)
            UpdateIf(self, group ~= new_group or vip ~= new_vip)
            group, vip = new_group, new_vip

            build_fit(w - 8)

            next_draw = RealTime()+3 --every 3 seconds
        end

        if not group_gradient then return end

        local tw = text_wide()
        if vip_gradient then
            local gw, sw = group_gradient.info.text_w, sep_gradient.info.text_w
            local x = w*0.5 - tw*0.5
            group_gradient:Draw(x, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            sep_gradient:Draw(x + gw, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            vip_gradient:Draw(x + gw + sw, h*0.5, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            group_gradient:Draw(w*0.5, h*0.5, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if radial_color then
            esclib.draw:Material(w*0.5 - tw,-4,tw*2,h+10,radial_color,radial_mat)
        end
    end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = sunset_rang(ply1)
    local v2 = sunset_rang(ply2)

    if v1 == v2 then
        return default_sort(ply1:SteamID64(), ply2:SteamID64(), inverse) --we need to be stable there 
    else
        return default_sort(v1, v2, inverse)
    end
end)

column:SetCategoryNameFunc(function(ply)
    return sunset_rang(ply)
end)

column:SetInitCategoryFunc(function(self, panel)
    panel:SetIcon(self.icon)
end)


--------------------
--# DARKRP MONEY #--
--------------------
local column = escore2:NewColumn("col_darkrpmoney")
column:SetFixedWide(0.11) -- Sunset (15/12/2026) : place donnée à la colonne du grade (le métier garde la sienne)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(darkrp_custom_check)
column:SetIcon(escore2:GetMaterial("wallet.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.money
    local fmt_k = escore2.addon:Translate("money_format_k") or "%s"
    local fmt_m = escore2.addon:Translate("money_format_m") or "%s"
    local fmt_b = escore2.addon:Translate("money_format_b") or "%s"

    local next_draw = 0
    local val = 0
    local text = ""
    
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:getDarkRPVar("money") or 0
            UpdateIf(self, val ~= new_val)
            val = new_val

            local fmt = "%s"

            if val >= 1000000000 then
                new_val = new_val / 1000000000
                fmt = fmt_b
            elseif val >= 1000000 then
                new_val = new_val / 1000000
                fmt = fmt_m
            elseif val >= 10000 then
                new_val = new_val / 1000
                fmt = fmt_k
            end
            
            text = DarkRP.formatMoney( round_decimals(new_val, 2) )
            text = string.format(fmt, text)

            next_draw = RealTime()+1
        end
        draw.SimpleText(text, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

column:SetSortFunc(function(ply1,ply2, inverse)
    return default_sort(ply1:getDarkRPVar("money") or 0, ply2:getDarkRPVar("money") or 0, inverse)
end)



-------------
--# FRAGS #--
-------------
local column = escore2:NewColumn("col_frags")
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(default_custom_check)
column:SetName("")
column:SetIcon(escore2:GetMaterial("kill.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Frags() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Frags() or 0
    local v2 = ply2:Frags() or 0
    return default_sort(v1, v2, inverse)
end)



--------------
--# DEATHS #--
--------------
local column = escore2:NewColumn("col_deaths", "col_frags") --derived from class col_frags
column:SetIcon(escore2:GetMaterial("skull.png"))
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:Deaths() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(val, main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:Deaths() or 0
    local v2 = ply2:Deaths() or 0
    return default_sort(v1, v2, inverse)
end)



------------
--# Time #--
------------
--Needs UTime or SAM
local column = escore2:NewColumn("col_time")
column:SetIcon(escore2:GetMaterial("time.png"))
column:SetCustomCheckFunc(default_custom_check)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    if not ply.GetUTimeTotalTime then 
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return 
    end

    local clr = main_pnl.clr.player.time
    local next_draw = 0
    local val = ""
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetUTimeTotalTime() or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(esclib.util:NiceTime(val, true, true, false, false, escore2.addon:GetLanguage()), 
            main_pnl.font, 
            w*0.5, h*0.5, 
            clr, 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    if not ply1.GetUTimeTotalTime or not ply2.GetUTimeTotalTime then return false end
    local v1 = ply1:GetUTimeTotalTime() or 0
    local v2 = ply2:GetUTimeTotalTime() or 0
    return default_sort(v1, v2, inverse)
end)


------------
--# Level #--
------------
-- Needs Glorified Leveling https://github.com/GlorifiedPig/GlorifiedLeveling
-- OR Leveling System https://github.com/uen/Leveling-System
local column = escore2:NewColumn("col_level")
column:SetIcon(escore2:GetMaterial("level.png"))
column:SetCustomCheckFunc(function()
    if not GlorifiedLeveling and not LevelSystemConfiguration then 
        return false 
    end
    return true --allow
end)
column:SetFixedWide(0.05)
column:SetInitTopbarFunc(shared_topbar_func)
column:SetName("")
column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    if not GlorifiedLeveling and not LevelSystemConfiguration then 
        pnl.Paint = function(pnl, w,h)
            draw.SimpleText("-", main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return 
    end

    local clr = main_pnl.clr.player.time
    local next_draw = 0
    local val = ""
    local get_val = function(ply)
        if GlorifiedLeveling then
            return GlorifiedLeveling.GetPlayerLevel(ply) or 1
        elseif LevelSystemConfiguration then
            return ply:getDarkRPVar("level")
        else
            return "-"
        end
    end
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = get_val(ply) or ""
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        
        draw.SimpleText(val, 
            main_pnl.font, 
            w*0.5, h*0.5, 
            clr, 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    if not GlorifiedLeveling then return false end

    local v1 = get_val(ply1) or 0
    local v2 = get_val(ply2) or 0
    return default_sort(v1, v2, inverse)
end)



-----------------
--# TTT KARMA #--
-----------------
local column = escore2:NewColumn("col_ttt_karma")
column:SetInitTopbarFunc(shared_topbar_func)
column:SetCustomCheckFunc(function()
    if not esclib:IsTTT() then return false end
    return true
end)
column:SetIcon(escore2:GetMaterial("copy.png"))

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = main_pnl.clr.player.text
    local next_draw = 0
    local val = 0
    pnl.Paint = function(pnl, w,h)
        if next_draw < RealTime() then
            local new_val = ply:GetBaseKarma() or 0
            UpdateIf(self, val ~= new_val)
            val = new_val
            next_draw = RealTime()+1
        end
        draw.SimpleText(floor(val), main_pnl.font, w*0.5, h*0.5, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
column:SetSortFunc(function(ply1,ply2, inverse)
    local v1 = ply1:GetBaseKarma() or 0
    local v2 = ply2:GetBaseKarma() or 0
    return default_sort(v1, v2, inverse)
end)


------------
--# PING #--
------------
local column = escore2:NewColumn("col_buttons")
column:SetFixedWide(0.08)
column:SetCustomCheckFunc(default_custom_check)

column:SetInitTopbarFunc(function(self, pnl)
    local clr = escore2.addon:GetColors()
    pnl:SetMouseInputEnabled(false)
    pnl.Paint = nil
end)

column:SetInitPlayerbarFunc(function(self, pnl, main_pnl)
    local ply = main_pnl:GetPlayer()
    local clr = escore2.addon:GetColors()
    local font = esclib:AdaptiveFont("escore2", 20, 500)

    local next_draw = 0
    local ping = 0
    local postfix = escore2.addon:Translate("ping_postfix")
    local tw, th = 0, 0

    local bar_w = pnl:GetTall()*0.1
    local bar_h = ceil(pnl:GetTall()*0.3)
    local bar_gap = ceil(pnl:GetTall()*0.03)

    local bar_bg = clr.ping.bg
    local ping_ok = clr.ping.good
    local ping_medium = clr.ping.medium
    local ping_bad = clr.ping.bad
    local text_col = clr.ping.text

    local get_ping_col = function()
        local clr = ping_ok
        if ping <= 50 then
            clr = ping_ok
        elseif ping <= 100 then
            clr = ping_medium
        else
            clr = ping_bad
        end
        return clr
    end

    pnl.Paint = function(s, w,h)
        if next_draw < RealTime() then
            local new_ping = ply:Ping()
            UpdateIf(self, ping ~= new_ping)
            ping = new_ping

            tw, th = esclib.util:TextSize(ping..postfix, font)
            next_draw = RealTime()+1
        end

        local clr = get_ping_col()

        draw.SimpleText(ping..postfix, font, w-5, h*0.5, text_col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


        local x = w - tw - 10 - bar_w-bar_gap
        local y = h-(h-bar_h)*0.5+2

        local clr = get_ping_col()
        
        draw.RoundedBox(0,x,y-bar_h, bar_w, bar_h, ping <= 50 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.6), bar_w, ceil(bar_h*0.6), ping <= 100 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)

        draw.RoundedBox(0,x,y-ceil(bar_h*0.3), bar_w, ceil(bar_h*0.3), ping <= 1000 and clr or bar_bg)
        x = ceil(x-bar_w-bar_gap)
    end
end)


if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/vgui/es2_category_pnl.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "text", "Text")
AccessorFunc(PANEL, "font", "Font")
AccessorFunc(PANEL, "icon", "Icon")
AccessorFunc(PANEL, "color", "Color")
AccessorFunc(PANEL, "icon_color", "IconColor")
AccessorFunc(PANEL, "player", "Player")

function PANEL:Init()
    self.shadow_color = Color(0,0,0, 150)
end


function PANEL:Paint(w,h)
    -- draw.RoundedBox(8, 0,0,w,h,clr.main.bg2)
    -- draw.RoundedBox(0,text_w+35, h*0.5, w-text_w-40, 6, clr.main.bg)
    -- draw.RoundedBox(0,0, h*0.5, 15, 6, clr.main.bg)
    esclib.draw:MaterialCenteredShadowed(h*0.5, h*0.5+2, h*0.25, self.icon_color, self.icon, 1, self.shadow_color)
    esclib.draw:ShadowText(self.text, self.font, h+2, h*0.5, self.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
end

vgui.Register( "escore2.category_pnl", PANEL, "DPanel" );
]=])
A("addons/gms_escore2/lua/","escore2/vgui/es2_particle_pnl.lua",[=[
local random = math.random
local rand = math.Rand
local sqrt = math.sqrt
local sin = math.sin

local PANEL={}

local function extend(child, parent)
    setmetatable(child,{__index = parent}) 
end

--base class for particle
local Particle2D = {}
function Particle2D:New(parent_panel)
    if not IsValid(parent_panel) then error("No valid parent panel") end

    local obj = {}
    obj.panel = parent_panel

    obj.x = 0
    obj.y = 0
    obj.ix = 0 --inertia x
    obj.iy = 0 --inertia y

    obj.w = 4 --width
    obj.h = 4 --height

    obj.color = Color(255,255,255)
    
    setmetatable(obj, self)
    self.__index = self

    return obj
end

function Particle2D:Paint()
    surface.SetDrawColor( self.color.r, self.color.g, self.color.b, self.color.a )
    surface.DrawRect(self.x, self.y, self.w, self.h)
end

function Particle2D:Move(px, py)
    local w,h = self.panel:GetSize()

    local newx = self.x + px
    local newy = self.y + py
    if newx > w then
        newx = 0
        newy = random(1,h-1)
    elseif newx < 0 then
        newx = w
        newy = random(1,h-1)
    end

    if newy > h then
        newy = 0
        newx = random(1,w-1)
    elseif newy < 0 then
        newy = h
        newx = random(1,w-1)
    end

    self.x = newx
    self.y = newy
end

function Particle2D:Init()
    --for override
end

function Particle2D:Think()
    --for override
end


-------------------
--# DOTS EFFECT #--
-------------------
local DotsParticle = {}
extend(DotsParticle, Particle2D)
function DotsParticle:Init()
    local w,h = self.panel:GetSize()
    self.line_clr = Color(200,200,200,20)
    self.x = random(0,w)
    self.y = random(0,h)

    self.force_x = (random()-0.5)*0.7
    self.force_y = (random()-0.5)*0.7
    self.xinert = 0
    self.yinert = 0
end

function DotsParticle:Think()
    local ft = RealFrameTime()*100
    self:Move((self.force_x+self.xinert)*ft, (self.force_y+self.yinert)*ft)
end

-- SUNSET PERF 22/12/2026 : réglage et souris lus une fois par image (PANEL:Paint), et chaque paire
-- de points calculée une seule fois (index i : on ne regarde que les points suivants). Les deux
-- lignes superposées de la paire sont toujours dessinées, l'intensité ne change pas.
function DotsParticle:Paint(i, mouse_interaction, mx, my)
    surface.SetDrawColor( self.color.r, self.color.g, self.color.b, self.color.a )
    surface.DrawRect(self.x-self.w*0.5, self.y-self.h*0.5, self.w, self.h)

    local maxdist = 15000

    if mouse_interaction then
        local dist_mouse = ((mx-self.x)*(mx-self.x) + (my-self.y)*(my-self.y))
        if dist_mouse < maxdist and dist_mouse > -maxdist then
            local dif = (maxdist / dist_mouse)*0.7
            surface.SetDrawColor( self.line_clr.r, self.line_clr.g, self.line_clr.b, self.line_clr.a*dif )
            surface.DrawLine(mx, my, self.x, self.y)

            local modifer = 50
            --attraction on lmb
            if input.IsMouseDown(MOUSE_LEFT) then
                modifer = -modifer
            end

            --x inertion
            if self.x >= mx then
                self.xinert = self.xinert + (self.x - mx)/(maxdist) * modifer
            elseif self.x <= mx then
                self.xinert = self.xinert - (mx - self.x)/(maxdist) * modifer
            end

            --y inertion
            if self.y >= my then
                self.yinert = self.yinert + (self.y - my)/(maxdist) * modifer
            elseif self.y <= my then
                self.yinert = self.yinert - (my - self.y)/(maxdist) * modifer
            end
        end

        --damping inertion
        self.xinert = Lerp(0.01, self.xinert, 0)
        self.yinert = Lerp(0.01, self.yinert, 0)
    end

    local particles = self.panel.particles
    local x, y, clr = self.x, self.y, self.line_clr
    for j = i + 1, #particles do
        local v = particles[j]
        local vx, vy = v.x, v.y
        local dist = (vx-x)*(vx-x) + (vy-y)*(vy-y)
        if dist < maxdist then
            surface.SetDrawColor( clr.r, clr.g, clr.b, clr.a*(maxdist / dist)*0.7 )
            surface.DrawLine(vx, vy, x, y)
            surface.DrawLine(x, y, vx, vy)
        end
    end
end
escore2.DotsParticle = DotsParticle


-------------------
--# SNOW EFFECT #--
-------------------
local SnowParticle = {}
extend(SnowParticle, Particle2D)
function SnowParticle:Init()
    local w,h = self.panel:GetSize()
    self.line_clr = Color(200,200,200,20)
    self.x = random(0,w)
    self.y = random(0,h)
    self.w = rand(2,5)
    self.h = self.w

    self.force_x = rand(0.1, 0.6)
    self.force_y = rand(0.5, 1.2)
    self.xinert = 0
    self.yinert = 0
    self.sin_shift = random(0, 100)

    local color_shift = random(-self.w * 50, -10)
    self.color.a = self.color.a + color_shift

    local blueness = random(0, 50)
    self.color.r = self.color.r - blueness
    self.color.g = self.color.g - blueness
end

function SnowParticle:Think()
    local ft = RealFrameTime()*100
    local move_x = sin(CurTime() + self.sin_shift)*self.force_x
    self:Move((move_x+self.xinert)*ft, (self.force_y+self.yinert)*ft)
end

function SnowParticle:Paint(i, mouse_interaction, mx, my)
    -- surface.SetDrawColor( self.color.r, self.color.g, self.color.b, self.color.a )
    -- surface.DrawRect(self.x-self.w*0.5, self.y-self.h*0.5, self.w, self.h)

    esclib.draw:Circle(self.x, self.y, self.w, self.color)

    local maxdist = 15000

    if mouse_interaction then
        local dist_mouse = ((mx-self.x)*(mx-self.x) + (my-self.y)*(my-self.y))
        if dist_mouse < maxdist and dist_mouse > -maxdist then
            local dif = (maxdist / dist_mouse)*0.7
            surface.SetDrawColor( self.line_clr.r, self.line_clr.g, self.line_clr.b, self.line_clr.a*dif )
            surface.DrawLine(mx, my, self.x, self.y)

            local modifer = 50
            --attraction on lmb
            if input.IsMouseDown(MOUSE_LEFT) then
                modifer = -modifer
            end

            --x inertion
            if self.x >= mx then
                self.xinert = self.xinert + (self.x - mx)/(maxdist) * modifer
            elseif self.x <= mx then
                self.xinert = self.xinert - (mx - self.x)/(maxdist) * modifer
            end

            --y inertion
            if self.y >= my then
                self.yinert = self.yinert + (self.y - my)/(maxdist) * modifer
            elseif self.y <= my then
                self.yinert = self.yinert - (my - self.y)/(maxdist) * modifer
            end
        end

        --damping inertion
        self.xinert = Lerp(0.01, self.xinert, 0)
        self.yinert = Lerp(0.01, self.yinert, 0)
    end
end
escore2.SnowParticle = SnowParticle



AccessorFunc(PANEL, "particle_class", "EffectClass")

function PANEL:Init()
    self.particles = {}

    self:SetMouseInputEnabled(false)
	self:SetSize(400,400)
    self:SetEffectClass(DotsParticle)
end

function PANEL:ClearParticles()
    table.Empty(self.particles)
end

function PANEL:CreateParticles(count)
    count = count or 200
    self:ClearParticles()
    for k = 1, count do
        local particle = self.particle_class:New(self)
        particle:Init()
        table.insert(self.particles, particle)
    end
end

function PANEL:Think()
    for _, v in ipairs(self.particles) do
        v:Think()
    end
end

function PANEL:Paint(w,h)
    local mouse_interaction = escore2.addon:GetVar("mouse_interaction")
    local mx, my = input.GetCursorPos()
    for i, v in ipairs(self.particles) do
        v:Paint(i, mouse_interaction, mx, my)
    end
end

vgui.Register( "escore2.particle_panel", PANEL, "DPanel" )

if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_escore2/lua/","escore2/vgui/es2_player_bar.lua",[=[
local ceil = math.ceil
local PANEL = {}

AccessorFunc(PANEL, "font", "Font")
AccessorFunc(PANEL, "rounding", "Rounding", FORCE_NUMBER)

local empty_fn = function() end

function PANEL:Init()
    self.clr = escore2.addon:GetColors()

    self:SetText("")
    self:SetRounding(escore2.addon:GetVar("rounding"))

    self.player = nil
    self.opened = false
    self.action_keys = table.GetKeys(escore2:GetActionCategories() or {})
    self.wanted_tall = esclib:AdaptiveSize(210)

    self.animate = escore2.addon:GetVar("animate")
    self.anim = empty_fn

    self.topbar = self:Add("DButton")
    self.topbar:Dock(TOP)
    self.topbar:SetText("")
    self.topbar.DoClick = function(pnl)
        if self.opened then 
            self:Close()
        else
            self:Open()
        end
        escore2:Update()
    end
    self.topbar.DoRightClick = function(pnl)
        local bg = escore2.bg
        local ply = self:GetPlayer()
        if not IsValid(bg) then return end

        local context = vgui.Create("esclib.contextmenu", bg)
        context:SetColor(self.clr.player.bg)
        context:SetBorderColor(self.clr.player.bg_hover)
        context.Think = function(pnl)
            if (not escore2:IsOpened()) or (not IsValid(self:GetPlayer())) then 
                pnl:Close()
            end
        end

        local actions = self.action_keys
        table.sort(actions, function(a,b)
            local acat = escore2:GetActionCategory(a)
            local bcat = escore2:GetActionCategory(b)
            return acat:GetPosition() < bcat:GetPosition()
        end)

        local action_count = #actions
        for k,action_cat_name in ipairs(actions) do
            local action_category = escore2:GetActionCategory(action_cat_name)
            if not action_category then continue end

            --skip category if returned false
            if action_category:GetCheckFunc()(action_category, "context", ply) == false then continue end
            local cat_color = action_category:GetColor() or color_white

            local header = context:AddHeader(escore2.addon:Translate(action_category:GetNameTranslateKey()))
            header:SetTextColor(cat_color)
            context:AddSeparator()

            local category_color = action_category:GetColor()
            local buttons = action_category:GetButtons() or {}
            table.sort(buttons, function(a,b)
                return a:GetPosition() < b:GetPosition()
            end)
            
            for _, button_info in ipairs(buttons) do
                if button_info:GetCheckFunc()(button_info, "context", ply) == false then continue end

                local name = escore2.addon:Translate(button_info:GetNameTranslateKey())
                local btn = context:AddButton(name, function()
                    button_info:GetFunc()(button_info, ply, btn)
                end, button_info:GetIcon())

                btn.Update = function(btn)
                    button_info:GetInitFunc()(button_info, ply, btn)
                    btn:SetTextColor(self.clr.player.text_gray)
                    btn:SetTextHoverColor(self.clr.player.text_hover)
                    btn:SetColorHover(self.clr.player.bg_hover)
                    btn:SetText(escore2.addon:Translate(button_info:GetNameTranslateKey()))
                end

                btn:Update()

                button_info.Update = function()
                    if IsValid(btn) then 
                        btn:Update()
                        self:RefreshBottomPanel()
                    end
                end

            end

            if action_count ~= k then
                context:AddSeparator()
            end
        end

        context:SetPosClamped(gui.MouseX()+5,gui.MouseY()+5)
    end
    self.topbar.Paint = function(pnl, w,h)
        local hovered = pnl:IsHovered() or self.opened
        draw.RoundedBoxEx(self.rounding,0,0,w,h,hovered and self.clr.player.bg_hover or self.clr.player.bg, true, true, not self.opened, not self.opened)
    end
    timer.Simple(0, function()
        if not IsValid(self) or not IsValid(self.topbar) then return end
        self.topbar:SetSize(self:GetWide(), self:GetTall())
    end)

    self.botbar = self:Add("DPanel")
    self.botbar:Dock(FILL)
    self.botbar:Hide()
    self.botbar.Paint = function(pnl, w,h)
        draw.RoundedBoxEx(8,0,0,w,h,self.clr.player.bg_hover, false, false, true, true)
        draw.RoundedBoxEx(8,2,0,w-4,h-2,self.clr.player.bg2, false, false, true, true)
    end
    self.botbar:InvalidateParent(true)
    
end

function PANEL:OnOpen() end --for override
function PANEL:OnClose() end --for override
function PANEL:OnRemove() end --for override

function PANEL:AnimTick(frac) end --for override

function PANEL:Open()
    self.old_tall = self:GetTall()

    local wanted_tall = self.wanted_tall
    -- local botbar_tall = wanted_tall - self.topbar:GetTall()
    if self.animate then
        self.anim()
        -- SUNSET PERF 22/12/2026 : le bas est construit à la première image de l'ouverture, puis
        -- seulement remis en place aux suivantes (avant : ~20 panneaux recréés à chaque image)
        local built = false
        self.anim = esclib:NewAnimation(0.2, 0, -1,
            function()
                if not IsValid(self) then return end
                self.anim = empty_fn
                self:SetTall(wanted_tall)
                self:RefreshBottomPanel()
            end, 
            function(frac)
                if not IsValid(self) then return end
                self:AnimTick(frac)
                self:SetTall(Lerp(frac, self:GetTall(), wanted_tall))
                if built then
                    self:LayoutActionButtons()
                else
                    self:RefreshBottomPanel()
                    built = true
                end
            end
        )
    else
        self:SetTall(wanted_tall)
        timer.Simple(0, function() --render on next frame
            if not IsValid(self) then return end
            self:RefreshBottomPanel()
        end)
    end

    self.botbar:Show()
    self.opened = true
    self:OnOpen()
end

function PANEL:OnClose() end --for override
function PANEL:Close()

    if self.animate then
        self.anim()
        local wanted_tall = self.old_tall
        self.anim = esclib:NewAnimation(0.2, 0, -1,
            function()
                if not IsValid(self) then return end
                self.anim = empty_fn
                self:SetTall(wanted_tall)
                self.botbar:Hide()
            end, 
            function(frac)
                if not IsValid(self) then return end
                self:AnimTick(frac)
                self:SetTall(Lerp(frac, self:GetTall(), wanted_tall))
            end
        )
    else
        self.botbar:Hide()
        self:SetTall(self.old_tall)
    end
    self.opened = false
    self:OnClose()
end

function PANEL:GenerateColumns(columns)
    if not IsValid(self.player) then return end
	local column_count = #columns

	local text = escore2.addon:Translate("col_nickname")
	
	---------------------
	--# OTHER COLUMNS #--
	---------------------
	for _, col_name in ipairs(columns) do
		local col_value = escore2:GetColumn(col_name)
		if not col_value then continue end
		local middle_topbar = self.topbar:Add("DButton")
		middle_topbar:Dock(LEFT)
		middle_topbar:SetWide(self:GetWide() * col_value:GetWide())
		middle_topbar:SetText("")
		middle_topbar:SetFont(self.font)
        middle_topbar:SetMouseInputEnabled(false)
        middle_topbar:InvalidateParent(true)
		middle_topbar.name = col_name
        middle_topbar.Paint = nil
        col_value.init_playerbar(col_value, middle_topbar, self)
	end
end

-- Place les boutons d'action (de haut en bas, colonnes de droite à gauche)
function PANEL:LayoutActionButtons()
    local actions_panel = self.botbar.actions_panel
    if not IsValid(actions_panel) then return end
    actions_panel:InvalidateParent(true)

    local h = self.wanted_tall - self.topbar:GetTall()
    local actions_border = esclib:AdaptiveSize(20)
    local spacing = esclib:AdaptiveSize(5)
    local num_buttons_x = 5
    local num_buttons_y = 3 
    local button_wide = (actions_panel:GetWide() - spacing * (num_buttons_x - 1)) / num_buttons_x
    local button_tall = (actions_panel:GetTall() - spacing * (num_buttons_y - 1)) / num_buttons_y
    local bx = actions_panel:GetWide() - button_wide
    local by = 0
    for _, btn in ipairs(self.action_buttons or {}) do
        if IsValid(btn) then
            btn:SetPos(bx, by)
            btn:SetSize(button_wide, button_tall)
        end

        by = by + button_tall + spacing

        --to new line
        if by >= h-actions_border*2 then
            by = 0
            bx = bx - button_wide - spacing
        end
    end
end

function PANEL:RefreshBottomPanel()
    local w, h = self.botbar:GetWide()
    local h = self.wanted_tall - self.topbar:GetTall()

    local ply = self:GetPlayer()
    local clr = self.clr
    if not IsValid(ply) then return end

    local border = esclib:AdaptiveSize(10)
    local actions_border = esclib:AdaptiveSize(20)
    local spacing = esclib:AdaptiveSize(5)
    local avatar_border = border
    local radial_grad = esclib:GetMaterial("radial_gradient.png")
    
    local avatar = self.botbar.avatar
    if not avatar then
        avatar = self.botbar:Add("esclib.circle_avatar")
        avatar:SetPlayer(ply, 184)
        self.botbar.avatar = avatar
    end
    avatar:Dock(LEFT)
    avatar:DockMargin(avatar_border,avatar_border,avatar_border,avatar_border)
    avatar:SetWide(h-avatar_border*2)

    local poly, poly_w, poly_h
    function avatar:DrawMask(w,h)
        if poly_w ~= w or poly_h ~= h then -- la hauteur change pendant l'ouverture
            poly_w, poly_h = w, h
            poly = esclib.util:PrecacheRoundedPoly(0, 0, w, h, 6, 3)
        end
        draw.NoTexture();
        surface.SetDrawColor( color_white )
        surface.DrawPoly( poly )
    end
    
    local tags_pnl = self.botbar.tags_pnl
    if not tags_pnl then
        tags_pnl = self.botbar:Add("DPanel")
        self.botbar.tags_pnl = tags_pnl
    end
    tags_pnl:Dock(LEFT)
    tags_pnl:SetWide(self.botbar:GetWide()*0.2)
    tags_pnl.Paint = nil

    local font = esclib:AdaptiveFont("escore2", 22, 500)
    local hint_font = esclib:AdaptiveFont("escore2", 18, 500)

    local layout = tags_pnl.layout
    if not layout then
        layout = tags_pnl:Add("DIconLayout")
        tags_pnl.layout = layout

        layout:SetWide(self.botbar:GetWide()*0.15)
        layout:Dock(FILL)
        layout:DockMargin(0,border,border,border)
        layout:SetSpaceX(spacing)
        layout:SetSpaceY(spacing)
    else
        layout:Clear()
    end

    --local copy_phrase = escore2.addon:Translate("copy_phrase").." "
    local info_buttons = {
        {
            ["icon"] = escore2:GetMaterial("user.png"),
            ["text"] = ply:Nick(),
            -- ["hint"] = copy_phrase..escore2.addon:Translate("col_nickname"),
        },
        {
            ["icon"] = escore2:GetMaterial("star.png"),
            -- Sunset (14/12/2026) : le VIP à part du grade SAM, « modo + VIP Or », ou le VIP seul pour un joueur
            ["text"] = (function()
                local g = ply:GetUserGroup() or "user"
                local v = SunsetVIP and SunsetVIP.Grade(ply)
                if not v or v == g then return g end
                local nom = SunsetVIP.Nom(ply) or v
                return g == "user" and nom or (g .. " + " .. nom)
            end)(),
            -- ["hint"] = copy_phrase..escore2.addon:Translate("col_rank"),
        },
        {
            ["icon"] = escore2:GetMaterial("steam.png"),
            ["text"] = ply:SteamID(),
            -- ["hint"] = copy_phrase.."SteamID",
        },
        {
            ["icon"] = escore2:GetMaterial("steam.png"),
            ["text"] = ply:SteamID64(),
            -- ["hint"] = copy_phrase.."SteamID64",
        },
    }

    local default_hover_icon = escore2:GetMaterial("copy.png")

    for _,v in ipairs(info_buttons) do
        local text = v.text
        local icon = v.icon
        local hint = v.hint

        local tw, th = esclib.util:TextSize(text, font)
        local icon_size = th * 0.8
        local total_wide = tw + 14 + icon_size*2--self.botbar:GetWide()*0.15 - 5--tw + 14 + icon_size*2
        local total_height = ceil(h / 4 - spacing*2) --th + 10
        local infobtn = layout:Add("DButton")
        infobtn:SetText("")
        infobtn:SetSize(total_wide, total_height)
        AccessorFunc(infobtn, "color", "Color")
        infobtn:SetColor(clr.player.text_gray)
        infobtn:NoClipping(true)

        if hint then
            infobtn:eAddHint(hint, hint_font)
        end
        function infobtn:Paint(w,h)
            local hovered = self:IsHovered()
            local clicked = self.clicked

            local frame_clr = hovered and self.color or clr.player.bg_hover
            local text_clr = hovered and clr.player.text_hover or clr.player.text
            if clicked then 
                frame_clr = self.color 
                -- text_clr = self.color
            end
            
            if hovered then
                surface.SetDrawColor(frame_clr)
                surface.SetMaterial(radial_grad)
                local offset_x = w*0.4
                local offset_y = h*0.8
                surface.DrawTexturedRect(-offset_x, -offset_y, w + offset_x*2, h + offset_y*2)
            end
            
            draw.RoundedBox(8, 0,0,w,h, frame_clr)
            draw.RoundedBox(6, 2,2,w-4,h-4,hovered and clr.player.bg_hover or clr.player.bg2)

            draw.SimpleText(text, font, icon_size*2, h*0.5-1, text_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            if icon then
                esclib.draw:MaterialCentered(icon_size+2, h*0.5+1, icon_size*0.5, clr.player.text_gray, hovered and default_hover_icon or icon)
            end
        end

        function infobtn:DoClick()
            if self.clicked then return end

            self.clicked = true
            self:SetColor(clr.main.text_hover)
            self:ColorTo(clr.player.text_gray, 0.3, 0, function()
                self.clicked = false
            end)

            SetClipboardText(text)
        end

        function infobtn:OnCursorEntered()
            self:SetZPos(2)
        end
        function infobtn:OnCursorExited()
            self:SetZPos(0)
        end
    end

    local actions_panel = self.botbar.actions_panel
    if not actions_panel then
        actions_panel = self.botbar:Add("DPanel")
        self.botbar.actions_panel = actions_panel
    end
    actions_panel:Dock(FILL)
    actions_panel:DockMargin(actions_border,actions_border,actions_border,actions_border)
    function actions_panel:Paint(w,h)
    end

    --to properly update
    actions_panel:Clear()

    local actions = self.action_keys
    table.sort(actions, function(a,b)
        local acat = escore2:GetActionCategory(a)
        local bcat = escore2:GetActionCategory(b)
        return acat:GetPosition() < bcat:GetPosition()
    end)

    local action_buttons = {}
    self.action_buttons = action_buttons
    for _,action_cat_name in ipairs(actions) do
        local action_category = escore2:GetActionCategory(action_cat_name)
        if not action_category then continue end

        --skip category if returned false
        if action_category:GetCheckFunc()(action_category, "player", ply) == false then continue end

        local category_color = action_category:GetColor()
        local buttons = action_category:GetButtons() or {}
        table.sort(buttons, function(a,b)
            return a:GetPosition() < b:GetPosition()
        end)
        
        for _, button_info in ipairs(buttons) do
            --skip button if returned false
            if button_info:GetCheckFunc()(button_info, "player", ply) == false then continue end

            local btn = actions_panel:Add("esclib.button")
            btn:NoClipping(true)
            action_buttons[#action_buttons + 1] = btn

            btn.Update = function(btn)
                button_info:GetInitFunc()(button_info, ply, btn)
                btn:SetFont(font)
                btn:SetIconSize(1.2)
                btn:SetTextColor(clr.player.text)
                btn:SetTextHoverColor(clr.player.text_hover)
                btn:SetText(escore2.addon:Translate(button_info:GetNameTranslateKey()))
                btn:SetIcon(button_info:GetIcon())
                btn:SetBackgroundColor(button_info:GetColor() or category_color)
                btn:SetIconColor(btn:GetBackgroundColor())
            end
            
            function btn:PaintBackground(w, h)
                local hovered = self:IsHovered()

                local border_color = hovered and self:GetBackgroundColor() or clr.player.bg_hover
                if hovered then
                    surface.SetDrawColor(border_color)
                    surface.SetMaterial(radial_grad)
                    local offset_x = w*0.4
                    local offset_y = h*0.8
                    surface.DrawTexturedRect(-offset_x, -offset_y, w + offset_x*2, h + offset_y*2)
                end

                draw.RoundedBox(8, 0, 0, w, h, border_color)
                draw.RoundedBox(6, 2, 2, w - 4, h - 4, clr.player.bg2)
            end
            function btn:OnCursorEntered()
                self:SetZPos(2)
            end
            function btn:OnCursorExited()
                self:SetZPos(0)
            end
            function btn:DoClick()
                button_info:GetFunc()(button_info, ply, btn)
            end
            function button_info:Update()
                if IsValid(btn) then btn:Update() end
            end

            btn:Update()
        end

    end

    self:LayoutActionButtons()
end


function PANEL:SetPlayer(ply)
    self.player = ply
    self.Think = function(self)
        if IsValid(self.player) then return end

        self:OnRemove()
        self:Remove()
        escore2:QueueUpdate() -- une seule mise en page, même si plusieurs joueurs sont partis
    end
end

function PANEL:GetPlayer()
    return self.player
end


function PANEL:Paint(w,h)

end

vgui.Register( "escore2.player_bar", PANEL, "DPanel" )

if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/bricks_gangs/sh_baseconfig.lua",[=[
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

--[[ MODULES CONFIG ]]--
BRICKS_SERVER.BASECONFIG.MODULES = BRICKS_SERVER.BASECONFIG.MODULES or {}
BRICKS_SERVER.BASECONFIG.MODULES["gangs"] = { true, {
    ["achievements"] = true,
    ["associations"] = true,
    ["leaderboards"] = true,
    ["territories"] = true
} }

--[[ GANGS CONFIG ]]--
BRICKS_SERVER.BASECONFIG.GANGS = {}
BRICKS_SERVER.BASECONFIG.GANGS["Max Level"] = 100
BRICKS_SERVER.BASECONFIG.GANGS["Original EXP Required"] = 100
BRICKS_SERVER.BASECONFIG.GANGS["EXP Required Increase"] = 1.25
BRICKS_SERVER.BASECONFIG.GANGS["Creation Fee"] = 1000000
BRICKS_SERVER.BASECONFIG.GANGS["Minimum Deposit"] = 1000
BRICKS_SERVER.BASECONFIG.GANGS["Minimum Withdraw"] = 1000
BRICKS_SERVER.BASECONFIG.GANGS["Max Storage Item Stack"] = 5
BRICKS_SERVER.BASECONFIG.GANGS["Territory Capture Distance"] = 20000
BRICKS_SERVER.BASECONFIG.GANGS["Territory UnCapture Time"] = 3
BRICKS_SERVER.BASECONFIG.GANGS["Territory Capture Time"] = 3
BRICKS_SERVER.BASECONFIG.GANGS["Leaderboard Refresh Time"] = 300
BRICKS_SERVER.BASECONFIG.GANGS["Gang Display Limit"] = 10
BRICKS_SERVER.BASECONFIG.GANGS["Gang Friendly Fire"] = true
BRICKS_SERVER.BASECONFIG.GANGS["Disable Gang Chat"] = false
BRICKS_SERVER.BASECONFIG.GANGS["Gang Display Distance"] = 10000
BRICKS_SERVER.BASECONFIG.GANGS.Upgrades = {
    ["MaxMembers"] = {
        Name = "Max Members", 
        Description = "Maximum allowed members.",
        Icon = "members_upgrade.png",
        Default = { 10 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 20 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 30 }
            }
        }
    },
    ["MaxBalance"] = {
        Name = "Max Balance", 
        Description = "Maximum allowed balance.",
        Icon = "balance.png",
        Default = { 500000000 },
        Tiers = {
            [1] = {
                Price = 5000,
                ReqInfo = { 500000000 }
            },
            [2] = {
                Price = 25000,
                ReqInfo = { 500000000 }
            }
        }
    },
    ["Health"] = {
        Name = "Increased Health", 
        Description = "Gives extra health on spawn.",
        Icon = "health_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 25 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 50 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 75 }
            },
            [4] = {
                Price = 500000000,
                ReqInfo = { 100 }
            }
        }
    },
    ["Armor"] = {
        Name = "Increased Armor", 
        Description = "Gives extra armor on spawn.",
        Icon = "armor_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 10 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 25 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 50 }
            }
        }
    },
    ["Salary"] = {
        Name = "Increased Salary", 
        Description = "Gives a higher salary.",
        Icon = "salary_upgrade.png",
        Default = { 0 },
        Tiers = {
            [1] = {
                Price = 500000000,
                ReqInfo = { 75 }
            },
            [2] = {
                Price = 500000000,
                ReqInfo = { 150 }
            },
            [3] = {
                Price = 500000000,
                ReqInfo = { 250 }
            }
        }
    },
    ["Weapon_1"] = {
        Name = "Permanent AK47",
        Description = "All members spawn with an AK47!",
        Icon = "https://i.imgur.com/iDezZ62.png",
        Price = 500000000,
        Type = "Weapon",
        ReqInfo = { "weapon_ak472" }
    },
    ["Weapon_2"] = {
        Name = "Permanent Sniper",
        Description = "All members spawn with a sniper!",
        Icon = "https://i.imgur.com/mPSQunx.png",
        Price = 500000000,
        Type = "Weapon",
        ReqInfo = { "ls_sniper" }
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Achievements = {
    --[[ CHAÎNE : FORTUNE (solde en banque) — jusqu'au milliard ]]--
    [1] = {
        Name = "Fortune I",
        Description = "Atteindre un solde de 10 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 10000 },
        Rewards = { ["GangBalance"] = { 2500 }, ["GangExperience"] = { 250 } }
    },
    [2] = {
        Name = "Fortune II",
        Description = "Atteindre un solde de 100 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 100000 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [3] = {
        Name = "Fortune III",
        Description = "Atteindre un solde de 1 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 1000000 },
        Rewards = { ["GangBalance"] = { 15000 }, ["GangExperience"] = { 1000 } }
    },
    [4] = {
        Name = "Fortune IV",
        Description = "Atteindre un solde de 10 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 10000000 },
        Rewards = { ["GangBalance"] = { 50000 }, ["GangExperience"] = { 2500 } }
    },
    [5] = {
        Name = "Fortune V",
        Description = "Atteindre un solde de 100 000 000 € en banque.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 100000000 },
        Rewards = { ["GangBalance"] = { 150000 }, ["GangExperience"] = { 5000 } }
    },
    [6] = {
        Name = "Empire financier",
        Description = "Atteindre le milliard en banque. La famille la plus riche du serveur.",
        Icon = "balance.png",
        Category = "Fortune",
        Type = "Balance",
        ReqInfo = { 1000000000 },
        Rewards = { ["GangBalance"] = { 500000 }, ["GangExperience"] = { 10000 } }
    },

    --[[ CHAÎNE : EFFECTIF (nombre de membres) — jusqu'à la famille complète ]]--
    [10] = {
        Name = "Recrutement I",
        Description = "Compter 5 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 2500 }, ["GangExperience"] = { 250 } }
    },
    [11] = {
        Name = "Recrutement II",
        Description = "Compter 10 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 10 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [12] = {
        Name = "Recrutement III",
        Description = "Compter 15 membres dans la famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 15 },
        Rewards = { ["GangBalance"] = { 10000 }, ["GangExperience"] = { 1000 } }
    },
    [13] = {
        Name = "Famille au complet",
        Description = "Atteindre 20 membres, l'effectif maximum d'une famille.",
        Icon = "members_upgrade.png",
        Category = "Effectif",
        Type = "Members",
        ReqInfo = { 20 },
        Rewards = { ["GangBalance"] = { 25000 }, ["GangExperience"] = { 2500 } }
    },

    --[[ CHAÎNE : ASCENSION (niveau de la famille) — jusqu'au niveau 100 ]]--
    [20] = {
        Name = "Ascension I",
        Description = "Atteindre le niveau 10.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 10 },
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 500 } }
    },
    [21] = {
        Name = "Ascension II",
        Description = "Atteindre le niveau 25.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 25 },
        Rewards = { ["GangBalance"] = { 15000 }, ["GangExperience"] = { 1500 } }
    },
    [22] = {
        Name = "Ascension III",
        Description = "Atteindre le niveau 50.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 50 },
        Rewards = { ["GangBalance"] = { 50000 }, ["GangExperience"] = { 5000 } }
    },
    [23] = {
        Name = "Ascension IV",
        Description = "Atteindre le niveau 75.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 75 },
        Rewards = { ["GangBalance"] = { 100000 }, ["GangExperience"] = { 7500 } }
    },
    [24] = {
        Name = "Légende du serveur",
        Description = "Atteindre le niveau 100, le sommet absolu.",
        Icon = "levelling.png",
        Category = "Ascension",
        Type = "Level",
        ReqInfo = { 100 },
        Rewards = { ["GangBalance"] = { 250000 }, ["GangExperience"] = { 10000 } }
    },

    --[[ CHAÎNE : CONQUÊTE (territoires contrôlés) — petits gains ]]--
    [30] = {
        Name = "Premier territoire",
        Description = "Contrôler 1 territoire.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 1 },
        Rewards = { ["GangBalance"] = { 1000 }, ["GangExperience"] = { 100 } }
    },
    [31] = {
        Name = "Territoires sous contrôle",
        Description = "Contrôler 2 territoires en même temps.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 2 },
        Rewards = { ["GangBalance"] = { 2000 }, ["GangExperience"] = { 150 } }
    },
    [32] = {
        Name = "Mainmise",
        Description = "Contrôler 3 territoires en même temps.",
        Icon = "gang_territory.png",
        Category = "Conquête",
        Type = "Territory",
        ReqInfo = { 3 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 250 } }
    },

    --[[ CHAÎNE : GUERRES (guerres déclarées) — petits gains ]]--
    [50] = {
        Name = "Première guerre",
        Description = "Déclarer 1 guerre à une autre famille.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 1 },
        Rewards = { ["GangBalance"] = { 500 }, ["GangExperience"] = { 50 } }
    },
    [51] = {
        Name = "Belliqueux",
        Description = "Être en guerre avec 3 familles.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 3 },
        Rewards = { ["GangBalance"] = { 1500 }, ["GangExperience"] = { 150 } }
    },
    [52] = {
        Name = "Terreur du serveur",
        Description = "Être en guerre avec 5 familles.",
        Icon = "gang_war.png",
        Category = "Guerres",
        Type = "War",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 300 } }
    },

    --[[ CHAÎNE : INVESTISSEUR (améliorations achetées) — petits gains ]]--
    [60] = {
        Name = "Premiers investissements",
        Description = "Acheter 5 améliorations (banque, membres ou rangs).",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 5 },
        Rewards = { ["GangBalance"] = { 1000 }, ["GangExperience"] = { 100 } }
    },
    [61] = {
        Name = "Mécène de la famille",
        Description = "Acheter 15 améliorations au total.",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 15 },
        Rewards = { ["GangBalance"] = { 3000 }, ["GangExperience"] = { 250 } }
    },
    [62] = {
        Name = "Bâtisseur d'empire",
        Description = "Acheter 30 améliorations au total.",
        Icon = "upgrades.png",
        Category = "Investisseur",
        Type = "Investment",
        ReqInfo = { 30 },
        Rewards = { ["GangBalance"] = { 6000 }, ["GangExperience"] = { 500 } }
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Leaderboards = {
    [1] = {
        Name = "Famille avec le plus d'XPs", 
        Type = "Experience",
        Color = Color( 22, 160, 133 )
    },
    [2] = {
        Name = "Famille avec le plus de membres", 
        Type = "Members",
        Color = Color( 41, 128, 185 )
    },
    [3] = {
        Name = "Famille avec le plus d'argent",
        Type = "Balance",
        Color = Color( 39, 174, 96 )
    }
}

BRICKS_SERVER.BASECONFIG.GANGS.Territories = {
    [1] = {
        Name = "HLM TACOS BELL",
        Color = Color( 52, 152, 219 ),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
    [2] = {
        Name = "Ruelle sombre",
        Color = Color( 103, 103, 103),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
    [3] = {
        Name = "Campagne",
        Color = Color( 5, 182, 11),
        RewardTime = 600,
        Rewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
    },
}

--[[ NPCS ]]--
BRICKS_SERVER.BASECONFIG.NPCS = BRICKS_SERVER.BASECONFIG.NPCS or {}
table.insert( BRICKS_SERVER.BASECONFIG.NPCS, {
    Name = "Gang",
    Type = "Gang"
} )]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/bricks_gangs/sh_clientconfig.lua",[=[
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

-- Gangs --
if( BRICKS_SERVER.Func.IsModuleEnabled( "gangs" ) ) then
    BRICKS_SERVER.BASECLIENTCONFIG.GangMenuBind = { BRICKS_SERVER.Func.L( "gangMenuBind" ), "bind", 0 }
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/bricks_gangs/sh_devconfig.lua",[=[
--[[
    !!WARNING!!
        ALL CONFIG IS DONE INGAME, DONT EDIT ANYTHING HERE
        Type !bricksserver ingame or use the f4menu
    !!WARNING!!
]]--

BRICKS_SERVER.DEVCONFIG.GangURLWhitelist = {
    "https://i.imgur.com/",
    "https://imgur.com/"
}

BRICKS_SERVER.DEVCONFIG.GangRankLimit = 15

-- Prix de création d'une famille en Suncoins (SBuy). Le prix en argent reste "Creation Fee" (config en jeu).
BRICKS_SERVER.DEVCONFIG.GangCreationSunCoins = 500

-- Places de membres : base gratuite (créateur inclus), max total, prix par place en Suncoins.
BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots = 5
BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots = 20
BRICKS_SERVER.DEVCONFIG.GangMemberSlotPrice = 250

-- Rangs : base gratuite (Chef + Membre = 2), plafond technique = GangRankLimit (15), prix par rang en Suncoins.
BRICKS_SERVER.DEVCONFIG.GangBaseRanks = 2
BRICKS_SERVER.DEVCONFIG.GangRankSlotPrice = 250

-- Craft d'armes : système en 2 étapes par arme.
--   1) Déblocage : la famille débloque l'arme une fois pour toutes en Suncoins (GangCraftUnlockSunCoins).
--   2) Fabrication : une fois débloquée, tout membre autorisé peut la fabriquer en dépensant
--      l'argent de la banque de la famille (GangCraftPrice), autant de fois que voulu.
-- Class = classe SWEP (validée à l'achat). Par arme : UnlockSunCoins (déblocage), Price (craft $), Damage (info affichée).
-- GangCraftUnlockSunCoins / GangCraftPrice = valeurs par défaut si non précisées sur l'arme.
BRICKS_SERVER.DEVCONFIG.GangCraftUnlockSunCoins = 1000  -- déblocage (Suncoins) par défaut
BRICKS_SERVER.DEVCONFIG.GangCraftPrice = 100000         -- fabrication (argent banque famille) par défaut
BRICKS_SERVER.DEVCONFIG.GangCraftWeapons = {
    { Name = "Desert Eagle", Category = "Pistolet",      Class = "tfa_deagle",       UnlockSunCoins = 1000, Price = 25000, Damage = 20 },
    { Name = "MP5-SD",       Category = "Mitraillette",   Class = "tfa_mp5sd",        UnlockSunCoins = 1500, Price = 50000, Damage = 20 },
    { Name = "MP9",          Category = "Mitraillette",   Class = "tfa_mp9",          UnlockSunCoins = 1500, Price = 50000, Damage = 20 },
    { Name = "AK-47",        Category = "Fusil d'assaut", Class = "tfa_ak47",         UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "FAMAS",        Category = "Fusil d'assaut", Class = "tfa_famas",        UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "M16A4 ACOG",   Category = "Fusil d'assaut", Class = "tfa_m16a4_acog",   UnlockSunCoins = 2000, Price = 75000, Damage = 25 },
    { Name = "SCAR",         Category = "Fusil d'assaut", Class = "tfa_scar",         UnlockSunCoins = 2000, Price = 75000, Damage = 25 }
}

-- Voitures : même système en 2 étapes que le craft d'armes, mais le spawn se fait au PNJ Garage.
--   1) Déblocage : la famille débloque la voiture une fois pour toutes en Suncoins (GangCarUnlockSunCoins).
--   2) Apparition : au PNJ Garage (entité bricks_server_garagenpc), un membre autorisé fait apparaître une
--      voiture débloquée en dépensant la banque de la famille (GangCarSpawnPrice), autant de fois que voulu.
-- Class = classe du véhicule (simfphys / SENT scriptée / liste Vehicles ; validée à l'apparition).
-- Par voiture : UnlockSunCoins (déblocage), Price (apparition $). GangCarUnlockSunCoins / GangCarSpawnPrice = défauts.
-- Trouver les classes exactes : commande console superadmin « bricks_gang_listcars ». Une classe inconnue est
-- refusée à l'apparition (aucun débit). Place le PNJ Garage au SWEP « Garage - Configurateur ».
BRICKS_SERVER.DEVCONFIG.GangCarUnlockSunCoins = 2000    -- déblocage (Suncoins) par défaut
BRICKS_SERVER.DEVCONFIG.GangCarSpawnPrice = 250000      -- apparition (banque famille) par défaut
BRICKS_SERVER.DEVCONFIG.GangCars = {
    { Name = "Fiat Multipla",       Category = "Ville", Class = "ctv_fiat_multipla",              UnlockSunCoins = 1000, Price = 25000 },
    { Name = "Peugeot 406 Taxi",    Category = "Ville", Class = "crsk_peugeot_406_taxi",          UnlockSunCoins = 1000, Price = 25000 },
    { Name = "Volkswagen Golf",     Category = "Ville", Class = "mkproddannio_golf20",            UnlockSunCoins = 1500, Price = 50000 },
    { Name = "Mercedes Classe A",   Category = "Ville", Class = "mkproddannio_aclass",            UnlockSunCoins = 1500, Price = 50000 },
    { Name = "Audi RS6",            Category = "Sport", Class = "sm2020rs6",                      UnlockSunCoins = 2000, Price = 75000 },
    { Name = "BMW M3",              Category = "Sport", Class = "mkproddannio_m3",                UnlockSunCoins = 2000, Price = 75000 },
    { Name = "Shelby GT350R",       Category = "Sport", Class = "gt350r_19785510",               UnlockSunCoins = 2000, Price = 75000 },
    { Name = "Mercedes G-Wagon",    Category = "Luxe",  Class = "mkproddannio_gwagon",            UnlockSunCoins = 2500, Price = 100000 },
    { Name = "Aston Martin DBX",    Category = "Luxe",  Class = "dannio_2023_dbx_aston_marting",  UnlockSunCoins = 2500, Price = 100000 },
    { Name = "Porsche 911 Turbo S", Category = "Luxe",  Class = "dannio_2021_porsche_911_turbos", UnlockSunCoins = 2500, Price = 100000 }
}

-- Territoires en ZONES (boîtes). Plus de drapeaux : chaque territoire configuré (Name/Color/Rewards) reçoit une
-- zone-boîte définie via l'outil « Territory Placer » (2 coins). La capture se fait à la présence :
--   à chaque tick on compte les joueurs de chaque famille dans la boîte ; la famille strictement majoritaire
--   doit tenir la majorité GangZoneCaptureHoldTime secondes d'affilée pour capturer. Égalité = statu quo.
BRICKS_SERVER.DEVCONFIG.GangZoneCaptureHoldTime = 30    -- secondes de majorité à tenir pour capturer un territoire
BRICKS_SERVER.DEVCONFIG.GangZoneMinPlayers = 1          -- joueurs minimum de la famille en tête pour contester
BRICKS_SERVER.DEVCONFIG.GangZoneTickInterval = 1        -- fréquence de vérification de présence (secondes)
BRICKS_SERVER.DEVCONFIG.GangZoneRenderDistance = 4000   -- distance à laquelle le contour de la zone s'affiche
BRICKS_SERVER.DEVCONFIG.GangZoneAbandonTime = 300       -- secondes sans membre du gang proprio sur la zone -> redevient neutre (0 = désactivé)

-- Journal des actions de famille (onglet Actions de l'accueil). Auto-suppression des logs plus vieux que N jours.
BRICKS_SERVER.DEVCONFIG.GangLogRetentionDays = 15

-- Boutique Suncoins : lien affiché dans le message marketing quand un joueur n'a pas assez de Suncoins.
BRICKS_SERVER.DEVCONFIG.GangShopSuncoinsURL = "https://sunsetgames.fr/boutique-easyrp/rayon/suncoins"

-- Logo du serveur affiché en haut de la barre latérale du menu famille (même logo que le F4).
BRICKS_SERVER.DEVCONFIG.GangMenuLogo = "https://i.imgur.com/o0W9WLl.png"

-- Annonces de famille (bouton Actions de l'accueil, permission "SendAnnouncements").
BRICKS_SERVER.DEVCONFIG.GangAnnounceDuration = 5     -- durée d'affichage du HUD par annonce (secondes)
BRICKS_SERVER.DEVCONFIG.GangAnnounceMaxLength = 160  -- longueur max d'une annonce
BRICKS_SERVER.DEVCONFIG.GangAnnounceCooldown = 5     -- délai anti-spam entre 2 annonces (secondes)

-- Boost de famille (achat Suncoins) : x2 XP + x2 récompenses de territoire pendant une durée.
-- Ré-achat = prolongation (le temps s'additionne). Persisté dans Upgrades.BoostUntil.
BRICKS_SERVER.DEVCONFIG.GangBoost = {
    Price = 200,          -- Suncoins
    Duration = 86400,     -- 24h (en secondes)
    XPMult = 2,           -- multiplicateur d'XP (toutes sources)
    TerritoryMult = 2     -- multiplicateur des récompenses argent de territoire (l'XP suit XPMult)
}

-- Les zones sont créées librement à l'outil (nom tapé par l'admin). Elles utilisent ces récompenses par défaut.
BRICKS_SERVER.DEVCONFIG.GangZoneRewardTime = 600        -- cooldown des récompenses d'un territoire capturé (s)
BRICKS_SERVER.DEVCONFIG.GangZoneDefaultRewards = { ["GangBalance"] = { 5000 }, ["GangExperience"] = { 25 } }
-- Couleur auto-attribuée à une nouvelle zone (rotation sur cette palette selon l'ordre de création).
BRICKS_SERVER.DEVCONFIG.GangZoneColors = {
    { 52, 152, 219 }, { 46, 204, 113 }, { 231, 76, 60 }, { 155, 89, 182 },
    { 241, 196, 15 }, { 26, 188, 156 }, { 230, 126, 34 }, { 52, 73, 94 }
}

--[[ AMÉLIORATIONS ACHETABLES (onglet "Améliorations")
    Système générique par paliers : valeur = Base + niveau*Step, plafonnée à Max.
    Chaque amélioration s'achète en argent (Price.Money, portefeuille du joueur) OU en Suncoins (Price.SunCoins).
    Le niveau est stocké dans gangTable.Upgrades[StoreKey] (persisté). Ajouter une entrée = nouvelle amélioration.
    Type : "money" (formaté en €) ou "number" (formaté avec séparateurs). ]]--
BRICKS_SERVER.DEVCONFIG.GangShopUpgrades = {
    ["Bank"] = {
        Order = 1,
        Name = "Banque",
        Description = "Augmente le montant maximum que ta famille peut stocker dans sa banque.",
        Icon = "balance.png",
        StoreKey = "BankLevel",
        Type = "money",
        Base = 1000000,       -- banque de base : 1 000 000 €
        Step = 5000000,       -- +5 000 000 € par palier
        Max = 1000000000,     -- plafond : 1 milliard
        Price = { Money = 1000000, SunCoins = 100 }
    },
    -- Places de membres : MÊME stockage (Upgrades.MemberSlots) que GangGetMaxMembers.
    -- Réutilise les constantes ci-dessus (5 / 20 / 250) → une seule source de vérité.
    ["MemberSlots"] = {
        Order = 2,
        Name = "Places de membres",
        Description = "Augmente le nombre maximum de membres dans ta famille.",
        Icon = "members_upgrade.png",
        StoreKey = "MemberSlots",
        Type = "number",
        Suffix = " membres",
        Base = BRICKS_SERVER.DEVCONFIG.GangBaseMemberSlots,  -- 5 (créateur inclus)
        Step = 1,
        Max = BRICKS_SERVER.DEVCONFIG.GangMaxMemberSlots,    -- 20
        Price = { SunCoins = BRICKS_SERVER.DEVCONFIG.GangMemberSlotPrice } -- 250, pas d'option argent
    },
    -- Rangs personnalisés : MÊME stockage (Upgrades.RankSlots) que GangGetMaxRanks. Base 2 (Chef+Membre).
    ["Ranks"] = {
        Order = 3,
        Name = "Rangs personnalisés",
        Description = "Débloque des rangs supplémentaires pour hiérarchiser ta famille (officiers, recruteurs, vétérans...).",
        Icon = "gang_ranks.png",
        StoreKey = "RankSlots",
        Type = "number",
        Suffix = " rangs",
        Base = BRICKS_SERVER.DEVCONFIG.GangBaseRanks,   -- 2 (Chef + Membre)
        Step = 1,
        Max = BRICKS_SERVER.DEVCONFIG.GangRankLimit,    -- 15 (plafond technique)
        Price = { SunCoins = BRICKS_SERVER.DEVCONFIG.GangRankSlotPrice } -- 250, pas d'option argent
    }
}

BRICKS_SERVER.DEVCONFIG.GangNameCharMin = 5
BRICKS_SERVER.DEVCONFIG.GangNameCharMax = 20
BRICKS_SERVER.DEVCONFIG.GangIconCharLimit = 200
BRICKS_SERVER.DEVCONFIG.GangNextEditTime = 1
BRICKS_SERVER.DEVCONFIG.GangPermissions = {
    ["DepositMoney"] = { BRICKS_SERVER.Func.L( "gangDepositMoney" ), BRICKS_SERVER.Func.L( "gangBalance" ) },
    ["WithdrawMoney"] = { BRICKS_SERVER.Func.L( "gangWithdrawMoney" ), BRICKS_SERVER.Func.L( "gangBalance" ) },
    ["EditRoles"] = { BRICKS_SERVER.Func.L( "gangEditRoles" ), BRICKS_SERVER.Func.L( "gangSettings" ) },
    ["EditSettings"] = { BRICKS_SERVER.Func.L( "gangEditSettings" ), BRICKS_SERVER.Func.L( "gangSettings" ) },
    ["InvitePlayers"] = { BRICKS_SERVER.Func.L( "gangInvitePlayers" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["KickPlayers"] = { BRICKS_SERVER.Func.L( "gangKickPlayers" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["ChangePlayerRoles"] = { BRICKS_SERVER.Func.L( "gangChangeRank" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["PurchaseUpgrades"] = { BRICKS_SERVER.Func.L( "gangPurchaseUpgrades" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["EditInbox"] = { BRICKS_SERVER.Func.L( "gangAcceptDeclineInbox" ), BRICKS_SERVER.Func.L( "gangManagement" ) },
    ["SendMessages"] = { BRICKS_SERVER.Func.L( "gangSendChatMessages" ), BRICKS_SERVER.Func.L( "gangChatLower" ) },
    ["CraftWeapons"] = { "Fabriquer des armes", "Armurerie" },
    ["SpawnCars"] = { "Débloquer / faire apparaître des voitures", "Garage" },
    ["SendAnnouncements"] = { "Faire des annonces", "Famille" }
}

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangPermissions["RequestAssociations"] = { "Déclarer / cesser une guerre", "Guerres" }
    BRICKS_SERVER.DEVCONFIG.GangPermissions["AcceptAssociations"] = { "Accepter une guerre", "Guerres" }
end

BRICKS_SERVER.DEVCONFIG.GangUpgrades = {
    ["MaxMembers"] = {
        Name = BRICKS_SERVER.Func.L( "gangMaxMembers" ),
        Format = function( reqInfo )
            return (reqInfo[1] or 0) .. " " .. BRICKS_SERVER.Func.L( "gangMembers" )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangMembers" ), "integer" }
        }
    },
    ["MaxBalance"] = { 
        Name = BRICKS_SERVER.Func.L( "gangMaxBalance" ), 
        Format = function( reqInfo )
            return DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangBalance" ), "integer" }
        }
    },
    ["Health"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedHealth" ), 
        Format = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangXHP", (reqInfo[1] or 0) )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraHealth" ), "integer" }
        }
    },
    ["Armor"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedArmor" ), 
        Format = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangXAP", (reqInfo[1] or 0) )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraArmor" ), "integer" }
        }
    },
    ["Salary"] = { 
        Name = BRICKS_SERVER.Func.L( "gangIncreasedSalary" ), 
        Format = function( reqInfo )
            return "+" .. DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangExtraSalary" ), "integer" }
        }
    },
    ["Weapon"] = { 
        Name = BRICKS_SERVER.Func.L( "gangPermWeapon" ), 
        Unlimited = true,
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangWeapon" ), "table", "weapons" }
        }
    }
}

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "achievements" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangAchievements = {
        ["Balance"] = {
            Name = "Fortune de la famille",
            Format = function( progress, goal )
                return DarkRP.formatMoney( progress ) .. "/" .. DarkRP.formatMoney( goal )
            end,
            GetProgress = function( gangTable )
                return gangTable.Money or 0
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "gangBalance" ), "integer" }
            }
        },
        ["Members"] = {
            Name = "Effectif de la famille",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " " .. BRICKS_SERVER.Func.L( "gangMembers" )
            end,
            GetProgress = function( gangTable )
                return table.Count( gangTable.Members or {} )
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "gangMembers" ), "integer" }
            }
        },
        ["Level"] = {
            Name = "Ascension de la famille",
            Format = function( progress, goal )
                return BRICKS_SERVER.Func.L( "level" ) .. " " .. progress .. "/" .. goal
            end,
            GetProgress = function( gangTable )
                return gangTable.Level or 0
            end,
            GetGoal = function( reqInfo )
                return reqInfo[1] or 0
            end,
            ReqInfo = {
                [1] = { BRICKS_SERVER.Func.L( "level" ), "integer" }
            }
        },

        -- Conquête de territoires : progression = territoires actuellement contrôlés.
        ["Territory"] = {
            Name = "Conquête de territoires",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " territoires"
            end,
            GetProgress = function( gangTable, gangID )
                local count = 0
                for k, v in pairs( BRS_GANG_TERRITORIES or {} ) do
                    if( v.Claimed and v.GangID == gangID ) then count = count+1 end
                end
                return count
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Territoires", "integer" } }
        },

        -- Guerres : progression = guerres déclarées/actives.
        ["War"] = {
            Name = "Seigneur de guerre",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " guerres"
            end,
            GetProgress = function( gangTable, gangID )
                return BRICKS_SERVER.Func.GangCountAssociations( gangID, "War" )
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Guerres", "integer" } }
        },

        -- Investissements : progression = paliers d'améliorations achetés (banque + membres + rangs).
        ["Investment"] = {
            Name = "Investissements",
            Format = function( progress, goal )
                return progress .. "/" .. goal .. " améliorations"
            end,
            GetProgress = function( gangTable )
                local u = gangTable.Upgrades or {}
                return (u.BankLevel or 0)+(u.MemberSlots or 0)+(u.RankSlots or 0)
            end,
            GetGoal = function( reqInfo ) return reqInfo[1] or 0 end,
            ReqInfo = { [1] = { "Améliorations", "integer" } }
        }
    }

end

BRICKS_SERVER.DEVCONFIG.GangNotifications = {
    ["GangInvite"] = {
        Name = BRICKS_SERVER.Func.L( "gangInvite" ),
        ReqInfo = {
            [1] = { "InviterGangID", "integer" },
            [2] = { "InviterGangName", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangInviteReceivedInbox", reqInfo[2] )
        end,
        AcceptFunc = function( reqInfo ) 
            net.Start( "BRS.Net.GangInviteAccept" )
                net.WriteUInt( reqInfo[1], 16 )
            net.SendToServer()
        end
    },
    ["AssociationInvite"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationInvite" ),
        ReqInfo = {
            [1] = { "InviterGangID", "integer" },
            [2] = { "InviterGangName", "string" },
            [3] = { "AssociationType", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationInviteInbox", reqInfo[2], reqInfo[3] )
        end,
        AcceptFunc = function( reqInfo )
            net.Start( "BRS.Net.AcceptGangAssociation" )
                net.WriteUInt( reqInfo[1], 16 )
            net.SendToServer()
        end
    },
    ["AssociationCreated"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationCreated" ),
        ReqInfo = {
            [1] = { "OtherGangID", "integer" },
            [2] = { "OtherGangName", "string" },
            [3] = { "AssociationType", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationCreatedInbox", reqInfo[2] )
        end
    },
    ["AssociationDissolved"] = {
        Name = BRICKS_SERVER.Func.L( "gangAssociationDissolved" ),
        ReqInfo = {
            [1] = { "OtherGangID", "integer" },
            [2] = { "OtherGangName", "string" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.L( "gangAssociationDissolvedInbox", reqInfo[2] )
        end
    },
    ["AdminMail"] = {
        Name = BRICKS_SERVER.Func.L( "gangAdminNotification" ),
        ReqInfo = {
            [1] = { "Header", "string" },
            [2] = { "Description", "string" }
        },
        FormatHeader = function( reqInfo )
            return reqInfo[1]
        end,
        FormatDescription = function( reqInfo )
            return reqInfo[2]
        end
    },
    ["Achievement"] = {
        Name = BRICKS_SERVER.Func.L( "gangInboxAchievement" ),
        ReqInfo = {
            [1] = { "Achievement Key", "integer" }
        },
        FormatDescription = function( reqInfo )
            local achievementConfig = BRICKS_SERVER.CONFIG.GANGS.Achievements[reqInfo[1]]

            return BRICKS_SERVER.Func.L( "gangInboxAchievementCompleted", achievementConfig.Name )
        end
    },
    ["AchievementReward"] = {
        Name = BRICKS_SERVER.Func.L( "gangInboxAchievement" ),
        ReqInfo = {
            [1] = { "Achievement Key", "integer" },
            [2] = { "Achievement Rewards", "table" }
        },
        FormatDescription = function( reqInfo )
            local rewardString = ""
            for k, v in pairs( reqInfo[2] or {} ) do
                local devConfigReward = BRICKS_SERVER.DEVCONFIG.GangRewards[k]

                if( not devConfigReward ) then continue end

                if( rewardString == "" ) then
                    rewardString =  devConfigReward.FormatDescription( v )
                else
                    rewardString = rewardString .. ", " .. devConfigReward.FormatDescription( v )
                end
            end

            local achievementConfig = BRICKS_SERVER.CONFIG.GANGS.Achievements[reqInfo[1]]

            return BRICKS_SERVER.Func.L( "gangInboxAchievementCompletedReward", achievementConfig.Name, rewardString )
        end,
        AcceptFunc = function( reqInfo, inboxKey ) 
            net.Start( "BRS.Net.GangAchievementClaim" )
                net.WriteUInt( inboxKey, 16 )
            net.SendToServer()
        end
    }
}

BRICKS_SERVER.DEVCONFIG.GangRewards = {
    ["GangExperience"] = {
        Name = BRICKS_SERVER.Func.L( "gangExperienceFull" ),
        Color = Color( 22, 160, 133 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "experience" ), "integer" }
        },
        FormatDescription = function( reqInfo )
            return BRICKS_SERVER.Func.FormatGangEXP( reqInfo[1] or 0 ) .. " " .. BRICKS_SERVER.Func.L( "exp" )
        end,
        RewardFunc = function( gangID, reqInfo )
            BRICKS_SERVER.Func.AddGangExperience( gangID, reqInfo[1] )

            return true
        end
    },
    ["GangBalance"] = {
        Name = BRICKS_SERVER.Func.L( "gangBalanceFull" ),
        Color = Color( 39, 174, 96 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "money" ), "integer" }
        },
        FormatDescription = function( reqInfo )
            return DarkRP.formatMoney( reqInfo[1] or 0 )
        end,
        RewardFunc = function( gangID, reqInfo )
            BRICKS_SERVER.Func.AddGangBalance( gangID, reqInfo[1] )
        end
    }
}

hook.Add("bWhitelist:Init", "BricksServerHooks_bWhitelist:Init_Gang", function()
    BRICKS_SERVER.DEVCONFIG.GangRewards["bWhitelist"] = {
        Name = BRICKS_SERVER.Func.L( "gangJobWhitelist" ),
        Temporary = true,
        Color = Color( 52, 152, 219 ),
        ReqInfo = {
            [1] = { BRICKS_SERVER.Func.L( "gangJobs" ), "custom", function( rewardTable, rewardKey, reqInfoKey, currentReqInfo )
                BRICKS_SERVER.Func.CreateTeamSelector( (currentReqInfo or {}), BRICKS_SERVER.Func.L( "gangJobsSelect" ), function( teamTable ) 
                    if( table.Count( teamTable ) > 0 ) then
                        rewardTable[rewardKey] = rewardTable[rewardKey] or {}
                        rewardTable[rewardKey][reqInfoKey] = teamTable
                    else
                        rewardTable[rewardKey] = nil
                    end
                end, function() end )
            end }
        },
        FormatDescription = function( reqInfo )
            local jobString = ""
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        if( jobString == "" ) then
                            jobString = val.name
                        else
                            jobString = jobString .. ", " .. val.name
                        end
                        break
                    end
                end
            end

            return jobString
        end,
        RewardFunc = function( gangID, reqInfo )
            local teams = {}
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        table.insert( teams, k )
                        break
                    end
                end
            end

            local gangTable = (BRICKS_SERVER_GANGS or {})[gangID] or {}

            for k, v in pairs( teams ) do
                for key, val in pairs( gangTable.Members ) do
                    GAS.JobWhitelist:AddToWhitelist( v, GAS.JobWhitelist.LIST_TYPE_STEAMID, key )
                end
            end

            return true
        end,
        UnRewardFunc = function( gangID, reqInfo )
            local teams = {}
            for k, v in pairs( reqInfo[1] or {} ) do
                for key, val in pairs( RPExtraTeams ) do
                    if( val.command == k ) then
                        table.insert( teams, k )
                        break
                    end
                end
            end

            local gangTable = (BRICKS_SERVER_GANGS or {})[gangID] or {}

            for k, v in pairs( teams ) do
                for key, val in pairs( gangTable.Members ) do
                    GAS.JobWhitelist:RemoveFromWhitelist( v, GAS.JobWhitelist.LIST_TYPE_STEAMID, key )
                end
            end

            return true
        end
    }
end )

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "leaderboards" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangLeaderboards = {
        ["Experience"] = {
            Name = BRICKS_SERVER.Func.L( "experience" ),
            Color = Color( 22, 160, 133 ),
            FormatDescription = function( value )
                -- Affiche le VRAI niveau (même courbe que le jeu) au lieu du nombre d'XP brut.
                return "Niveau " .. (isfunction( BRICKS_SERVER.Func.GangLevelFromExp ) and BRICKS_SERVER.Func.GangLevelFromExp( value or 0 ) or 0)
            end,
            GetSortValue = function( gangTable )
                return gangTable.Experience or 0
            end
        },
        ["Members"] = {
            Name = BRICKS_SERVER.Func.L( "gangMembers" ),
            Color = Color( 41, 128, 185 ),
            FormatDescription = function( value )
                return (value or 0) .. " " .. (((value or 0) != 1 and BRICKS_SERVER.Func.L( "gangMembers" )) or BRICKS_SERVER.Func.L( "gangMember" ))
            end,
            GetSortValue = function( gangTable )
                return table.Count( gangTable.Members or {} )
            end
        },
        ["Balance"] = {
            Name = BRICKS_SERVER.Func.L( "gangBalance" ),
            Color = Color( 39, 174, 96 ),
            FormatDescription = function( value )
                return DarkRP.formatMoney( value or 0 )
            end,
            GetSortValue = function( gangTable )
                return gangTable.Money or 0
            end
        }
    }

end

if( BRICKS_SERVER.Func.IsSubModuleEnabled( "gangs", "associations" ) ) then
    BRICKS_SERVER.DEVCONFIG.GangAssociationTypes = {
        ["War"] = {
            Icon = "gang_war.png",
            Color = Color( 231, 76, 60 ),
            Query = BRICKS_SERVER.Func.L( "gangWarRequest" )
        },
    }
end

BRICKS_SERVER.DEVCONFIG.GangAdminCmds = {
    [1] = {
        Name = BRICKS_SERVER.Func.L( "gangSetLevel" ),
        Icon = "levelling.png",
        ReqInfo = {
            [1] = { "Level", "integer", false, BRICKS_SERVER.Func.L( "gangSetLevelQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local newLevel = math.Clamp( reqInfo[1] or (gangTable.Level or 0), 0, BRICKS_SERVER.CONFIG.GANGS["Max Level"] )
            BRICKS_SERVER.Func.SetGangLevel( gangID, newLevel )
            BRICKS_SERVER.Func.SetGangExperience( gangID, BRICKS_SERVER.Func.GetGangExpToLevel( 0, newLevel ) )
            return BRICKS_SERVER.Func.L( "gangSetLevelMsg", (gangTable.Name or "NIL"), newLevel )
        end
    },
    [2] = {
        Name = BRICKS_SERVER.Func.L( "gangAddExperience" ),
        Icon = "gang_experience.png",
        ReqInfo = {
            [1] = { "Experience", "integer", false, BRICKS_SERVER.Func.L( "gangAddExperienceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local experience = reqInfo[1] or (gangTable.Experience or 0)
            BRICKS_SERVER.Func.AddGangExperience( gangID, experience )
            return BRICKS_SERVER.Func.L( "gangAddExperienceMsg", BRICKS_SERVER.Func.FormatGangEXP( experience ), (gangTable.Name or "NIL") )
        end
    },
    [3] = {
        Name = BRICKS_SERVER.Func.L( "gangSetBalance" ),
        Icon = "balance.png",
        ReqInfo = {
            [1] = { "Money", "integer", false, BRICKS_SERVER.Func.L( "gangSetBalanceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local newBalance = reqInfo[1] or (gangTable.Money or 0)
            BRICKS_SERVER.Func.SetGangBalance( gangID, newBalance )
            return BRICKS_SERVER.Func.L( "gangSetBalanceMsg", (gangTable.Name or "NIL"), DarkRP.formatMoney( newBalance ) )
        end
    },
    [4] = {
        Name = BRICKS_SERVER.Func.L( "gangAddBalance" ),
        Icon = "gang_add_money.png",
        ReqInfo = {
            [1] = { "Money", "integer", false, BRICKS_SERVER.Func.L( "gangAddBalanceQuery" ) }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local addBalance = reqInfo[1] or 0
            BRICKS_SERVER.Func.AddGangBalance( gangID, addBalance )
            return BRICKS_SERVER.Func.L( "gangAddBalanceMsg", DarkRP.formatMoney( addBalance ), (gangTable.Name or "NIL") )
        end
    },
    [5] = {
        Name = BRICKS_SERVER.Func.L( "gangViewMembers" ),
        Icon = "gang_viewmembers.png",
        ClientFunc = function( gangTable, gangID, panel )
            panel:ViewMembers()
        end
    },
    [6] = { -- Kick member
        ReqInfo = {
            [1] = { "MemberSteamID", "string" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            if( gangTable.Owner == reqInfo[1] ) then
                return BRICKS_SERVER.Func.L( "gangCantKickOwner" )
            end

            local success = BRICKS_SERVER.Func.GangKickMember( gangID, reqInfo[1] )

            return (success and BRICKS_SERVER.Func.L( "gangKickSuccessAdmin" )) or BRICKS_SERVER.Func.L( "gangKickFailAdmin" )
        end
    },
    [7] = { -- Set member rank
        ReqInfo = {
            [1] = { "MemberSteamID", "string" },
            [2] = { "NewRank", "integer" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            local success = BRICKS_SERVER.Func.GangMemberSetRank( gangID, reqInfo[1], reqInfo[2] )

            return (success and BRICKS_SERVER.Func.L( "gangSetRankSuccessAdmin" )) or BRICKS_SERVER.Func.L( "gangSetRankFailAdmin" )
        end
    },
    [8] = { -- Transfer ownership
        ReqInfo = {
            [1] = { "MemberSteamID", "string" }
        },
        ServerFunc = function( gangTable, gangID, reqInfo )
            if( gangTable.Owner == reqInfo[1] ) then
                return BRICKS_SERVER.Func.L( "gangMemberAlreadyOwner" )
            end

            if( not gangTable.Members or not gangTable.Members[reqInfo[1]] ) then 
                return BRICKS_SERVER.Func.L( "gangNotMember" )
            end
        
            BRICKS_SERVER.Func.UpdateGangTable( gangID, "Owner", reqInfo[1] )

            return BRICKS_SERVER.Func.L( "gangOwnershipTransferedAdmin" )
        end
    },
    [9] = {
        Name = BRICKS_SERVER.Func.L( "delete" ),
        Icon = "gang_delete.png",
        ClientFunc = function( gangTable, gangID, panel )
            BRICKS_SERVER.Func.StringRequest( BRICKS_SERVER.Func.L( "gang" ), BRICKS_SERVER.Func.L( "gangDeleteAdminQuery", string.upper( gangTable.Name or "" ) ), "", function( text ) 
                if( text == string.upper( gangTable.Name ) ) then
                    net.Start( "BRS.Net.AdminGangCMD" )
                        net.WriteUInt( 9, 8 )
                        net.WriteUInt( gangID, 16 )
                        net.WriteTable( {} )
                    net.SendToServer()
                end
            end, function() end, BRICKS_SERVER.Func.L( "ok" ), BRICKS_SERVER.Func.L( "cancel" ), false )
        end,
        ServerFunc = function( gangTable, gangID, reqInfo )
            BRICKS_SERVER.Func.DeleteGangTable( gangID )

            return BRICKS_SERVER.Func.L( "gangDeleteSuccessAdmin", gangTable.Name )
        end
    }
}

BRICKS_SERVER.DEVCONFIG.PresetGangIcons = {
    "bricks_server/gang_viewmembers.png",
    "bricks_server/gang_add_money.png",
    "bricks_server/storage_64.png"
}

-- 1: sql key (set to false to not save to DB), 2: data type
BRICKS_SERVER.DEVCONFIG.GangTableKeys = {
    ["Name"] = { "gangName", "string" },
    ["Icon"] = { "gangIcon", "string" },
    ["Owner"] = { "owner", "string" },
    ["Level"] = { "level", "integer" },
    ["Experience"] = { "experience", "integer" },
    ["Money"] = { "money", "integer" },
    ["Storage"] = { "storage", "table" },
    ["Members"] = { "members", "table" },
    ["Roles"] = { "roles", "table" },
    ["Upgrades"] = { "upgrades", "table" },
    ["Achievements"] = { "achievements", "table" },
    ["Printers"] = { false, "table" },
}

BRICKS_SERVER.DEVCONFIG.NPCTypes = BRICKS_SERVER.DEVCONFIG.NPCTypes or {}
BRICKS_SERVER.DEVCONFIG.NPCTypes["Gang"] = {
    UseFunction = function( ply, ent, NPCKey )
        BRICKS_SERVER.Func.OpenGangMenu( ply )
    end
}

BRICKS_SERVER.DEVCONFIG.EntityTypes = BRICKS_SERVER.DEVCONFIG.EntityTypes or {}
BRICKS_SERVER.DEVCONFIG.EntityTypes["bricks_server_territory"] = { 
    GetDataFunc = function( entity ) 
        return entity:GetTerritoryKey() or 0
    end,
    SetDataFunc = function( entity, data ) 
        return entity:SetTerritoryKeyFunc( data or 0 )
    end
}]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/bricks_server_autorun_gangs.lua",[=[
BRICKS_SERVER.GANGS = {}

local module = BRICKS_SERVER.Func.AddModule( "gangs", "Easy RP - Familles", "materials/bricks_server/gangs.png", "1.7.6" )
module:AddSubModule( "achievements", "Achievements" )
module:AddSubModule( "associations", "Associations" )
module:AddSubModule( "leaderboards", "Leaderboards" )
module:AddSubModule( "territories", "Territories" )

hook.Add( "BRS.Hooks.BaseConfigLoad", "BricksServerHooks_BRS_BaseConfigLoad_Gangs", function()
    AddCSLuaFile( "bricks_server/bricks_gangs/sh_baseconfig.lua" )
    include( "bricks_server/bricks_gangs/sh_baseconfig.lua" )
end )

hook.Add( "BRS.Hooks.ClientConfigLoad", "BricksServerHooks_BRS_ClientConfigLoad_Gangs", function()
    AddCSLuaFile( "bricks_server/bricks_gangs/sh_clientconfig.lua" )
    include( "bricks_server/bricks_gangs/sh_clientconfig.lua" )
end )

hook.Add( "BRS.Hooks.DevConfigLoad", "BricksServerHooks_BRS_DevConfigLoad_Gangs", function()
    AddCSLuaFile( "bricks_server/bricks_gangs/sh_devconfig.lua" )
    include( "bricks_server/bricks_gangs/sh_devconfig.lua" )
end )

if( SERVER ) then
    resource.AddWorkshop( "2172708113" ) -- Brick's Gangs
    resource.AddWorkshop( "2136421687" ) -- Brick's Server

    hook.Add( "BRS.Hooks.SQLLoad", "BricksServerHooks_BRS_SQLLoad_Gangs", function()
        if( BRICKS_SERVER.GANGS.LUACFG.UseMySQL ) then
            include( "bricks_server/bricks_gangs/sv_mysql.lua" )
        else
            include( "bricks_server/bricks_gangs/sv_sqllite.lua" )
        end
    end )
end]=])
A("addons/gms_famille_bricks-gangs/lua/","bricks_server/bricks_server_luacfg_gangs.lua",[=[
--[[ LUA CONFIG ]]--
BRICKS_SERVER.GANGS.LUACFG = {}
BRICKS_SERVER.GANGS.LUACFG.UseMySQL = true -- Sauvegarde des familles en MySQL (base dédiée ; identifiants dans sv_mysql.lua → BRICKS_GANG_DB_CONFIG)

BRICKS_SERVER.GANGS.LUACFG.MenuCommands = {

    ["!famille"] = true,
    ["!familles"] = true,
    ["!gang"] = true,
    ["!gangs"] = true,
    
    ["/famille"] = true,
    ["/familles"] = true,
    ["/gang"] = true,
    ["/gangs"] = true,

}]=])

