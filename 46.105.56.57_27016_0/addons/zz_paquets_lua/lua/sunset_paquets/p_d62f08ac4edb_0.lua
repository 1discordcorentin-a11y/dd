-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_d62f08ac4edb.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/sh_settings_wrapper.lua",[=[
local function Capitalize(str)
	return (str:gsub("^%l", string.upper))
end

-----------------
--# VARS META #--
-----------------
local VarsMeta = {}
VarsMeta.__index = VarsMeta
function VarsMeta:Set(param, value)
	if param == nil or value == nil then return end
	self[param] = value
	return self
end

function VarsMeta:SetName(value)
	self:Set("name", value)
	return self
end

function VarsMeta:SetDesc(value)
	self:Set("desc", value)
	return self
end

function VarsMeta:SetNameTranslateKey(value)
	self:Set("name_tr", value)
	return self
end

function VarsMeta:SetDescTranslateKey(value)
	self:Set("desc_tr", value)
	return self
end

function VarsMeta:SetPosition(value)
	self:Set("sortOrder", value)
	return self
end

function VarsMeta:SetShared(value)
	if CLIENT then return self end --do nothing on client
	self:Set("shared", value)
	return self
end

--Do nothing, just for support
function VarsMeta:RestartAddon(value)
	self:Set("restart_addon", value)
	return self
end

function VarsMeta:CustomCheck(fun)
	self:Set("customCheck", fun)
	return self
end

function VarsMeta:CanChange(change_type, change_who)
	local fun

	if type(change_type) == "boolean" then
		fun = function() return change_type or esclib:HasAdminAccess(LocalPlayer()) end
		self:Set("change_type",'boolean')
		self:Set("who_can_change",change_type)
	elseif (change_type == "steamid") then
		if type(change_who) ~= "table" then change_who = {change_who} end
		fun = function()
			return change_who[LocalPlayer():SteamID()] or esclib:HasAdminAccess(LocalPlayer())
		end
		self:Set("change_type",'steamid')
		self:Set("who_can_change",change_who)
	elseif (change_type == "usergroup") then
		if type(change_who) ~= "table" then change_who = {change_who} end
		fun = function()
			return change_who[LocalPlayer():GetUserGroup()] or esclib:HasAdminAccess(LocalPlayer())
		end
		self:Set("change_type",'usergroup')
		self:Set("who_can_change",change_who)
	end

	self:Set("customCheck", fun)
	return self
end

esclib.VARS_META = VarsMeta

-----------------
--# TABS META #--
-----------------
local TabMeta = {}
TabMeta["__index"] = TabMeta
function TabMeta:Set(param, value)
	if param == nil or value == nil then return end
	self[param] = value
	return self
end

function TabMeta:SetName(value)
	self:Set("name", value)
	return self
end

function TabMeta:SetNameTranslateKey(value)
	self:Set("name_tr", value)
	return self
end

function TabMeta:SetPosition(value)
	self:Set("sortOrder", value)
	return self
end

function TabMeta:AddVar(var_uid, vtype)

	if self["vars"][var_uid] then
		print("[ESCLIB] [ERROR HELPER] This name is already exists, please take another one. Busy names:\n")
		for k,v in ipairs(table.GetKeys(vars)) do
			print(k,v)
		end
		print("\nStack trace: ")
		error("Not valid var name ("..tostring(var_uid)..")")
	end

	local stype = esclib.allowed_settings_types[vtype]
	if not stype then
		print("[ESCLIB] [ERROR HELPER] Valid types are:\n")
		for k,v in pairs(table.GetKeys(esclib.allowed_settings_types)) do
			print(k,v)
		end
		print("\nStack trace: ")
		error("Not valid var type ("..tostring(vtype)..")")
	end

	setmetatable(stype, VarsMeta)

	-- esclib:SafeMerge(stype, VarsMeta, true)

	self["vars"][var_uid] = {}
	self["vars"][var_uid]["type"] = vtype

	stype["__index"] = stype
	setmetatable(self["vars"][var_uid], stype)

	return self["vars"][var_uid]
end

function TabMeta:CustomCheck(fun)
	self:Set("customCheck", fun)
	return self
end

esclib.TAB_META = TabMeta


---------------------
--# SETTINGS META #--
---------------------
local settings_meta = {}
settings_meta["__index"] = settings_meta
function settings_meta:AddTab(uid)
	local uid = string.lower(uid)

	if self[uid] then
		print("[ESCLIB] [ERROR HELPER] This name is already exists, please take another one. Busy names:\n")
		for k,v in ipairs(table.GetKeys(self)) do
			print(k,v)
		end
		print("\nStack trace: ")
		error("Not valid tab name ("..tostring(uid)..")")
	end

	self[uid] = {
		["vars"] = {},
		["__realm"] = self.__realm
	}
	setmetatable(self[uid], TabMeta)

	return self[uid]
end

function settings_meta:Print()
	PrintTable(self)
end

function settings_meta:End()
	local add_name = self.__addon
	local addon = esclib:GetAddon(add_name)
	if not addon then return end
	local realm = self.__realm

	--check all
	for tab,tab_val in pairs(self) do
		local vars = tab_val["vars"]
		for varid,varc in pairs(vars) do
			for id,need in ipairs(esclib.allowed_settings_types[varc.type]["important_vars"]) do
				if varc[need] == nil then
					print("[ESCLIB] [ERROR HELPER] No important keys for "..varid.."! Needed keys:\n")
					for k,v in ipairs(esclib.allowed_settings_types[varc.type]["important_vars"]) do
						print(k,v)
					end
					print("\nStack trace: ")
					error(varid.." - not contains key ["..tostring(need).."]")
				end
			end
		end
	end

	if realm == "client" and CLIENT then --ONLY on client
		-- Init settings and load from file
		addon:RegisterSettings(self)
	elseif realm == "server" then --can be both
		addon:RegisterServerSettings(self)
	end
	
	if (CLIENT) then
		hook.Add("InitPostEntity",add_name.."_request_settings",function()
			addon:RequestSettings()
			hook.Remove("InitPostEntity",add_name.."_request_settings")
		end)
	end
end

---------------
--# WRAPPER #--
---------------
local all_realms = {
	["client"] = true,
	["server"] = true
}
function esclib:InitSettings(addon_uid, realm)
	realm = realm or "client"
	if not all_realms[realm] then
		print("[ESCLIB] [ERROR HELPER] invalid addon realm (Must be client or server)\n")
		error("Invalid addon realm ("..tostring(addon_uid)..")")
	end
	
	local addons = esclib:GetAddons()
	if not addons[addon_uid] then
		print("[ESCLIB] [ERROR HELPER] Addon uid not found. Available addons:\n")
		for k,v in ipairs(table.GetKeys(addons)) do
			print(k,v)
		end
		print("\nStack trace: ")
		error("Not valid addon uid ("..tostring(addon_uid)..")")
	end

	local addon_settings_meta = {}
	settings_meta["__addon"] = addon_uid
	settings_meta["__realm"] = realm

	setmetatable(addon_settings_meta,settings_meta)

	return addon_settings_meta
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_bool.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick

------------
--# BOOL #--
------------
local stype = esclib:RegisterSettingsType("bool")
stype:Require("value")
function stype:Build( parent ) --not used on serverside
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local vars_copy = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	--other: button_wide / button_tall / current_vars_copy
	local button_wide = parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()

	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)
	if (varc.change_type == "usergroup") or (varc.change_type == "steamid") then
		if varc.who_can_change and istable(varc.who_can_change) then
			if not desc then desc = "" end
			desc = desc.." "..esclib.addon:Translate("phrase_WhoCanChange")..": [ "
			for k,v in pairs(varc.who_can_change) do
				desc = desc..tostring(k).." "
			end
			desc = desc.." ]"
		end
	end

	if (varc.change_type == "boolean") then
		if not varc.who_can_change then
			if not desc then desc = "" end
			desc = desc.." "..esclib.addon:Translate("phrase_WhoCanChange")..": [ "..esclib.addon:Translate("phrase_NoOne").." ]"
		end
	end

	local offset_x = esclib:AdaptiveSize(20)
	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 16, 500)
	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide*0.8, "...")
	local desc_text = esclib.util:TextCutAccurate(desc or "", font2, button_wide*0.8, "...")

	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	button.DoRightClick = function(self) SharedDoRightClick(self, settab, name_tr, addon, varid, varc, def_val, callback) end
	if desc and desc ~= "" then
		button:eAddHint(desc,esclib:AdaptiveFont("esclib", 20, 500),TEXT_ALIGN_TOP,settab)
	end

	function button:DoClick()
		varc.value = not varc.value
		callback(varid,varc.value)
	end

	local box_mat = esclib:GetMaterial("box.png")
	local true_mat = esclib:GetMaterial("true.png")

	function button:Paint(w,h)
		local hovered = self:IsHovered()
		local is_changed = varc.value ~= vars_copy[varid]

		draw_bg(w,h,hovered,clr,is_changed)

		if desc and desc ~= "" then
			draw.SimpleText(name,font,offset_x,h*0.2,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
			draw.SimpleText(desc_text,font2,offset_x,h*0.82,clr.button.text_gray,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		else
			draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
		end

		local checkbox_size = h*0.25
		esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size,  hovered and clr.button.main or clr.button.hover , box_mat)
		if varc.value then
			esclib.draw:MaterialCentered(w-checkbox_size-15, h*0.5, checkbox_size*0.6, hovered and clr.button.accent_hover or clr.button.accent, true_mat)
		end
	end
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_choicelist.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick


------------------
--# CHOICELIST #--
------------------
local stype = esclib:RegisterSettingsType("choicelist")
stype:Require("values")
stype:Require("value")
stype:Require("SelectableCount")
stype:SoftRequire("TranslateValues")
stype:SoftRequire("SearchEnabled")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local init_vals = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	local button_wide = parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)
	
	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 18, 500)
	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide-5, "...")

	local selected = istable(varc.value) and varc.value or {varc.value}
	varc.value = selected --convert to table or do nothing

	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	if desc and desc ~= "" then
		button:eAddHint(desc,font,TEXT_ALIGN_TOP,settab)
	end
	button.DoRightClick = function(self) SharedDoRightClick(self, settab, name, addon, varid, varc, def_val, callback) end
	

	function button:DoClick()

		local clr = esclib.addon:GetColors()

		if varc.SelectableCount == 1 then
			local mx, my = input.GetCursorPos()
			local context = settab:Add("esclib.contextmenu")
			context:SetPosClamped(mx+5,my+5)
			context:AddHeader(name)

			context:AddSeparator()

			local selected = {}
			for _,name in ipairs(varc.value) do
				selected[name] = true
			end

			for k,name in ipairs(varc.values) do
				local btn_name = name
				if varc.TranslateValues then
					btn_name = addon:Translate(btn_name)
				end

				local mat = nil
				if selected[name] then
					mat = esclib:GetMaterial("true.png")
				end

				local btn = context:AddButton(btn_name, function()
					varc.value = {name}
					callback()
				end, mat)

				btn.Color = clr.frame.bg

				if selected[name] then
					btn.TextColor = clr.button.accent
				end
			end
		else
			local value_paint = function(self,w,h,val,active)
				local hovered = self:IsHovered()
				if varc.TranslateValues then
					val = addon:Translate(val)
				end
				
				draw_bg(w,h,hovered,clr)
				if active then
					draw.RoundedBox(0,0,0,5,h,clr.button.accent)
				end
				
				draw.SimpleText(val,font,15,h*0.5,hovered and clr.button.text_hover or clr.button.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		
			end

			local return_result = function(result)
				local val = result and (istable(result) and result or {result}) or {}
				if not table.IsEmpty(val) then
					varc.value = val
					callback(varid,varc.value)
				end
			end

			esclib:ChoiceMenu(name, varc.values, varc.SelectableCount, value_paint, return_result, nil, varc.SearchEnabled ~= false, varc.value[1], button_wide)
		end
	end

	local wrench_mat = esclib:GetMaterial("wrench.png")
	local offset_x = esclib:AdaptiveSize(20)
	local target_offset_x = offset_x
	function button:Paint(w,h)
		local hovered = self:IsHovered()

		local value = ""
		if istable(varc.value) then
			for _, v in pairs(varc.value) do
				if varc.TranslateValues then v = addon:Translate(v) end
				value = value .. v .. " "
			end
		else
			if varc.TranslateValues then 
				value = addon:Translate(varc.value)
			else
				value = varc.value
			end
		end
		local copied_name = ""
		if istable(init_vals[varid]) then
			for _, v in pairs(init_vals[varid]) do
				if varc.TranslateValues then v = addon:Translate(v) end
				copied_name = copied_name .. v .. " "
			end
		else
			if varc.TranslateValues then 
				copied_name = addon:Translate(init_vals[varid])
			else
				copied_name = init_vals[varid]
			end
		end

		local is_changed = value ~= copied_name
		draw_bg(w,h,hovered,clr,is_changed)

		if hovered then
			offset_x = Lerp(0.1, offset_x, h)
			esclib.draw:MaterialCentered(offset_x-h*0.5, h*0.5, h*0.25, clr.button.text, wrench_mat)
		else
			offset_x = Lerp(0.1, offset_x, target_offset_x)
		end

		draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		draw.SimpleText("["..value:TrimRight().."]",font2,offset_x,h*0.52,clr.button.accent,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
		draw.SimpleText("p","Marlett",w-4,h-4,clr.button.text,TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
	end
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_color.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick

-------------
--# CLR #--
-------------
local matGrid = Material( "gui/alpha_grid.png", "nocull" )

local stype = esclib:RegisterSettingsType("clr")
stype:Require("value")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local varc_copy = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	local button_wide = parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)
	local offset_x = esclib:AdaptiveSize(20)
	local target_offset_x = offset_x

	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 22, 500)
	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide-15-90, "...")

	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	button.DoRightClick = function(self) SharedDoRightClick(self, settab, name_tr, addon, varid, varc, def_val, callback) end
	if desc and desc ~= "" then
		local added = ""
		if varc.max or varc.min then
			added = "("..(varc.min or "∞").." - "..(varc.max or "∞")..")\n"
		end
		button:eAddHint(added.." "..desc,font2,TEXT_ALIGN_CENTER,settab)
	end

	local quad_size = button:GetTall()*0.6
	local inv_size  = (button:GetTall()-quad_size)*0.5

	local clr_pnl = button:Add("DPanel")
	clr_pnl:SetSize(quad_size, quad_size)
	clr_pnl:SetPos(button:GetWide() - clr_pnl:GetWide() - offset_x, button:GetTall()*0.5 - clr_pnl:GetTall()*0.5)
	clr_pnl:SetMouseInputEnabled(false)
	function clr_pnl:Paint(w,h)
		esclib.draw:Material(0,0,w,h,color_white,matGrid)

		draw.RoundedBox(0, 0,0,w,h, varc.value)
	end
	
	local wrench_mat = esclib:GetMaterial("wrench.png")
	function button:Paint(w,h)
		local hovered = self:IsHovered()
		local is_changed = not esclib.util:IsValuesEqual(varc.value, varc_copy[varid])
		draw_bg(w,h,hovered,clr,is_changed)

		if hovered then
			offset_x = Lerp(0.1, offset_x, h)
			esclib.draw:MaterialCentered(offset_x-h*0.5, h*0.5, h*0.25, clr.button.text, wrench_mat)
		else
			offset_x = Lerp(0.1, offset_x, target_offset_x)
		end

		draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
	end

	function button:DoClick()
		local bg = esclib:GenerateBGClicker(true)
		-- bg.Paint = nil

		local mx, my = input.GetCursorPos()

		local pnl = bg:Add("DPanel")
		pnl:SetSize(self:GetWide(), bg:GetTall()*0.2)
		local x, y = self:LocalToScreen(self:GetWide()*0.5, self:GetTall())
		pnl:SetPos(x - pnl:GetWide()*0.5, y + 5)
		function pnl:Paint(w,h)
			draw.RoundedBox(8,0,0,w,h,clr.frame.bg)
		end

		local colorpicker = pnl:Add("esclib.colorpicker")
		colorpicker:Dock(FILL)
		colorpicker:DockMargin(15,15,15,15)
		colorpicker:SetColor(varc.value)

		function colorpicker:ValueChanged(new_col)
			varc.value = Color(new_col.r, new_col.g, new_col.b, new_col.a)
		end

		function bg:OnClose()
			callback()
		end
	end
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_float.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick

-------------
--# FLOAT #--
-------------
local stype = esclib:RegisterSettingsType("float")
stype:Require("value")
stype:SoftRequire("min")
stype:SoftRequire("max")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local varc_copy = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	local button_wide = parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)

	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 16, 500)
	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide*0.8, "...")
	-- local desc_text = esclib.util:TextCutAccurate(desc or "", font2, button_wide*0.8, "...")

	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	if desc and desc ~= "" then
		local added = ""
		if varc.max or varc.min then
			added = "("..(varc.min or "∞").." - "..(varc.max or "∞")..")\n"
		end
		button:eAddHint(added.." "..desc,font,TEXT_ALIGN_CENTER,settab)
	end

	function button:DoClick()
		local text_input = esclib:TextInputWindow(esclib.addon:Translate("window_ValueEdit"), (addon:Translate(varc.name_tr) or varc.name).." ("..varc.value..")",false,true,function(res)
			if not res then return end
			if res == 0 then return end
			if varc.max and varc.min then
				res = math.Clamp(res, varc.min, varc.max)
			elseif varc.max then
				res = math.Clamp(res, -math.huge, varc.max)
			elseif varc.min then
				res = math.Clamp(res, varc.min, math.huge)
			end
				
			varc.value = res
			callback(varid,varc.value)
		end)
		text_input:SetValue(varc.value)
	end

	button.DoRightClick = function(self) SharedDoRightClick(self, settab, name_tr, addon, varid, varc, def_val, callback) end

	local wrench_mat = esclib:GetMaterial("wrench.png")
	local target_offset_x = esclib:AdaptiveSize(20)
	local offset_x = 0
	function button:Paint(w,h)
		local hovered = self:IsHovered()
		local is_changed = varc.value ~= varc_copy[varid]
		draw_bg(w,h,hovered,clr, is_changed)

		if hovered then
			offset_x = Lerp(0.1, offset_x, h)
			esclib.draw:MaterialCentered(offset_x-h*0.5, h*0.5, h*0.25, clr.button.text, wrench_mat)
		else
			offset_x = Lerp(0.1, offset_x, target_offset_x)
		end

		if desc and desc ~= "" then
			draw.SimpleText(name,font,offset_x,h*0.2,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
			local desc_text = esclib.util:TextCut(desc or "", font2, w*0.8-offset_x, "...")
			draw.SimpleText(desc_text,font2,offset_x,h*0.85,clr.button.text_gray,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		else
			draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
		end
		draw.SimpleText(varc.value,font,w-target_offset_x,h*0.5,clr.button.accent,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,1)
	end
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_form.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick

------------
--# FORM #--
------------
local stype = esclib:RegisterSettingsType("form")
stype.form_data = {}
stype:Require("FormFields")
stype:Require("value")
stype:SoftRequire("HintTranslateKey")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local varc_copy = parent.initial_values
	local settab    = parent.bg
	local listing   = parent.parent
	local def_val   = parent.default_value or {}

	local button_wide = parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 16, 500)
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)

	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide-15-90, "...")

	local form_data = table.Copy(varc.FormFields)

	local shadow_bg = Color(0,0,0, 200)
	local mat = esclib:GetMaterial("cross.png")
	local x,y = 0,0
	for sub_name,subvar in pairs(varc.value) do
		local var_pnl = listing:Add("DButton")
		var_pnl:SetSize(button_wide, button_tall)
		var_pnl:SetText("")
		var_pnl.DoRightClick = function(self) 
			local context = SharedDoRightClick(self, settab, name_tr, addon, varid, varc.value[sub_name], nil, callback)

			local set_default = esclib.addon:Translate("phrase_ReturnDefault", addon:GetLanguage())
			context:AddButton(set_default, function()
				esclib:SafeMerge(varc.value[sub_name] or {}, def_val[sub_name] or {}, true)
				callback(varid,varc.value)
			end, esclib:GetMaterial("revert.png"))
		end

		local remove_btn = var_pnl:Add("DButton")
		remove_btn:SetText("")
		remove_btn:SetSize(var_pnl:GetTall()*0.8, var_pnl:GetTall())
		remove_btn:SetPos(var_pnl:GetWide()-remove_btn:GetWide(), var_pnl:GetTall()*0.5 - remove_btn:GetTall()*0.5)
		function remove_btn:Paint(w,h)
			local hovered = self:IsHovered()

			esclib.draw:MaterialCentered(w*0.5, h*0.5, h*0.15, hovered and clr.button.discard or clr.button.text, mat)
		end

		function remove_btn:DoClick()
			esclib:ConfirmWindow("", esclib.addon:Translate("phrase_AreYouSure", addon:GetLanguage()),function(res)
				if res then
					varc.value[sub_name] = nil
					callback()
					parent:SaveAll()
				end
			end)
		end

		function var_pnl:DoClick()
			local pnl = esclib:GeneratePopWindow()
			pnl:SetTitle(sub_name)
			pnl:SetSize(button_wide,esclib.scrh*0.7)
			pnl:SetRoundSize(8)
			pnl:SetIcon(esclib:GetMaterial("cog.png"))
			
			function pnl:OnEndDragging()
				x,y = self:GetPos()
			end

			local content = pnl:GetContent()

			local function own_build()
				content:Clear()
			
				local plist = content:Add("esclib.scrollpanel")
				plist:Dock(FILL)
				plist:InvalidateParent(true)
				plist:Clear()

				local layout = plist:Add("DIconLayout")
				-- layout:SetSize(plist:GetWide(), plist:GetTall())
				layout:SetWide(plist:GetWide())
				layout:SetBorder(5)
				layout:SetSpaceY(5)
				layout:SetStretchHeight(true)
				layout:Clear()
				
				for _,form_value in ipairs(form_data) do
					local form_name = form_value["uid"]
					local var_value = subvar[form_name]

					local var = {}
					esclib:SafeMerge(var, form_value, true)

					if type(var_value) == "table" then
						var.value = table.Copy(var_value)
					else
						var.value = var_value
					end

					local var_base = layout:Add("DPanel")
					var_base:SetSize(plist:GetWide()-layout:GetBorder()*2, button_tall)
					var_base.Paint = nil
					var_base.addon = addon
					var_base.var_uid = form_name
					var_base.var = var
					if def_val[sub_name] then
						var_base.default_value = def_val[sub_name][form_name]
					end

					var_base.initial_values = varc.value[sub_name]
					var_base.ApplyValue = function()
						subvar[form_name] = var_base.var.value
						varc.value[sub_name][form_name] = var_base.var.value
						-- callback()
						own_build()
					end
					var_base.bg = pnl.bg
					var_base.parent = listing

					local ftype = form_value["type"]
					local builder = esclib.allowed_settings_types[ftype]
					if builder then
						builder:Build(var_base)
					end
				end

				timer.Simple(0, function()
					if not IsValid(pnl) or not IsValid(layout) then return end
					
					local tall = layout:GetTall() + pnl.titlepanel:GetTall() + layout:GetBorder()
					pnl:SetTall(math.min(tall, esclib.scrh*0.7))
					if x == 0 and y == 0 then
						pnl:Center()
						x,y = pnl:GetPos()
					else
						pnl:SetPos(x,y)
					end
				end)
			end

			function pnl.bg:OnClose()
				callback()
			end

			own_build()
		end

		local mat = esclib:GetMaterial("wrench.png")
		local offset_x = esclib:AdaptiveSize(20)
		local target_offset_x = offset_x
        local first_text = name.." ["..sub_name.."]"
        local second_text = ""
        for _,sfdata in ipairs(form_data) do
            if sfdata.form_display then
                local form_name = sfdata.name or addon:Translate(sfdata.name_tr) or ""
				local form_value = varc.value[sub_name][sfdata.uid]
				if istable(form_value) then
					form_value = table.concat(form_value, ", ")
				end
                local text_to_add = form_name..": "..tostring(form_value)
                if second_text ~= "" then
                    second_text = second_text..', '
                end
                second_text = second_text..text_to_add
            end
        end
		function var_pnl:Paint(w,h)
			local hovered = self:IsHovered()
			local is_changed = not VarsIsEqual(varc_copy[varid][sub_name], varc.value[sub_name])
			draw_bg(w,h,hovered,clr,is_changed)

			draw.SimpleText(first_text,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
			draw.SimpleText(second_text,font2,offset_x,h*0.52,clr.button.accent,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)

			if hovered then
				offset_x = Lerp(0.1, offset_x, h)
				esclib.draw:MaterialCentered(offset_x-h*0.5, h*0.5, h*0.25, clr.button.text, mat)
			else
				offset_x = Lerp(0.1, offset_x, target_offset_x)
			end
		end
	end

	parent:Hide()

	local button = listing:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	if desc and desc ~= "" then
		local added = ""
		button:eAddHint(added.." "..desc,esclib:AdaptiveFont("esclib", 20, 500),TEXT_ALIGN_CENTER,settab)
	end
	
	local offsety = button:GetTall()*0.2
	local clr_black = Color(0,0,0)
	function button:Paint(w,h)
		local hovered = self:IsHovered()
		draw.RoundedBox(8,0,0,w,h,hovered and clr.button.accent_hover or clr.button.accent)
		
		draw.SimpleText("+ "..name,font,15,h*0.5,clr_black,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		draw.SimpleText(desc,font2,15,h*0.52,clr_black,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
	end

	function button:DoClick()
		local hint = varc.HintTranslateKey and addon:Translate(varc.HintTranslateKey) or esclib.addon:Translate("window_ValueEdit", addon.info.language)
		local text_input = esclib:TextInputWindow(name_tr, hint, false, false, 
			function(result)
				if not result then return end

				local tbl = {}

				for _,v in ipairs(form_data) do
					tbl[v["uid"]] = v["value"] or ""
				end

				varc.value[result] = tbl
				callback()
				parent:SaveAll()
			end,
			function(val)
				local slen = string.len(string.Trim(val) or "")
				local maxv = 255
				local minv = 2

				if not ((slen >= minv) and (slen <= maxv)) then
					return string.format("%s <= #str <= %s", minv, maxv)
				end
				return not ((slen >= minv) and (slen <= maxv))
			end,
			addon.info.language
		)
		text_input:SetText("")
	end
end



---------------
--# EXAMPLE #--
---------------

--[[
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
--]]]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_numslider.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick


-----------------
--# NUMSLIDER #--
-----------------
local stype = esclib:RegisterSettingsType("numslider")
stype:Require("value")
stype:Require("min")
stype:Require("max")
stype:SoftRequire("decimals")
stype:SoftRequire("step")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local init_vals = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	local button_wide= parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)

	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 22, 500)
	local name = esclib.util:TextCutAccurate(name_tr, font, button_wide-5, "...")
	local offset_x = esclib:AdaptiveSize(20)

	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	button:SetCursor("arrow")
	button.DoClick = function() end
	if desc and desc ~= "" then
		button:eAddHint(desc,font2,TEXT_ALIGN_TOP,settab)
	end

	local slider = button:Add("esclib.numslider")
	slider:SetSize(button:GetWide()-offset_x*2,button:GetTall()*0.3)
	slider:CenterHorizontal()
	slider:SetY(button:GetTall()*0.5+slider:GetTall()*0.25)
	slider:SetBG(settab)

	slider:SetMin(varc.min or 0)
	slider:SetMax(varc.max or 1)
	slider:SetValue(varc.value)
	slider:SetDecimals(varc.decimals or 0)
	slider:SetStep(varc.step or 1)

	button.DoRightClick = function(self) 
		local context = SharedDoRightClick(self, settab, name_tr, addon, varid, varc, nil, callback)

		local set_default = esclib.addon:Translate("phrase_ReturnDefault", addon:GetLanguage())
		context:AddButton(set_default, function()
			slider:SetValue(def_val)
			varc.value = def_val
		end, esclib:GetMaterial("revert.png"))
	end

	function slider:DoRightClick()
		button:DoRightClick()
	end

	function button:Paint(w,h)
		local is_changed = varc.value ~= init_vals[varid]
		draw_bg(w,h,false,clr, is_changed)

		draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
	end


	slider.OnValueChanged = function(self,x)
		varc.value = x
		callback(varid,varc.value)
	end
end]=])
A("addons/gms_esclib/lua/","esclib/ui/settings_menu/types/esc_type_string.lua",[=[
local draw_bg = esclib.settings_shared_funcs.draw_bg
local VarsIsEqual = esclib.settings_shared_funcs.VarsIsEqual
local SharedDoRightClick = esclib.settings_shared_funcs.SharedDoRightClick

-----------
--# STR #--
-----------
local stype = esclib:RegisterSettingsType("str")
stype:Require("value")
stype:SoftRequire("MaximumCharCount")
stype:SoftRequire("MinimumCharCount")
stype:SoftRequire("HintTranslateKey")
stype:SoftRequire("Multiline")
function stype:Build( parent )
	local addon     = parent.addon
	local varid     = parent.var_uid
	local varc      = parent.var
	local callback  = parent.ApplyValue
	local init_vals = parent.initial_values
	local settab    = parent.bg
	local def_val   = parent.default_value

	local button_wide= parent:GetWide()
	local button_tall = parent:GetTall()

	local clr = esclib.addon:GetColors()
	local name_tr  = varc.name or addon:Translate(varc.name_tr)
	local desc = varc.desc or addon:Translate(varc.desc_tr)

	local font = esclib:AdaptiveFont("esclib", 22, 500)
	local font2 = esclib:AdaptiveFont("esclib", 18, 500)
	
	local button = parent:Add("DButton")
	button:SetSize(button_wide, button_tall)
	button:SetText("")
	button.DoRightClick = function(self) SharedDoRightClick(self, settab, name_tr, addon, varid, varc, def_val, callback) end
	if desc and desc ~= "" then
		button:eAddHint(desc,font2,TEXT_ALIGN_TOP,settab)
	end

	local wrench_mat = esclib:GetMaterial("wrench.png")
	local offset_x = esclib:AdaptiveSize(20)
	local target_offset_x = offset_x
	function button:Paint(w,h)
		local hovered = self:IsHovered()
		local is_changed = varc.value ~= init_vals[varid]
		draw_bg(w,h,hovered,clr,is_changed)

		if hovered then
			offset_x = Lerp(0.1, offset_x, h)
			esclib.draw:MaterialCentered(offset_x-h*0.5, h*0.5, h*0.25, clr.button.text, wrench_mat)
		else
			offset_x = Lerp(0.1, offset_x, target_offset_x)
		end

		local name = esclib.util:TextCut(name_tr, font, button_wide-offset_x-25, "...")
		local value_text = esclib.util:TextCut(varc.value, font2, button_wide-offset_x-25, "...")

		draw.SimpleText(name,font,offset_x,h*0.5,clr.button.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
		draw.SimpleText(value_text,font2,offset_x,h*0.52,clr.button.accent,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
	end

	function button:DoClick()
		local hint = varc.HintTranslateKey and addon:Translate(varc.HintTranslateKey) or esclib.addon:Translate("window_ValueEdit", addon.info.language)
		local text_input = esclib:TextInputWindow(name_tr, hint, varc.Multiline, false, 
			function(result)
				varc.value = result
				callback(varid,varc.value)
			end,
			function(val)
				local slen = string.len(string.Trim(val) or "")
				local maxv = varc.MaximumCharCount or math.huge
				local minv = varc.MinimumCharCount or -math.huge

				if not ((slen >= minv) and (slen <= maxv)) then
					return string.format("%s <= #str <= %s", minv, maxv)
				end
				return not ((slen >= minv) and (slen <= maxv))
			end,
			addon.info.language
		)
		text_input:SetText(varc.value)
	end

end]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_button.lua",[=[
local max = math.max
local accessor_fn = esclib.accessor
local color_black = Color(0,0,0)

local PANEL = {}

AccessorFunc(PANEL, "m_nBorderRadius", "BorderRadius", FORCE_NUMBER)
AccessorFunc(PANEL, "m_sButtonText", "ButtonText", FORCE_STRING)
AccessorFunc(PANEL, "m_cTextAlignX", "TextAlignX", FORCE_NUMBER)
AccessorFunc(PANEL, "m_cTextAlignY", "TextAlignY", FORCE_NUMBER)
AccessorFunc(PANEL, "icon_size", "IconSize", FORCE_NUMBER)
AccessorFunc(PANEL, "icon_offset", "IconOffset", FORCE_NUMBER)
AccessorFunc(PANEL, "text_x_offset", "TextXOffset", FORCE_NUMBER)
AccessorFunc(PANEL, "text_y_offset", "TextYOffset", FORCE_NUMBER)
AccessorFunc(PANEL, "enabled", "Enabled", FORCE_BOOL)
AccessorFunc(PANEL, "draw_text_shadow", "DrawTextShadow", FORCE_BOOL)
AccessorFunc(PANEL, "draw_icon_shadow", "DrawIconShadow", FORCE_BOOL)
AccessorFunc(PANEL, "m_matIcon", "Icon")

AccessorFunc(PANEL, "bg_col", "BackgroundColor", FORCE_COLOR)
AccessorFunc(PANEL, "bg_col_hover", "BackgroundHoverColor", FORCE_COLOR)
AccessorFunc(PANEL, "bg_col_disabled", "BackgroundDisabledColor", FORCE_COLOR)
AccessorFunc(PANEL, "bg_col2", "BackgroundColor2")
AccessorFunc(PANEL, "bg_col2_hover", "BackgroundHoverColor2")

AccessorFunc(PANEL, "text_col", "TextColor", FORCE_COLOR)
AccessorFunc(PANEL, "text_col_hover", "TextHoverColor", FORCE_COLOR)

AccessorFunc(PANEL, "icon_col", "IconColor", FORCE_COLOR)
AccessorFunc(PANEL, "icon_col_hover", "IconHoverColor", FORCE_COLOR)

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self:SetEnabled(true)

    self.skin = esclib.addon:GetCurrentSkin()
    self.colors = self.skin.colors

    self:SetTextAlignX(TEXT_ALIGN_CENTER)
    self:SetTextAlignY(TEXT_ALIGN_CENTER)
    self:SetTextXOffset(0)
    self:SetTextYOffset(0)

    self:SetText("")
    self:SetIcon(nil)
    self:SetIconSize(1)
    self:SetIconOffset(esclib:AdaptiveSize(8))

    self:SetBorderRadius(8)
    self:SetButtonText("SetButtonText")

    self:SetCursor("hand")
    self:SetFont(esclib:AdaptiveFont("esclib", 18, 500))

    self:SetBackgroundColor(self.colors.button.main)
    self:SetBackgroundHoverColor(self.colors.button.hover)
    self:SetBackgroundColor2(self.colors.button.hover)
    self:SetBackgroundHoverColor2(self.colors.button.hover)
    self:SetBackgroundDisabledColor(self.colors.button.discard)

    self:SetTextColor(self.colors.button.text)
    self:SetTextHoverColor(self.colors.button.text_hover)

	self:SetIconColor(self.colors.button.text)
    self:SetIconHoverColor(self.colors.button.text_hover)

    self:SetEnabled(true)

    function self.SetText(pnl, text)
        self:SetButtonText(text)
    end

    function self.GetText(pnl)
        return self:GetButtonText()
    end
end

function PANEL:IsDown()
    return self.Depressed
end

function PANEL:IsEnabled()
    return self.enabled
end

function PANEL:BeforePaint(w,h)
    --For override
end

function PANEL:PaintBackground(w,h)
    local enabled = self:IsEnabled()
    local hovered = self:IsHovered() and enabled
    local bg_col = hovered and self.bg_col_hover or self.bg_col
    local bg_col2 = hovered and self.bg_col2_hover or self.bg_col2
    if not enabled then
        bg_col = self:GetBackgroundDisabledColor()
        -- bg_col2 = self:GetBackgroundDisabledColor()
    end

    draw.RoundedBox(self:GetBorderRadius(),0,0,w,h,bg_col2)
    draw.RoundedBox(max(self:GetBorderRadius()-2, 0),2,2,w-4,h-4,bg_col)
end

function PANEL:Paint(w, h)
    self:BeforePaint(w,h)

    self:SetCursor("hand")
    local active = self:IsEnabled()
    local hovered = self:IsHovered() and active
    if self.PaintBackground then self:PaintBackground(w,h) end
    
    local tax = self:GetTextAlignX()
    local text = self:GetButtonText()
    local font = self:GetFont()
    local icon = self:GetIcon()
    local text_offset = esclib:AdaptiveSize(10)
    local text_x_offset = self.text_x_offset
    local text_y_offset = self.text_y_offset
    local iconSize = h * (0.5 * self.icon_size)
    surface.SetFont(font)
    local textWidth, textHeight = surface.GetTextSize(text)

	local icon_color = hovered and self.icon_col_hover or self.icon_col

    if text == "" then
        if icon then
            local iconOffsetX = (w - iconSize) * 0.5
            local iconOffsetY = (h - iconSize) * 0.5 + 1
            surface.SetDrawColor(icon_color.r, icon_color.g, icon_color.b, icon_color.a)
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(iconOffsetX, iconOffsetY, iconSize, iconSize)
        end
    else
        if icon then
            local totalWidth = textWidth + iconSize + 5
            local iconOffsetX, textOffsetX
            
            if tax == TEXT_ALIGN_LEFT then
                iconOffsetX = text_offset
                textOffsetX = iconOffsetX + iconSize + self.icon_offset + text_x_offset
            elseif tax == TEXT_ALIGN_RIGHT then
                textOffsetX = w - text_offset - textWidth - text_x_offset
                iconOffsetX = textOffsetX - iconSize - self.icon_offset
            else
                local startX = (w - totalWidth) * 0.5
                iconOffsetX = startX
                textOffsetX = startX + iconSize + self.icon_offset + text_x_offset
            end
            
            local iconOffsetY = (h - iconSize) * 0.5 + 1

            -----------------
            --# DRAW ICON #--
            -----------------
            if self.draw_icon_shadow then
                surface.SetDrawColor(color_black.r, color_black.g, color_black.b, color_black.a)
                surface.SetMaterial(icon)
                surface.DrawTexturedRect(iconOffsetX+1, iconOffsetY+1, iconSize, iconSize)
            end
            surface.SetDrawColor(icon_color.r, icon_color.g, icon_color.b, icon_color.a)
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(iconOffsetX, iconOffsetY, iconSize, iconSize)

            -----------------
            --# DRAW TEXT #--
            -----------------
            if self.draw_text_shadow then
                draw.SimpleText(text, font, textOffsetX+1, h * 0.5+1+text_y_offset, color_black, TEXT_ALIGN_LEFT, self:GetTextAlignY())
            end
            draw.SimpleText(text, font, textOffsetX, h * 0.5+text_y_offset, hovered and self.text_col_hover or self.text_col, TEXT_ALIGN_LEFT, self:GetTextAlignY())
        else
            local textOffsetX
            if tax == TEXT_ALIGN_LEFT then
                textOffsetX = text_offset + text_x_offset
            elseif tax == TEXT_ALIGN_RIGHT then
                textOffsetX = w - text_offset - textWidth - text_x_offset
            else
                textOffsetX = w * 0.5 + text_x_offset
            end
            
            if self.draw_text_shadow then
                draw.SimpleText(text, font, textOffsetX+1, h * 0.5+1+text_y_offset, color_black, tax, self:GetTextAlignY())
            end
            draw.SimpleText(text, font, textOffsetX, h * 0.5+text_y_offset, hovered and self.text_col_hover or self.text_col, tax, self:GetTextAlignY())
        end
    end

    if not active then
        self:SetCursor("no")
    end
end

function PANEL:SetIcon(material)
    self.m_matIcon = material
end

function PANEL:GetIcon()
    return self.m_matIcon
end

function PANEL:StretchWidth(additional_width)
    additional_width = additional_width or 0
    local w,h = self:GetSize()
    local icon_size = h * (0.5 * self.icon_size)
    local tw, th = esclib.util:TextSize(self:GetButtonText(), self:GetFont())
    self:SetWide(tw+icon_size+self.icon_offset*2+esclib:AdaptiveSize(10)+additional_width)
end

derma.DefineControl("esclib.button", "A button for esclib", PANEL, "DLabel")








----------------------
--# glow_button #--
----------------------
local PANEL = {}
accessor_fn(PANEL, "glow_size_x", "GlowSizeX", 0.5, "number")
accessor_fn(PANEL, "glow_size_y", "GlowSizeY", 0.7, "number")
accessor_fn(PANEL, "glow_clr", "GlowColor", Color(255,0,0,255), "table")
local allowed_modes = {
    ["radial"] = true,
    ["mouse"] = true,
    ["always"] = true
}
accessor_fn(PANEL, "glow_mode", "GlowMode", "radial", function(val) return allowed_modes[val] end)

function PANEL:Init()
    self.radial_grad = esclib:GetMaterial("radial_gradient.png")
    self:NoClipping(true)
end

function PANEL:PaintBackground(w,h)
    local enabled = self:IsEnabled()
    local hovered = self:IsHovered() and enabled
    local glow_mode = self:GetGlowMode()

    local bg_col = hovered and self.bg_col_hover or self.bg_col
    local bg_col2 = hovered and self.bg_col2_hover or self.bg_col2
    if not enabled then
        bg_col = self:GetBackgroundDisabledColor()
    end

    draw.RoundedBox(self:GetBorderRadius(),0,0,w,h,bg_col2)

    if hovered or glow_mode == "always" then
        surface.SetDrawColor(self:GetGlowColor())
        surface.SetMaterial(self.radial_grad)
        local offset_x = w*self.glow_size_x
        local offset_y = h*self.glow_size_y
    
        if glow_mode == "radial" then
            surface.DrawTexturedRect(-offset_x, -offset_y, w + offset_x*2, h + offset_y*2)
        elseif glow_mode == "mouse" then
            local mx,my = input.GetCursorPos()
            local px,py = self:ScreenToLocal(mx,my)
            surface.DrawTexturedRect(px-w*0.5-offset_x,py-h*0.5-offset_y,w+offset_x*2,h+offset_y*2)
        elseif glow_mode == "always" then
            surface.DrawTexturedRect(-offset_x, -offset_y, w + offset_x*2, h + offset_y*2)
        end
    end

    draw.RoundedBox(max(self:GetBorderRadius()-2, 0),2,2,w-4,h-4,bg_col)
end

function PANEL:OnCursorEntered()
    self:SetZPos(2)
end
function PANEL:OnCursorExited()
    self:SetZPos(0)
end

vgui.Register("esclib.glow_button", PANEL, "esclib.button")
--test
-- if IsValid(tests) then tests:Remove() end
-- tests = vgui.Create("esclib.glow_button")
-- tests:SetSize(75,25)
-- tests:SetPos(ScrW()/2, ScrH()/2)
-- tests:SetButtonText("Test")
-- tests:SetBackgroundColor(Color(13,13,13))
-- tests:SetBackgroundHoverColor(Color(20,20,20))
-- tests:SetBackgroundColor2(Color(20,20,20))
-- tests:SetBackgroundHoverColor2(Color(0,255,100))
-- tests:SetGlowMode("always")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_circle_avatar.lua",[=[
local cos, sin, rad, floor = math.cos, math.sin, math.rad, math.floor

local PANEL = {}

AccessorFunc(PANEL, "poly_count", "PolyCount")
 
function PANEL:Init()
    self.Avatar = vgui.Create("AvatarImage", self)
    self.Avatar:SetPaintedManually(true)

    self:SetPolyCount(16)
end

function PANEL:MakePoly(x,y,w,h)
    return self:MakeCirclePoly(x+w*0.5, y+h*0.5, w*0.5)
end

function PANEL:MakeCirclePoly( x, y, r )
    local circle = {}

    local count = self.poly_count
    for i = 1, count do
        circle[i] = {}
        circle[i].x = x + cos(rad(i * 360) / count) * r
        circle[i].y = y + sin(rad(i * 360) / count) * r
    end

    return circle
end

function PANEL:SetPolyCount(count)
    self.poly_count = count
    self:PerformLayout()
end
 
function PANEL:PerformLayout()
    self:OnSizeChanged(self:GetWide(), self:GetTall())
end
 
function PANEL:SetSteamID(...)
    self.Avatar:SetSteamID(...)
end
 
function PANEL:SetPlayer(...)
    self.Avatar:SetPlayer(...)
end
 
function PANEL:OnSizeChanged(w, h)
    self.Avatar:SetSize(self:GetWide(), self:GetTall())
    self.poly = self:MakePoly(0, 0, self:GetWide(), self:GetTall())
end
 
function PANEL:DrawMask(w, h)
    draw.NoTexture();
    surface.SetDrawColor( color_white )
    surface.DrawPoly( self.poly )
end

function PANEL:DrawBackground(w,h)
    --for override
end

function PANEL:Paint(w, h)
    self:DrawBackground(w,h)

    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask( 1 )
    render.SetStencilTestMask( 1 )
 
    render.SetStencilFailOperation( STENCILOPERATION_REPLACE )
    render.SetStencilPassOperation( STENCILOPERATION_ZERO )
    render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
    render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_NEVER )
    render.SetStencilReferenceValue( 1 )
    self:DrawMask(w, h)

    render.SetStencilFailOperation( STENCILOPERATION_ZERO )
    render.SetStencilPassOperation( STENCILOPERATION_REPLACE )
    render.SetStencilZFailOperation( STENCILOPERATION_ZERO )
    render.SetStencilCompareFunction( STENCILCOMPARISONFUNCTION_EQUAL )
    render.SetStencilReferenceValue( 1 )
 
    self.Avatar:SetPaintedManually(false)
    self.Avatar:PaintManual()
    self.Avatar:SetPaintedManually(true)
    render.SetStencilEnable(false)
 
    render.ClearStencil()
end

vgui.Register("esclib.circle_avatar", PANEL)]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_collapsible.lua",[=[
local ceil = math.ceil
local PANEL = {}

AccessorFunc(PANEL, "animate", "Animate", FORCE_BOOL)

local empty_fn = function() end

function PANEL:Init()
    self.clr = esclib.addon:GetColors()
    self.opened = false
    self.animate = true

    self:SetText("")

    -- Top bar setup
    self.topbar = self:Add("DButton")
    self.topbar:SetPos(0, 0)
    self.topbar:SetSize(self:GetWide(), 30) -- Default height
    self.topbar:SetText("")
    self.topbar.DoClick = function(pnl)
        if self.opened then 
            self:Close()
        else
            self:Open()
        end
    end
    self.topbar.Paint = function(pnl, w, h)
        -- local hovered = pnl:IsHovered() or self.opened
        draw.RoundedBoxEx(8, 0, 0, w, h, self.clr.frame.bg, true, true, not self.opened, not self.opened)
    end

    -- Bottom panel setup
    self.botbar = self:Add("esclib.iconlayout")
    self.botbar:SetPos(0, self.topbar:GetTall())
    self.botbar:SetSize(self:GetWide(), 0)
    self.botbar:Hide()
    self.botbar:SetStretchHeight(true)
    self.botbar.Paint = function(pnl, w, h)
        draw.RoundedBoxEx(8, 0, 0, w, h, self.clr.frame.accent, false, false, true, true)
        draw.RoundedBoxEx(8, 2, 0, w-4, h-2, self.clr.frame.bg, false, false, true, true)
    end

    -- Set initial size
    self:SetSize(self:GetWide(), self.topbar:GetTall())
end

function PANEL:PerformSize()
    local w = self:GetWide()
    local h = self:GetTall()

    self.topbar:SetSize(w, self.topbar:GetTall())
    self.botbar:SetWide(w)

    local wanted_tall = self.topbar:GetTall()
    if self.opened then
        wanted_tall = wanted_tall + self.botbar:GetTall()
    end

    self.botbar:SetPos(0, self.topbar:GetTall())

    self:SetTall(wanted_tall)
end

function PANEL:PerformLayout()
    self:PerformSize()
end

-- Override functions
function PANEL:OnOpen() end
function PANEL:OnClose() end
function PANEL:OnRemove() end
function PANEL:AnimTick(frac) end

function PANEL:GetHeader()
    return self.topbar
end

function PANEL:GetContent()
    return self.botbar
end

function PANEL:IsOpened()
    return self.opened
end

function PANEL:Open()
    local border = self.botbar:GetBorder()
    self.botbar:Show()

    self.opened = true

    self:PerformSize()
    self:OnOpen()
end

function PANEL:Close()
    self.opened = false
    self.botbar:Hide()

    self:PerformSize()
    self:OnClose()
end

function PANEL:Paint(w, h)
    --for override
end

vgui.Register("esclib.collapsible", PANEL, "DPanel")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_colorpicker.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "m_ConVarR", "ConVarR" )
AccessorFunc( PANEL, "m_ConVarG", "ConVarG" )
AccessorFunc( PANEL, "m_ConVarB", "ConVarB" )
AccessorFunc( PANEL, "m_ConVarA", "ConVarA" )

AccessorFunc( PANEL, "m_bPalette", "Palette", FORCE_BOOL )
AccessorFunc( PANEL, "m_bAlpha", "AlphaBar", FORCE_BOOL )
AccessorFunc( PANEL, "m_bWangsPanel", "Wangs", FORCE_BOOL )

AccessorFunc( PANEL, "m_Color", "Color" )

local BarWide = 20

local function CreateWangFunction( self, colindex )
	local function OnValueChanged( ptxt, strvar )
		if ( ptxt.notuserchange ) then return end

		local targetValue = tonumber( strvar ) or 0
		self:GetColor()[ colindex ] = targetValue
		if ( colindex == "a" ) then
			self.Alpha:SetBarColor( ColorAlpha( self:GetColor(), 255 ) )
			self.Alpha:SetValue( targetValue / 255 )
		else
			self.HSV:SetColor( self:GetColor() )

			local h, s, v = ColorToHSV( self.HSV:GetBaseRGB() )
			self.RGB.LastY = ( 1 - h / 360 ) * self.RGB:GetTall()
		end

		self:UpdateColor( self:GetColor() )
	end

	return OnValueChanged
end

function PANEL:Init()

	self.skin = esclib.addon:GetCurrentSkin()
	self.clr = self.skin.colors
	local clr = self.clr

	local clwhite=Color(255,255,255)

	self.Palette = vgui.Create( "DColorPalette", self )
	self.Palette:Dock( BOTTOM )
	self.Palette:SetTall( 100 )
	self.Palette:SetButtonSize( 16 )
	self.Palette:DockMargin( 0, 8, 0, 0 )
	self.Palette:Reset()
	self.Palette.DoClick = function( ctrl, color, btn )
		self:SetColor( Color( color.r, color.g, color.b, self:GetAlphaBar() && color.a or 255 ) )
	end
	self.Palette.OnRightClickButton = function( ctrl, btn )
		local m = DermaMenu()
		m:AddOption( "Save Color", function() ctrl:SaveColor( btn, self:GetColor() ) end )
		m:AddOption( "Reset Palette", function() ctrl:ResetSavedColors() end )
		m:Open()
	end
	self:SetPalette( false )

	-- The label
	self.label = vgui.Create( "DLabel", self )
	self.label:SetText( "" )
	self.label:Dock( TOP )
	self.label:SetDark( true )
	self.label:SetVisible( false )

	--The number stuff
	self.WangsPanel = vgui.Create( "Panel", self )
	self.WangsPanel:SetWide( 60 )
	self.WangsPanel:Dock( RIGHT )
	self.WangsPanel:DockMargin( 4, 0, 0, 0 )
	self:SetWangs( true )

	self.txtR = self.WangsPanel:Add( "DNumberWang" )
	self.txtR:SetDecimals( 0 )
	self.txtR:SetMinMax( 0, 255 )
	self.txtR:SetTall( 25 )
	self.txtR:Dock( TOP )
	self.txtR:DockMargin( 0, 0, 0, 0 )
	self.txtR:SetFont(esclib:AdaptiveFont("esclib", 16, 500))
	function self.txtR:Paint(w,h)
		draw.RoundedBoxEx(4,0,0,w,h,clr.button.hover,true,true,false,false)
		draw.RoundedBox(0,0,h-1,w,1,clr.default.red)
		self:DrawTextEntryText(clr.button.text,clr.button.apply,clr.button.text_hover)
	end


	self.txtG = self.WangsPanel:Add( "DNumberWang" )
	self.txtG:SetDecimals( 0 )
	self.txtG:SetMinMax( 0, 255 )
	self.txtG:SetTall( 25 )
	self.txtG:Dock( TOP )
	self.txtG:DockMargin( 0, 4, 0, 0 )
	self.txtG:SetFont(esclib:AdaptiveFont("esclib", 16, 500))
	function self.txtG:Paint(w,h)
		draw.RoundedBoxEx(4,0,0,w,h,clr.button.hover,true,true,false,false)
		draw.RoundedBox(0,0,h-1,w,1,clr.default.green)
		self:DrawTextEntryText(clr.button.text,clr.button.apply,clr.button.text_hover)
	end

	self.txtB = self.WangsPanel:Add( "DNumberWang" )
	self.txtB:SetDecimals( 0 )
	self.txtB:SetMinMax( 0, 255 )
	self.txtB:SetTall( 25 )
	self.txtB:Dock( TOP )
	self.txtB:DockMargin( 0, 4, 0, 0 )
	self.txtB:SetFont(esclib:AdaptiveFont("esclib", 16, 500))
	function self.txtB:Paint(w,h)
		draw.RoundedBoxEx(4,0,0,w,h,clr.button.hover,true,true,false,false)
		draw.RoundedBox(0,0,h-1,w,1,clr.default.blue)
		self:DrawTextEntryText(clr.button.text,clr.button.apply,clr.button.text_hover)
	end

	self.txtA = self.WangsPanel:Add( "DNumberWang" )
	self.txtA:SetDecimals( 0 )
	self.txtA:SetMinMax( 0, 255 )
	self.txtA:SetTall( 25 )
	self.txtA:Dock( TOP )
	self.txtA:DockMargin( 0, 4, 0, 0 )
	self.txtA:SetFont(esclib:AdaptiveFont("esclib", 16, 500))
	function self.txtA:Paint(w,h)
		draw.RoundedBoxEx(4,0,0,w,h,clr.button.hover,true,true,false,false)
		draw.RoundedBox(0,0,h-1,w,1,clr.default.white)
		self:DrawTextEntryText(clr.button.text,clr.button.apply,clr.button.text_hover)
	end

	self.txtR.OnValueChanged = CreateWangFunction( self, "r" )
	self.txtG.OnValueChanged = CreateWangFunction( self, "g" )
	self.txtB.OnValueChanged = CreateWangFunction( self, "b" )
	self.txtA.OnValueChanged = CreateWangFunction( self, "a" )

	-- The colouring stuff
	self.HSV = vgui.Create( "DColorCube", self )
	self.HSV:Dock( FILL )
	self.HSV.OnUserChanged = function( ctrl, color )
		color.a = self:GetColor().a
		self:UpdateColor( color )
	end
	function self.HSV.Knob:Paint(w,h)
		draw.RoundedBox(4,w*0.5-3,h*0.5-3,6,6,clr.default.white)
		draw.RoundedBox(4,w*0.5-2,h*0.5-2,4,4,clr.default.black)
	end
	function self.HSV:PaintOver()
		surface.SetDrawColor( clr.frame.accent )
		self:DrawOutlinedRect()
	end

	self.RGB = vgui.Create( "DRGBPicker", self )
	self.RGB:Dock( RIGHT )
	self.RGB:SetWidth( BarWide )
	self.RGB:DockMargin( 4, 0, 0, 0 )
	self.RGB.OnChange = function( ctrl, color )
		self:SetBaseColor( color )
	end
	function self.RGB:Paint(w,h)
		surface.SetDrawColor( clwhite )
		surface.SetMaterial( self.Material )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetDrawColor( clr.frame.accent )
		self:DrawOutlinedRect()

		surface.SetDrawColor( clwhite )
		surface.DrawRect( 0, self.LastY - 1, w, 1 )
	end


	self.Alpha = vgui.Create( "DAlphaBar", self )
	self.Alpha:DockMargin( 4, 0, 0, 0 )
	self.Alpha:Dock( RIGHT )
	self.Alpha:SetWidth( BarWide )
	self.Alpha.OnChange = function( ctrl, fAlpha )
		self:GetColor().a = math.floor( fAlpha * 255 )
		self:UpdateColor( self:GetColor() )
	end

	local matGradient = Material( "vgui/gradient-u" )
	local matGrid = Material( "gui/alpha_grid.png", "nocull" )

	function self.Alpha:Paint(w,h)
		surface.SetDrawColor( clwhite )
		surface.SetMaterial( matGrid )
		local size = 128
		for i = 0, math.ceil( h / size ) do
			surface.DrawTexturedRect( w / 2 - size / 2, i * size, size, size )
		end

		surface.SetDrawColor( self.m_BarColor )
		surface.SetMaterial( matGradient )
		surface.DrawTexturedRect( 0, 0, w, h )
		surface.DrawTexturedRect( 0, 0, w, h )

		surface.SetDrawColor( clr.frame.accent )
		self:DrawOutlinedRect()

		surface.SetDrawColor( clwhite )
		surface.DrawRect( 0, ( 1 - self.m_Value ) * h - 1, w, 1 )
	end
	self:SetAlphaBar( true )


	-- Layout
	self:SetColor( Color( 255, 0, 0 ) )
	self:SetSize( 285, 175 )
	self:InvalidateLayout()

end

function PANEL:SetLabel( text )

	if ( not text or text == "" ) then
		self.label:SetVisible( false )

		return
	end

	self.label:SetText( text )
	self.label:SetVisible( true )

	self:InvalidateLayout()
end

function PANEL:SetPalette( bEnabled )
	self.m_bPalette = bEnabled

	self.Palette:SetVisible( bEnabled )

	self:InvalidateLayout()
end

function PANEL:SetAlphaBar( bEnabled )
	self.m_bAlpha = bEnabled

	self.Alpha:SetVisible( bEnabled )
	self.txtA:SetVisible( bEnabled )

	self:InvalidateLayout()
end

function PANEL:SetWangs( bEnabled )
	self.m_bWangsPanel = bEnabled

	self.WangsPanel:SetVisible( bEnabled )

	self:InvalidateLayout()
end

function PANEL:SetConVarR( cvar )
	self.m_ConVarR = cvar
end

function PANEL:SetConVarG( cvar )
	self.m_ConVarG = cvar
end

function PANEL:SetConVarB( cvar )
	self.m_ConVarB = cvar
end

function PANEL:SetConVarA( cvar )
	self.m_ConVarA = cvar
	self:SetAlphaBar( cvar ~= nil )
end

function PANEL:PerformLayout( w, h )

	local h, s, v = ColorToHSV( self.HSV:GetBaseRGB() )
	self.RGB.LastY = ( 1 - h / 360 ) * self.RGB:GetTall()

end

function PANEL:Paint()
	-- Invisible background!
end

function PANEL:TranslateValues( x, y )
end

function PANEL:SetColor( color )

	local h, s, v = ColorToHSV( color )
	self.RGB.LastY = ( 1 - h / 360 ) * self.RGB:GetTall()

	self.HSV:SetColor( color )

	self:UpdateColor( color )

end

function PANEL:SetVector( vec )

	self:SetColor( Color( vec.x * 255, vec.y * 255, vec.z * 255 ) )

end

function PANEL:SetBaseColor( color )
	self.HSV:SetBaseRGB( color )
	self.HSV:TranslateValues()
end

function PANEL:UpdateConVar( strName, strKey, color )
	if ( not strName ) then return end
	local col = color[ strKey ]

	RunConsoleCommand( strName, tostring( col ) )

	self[ "ConVarOld" .. strName ] = col
end

function PANEL:UpdateConVars( color )

	self.NextConVarCheck = SysTime() + 0.2

	self:UpdateConVar( self.m_ConVarR, 'r', color )
	self:UpdateConVar( self.m_ConVarG, 'g', color )
	self:UpdateConVar( self.m_ConVarB, 'b', color )
	self:UpdateConVar( self.m_ConVarA, 'a', color )

end

function PANEL:UpdateColor( color )

	self.Alpha:SetBarColor( ColorAlpha( color, 255 ) )
	self.Alpha:SetValue( color.a / 255 )

	if ( color.r ~= self.txtR:GetValue() ) then
		self.txtR.notuserchange = true
		self.txtR:SetValue( math.Clamp(color.r,0,255) )
		self.txtR.notuserchange = nil
	end

	if ( color.g ~= self.txtG:GetValue() ) then
		self.txtG.notuserchange = true
		self.txtG:SetValue( math.Clamp(color.g,0,255) )
		self.txtG.notuserchange = nil
	end

	if ( color.b ~= self.txtB:GetValue() ) then
		self.txtB.notuserchange = true
		self.txtB:SetValue( math.Clamp(color.b,0,255) )
		self.txtB.notuserchange = nil
	end

	if ( color.a ~= self.txtA:GetValue() ) then
		self.txtA.notuserchange = true
		self.txtA:SetValue( math.Clamp(color.a,0,255) )
		self.txtA.notuserchange = nil
	end

	self:UpdateConVars( color )
	self:ValueChanged( color )

	self.m_Color = color

end

function PANEL:ValueChanged( color )
	-- Override
end

function PANEL:GetColor()

	self.m_Color.a = 255
	if ( self.Alpha:IsVisible() ) then
		self.m_Color.a = math.floor( self.Alpha:GetValue() * 255 )
	end

	return self.m_Color

end

function PANEL:GetVector()

	local col = self:GetColor()
	return Vector( col.r / 255, col.g / 255, col.b / 255 )

end

function PANEL:Think()

	self:ConVarThink()

end

function PANEL:ConVarThink()

	-- Don't update the convars while we're changing them!
	if ( input.IsMouseDown( MOUSE_LEFT ) ) then return end
	if ( self.NextConVarCheck > SysTime() ) then return end

	local r, changed_r = self:DoConVarThink( self.m_ConVarR )
	local g, changed_g = self:DoConVarThink( self.m_ConVarG )
	local b, changed_b = self:DoConVarThink( self.m_ConVarB )
	local a, changed_a = 255, false

	if ( self.m_ConVarA ) then
		a, changed_a = self:DoConVarThink( self.m_ConVarA, "a" )
	end

	if ( changed_r or changed_g or changed_b or changed_a ) then
		self:SetColor( Color( r, g, b, a ) )
	end

end

function PANEL:DoConVarThink( convar )

	if ( not convar ) then return end

	local fValue = GetConVarNumber( convar )
	local fOldValue = self[ "ConVarOld" .. convar ]
	if ( fOldValue && fValue == fOldValue ) then return fOldValue, false end

	self[ "ConVarOld" .. convar ] = fValue

	return fValue, true

end

vgui.Register( "esclib.colorpicker", PANEL, "DPanel" )]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_combolist.lua",[=[
local PANEL = {}

function PANEL:Init()
	self.skin = esclib.addon:GetCurrentSkin()
	self.colors = self.skin.colors 

	self.list = {}
	self.seqlist = {}
	self.panels = {}
	self.navfont = esclib:AdaptiveFont("esclib", 20, 500)
	self.activetextcol = self.colors.button.text_hover
	self.textcol = self.colors.button.text
	self.textcolhover = self.colors.button.text_hover
	self.minsize = 30
	self.dock = LEFT

	local margin = esclib:AdaptiveSize(7)
	self.navbar = self:Add("DPanel")
	local navbar = self.navbar
	navbar:Dock(TOP)
	-- navbar:DockMargin(margin,0,0,margin)
	
	self.navbar.Accent = self.colors.frame.accent2
	self.navbar.PaintBG = false
	self.navbar.ColorBG = self.colors.frame.bg

	local xb2 = 0
	local wb2 = 0
	function navbar.Paint(pnl,w,h)
		if not self.activename then return end 

		local button = self.list[self.activename]
		if not IsValid(button) then return end

		if self.navbar.PaintBG then
			local clr = self.navbar.ColorBG
			surface.SetDrawColor(clr.r,clr.g,clr.b,clr.a)
			surface.DrawRect(0,0,w,h)
		end

		-- draw.RoundedBox(0,0,0,w,h,Color(255,0,0))

		-- surface.SetDrawColor(accent:Unpack())
		-- surface.DrawRect(0,h-3,w,3)

		local xb1,yb1,wb1,hb1 = button:GetBounds()
		
		xb2 = Lerp(0.1, xb2, xb1)
		wb2 = Lerp(0.1, xb2, wb1)

		-- draw.RoundedBox(6,xb2,4,wb1,h-8,pnl.Accent or esclib.white)
		-- draw.RoundedBox(4,xb2+1,5,wb1-2,h-10,self.colors.button.main)

		esclib.draw:FullRoundedBox(xb2,4,wb1,h-8,pnl.Accent or esclib.white, 6)
		esclib.draw:FullRoundedBox(xb2+1,5,wb1-2,h-10,self.colors.button.main)
	end

	self.content = self:Add("EditablePanel")
end

function PANEL:InvalidateSize()
	local navsize = draw.GetFontHeight(self.navfont)
	self.navbar:SetTall(navsize+15)
	self.navbar:InvalidateParent(true)

	self.content:SetSize(self:GetWide(),self:GetTall()-self.navbar:GetTall())
	self.content:SetPos(0,self.navbar:GetTall())
end

function PANEL:EnableBG(bool)
	self.navbar.PaintBG = bool
end

function PANEL:SetBGColor(col)
	if IsColor(col) then
		self.navbar.ColorBG = col
	end
end

function PANEL:SetAccentColor(col)
	if IsColor(col) then
		self.navbar.Accent = col
	end
end


function PANEL:SetActiveTextColor(col)
	if IsColor(col) then
		self.activetextcol = col
	end
end


function PANEL:SetTextColor(col)
	if IsColor(col) then
		self.textcol = col
	end
end

function PANEL:SetTextHoverColor(col)
	if IsColor(col) then
		self.textcolhover = col
	end
end

function PANEL:SetFont(font)
	self.navfont = font
	self:InvalidateSize()
end

function PANEL:OnChange(active_name)
	--for override
end

function PANEL:RemoveTab(name)
	for k,seq_name in ipairs(self.seqlist) do
		if name == seq_name then
			table.remove(self.seqlist, k)
		end
	end
	if IsValid(self.list[name]) then
		self.list[name]:Remove()
	end
	self.list[name] = nil
end

function PANEL:AddTab(name,func,customCheck)
	if isfunction(customCheck) then
		if not customCheck() then return end
	end
	if not name then return end
	self:InvalidateSize()
	table.insert(self.seqlist,name)

	self.list[name] = vgui.Create("DButton",self.navbar)
	local button = self.list[name]
	button:SetText("")
	button:SetFont(self.navfont)
	button:SetTextColor(self.textcol)
	function button.Paint(pnl,w,h)
		local active = self.activename == name
		local hovered = pnl:IsHovered()
		local clr = hovered and self.textcolhover or (active and self.activetextcol or self.textcol)
		draw.SimpleText(name,self.navfont, w*0.5, h*0.5-1, clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local tsize = esclib.util.GetTextSize(name,self.navfont)
	button:SetWide(math.max(self.minsize,tsize.w+25))
	button:Dock(self.dock)

	function button.DoClick(pnl)
		self:SetActive(name)
		self:OnChange(name)
	end

	self.panels[name] = func

	if #self.seqlist == 1 then
		self:SetActive(name, true)
	end

	return button
end

function PANEL:GetCurrentPanel()
	return self.active
end

function PANEL:SetActive(name, skip_anim)
	if self.activename == name then return end
	if self.panels[name] then
		if IsValid(self.content) then

			local direction = 1
			for k,v in ipairs(self.seqlist) do
				if self.activename == v then
					direction = 1
					break
				elseif name == v then
					direction = -1
					break
				end
			end
			local duration = 0.1
			if skip_anim then duration = 0 end
			self.content:MoveTo(direction*self.content:GetWide(), self.content:GetY(), duration, 0, -1, function()
				if IsValid(self.content) then self.content:Remove() end
				if isfunction(self.panels[name]) then
					self.content = self:Add("EditablePanel")--self.panels[name](self.content)
					self:InvalidateSize()

					self.panels[name](self.content)

					if IsValid(self.content) then
						self.content:SetX(-direction*self.content:GetWide())
						self.content:MoveTo(0,self.content:GetY(),duration)

						self.activename = name
					end
				end
			end)

			return
		end

		self.content = self:Add("EditablePanel")
		self:InvalidateSize()

		self.panels[name](self.content)
		self.activename = name
	end
end

function PANEL:GetActive()
	return self.activename
end

function PANEL:GetNavBar()
	return self.navbar
end

function PANEL:GetContent()
	return self.content
end

function PANEL:Paint(w,h)

end

vgui.Register( "esclib.combolist", PANEL, "DPanel" )]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_context.lua",[=[
local PANEL={}
AccessorFunc(PANEL, "color", "Color", FORCE_COLOR)
AccessorFunc(PANEL, "border_color", "BorderColor", FORCE_COLOR)
AccessorFunc(PANEL, "enable_layouting", "EnableLayouting")
AccessorFunc(PANEL, "headerfont", "HeaderFont")
AccessorFunc(PANEL, "buttonfont", "ButtonFont")
AccessorFunc(PANEL, "maxheight", "MaxHeight")


function PANEL:Init()

	self.clr = esclib.addon:GetColors()

	self:SetColor(self.clr.button.main)
	self:SetBorderColor(self.clr.button.hover)
	self:SetEnableLayouting(true)

	local parent = self:GetParent()
	local outpnl = vgui.Create("DButton",parent)
	outpnl:SetSize(parent:GetWide(),parent:GetTall())
	outpnl:SetText("")
	outpnl:SetZPos(10)
	outpnl.Paint = nil
	outpnl:SetCursor("arrow")
	self.contextbackground = outpnl
	function outpnl.Close(pnl)
		pnl:SizeTo(1,1,0.1,0,-1,function()
			if self.OnClose then self:OnClose() end
			pnl:Remove()
		end)
	end
	function outpnl.DoClick()
		outpnl:Close()
		if IsValid(self) then self:Close(true) end
	end
	function outpnl.DoRightClick()
		outpnl:Close()
		if IsValid(self) then self:Close(true) end
	end
	parent.contextbg = outpnl

	self:SetHeaderFont(esclib:AdaptiveFont("esclib", 18, 500))
	self:SetButtonFont(esclib:AdaptiveFont("esclib", 18, 500))
	self.subMenus = {}

	self.next_check = 0
	self.border = esclib:AdaptiveSize(5)
	self.buttonheight = math.max(draw.GetFontHeight(self:GetHeaderFont()),draw.GetFontHeight(self:GetButtonFont())) + 10
	self.sepheight = 2
	self.spacey = 0

	self.player = LocalPlayer()
	self:SetParent(outpnl)

	self:SetSize(100,self.buttonheight)
	self:SetMaxHeight(0) -- 0 means no limit
	
	-- Create scrollpanel as container
	self.scrollpanel = vgui.Create("esclib.scrollpanel", self)
	self.scrollpanel:SetPos(0, 0)
	self.scrollpanel:SetSize(self:GetWide(), self:GetTall())
	
	-- Create DIconLayout inside scrollpanel
	self.list = vgui.Create("DIconLayout", self.scrollpanel)
	self.list:SetBorder(self.border)
	self.list:SetSpaceY(self.spacey)
	self.list:SetSize(self:GetWide()+self.list:GetBorder()*2,self:GetSize())
end

function PANEL:SetWide(wide)
	self:SetSize(wide+self.list:GetBorder()*2,self:GetTall())
	self.scrollpanel:SetSize(self:GetWide(), self:GetTall())
	self.list:SetSize(wide+self.list:GetBorder()*2,self:GetTall())
end

function PANEL:SetBorder(border)
	self.border = border
	self.list:SetBorder(border)
end

function PANEL:GetBorder()
	return self.border
end

function PANEL:Close(anim)
	if anim then

		self:SizeTo(1,1,esclib.addon:GetVar("animtime"),0,-1,function()
			if self.OnClose then self:OnClose() end
			self:Remove()
			if IsValid(self.contextbackground) then self.contextbackground:Remove() end
		end)

	else
		if self.OnClose then self:OnClose() end
		self:Remove()
		if IsValid(self.contextbackground) then self.contextbackground:Remove() end
	end
end

function PANEL:SetPly(ply)
	self.player = ply
end

function PANEL:GetPly(ply)
	return self.player
end

function PANEL:SetPosClamped(posx,posy)
	local x = math.Clamp( posx, 0, ScrW() - self:GetWide() )
	local y = math.Clamp( posy, 0, ScrH() - self:GetTall() )
	self:SetPos(x,y)
end

function PANEL:E_InvalidateLayout()

	local sizex = 1
	local sizey = 0
	for _,v in ipairs(self.list:GetChildren()) do

		local textsize = {w = 200, h = 100}
		if v.text then
			textsize = esclib.util.GetTextSize(v.text,self:GetButtonFont())
		end
		if v.icon then
			textsize.w = textsize.w + v:GetTall()*0.35 + 10
		end
		sizex = math.max(sizex,textsize.w+40)
		sizey = sizey + v:GetTall() + self.spacey
	end

	local finalHeight = sizey + self.list:GetBorder() * 2
	local maxHeight = self:GetMaxHeight()
	
	-- Apply max height limit if set
	if maxHeight > 0 and finalHeight > maxHeight then
		finalHeight = maxHeight
	end

	self:SetSize(sizex + self.list:GetBorder() * 2, finalHeight)
	
	-- Update scrollpanel size to match panel
	self.scrollpanel:SetSize(self:GetWide(), self:GetTall())
	
	-- Set list size to actual content size for proper scrolling
	self.list:SetSize(self:GetWide(), sizey + self.list:GetBorder() * 2)
	
	self.contextbackground:SetZPos(10)

	if not self.enable_layouting then return end
	for _,v in ipairs(self.list:GetChildren()) do
		v:SetWide(sizex)
		if IsValid(v.lbl) then
			v.lbl:Center()
		end
	end
end

function PANEL:AddButton(text,func,icon)
	local button = vgui.Create("DButton",self.list)
	button:SetSize(self.list:GetWide(), self.buttonheight)
	button:SetText("")

	AccessorFunc(button, "text", "Text")
	AccessorFunc(button, "TextColor", "TextColor", FORCE_COLOR)
	AccessorFunc(button, "TextHoverColor", "TextHoverColor", FORCE_COLOR)
	AccessorFunc(button, "IconColor", "IconColor", FORCE_COLOR)
	AccessorFunc(button, "IconHoverColor", "IconHoverColor", FORCE_COLOR)
	AccessorFunc(button, "Color_Hover", "ColorHover", FORCE_COLOR)
	AccessorFunc(button, "icon", "Icon")
	AccessorFunc(button, "font", "Font")
	AccessorFunc(button, "func", "Func")

	button:SetTextColor(self.clr.button.text)
	button:SetTextHoverColor(self.clr.button.text_hover)
	button:SetIconColor(self.clr.button.text)
	button:SetIconHoverColor(self.clr.button.text_hover)
	button:SetColorHover(self.clr.button.hover)
	button:SetFont(self:GetButtonFont())

	button:SetText(text)
	button:SetIcon(icon)
	button:SetFunc(func)

	function button:Paint(w,h)
		local hover = self:IsHovered()

		if hover then
			draw.RoundedBox(8,0,0,w,h,self.Color_Hover)
		end

		draw.SimpleText(self.text,self.font,self.icon and h*0.3*2+15 or 10,h*0.5,hover and self.TextHoverColor or self.TextColor,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)

		if self.icon then
			esclib.draw:MaterialCentered(h*0.35+5, h*0.5, h*0.3, hover and self.TextHoverColor or self.TextColor, self.icon)
		end
	end

	function button.DoClick()
		self:Close()
		button.func(self.player)
	end

	function button:SetTextColor(col)
		if IsColor(col) then self.TextColor = col end
	end

	function button:SetTextHoverColor(col)
		if IsColor(col) then self.TextHoverColor = col end
	end

	function button:SetIconColor(col)
		if IsColor(col) then self.IconColor = col end
	end

	function button:SetIconHoverColor(col)
		if IsColor(col) then self.IconHoverColor = col end
	end

	self:E_InvalidateLayout()
	return button
end

function PANEL:IsMouseInside()
	-- if not self:IsVisible() then return false end
    local mouseX, mouseY = gui.MousePos()
    local panelX, panelY = self:GetPos()
    local panelWide, panelTall = self:GetSize()

    if mouseX >= panelX and mouseX <= panelX + panelWide and mouseY >= panelY and mouseY <= panelY + panelTall then
        return true
    end

    for _, subMenu in ipairs(self.subMenus) do
        if subMenu.IsMouseInside and subMenu:IsMouseInside() then
            return true
        end
    end

    return false
end


function PANEL:OnClick()
	--for override
end

function PANEL:OnClose()
	--for override
end

function PANEL:SetFont(font)
	self.headerfont = font
	self.buttonfont = font
end

function PANEL:AddHeader(text,col)
	local pnl = vgui.Create("DPanel",self.list)

	AccessorFunc(pnl, "TextColor", "TextColor", FORCE_COLOR)
	AccessorFunc(pnl, "font", "Font")

	pnl:SetTextColor(col or self.clr.frame.text)
	pnl:SetFont(self.headerfont)
	pnl:SetSize(self.list:GetWide(), self.buttonheight)
	pnl.text = text
	function pnl.Paint(pnl,w,h)
		-- draw.RoundedBox(8,0,0,w,h,self.clr.frame.accent)
		draw.SimpleText(text, pnl.font, w*0.5, h*0.5, pnl.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	function pnl:SetTextColor(col)
		if IsColor(col) then self.TextColor = col end
	end

	self:E_InvalidateLayout()
	return pnl
end

function PANEL:AddSeparator()
	local pnl = vgui.Create("DPanel",self.list)
	pnl.text = ""
	local sepheight = self.sepheight
	AccessorFunc(pnl, "Color", "Color", FORCE_COLOR)
	pnl:SetSize(self.list:GetWide(), sepheight+self.border)
	pnl:SetColor(self.border_color)
	pnl.Paint = function(pnl, w,h)
		surface.SetDrawColor(pnl.Color)
		surface.DrawRect(0,(h-sepheight)*0.5,w,sepheight)
	end
	self:E_InvalidateLayout()
	return pnl
end


function PANEL:AddSubMenu(text, icon)
	local parent = self
    local subMenu = vgui.Create("esclib.contextmenu", self:GetParent())
    subMenu:SetParent(self:GetParent())
	subMenu:SetZPos(self:GetZPos()+1)
	subMenu:SetColor(self:GetColor())
	subMenu:SetBorderColor(self:GetBorderColor())
	subMenu.contextbackground:Remove()
	subMenu.contextbackground = self.contextbackground
	subMenu:SetMouseInputEnabled(true)
	subMenu.button_hovered = false

	function subMenu.eHide(pnl)
		pnl.hidden = true
		pnl:SetAlpha(0)
		pnl:SetMouseInputEnabled(false)
		self.current_subpanel = nil
	end

	function subMenu.eShow(pnl)
		if IsValid(self.current_subpanel) then
			self.current_subpanel:eHide()
		end

		self.current_subpanel = pnl
		pnl.hidden = false
		pnl:SetAlpha(255)
		pnl:SetMouseInputEnabled(true)
	end

	subMenu:eHide()

	table.insert(self.subMenus, subMenu)

    local button = self:AddButton(text, function() end, icon)
	function button:PaintOver(w,h)
		draw.SimpleText(">", self.font, w-10, h*0.5, self.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	local x,y = button:LocalToScreen(0,0)
	subMenu.parent_button = button

	local next_check = 0
	function subMenu:Think()
		if button:IsHovered() then
			self:eShow()

			local x, y = self.parent_button:LocalToScreen(0, 0)
			self:SetPosClamped(x + self.parent_button:GetWide() + self.border * 2, y-self.border)
			next_check = CurTime() + 0.3
			return
		end

		-- if self.hidden then return end

		if next_check < CurTime() then
			next_check = CurTime() + 0.3

			if not self:IsMouseInside() then
				self:eHide()
				return 
			end
		end
	end

    return button, subMenu
end


function PANEL:Paint(w,h)
	draw.RoundedBox(8,0,0,w,h,self.border_color)
	draw.RoundedBox(6,2,2,w-4,h-4,self.color)
end


vgui.Register( "esclib.contextmenu", PANEL )




-- local function CreateContextExample()
--     local frame = vgui.Create("DFrame")
--     frame:SetSize(400, 300)
--     frame:Center()
--     frame:SetTitle("Context Menu Example")
--     frame:MakePopup()
    
--     local button = vgui.Create("DButton", frame)
--     button:SetSize(200, 50)
--     button:SetPos(100, 125)
--     button:SetText("Right Click Me!")
    
--     function button:DoRightClick()
--         -- Create context menu
--         local context = vgui.Create("esclib.contextmenu")
        
--         -- Set position near mouse cursor
--         local x, y = gui_MousePos()
--         context:SetPosClamped(x, y)
        
--         -- Add header
--         context:AddHeader("Player Actions", Color(255, 255, 255))
        
--         -- Add buttons with icons
--         context:AddButton("Teleport to Player", function(ply)
--             print("Teleporting to player: " .. ply:Nick())
--         end, Material("icon16/user.png"))
        
--         context:AddButton("Give Money", function(ply)
--             print("Giving money to: " .. ply:Nick())
--         end, Material("icon16/money.png"))
        
--         -- Add separator
--         context:AddSeparator()
        
--         -- Add submenu
--         local subButton, subMenu = context:AddSubMenu("Admin Actions", Material("icon16/shield.png"))
        
--         -- Add items to submenu
--         subMenu:AddButton("Kick Player", function(ply)
--             print("Kicking player: " .. ply:Nick())
--         end, Material("icon16/door_out.png"))
        
--         subMenu:AddButton("Ban Player", function(ply)
--             print("Banning player: " .. ply:Nick())
--         end, Material("icon16/stop.png"))
        
--         subMenu:AddButton("Slap Player", function(ply)
--             print("Slapping player: " .. ply:Nick())
--         end, Material("icon16/lightning.png"))
        
--         -- Add another separator
--         context:AddSeparator()
        
--         -- Add more buttons
--         context:AddButton("Copy Steam ID", function(ply)
--             SetClipboardText(ply:SteamID())
--             print("Copied Steam ID: " .. ply:SteamID())
--         end, Material("icon16/page_copy.png"))
        
--         context:AddButton("View Profile", function(ply)
--             ply:ShowProfile()
--         end, Material("icon16/world.png"))
        
--         -- Set custom colors for specific button
--         local customButton = context:AddButton("Dangerous Action", function(ply)
--             print("Dangerous action performed on: " .. ply:Nick())
--         end, Material("icon16/exclamation.png"))
        
--         customButton:SetTextColor(Color(255, 100, 100))
--         customButton:SetTextHoverColor(Color(255, 150, 150))
--         customButton:SetColorHover(Color(100, 0, 0))
        
--         -- Set max height to enable scrolling
--         context:SetMaxHeight(300)
        
--         -- Custom close callback
--         function context:OnClose()
--             print("Context menu closed")
--         end
--     end
-- end]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_dragbase.lua",[=[
local PANEL={}

AccessorFunc( PANEL, "m_bDraggable",		"Draggable",		FORCE_BOOL )
AccessorFunc( PANEL, "m_bScreenLock",		"ScreenLock",		FORCE_BOOL )
AccessorFunc( PANEL, "m_bSizable",			"Sizable",			FORCE_BOOL )

AccessorFunc( PANEL, "m_iMinWidth",			"MinWidth",			FORCE_NUMBER )
AccessorFunc( PANEL, "m_iMinHeight",		"MinHeight",		FORCE_NUMBER )

function PANEL:Init()
	self:SetSize(400,400)
	self.dragarea = { x=0, y=0, w=self:GetWide(), h=self:GetTall()}

	self:SetDraggable( true )
	self:SetSizable( false )
	self:SetMinWidth( 100 )
	self:SetMinHeight( 50 )
	self:SetScreenLock( false )
end

function PANEL:IsMouseInDragArea()
    local x, y = self:LocalToScreen(0, 0)
    local mx, my = gui.MousePos()

    return mx >= x + self.dragarea.x 
    and my >= y + self.dragarea.y 
    and mx < x + self.dragarea.x + self.dragarea.w 
    and my < y + self.dragarea.y + self.dragarea.h
end

function PANEL:IsMouseInSizeArea()
	local screenX, screenY = self:LocalToScreen( 0, 0 )
	return gui.MouseX() > ( screenX + self:GetWide() - 20 ) && gui.MouseY() > ( screenY + self:GetTall() - 20 )
end

--MOUSE DRAGGING
function PANEL:OnMousePressed()
	self:OnPress()
	local screenX, screenY = self:LocalToScreen( 0, 0 )
	if ( self.m_bSizable && self:IsMouseInSizeArea() ) then
		self.Sizing = { gui.MouseX() - self:GetWide(), gui.MouseY() - self:GetTall() }
		self:MouseCapture( true )
		return
	end

	--if ( self:GetDraggable() && gui.MouseY() < ( screenY + 24 ) ) then
	if ( self:GetDraggable() && self:IsMouseInDragArea()) then
		self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
		self:MouseCapture( true )
		self:OnStartDragging(self:GetX(),self:GetY())
		return
	end
end

function PANEL:OnMouseReleased()
	self:OnUnpress()
	if self.Dragging then
		self.Dragging = nil
		self:OnEndDragging(self:GetX(),self:GetY())
	end
	if self.Sizing then
		self.Sizing = nil
		self:InvalidateChildren(true)
		self:OnEndSizing(self:GetWide(),self:GetTall())
	end
	self:MouseCapture( false )
end

function PANEL:SetDragArea(x,y,w,h)
	self.dragarea.x = x
	self.dragarea.y = y
	self.dragarea.w = w
	self.dragarea.h = h
end

function PANEL:OnDragging(newx,newy)
	--for override
end

function PANEL:OnSizing(neww,newh)
	--for override
end

function PANEL:OnStartDragging(x,y)
	--for override
end

function PANEL:OnEndDragging(newx,newy)
	--for override
end

function PANEL:UpdateDragArea()
	self.dragarea = { x=0, y=0, w=self:GetWide(), h=self:GetTall()}
end

function PANEL:OnEndSizing(neww, newh)
	--for override
	self:UpdateDragArea()
end

function PANEL:OnPress()
	--for override
end

function PANEL:OnUnpress()
	--for override
end

function PANEL:Think()

	local mousex = math.Clamp( gui.MouseX(), 1, esclib.scrw - 1 )
	local mousey = math.Clamp( gui.MouseY(), 1, esclib.scrh - 1 )

	if ( self.Dragging ) then

		local x = mousex - self.Dragging[1]
		local y = mousey - self.Dragging[2]

		-- Lock to screen bounds if screenlock is enabled
		if ( self:GetScreenLock() ) then

			x = math.Clamp( x, 0, esclib.scrw - self:GetWide() )
			y = math.Clamp( y, 0, esclib.scrh - self:GetTall() )

		end

		self:OnDragging(newx,newy)
		self:SetPos( x, y )

	end

	if ( self.Sizing ) then

		local x = mousex - self.Sizing[1]
		local y = mousey - self.Sizing[2]
		local px, py = self:GetPos()

		if ( x < self.m_iMinWidth ) then x = self.m_iMinWidth elseif ( x > esclib.scrw - px && self:GetScreenLock() ) then x = esclib.scrw - px end
		if ( y < self.m_iMinHeight ) then y = self.m_iMinHeight elseif ( y > esclib.scrh - py && self:GetScreenLock() ) then y = esclib.scrh - py end

		self:OnSizing(x,y)
		self:SetSize( x, y )
		return

	end

	local screenX, screenY = self:LocalToScreen( 0, 0 )
	if ( self.Hovered && self.m_bSizable && mousex > ( screenX + self:GetWide() - 20 ) && mousey > ( screenY + self:GetTall() - 20 ) ) then
		self:SetCursor( "sizenwse" )
		return
	end

	--if ( self.Hovered && self:GetDraggable() && mousey < ( screenY + 24 ) ) then
	if ( self.Hovered && self:GetDraggable() && self:IsMouseInDragArea() ) then
		self:SetCursor( "sizeall" )
		return
	end

	self:SetCursor( "arrow" )

	if ( self.y < 0 ) then
		self:SetPos( self.x, 0 )
	end

end

function PANEL:Paint(w,h)
	--for rewrite
end

vgui.Register( "esclib.dragbase", PANEL, "EditablePanel" );]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_dropdown.lua",[=[
local accessor_fn = esclib.accessor
local PANEL = {}

accessor_fn(PANEL, "value", "Value", "SetValue", "string")
accessor_fn(PANEL, "values", "Values", {}, "table")
accessor_fn(PANEL, "opened", "Opened", false, "boolean")

function PANEL:Init()
    self.colors = esclib.addon:GetColors()

    accessor_fn(self, "font", "Font", esclib:AdaptiveFont("esclib", 20, 500), "string")
    accessor_fn(self, "IconFont", "IconFont", esclib:AdaptiveFont("esclib", 12, 500), "string")
    accessor_fn(self, "TextColor", "TextColor", self.colors.button.text)
    accessor_fn(self, "TextColorHover", "TextColorHover", self.colors.button.text_hover)
    accessor_fn(self, "BackgroundColor", "BackgroundColor", self.colors.button.main)
    accessor_fn(self, "BackgroundColorHover", "BackgroundColorHover", self.colors.button.hover)
    accessor_fn(self, "context_parent", "ContextParent", self:GetParent())


    self.offset_x = esclib:AdaptiveSize(10)
    self:SetWide(100)
    self:SetTall(draw.GetFontHeight(self.font)+10)
    self:SetText("")
end

function PANEL:DoClick()
    local bg = IsValid(self.context_parent) and self.context_parent or self:GetParent()
    self:SetOpened(true)
    --Context
    local context = vgui.Create("esclib.contextmenu", bg)
    context:SetColor(self.BackgroundColor)
    context:SetBorderColor(self.BackgroundColorHover)
    local x,y = self:LocalToScreen(0,self:GetTall())
    context:SetPosClamped(x, y)
    context:SetBorder(0)
    context:SetEnableLayouting(false)

    function context.OnClose(pnl)
        if not IsValid(self) then return end
        self:SetOpened(false)
    end

    function context.Paint(pnl,w,h)
        if not IsValid(self) then pnl:Remove() return end
        draw.RoundedBoxEx(8,0,0,w,h,self.BackgroundColorHover, false, false, true, true)
        draw.RoundedBoxEx(6,2,2,w-4,h-4,self.BackgroundColor, false, false, true, true)
    end

    self.context = context

    for _,v in ipairs(self.values) do
        local btn = context:AddButton(v, function()
            self:SetValue(v)
        end)
        btn:SetFont(self.font)
        btn:SetTextColor(self.TextColor)
        btn:SetColor(self.BackgroundColor)
        btn:SetColorHover(self.BackgroundColorHover)
        btn:SetWide(self:GetWide())
    end


    context:SetWide(self:GetWide() - context.list:GetBorder()*2)
    self:OnClick(context)
    return context
end

function PANEL:OnClick(context)
    --For override
end

function PANEL:OnValueChanged(value)
    --For override
end

function PANEL:SetValue(value)
    self.value = value
    self:OnValueChanged(value)
end

function PANEL:IsOpened()
    return self.opened
end

function PANEL:Paint(w,h)
    local hovered = self:IsHovered()
    draw.RoundedBoxEx(8, 0, 0, w, h, self.BackgroundColorHover, true, true, not self.opened, not self.opened)
    draw.RoundedBoxEx(6,2,2,w-4,h-(self.opened and 0 or 4), hovered and self.BackgroundColorHover or self.BackgroundColor, true, true, not self.opened, not self.opened)

    draw.SimpleText(self.value, self.font, self.offset_x, h*0.5, hovered and self.TextColorHover or self.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(self:IsOpened() and "▲" or "▼", self.IconFont, w-self.offset_x, h*0.5-1, hovered and self.TextColorHover or self.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:SizeToContents()
    self:SetTall(draw.GetFontHeight(self.font)+10)

    local max_width = 0
    for _,v in ipairs(self.values) do
        local w,h = esclib.util:TextSize(v, self.font)
        if w > max_width then max_width = w end
    end
    self:SetWide(max_width+self.offset_x*4)
end

vgui.Register("esclib.dropdown", PANEL, "DButton")]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_dvscrollbar.lua",[=[
local PANEL = {}

AccessorFunc( PANEL, "m_HideButtons", "HideButtons" )
AccessorFunc( PANEL, "color", "Color", FORCE_COLOR )

function PANEL:Init()

	self.skin = esclib.addon:GetCurrentSkin()

	self.Offset = 0
	self.Scroll = 0
	self.CanvasSize = 1
	self.BarSize = 1

	self.scroll_speed = 0.5
	self.scrollspeed = 20
	self.scrollsoftness = 0.15 --the smaller the softer

	self.btnUp = vgui.Create( "DButton", self )
	self.btnUp:SetText( "" )
	self.btnUp.DoClick = function( self ) self:GetParent():AddScroll( -1 ) end
	self.btnUp.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "ButtonUp", panel, w, h ) end

	self.btnDown = vgui.Create( "DButton", self )
	self.btnDown:SetText( "" )
	self.btnDown.DoClick = function( self ) self:GetParent():AddScroll( 1 ) end
	self.btnDown.Paint = function( panel, w, h ) derma.SkinHook( "Paint", "ButtonDown", panel, w, h ) end

	self.btnGrip = vgui.Create( "DScrollBarGrip", self )
	self:SetColor(self.skin.colors.button.hover)
    self.btnGrip.Paint = function( pnl, w, h ) 
    	draw.RoundedBox(0,0,0,w,h, self.color)
    end

	self:SetSize( 5, 15 )
	self:SetHideButtons( true )
end

function PANEL:SetSpeed(num)
	self.scrollspeed = num
end

function PANEL:GetSpeed()
	return self.scrollspeed
end

function PANEL:SetSoftness(num)
	self.scrollsoftness = num
end

function PANEL:GetSoftness()
	return self.scrollsoftness
end


function PANEL:SetEnabled( b )
	if not ( b ) then
		self.Offset = 0
		self:SetScroll( 0 )
		self.HasChanged = true
	end

	self:SetMouseInputEnabled( b )
	self:SetVisible( b )

	if ( self.Enabled ~= b ) then
		self:GetParent():InvalidateLayout()
		if ( self:GetParent().OnScrollbarAppear ) then
			self:GetParent():OnScrollbarAppear()
		end
	end

	self.Enabled = b
end

function PANEL:Value()
	return self.Pos
end

function PANEL:BarScale()
	if ( self.BarSize == 0 ) then return 1 end
	return self.BarSize / ( self.CanvasSize + self.BarSize )
end

function PANEL:SetUp( _barsize_, _canvassize_ )
	self.BarSize = _barsize_
	self.CanvasSize = math.max( _canvassize_ - _barsize_, 1 )
	self:SetEnabled( _canvassize_ > _barsize_ )
	self:InvalidateLayout()
end

function PANEL:SetScroll( scrll )
	-- if ( not self.Enabled ) then self.Scroll = 0 return end
	self.Scroll = math.Clamp( scrll, 0, self.CanvasSize )
	self:InvalidateLayout()

	local func = self:GetParent().OnVScroll
	if ( func ) then
		func( self:GetParent(), self:GetOffset() )
	else
		self:GetParent():InvalidateLayout()
	end
end

function PANEL:OnMouseWheeled( dlta )
	if ( not self:IsVisible() ) then return false end

	self.scroll_speed = self.scroll_speed + (6 * RealFrameTime()) --gain

	return self:AddScroll( dlta * -self.scroll_speed )
end

function PANEL:AddScroll( dlta )
	local OldScroll = self:GetScroll()
	dlta = dlta * (self.scrollspeed)
	self.Scroll2Add = dlta

	return OldScroll ~= self:GetScroll()
end

function PANEL:Think()

	if self.Scroll2Add then
		local oldscroll = self:GetScroll()
		local newscroll = self:GetScroll() + self.Scroll2Add

		-- print(newscroll)
		self:SetScroll( newscroll )
		self.Scroll2Add = self.Scroll2Add - self.Scroll2Add*self.scrollsoftness

		if math.floor(self:GetScroll()) == math.floor(oldscroll) then self.Scroll2Add = nil end
	end

	-- if (self.Scroll > self.CanvasSize) then
	-- 	self:SetScroll( self:GetScroll() - (self.Scroll-self.CanvasSize)*0.08)
	-- end

	if (self.Scroll < 0) then
		self:SetScroll( self:GetScroll() + 5 )
	end

	self.scroll_speed = Lerp(RealFrameTime(), self.scroll_speed, 0.2)
end

function PANEL:AnimateTo( scrll, length, delay, ease )

	local anim = self:NewAnimation( length, delay, ease )
	anim.StartPos = self.Scroll
	anim.TargetPos = scrll
	anim.Think = function( anim, pnl, fraction )
		pnl:SetScroll( Lerp( fraction, anim.StartPos, anim.TargetPos ) )
	end

end

function PANEL:GetScroll()
	if ( not self.Enabled ) then self.Scroll = 0 end
	return self.Scroll

end

function PANEL:GetOffset()

	if ( not self.Enabled ) then return 0 end
	return self.Scroll * -1

end

function PANEL:ScrollToBottom()
	self:InvalidateParent(true)
	self.Scroll = self.CanvasSize
end


function PANEL:Paint( w, h )
end

function PANEL:OnMousePressed()
	local x, y = self:CursorPos()
	local PageSize = self.BarSize
	if ( y > self.btnGrip.y ) then
		self:SetScroll( self:GetScroll() + PageSize )
	else
		self:SetScroll( self:GetScroll() - PageSize )
	end
end

function PANEL:OnMouseReleased()
	self.Dragging = false
	self.DraggingCanvas = nil
	self:MouseCapture( false )

	self.btnGrip.Depressed = false
end

function PANEL:OnCursorMoved( x, y )
	if ( not self.Enabled ) then return end
	if ( not self.Dragging ) then return end

	local x, y = self:ScreenToLocal( 0, gui.MouseY() )

	-- Uck.
	y = y - self.btnUp:GetTall()
	y = y - self.HoldPos

	local BtnHeight = self:GetWide()
	if ( self:GetHideButtons() ) then BtnHeight = 0 end

	local TrackSize = self:GetTall() - BtnHeight * 2 - self.btnGrip:GetTall()

	y = y / TrackSize

	self:SetScroll( y * self.CanvasSize )
end

function PANEL:Grip()

	if ( not self.Enabled ) then return end
	if ( self.BarSize == 0 ) then return end

	self:MouseCapture( true )
	self.Dragging = true

	local x, y = self.btnGrip:ScreenToLocal( 0, gui.MouseY() )
	self.HoldPos = y

	self.btnGrip.Depressed = true

end

function PANEL:PerformLayout()

	local Wide = self:GetWide()
	local BtnHeight = Wide
	if ( self:GetHideButtons() ) then BtnHeight = 0 end
	local Scroll = self:GetScroll() / self.CanvasSize
	local BarSize = math.max( self:BarScale() * ( self:GetTall() - ( BtnHeight * 2 ) ), 10 )
	local Track = self:GetTall() - ( BtnHeight * 2 ) - BarSize
	Track = Track + 1

	Scroll = Scroll * Track

	self.btnGrip:SetPos( 0, BtnHeight + Scroll )
	self.btnGrip:SetSize( Wide, BarSize )

	if ( BtnHeight > 0 ) then
		self.btnUp:SetPos( 0, 0, Wide, Wide )
		self.btnUp:SetSize( Wide, BtnHeight )

		self.btnDown:SetPos( 0, self:GetTall() - BtnHeight )
		self.btnDown:SetSize( Wide, BtnHeight )
		
		self.btnUp:SetVisible( true )
		self.btnDown:SetVisible( true )
	else
		self.btnUp:SetVisible( false )
		self.btnDown:SetVisible( false )
		self.btnDown:SetSize( Wide, BtnHeight )
		self.btnUp:SetSize( Wide, BtnHeight )
	end

end

derma.DefineControl( "esclib.scrollbar", "A Scrollbar for esclib", PANEL, "Panel" )]=])
A("addons/gms_esclib/lua/","esclib/ui/vgui/esc_frame.lua",[=[
local x = esclib.scrw
local y = esclib.scrh

local PANEL={}

AccessorFunc( PANEL, "m_bDraggable",		"Draggable",		FORCE_BOOL )
AccessorFunc( PANEL, "m_bScreenLock",		"ScreenLock",		FORCE_BOOL )
AccessorFunc( PANEL, "m_bSizable",			"Sizable",			FORCE_BOOL )
AccessorFunc( PANEL, "ColorThink",			"ColorThink",		FORCE_BOOL )
AccessorFunc( PANEL, "AutoRestoreColor",	"AutoRestoreColor",	FORCE_BOOL )

AccessorFunc( PANEL, "m_iMinWidth",			"MinWidth",			FORCE_NUMBER )
AccessorFunc( PANEL, "m_iMinHeight",		"MinHeight",		FORCE_NUMBER )

AccessorFunc( PANEL, "gain_frac",			"GainFraction",		FORCE_NUMBER )
AccessorFunc( PANEL, "restore_frac",		"RestoreFraction",	FORCE_NUMBER )
AccessorFunc( PANEL, "grad_col", 			"GradientColor", 	FORCE_COLOR)
AccessorFunc( PANEL, "target_grad_col", 	"TargetGradientColor", 	FORCE_COLOR)
AccessorFunc( PANEL, "color",				"Color",				FORCE_COLOR)
AccessorFunc( PANEL, "color_border",		"BorderColor",				FORCE_COLOR)

function PANEL:Init()

	self.skin = esclib.addon:GetCurrentSkin()
	self.colors = self.skin.colors 

	self:SetSize(400,400)
	self.color = self.colors.frame.bg or Color(13,13,13)
	self.color_border = self.colors.frame.accent
	self.roundsize = self.skin.roundsize or 8

	self.title = "Window"
	self.titlexoffset = esclib:AdaptiveSizeRound(10)
	self.titlecolor = self.colors.frame.bg or Color(255,255,255)
	self.titlealignx = TEXT_ALIGN_LEFT
	self.titlealigny = TEXT_ALIGN_CENTER
	self.titlefont = esclib:AdaptiveFont("esclib", 24, 500)
	self.paintbg = true
	self.titlepaint = true
	

	self.titlecolor_def = esclib.util:TextOnBG(self.titlecolor, self.colors.default.white, self.colors.default.black)

	--GRADIENT
	local grad_col = table.Copy(self.colors.frame.accent)
    grad_col.a = 255
	self.target_grad_col = grad_col
	self.grad_col_copy = grad_col
	self:SetGainFraction(0.01)
	self:SetRestoreFraction(0.05)
	self:SetGradientColor(grad_col)
	self.bottom_gradient = esclib:GetMaterial("bottom_gradient.png")
	self.restore_time = 0

	--CONTENT
	if not IsValid(self.content) then
		self.content = vgui.Create( "EditablePanel", self )
	end 
	self.content.Paint = function(self, w, h)
		--for override
	end

	self:PerformLayout()

	if IsValid(self.titlepanel) then self.titlepanel:Remove() end
	self.titlepanel = vgui.Create("DDragBase",self)
	self.titlepanel:SetMouseInputEnabled(false)
	self.titlepanel:SetSize(self:GetWide(), self.titlesize.height)

	--closebutton
	self.closebutton = vgui.Create("DButton",self)
	self.closebutton:SetText( "" )
	local close_icon = esclib:GetMaterial("cross.png")
	function self.closebutton.Paint(_,w,h)
		local hover = self.closebutton:IsHovered()
		local color = hover and (self.colors.default.red) or self.titlecolor_def
		esclib.draw:MaterialCentered(w*0.5,h*0.5,h*0.15, color, close_icon)
		-- draw.SimpleText("r",
		-- 	"Marlett",
		-- 	w*0.5,
		-- 	h*0.5,
		-- 	color, 
		-- 	TEXT_ALIGN_CENTER,
		-- 	TEXT_ALIGN_CENTER
		-- )
		-- draw.RoundedBox(0,0,0,w,h,Color(255,0,0))
	end
	function self.closebutton.DoClick() self:Close() end

	self:SetDraggable( true )
	self:SetSizable( false )
	self:SetMinWidth( 100 )
	self:SetMinHeight( 50 )
	self:SetScreenLock( false )
end

function PANEL:EnableCloseButton(bool)
	self.closebutton:SetVisible(bool)
end

function PANEL:SetGradientColor(clr)
	self.grad_col = table.Copy(clr)
	self.grad_col_copy = table.Copy(self.grad_col)
	if self.ColorThink then
		self.target_grad_col = grad_col
	end
end

function PANEL:SetTargetGradientColor(clr)
	self.target_grad_col = clr
	self.restore_time = CurTime()+0.05
end

-- USER INPUT
function PANEL:SetTitle(title,color,font,alignx,aligny)
	if color then
		if IsColor(color) then self.titletextcolor = color end
	end
	if font then
		self.titlefont = font
	end
	if alignx then
		self.titlealignx = alignx
	end
	if aligny then
		self.titlealigny = aligny
	end
	if title then
		self.title = title
	end
	self:PerformLayout()
end

function PANEL:SetIcon(icon)
	self.icon = icon
	self.titlexoffset = self.titlepanel:GetTall()
end

function PANEL:GetTitle() return self.title end

function PANEL:SetBackgroundColor(col) 
	if IsColor(col) then self.color = col end 
end

function PANEL:GetColor() return self.color end


function PANEL:SetTitleColor(col)
	if IsColor(col) then self.titlecolor = col end
end

function PANEL:GetTitleColor() return self.titlecolor end

function PANEL:GetContent() return self.content end
function PANEL:GetTitlePanel() return self.titlepanel end

function PANEL:SetRoundSize(size)
	self.roundsize = size
	self:PerformLayout()
end

function PANEL:Close(callback)
	self:OnClose(callback)
end

function PANEL:OnClose(callback)
	--
end

function PANEL:PerformLayout()
	surface.SetFont(self.titlefont)
	local wide, height = surface.GetTextSize(self.title)

	self.titlesize = {
		wide = wide+2,
		height = height+20
	}

	self.content:SetSize(self:GetWide(),self:GetTall()-self.titlesize.height)
	self.content:SetPos(0,self.titlesize.height)
	if IsValid(self.titlepanel) then
		self.titlecolor_def = esclib.util:TextOnBG(self.titlecolor, self.colors.default.black, self.colors.default.white)
		self.titlepanel:SetSize(self:GetWide(), self.titlesize.height)

		self.closebutton:SetSize(self.titlepanel:GetTall(),self.titlepanel:GetTall())
		local ost = self:GetWide()-self.closebutton:GetWide()
		self.closebutton:SetPos(ost,0)
	end

	self:DockPadding(0, self.titlesize.height, 0, 0)
end



--MOUSE DRAGGING
function PANEL:OnMousePressed()
	self:OnPress()
	local screenX, screenY = self:LocalToScreen( 0, 0 )
	if ( self.m_bSizable && gui.MouseX() > ( screenX + self:GetWide() - 20 ) && gui.MouseY() > ( screenY + self:GetTall() - 20 ) ) then
		self.Sizing = { gui.MouseX() - self:GetWide(), gui.MouseY() - self:GetTall() }
		self:MouseCapture( true )
		return
	end

	if ( self:GetDraggable() && gui.MouseY() < ( screenY + 24 ) ) then
		self.Dragging = { gui.MouseX() - self.x, gui.MouseY() - self.y }
		self:MouseCapture( true )
		self:OnStartDragging(self:GetX(),self:GetY())
		return
	end
end

function PANEL:OnMouseReleased()
	self:OnUnpress()
	if self.Dragging then
		self.Dragging = nil
		self:OnEndDragging(self:GetX(),self:GetY())
	end
	if self.Sizing then
		self.Sizing = nil
		self:InvalidateChildren(true)
	end
	self:MouseCapture( false )
end

function PANEL:OnDragging(newx,newy)
	--for override
end

function PANEL:OnStartDragging(x,y)
	--for override
end

function PANEL:OnEndDragging(newx,newy)
	--for override
end

function PANEL:OnPress()
	--for override
end

function PANEL:OnUnpress()
	--for override
end

function PANEL:Think()

	--Color think
	if self.ColorThink then
		local restoring = self.restore_time > CurTime()
		--gain
		if esclib.util:ColorDiff(self.grad_col, self.target_grad_col) > 0 then
			esclib.util:ColorLerp(restoring and self.gain_frac or self.restore_frac , self.grad_col, self.target_grad_col)
		end

		--restore
		if self.AutoRestoreColor and esclib.util:ColorDiff(self.target_grad_col, self.grad_col_copy) > 0 then
			self.target_grad_col = self.grad_col_copy
		end
	end

	local mousex = math.Clamp( gui.MouseX(), 1, esclib.scrw - 1 )
	local mousey = math.Clamp( gui.MouseY(), 1, esclib.scrh - 1 )

	if ( self.Dragging ) then

		local x = mousex - self.Dragging[1]
		local y = mousey - self.Dragging[2]

		-- Lock to screen bounds if screenlock is enabled
		if ( self:GetScreenLock() ) then

			x = math.Clamp( x, 0, esclib.scrw - self:GetWide() )
			y = math.Clamp( y, 0, esclib.scrh - self:GetTall() )

		end

		self:OnDragging(newx,newy)
		self:SetPos( x, y )

	end

	if ( self.Sizing ) then

		local x = mousex - self.Sizing[1]
		local y = mousey - self.Sizing[2]
		local px, py = self:GetPos()

		if ( x < self.m_iMinWidth ) then x = self.m_iMinWidth elseif ( x > esclib.scrw - px && self:GetScreenLock() ) then x = esclib.scrw - px end
		if ( y < self.m_iMinHeight ) then y = self.m_iMinHeight elseif ( y > esclib.scrh - py && self:GetScreenLock() ) then y = esclib.scrh - py end

		self:SetSize( x, y )
		return

	end

	local screenX, screenY = self:LocalToScreen( 0, 0 )
	if ( self.Hovered && self.m_bSizable && mousex > ( screenX + self:GetWide() - 20 ) && mousey > ( screenY + self:GetTall() - 20 ) ) then
		self:SetCursor( "sizenwse" )
		return
	end

	if ( self.Hovered && self:GetDraggable() && mousey < ( screenY + 24 ) ) then
		self:SetCursor( "sizeall" )
		return
	end

	self:SetCursor( "arrow" )

	if ( self.y < 0 ) then
		self:SetPos( self.x, 0 )
	end
end

function PANEL:PaintTitle(w,h)
	if not self.titlepaint then return end
	--Title bg
	-- draw.RoundedBoxEx(self.roundsize,0,0,w,self.titlesize.height, self.titlecolor, true,true,false,false)

	if self.icon then
		esclib.draw:MaterialCentered(h*0.3+15,h*0.5,h*0.22,self.titlecolor_def,self.icon)
	end

	draw.SimpleText(self.title,
		self.titlefont,
		(self.titlealignx == TEXT_ALIGN_CENTER) and (w*0.5) or self.titlexoffset+5,
		(self.titlealigny == TEXT_ALIGN_CENTER) and (self.titlesize.height*0.5) or 0,
		self.titlecolor_def,
		self.titlealignx,
		self.titlealigny
	)
end

--BACKGROUND
function PANEL:PaintBG(w,h)
	if not self.titlepanel then return end
	local sizey = self.titlepanel:GetTall()
	-- draw.RoundedBoxEx(self.roundsize,0,sizey,w,h-sizey,self.color,false,false,true,true)

	draw.RoundedBox(16,0,0,w,h, self.color_border)
	draw.RoundedBox(14,2,2,w-4,h-4, self.color)
end

function PANEL:Paint(w,h)
	--background
	esclib.draw:Mask(function()
		if not self.poly then
			self.poly = esclib.util:PrecacheRoundedPoly(0, 0, w, h, 16, 6)
		end
		draw.NoTexture();
		surface.SetDrawColor( color_white )
		surface.DrawPoly( self.poly )
	end, 
	function()
		if self.PaintBG then self:PaintBG(w,h) end
		esclib.draw:Material(-w*0.5, 0, w*2, h, self.grad_col, self.bottom_gradient)
		self:PaintTitle(self.titlepanel:GetWide(),self.titlepanel:GetTall())
	end,false)


	local posx,posy = self:GetPos()
	local mx,my = input.GetCursorPos()
	if (mx >= posx) and (mx <= posx+w) then
		if (my >= posy) and (my <= posy+h) then
			self.Hovered = true
		else
			self.Hovered = false
		end
	else
		self.Hovered = false
	end

 	
	return true
end

vgui.Register( "esclib.frame", PANEL, "EditablePanel");]=])

