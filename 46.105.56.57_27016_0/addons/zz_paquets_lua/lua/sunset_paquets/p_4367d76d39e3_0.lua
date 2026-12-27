-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_4367d76d39e3.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_echat/lua/","echat/config/meta.lua",[=[
echat.addon = esclib:Addon("echat")
echat.addon:SetName("echat")
echat.addon:SetBranch("release")
echat.addon:SetVersion("1.48.4")
echat.addon:SetDescription("Chat for Gmod")
echat.addon:SetColor(Color(198,53,255))
echat.addon:SetSortOrder(-1)

if CLIENT then
	echat.addon:SetThumbnail(echat:GetMaterial("echat_icon.png"))
end]=])
A("addons/gms_echat/lua/","echat/config/themes.lua",[=[
local skin = {}
skin.name = "Blackout"
skin.color = Color(13,13,13)
skin.colors = {}
skin.colors.main = {
	bg = Color(26, 27, 30, 250),
	bg2 = Color(14, 17, 14, 250),

	button = Color(1, 10, 25, 250),
	button_hover = Color(45, 45, 47),
	accent = Color(206,133,255),
	scrollbar = Color(57, 57, 59, 100),
	text_entry = Color(14, 17, 14, 170),

	text = Color(255,255,255),
	text_gray = Color(160,160,160),
	text_hover = Color(183, 176, 255),
	text_selection = Color(92, 79, 238),
}

echat.addon:RegisterSkin("blackout", skin)

local skin = {}
skin.name = "Snow"
skin.color = Color(255,255,255)
skin.colors = {}
skin.colors.main = {
	bg = Color(200, 200, 220, 200),
	bg2 = Color(229, 238, 238),
	
	button = Color(255, 255, 255),
	button_hover = Color(200, 200, 200),
	accent = Color(153,0,255),
	scrollbar = Color(246, 255, 255, 155),
	text_entry = Color(229, 238, 238),
	
	text = Color(20, 20, 20),
	text_gray = Color(95, 95, 95),
	text_hover = Color(183, 176, 255),
	text_selection = Color(92, 79, 238),
}

echat.addon:RegisterSkin("snow", skin)

local skin = {}
skin.name = "Transparent"
skin.color = Color(50,50,50)
skin.colors = {}
skin.colors.main = {
	bg = Color(1, 10, 25, 200),
	bg2 = Color(1, 10, 25, 200),
	
	button = Color(1, 10, 25),
	button_hover = Color(20, 30, 45),
	accent = Color(153,0,255),
	scrollbar = Color(20, 20, 20, 150),
	text_entry = Color(1, 10, 25, 0),

	text = Color(255,255,255),
	text_gray = Color(160,160,160),
	text_hover = Color(183, 176, 255),
	text_selection = Color(92, 79, 238),
}

echat.addon:RegisterSkin("transparent", skin)


--RegisterSkin(<uid>,<skin table>)

echat.addon:SetDefaultSkin("blackout")]=])
A("addons/gms_echat/lua/","echat/core/__core_build__.lua",[=[
local max = math.max
local min = math.min

------------------
--# MAIN BUILD #--
------------------
function echat:Build()
	echat.addon:ClearDownloadCache("temp")

	self.skin = echat.addon:GetCurrentSkin()
	self.sizing = false
	local clr = echat.addon:GetColors()
	local ply = LocalPlayer()

	--fullscreen panel
	local bg = vgui.Create("EditablePanel")
	bg:SetText("")
	bg:SetSize(esclib.scrw,esclib.scrh)
	bg:SetZPos(-10)
	bg:SetMouseInputEnabled(true)
	bg:SetKeyboardInputEnabled(true)
	bg.Paint = nil
	self.bg = bg

	function bg:OnKeyCodeReleased(key)
		if key == KEY_ESCAPE then
			echat:Close()
		end
	end

	-- Fullscreen button, detecting click outside
	local loose_focus_button = bg:Add("DButton")
	loose_focus_button:Dock(FILL)
	loose_focus_button:SetZPos(-1)
	loose_focus_button:SetText("")
	loose_focus_button:SetCursor("arrow")
	loose_focus_button:SetMouseInputEnabled(true)
	loose_focus_button:SetKeyboardInputEnabled(true)
	loose_focus_button.Paint = nil
	function loose_focus_button:DoClick()
		echat:Close()
	end
	loose_focus_button:SetZPos(-1)

	-----------------
	--# DRAG BASE #--
	-----------------
	local panel_top_height = max(bg:GetTall()*0.028, 20)
	local pnl = vgui.Create("esclib.dragbase", bg)
	if IsValid(echat.chatbox) then echat.chatbox:Remove() end
	echat.chatbox = pnl
	local size_w = bg:GetWide()*(echat.addon:GetVar("size_w") or 0.45)
	local size_h = bg:GetTall()*(echat.addon:GetVar("size_h") or 0.37)
	local pos_x  = bg:GetWide()*(echat.addon:GetVar("pos_x") or 0.01)
	local pos_y  = bg:GetTall()*(echat.addon:GetVar("pos_y") or 0.41)
	pnl:SetSize(size_w, size_h)
	pnl:SetPos(pos_x, pos_y)
	pnl:SetSizable(true)
	pnl:SetZPos(10)
	pnl:SetMinimumSize(bg:GetWide()*0.2, bg:GetTall()*0.2)
	pnl:DockPadding(5,panel_top_height,5,10)
	pnl.alpha_clr = table.Copy(clr.main.bg2)

	local sizing_clr = Color(13,13,13)
	local sizing_sub_clr = clr.main.accent
	local sizing_text = echat.addon:Translate("sizing_mode")

	local font = echat:AdaptiveFont("echat", 16, 500)
	function pnl:PaintOver(w,h)
		if echat.sizing then
			draw.RoundedBox(8,0,0,w,h,sizing_sub_clr)
			draw.RoundedBox(6,3,3,w-6,h-6,sizing_clr)

			draw.SimpleText(sizing_text, font, w*0.5, h*0.5, sizing_sub_clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(string.format("(%dpx x %dpx)", w, h), font, w*0.5, h*0.5, sizing_sub_clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(w.."px", font, w*0.5, h-15, sizing_sub_clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(h.."px", font, w-15, h*0.5, sizing_sub_clr, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

			draw.SimpleText(w.."px", font, w*0.5, 15, sizing_sub_clr, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			draw.SimpleText(h.."px", font, 15, h*0.5, sizing_sub_clr, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		
	end

	--------------------
	--# OPENED PANEL #--
	--------------------
	local opened_base = pnl:Add("EditablePanel")
	opened_base:Dock(FILL)
	opened_base:InvalidateParent(true)
	opened_base:SetAlpha(0)
	echat.chatbox.opened_panel = opened_base

	local text_entry_font = echat:AdaptiveFont("echat", 18, 500)
	local button_tall = draw.GetFontHeight(text_entry_font)+4 -- font

	--panel for text entry, chat modes
	local bottom_panel = opened_base:Add("EditablePanel")
	bottom_panel:Dock(BOTTOM)
	bottom_panel:DockPadding(5,4,5,4) --just few pixels
	echat.bottom_panel = bottom_panel
	function bottom_panel:Paint(w,h)
		-- draw.RoundedBoxEx(8,0,0,w,h,clr.main.bg2,false,false,true,true)
	end

	
	function opened_base:Paint(w,h)
		-- draw.RoundedBox(0,0,0,w,h-bottom_panel:GetTall(), clr.main.bg)
	end

	------------------
	--# TEXT MODES #--
	------------------
	local text_mode = bottom_panel:Add("echat.choicelist")
	local tw, th = esclib.util:TextSize(echat.addon:Translate("chat_mode_normal"),text_entry_font)
	text_mode:SetWide(tw+30)
	text_mode:Dock(LEFT)
	text_mode:SetFont(text_entry_font)
	text_mode:SetColor(clr.main.text)
	text_mode:SetBackgroundColor(color_transparent)

	text_mode:AddChoice(echat.addon:Translate("chat_mode_normal"), nil, true)
	text_mode:AddChoice(echat.addon:Translate("chat_mode_team"))
	for k,_ in pairs(echat.chat_modes) do
		text_mode:AddChoice(k)
	end
	bg.mode_pnl = text_mode

	function text_mode:OnSelect(index, value, data)
		local tw, th = esclib.util:TextSize(value,self:GetFont())
		self:SetWide(tw+30)
	end
	
	local close_button = pnl:Add("DButton")
	close_button:Hide()
	close_button:SetText("")
	echat.chatbox.close_button = close_button
	function close_button:Paint(w,h)
		
		draw.SimpleText("r", "Marlett", w*0.5, h*0.5, self:IsHovered() and clr.main.text_gray or clr.main.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	function close_button:DoClick() 
		echat:Close()
	end
	
	local btn_mar_x = bottom_panel:GetWide()*0.05
	local send_button = bottom_panel:Add("DButton")
	send_button:SetWide(button_tall)
	send_button:Dock(RIGHT)
	send_button:SetText("")
	send_button:eAddHint( echat.addon:Translate("send"), nil, nil, bg)
	send_button:DockMargin(btn_mar_x,0,btn_mar_x,0)
	function send_button:Paint(w,h)
		local hovered = self:IsHovered()
		esclib.draw:MaterialCentered(w*0.5,h*0.5,w*0.4,hovered and clr.main.text_hover or clr.main.text,echat:GetMaterial("send.png"))
	end

	local settings_button = bottom_panel:Add("DButton")
	settings_button:SetWide(button_tall)
	settings_button:Dock(RIGHT)
	settings_button:SetText("")
	settings_button:eAddHint(echat.addon:Translate("settings"), nil, nil, bg)
	settings_button:DockMargin(btn_mar_x,0,0,0)
	function settings_button:Paint(w,h)
		local hovered = self:IsHovered()
		esclib.draw:MaterialCentered(w*0.5,h*0.5,w*0.4,hovered and clr.main.text_hover or clr.main.text,esclib.Materials["cog.png"])
	end
	function settings_button:DoClick()
		esclib:opensettings("echat")
	end

	local font = echat:AdaptiveFont("echat", 16, 500)
	--panel paint
	pnl:NoClipping(true)
	local chat_name = echat.addon:GetVar("chat_name") or echat.config.chat_name
	function pnl:Paint(w,h)
		if not self.opened then return end
		if echat.sizing then return end

		self.alpha_clr.a = opened_base:GetAlpha()
		
		local px,py,pw,ph = self:GetDockPadding()
		if self.ambilight then
			-- draw.RoundedBox(8,px-3,-3,w-px-pw+6,h-ph+6,clr.main.bg)
			self.ambilight:Draw(px-2,0,w-px-pw+4,h-ph+2)
		end

		draw.RoundedBox(6,px,2,w-px-pw,h-ph-2,clr.main.bg)
		
		draw.SimpleText(chat_name, font, 15, panel_top_height*0.5-1, clr.main.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	------------------
	--# TEXT ENTRY #--
	------------------
	local text_entry = bottom_panel:Add("echat.textentry")
	text_entry:Dock(FILL)
	text_entry:DockMargin(0,0,btn_mar_x,0)
	text_entry:SetFont(text_entry_font)
	text_entry:SetPlaceholderText(echat.addon:Translate("type_something"))
	text_entry:SetDrawLanguageID(false)
	text_entry:SetMaximumCharCount(echat.config.max_message_len)
	text_entry:SetMultiline(echat.config.multiline)
	timer.Simple(0, function() -- update size
		if text_entry and text_entry.CalculateParentSize then text_entry:CalculateParentSize() end
	end)
	echat.chatbox.text_entry = text_entry
	function send_button:DoClick()
		text_entry:OnEnter( text_entry:GetText() )
	end

	function text_entry:OnKeyCode(key) 
		if input.IsKeyDown(KEY_ESCAPE) then
			echat:Close()
		end
	end

	function text_entry:OnEnter(text)
		self:SetText("")
		echat:SendMessageToServer(text)
		echat:Close()
	end

	--Auto complete sorting
	local function sortWordsBySubstring(words, target)
	  table.sort(words, function(a, b)
	    local aScore = string.find(a.text, target, 1, true)
	    local bScore = string.find(b.text, target, 1, true)
	    if aScore == bScore then
	      return a.text < b.text
	    else
	      return (aScore > bScore)
	    end
	  end)
	  return words
	end

	--Auto complete
	function text_entry:GetAutoComplete( text, word )
		local suggestions = {}

		local max_iters = echat.addon:GetVar("autocomplete_count") or 20 --maximum commands visible at once
		local iters = 0
		local need_break = false
		for id,fn in pairs(echat.auto_complete) do
			local prompt = fn(text, word)
			if prompt then
				for k,cmd in ipairs(prompt) do
					if iters >= max_iters then
						need_break = true
						break
					end
					table.insert(suggestions,cmd)
					iters = iters + 1
				end
				if need_break then
					break
				end
			end
		end
		
		suggestions = sortWordsBySubstring(suggestions, text)

		return suggestions
	end

	function text_entry:OnChange(text)
		hook.Run("ChatTextChanged", self:GetText())
	end


	--------------------
	--# EMOJI BUTTON #--
	--------------------
	if echat.config.emojies then
		local emoji_button = bottom_panel:Add("DButton")
		emoji_button:SetWide(button_tall)
		emoji_button:Dock(RIGHT)
		emoji_button:SetText("")
		emoji_button:eAddHint(echat.addon:Translate("emoji"), nil, nil, bg)
		emoji_button:DockMargin(btn_mar_x,0,0,0)
		function emoji_button:Paint(w,h)
			local hovered = self:IsHovered()
			esclib.draw:MaterialCentered(w*0.5,h*0.5,w*0.4,hovered and clr.main.text_hover or clr.main.text,echat:GetMaterial("emoji.png"))
		end
		function emoji_button:DoClick()
			local bg_clicker = esclib:GenerateBGClicker()
			bg_clicker.Paint = nil
			
			local mx,my = gui.MouseX(), gui.MouseY()
			local emoji_size = echat:AdaptiveSize(32)

			local pnl = bg_clicker:Add("DPanel")
			pnl:SetSize(emoji_size*10+5*12, esclib.scrh*0.4)
			pnl:SetPos(mx-pnl:GetWide()*0.5, my-pnl:GetTall()-15)
			function pnl:Paint(w,h)
				draw.RoundedBox(4,0,0,w,h,clr.main.bg2)
			end

			local scroll = pnl:Add("esclib.scrollpanel")
			scroll:Dock(FILL)
			scroll:SetScrollSpeed(10)
			
			local layout = scroll:Add("DIconLayout")
			layout:Dock(FILL)
			layout:SetBorder(5)
			layout:SetSpaceX(5)
			layout:SetSpaceY(5)

			local emoji_list = echat:GetEmojiList()
			table.sort(emoji_list)

			local prev_char = nil

			local font = echat:AdaptiveFont("echat", 24, 500)
			local font_height = draw.GetFontHeight(font)
			for i, name in ipairs(emoji_list) do
				if name == "" then continue end
				local ch = string.sub(name, 1,1)

				if prev_char ~= ch then
					local ch_pnl = layout:Add("DPanel")
					ch_pnl:SetSize(pnl:GetWide()-layout:GetBorder(),font_height+2)
					function ch_pnl:Paint(w,h)
						draw.RoundedBox(0,0,h-2,w,2,clr.main.scrollbar)
						draw.SimpleText(ch, font, 5, h*0.5-2, clr.main.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					end
				end

				local img_btn = layout:Add("DImageButton")
				img_btn:SetMaterial(echat:GetEmoji(name))
				img_btn:SetSize(emoji_size,emoji_size)
				img_btn:eAddHint( ":"..name..":", nil, nil, bg_clicker)

				function img_btn:DoClick()
					text_entry:SetValue(text_entry:GetValue()..":"..name..":")
					bg_clicker:Close()
					text_entry:RequestFocus()
					text_entry:SetCaretPos( string.len(text_entry:GetValue() or "") ) 
				end

				prev_char = ch
			end
		end
	end



	local msg_base = vgui.Create("EditablePanel", opened_base)
	echat.bg.message_base = msg_base
	msg_base:Dock(FILL)

	----------------
	--# RICHTEXT #--
	----------------
	local richtext = vgui.Create("echat.richtext", msg_base)
	echat.richtext = richtext
	richtext:Dock(FILL)
	richtext:DockMargin(opened_base:GetWide()*0.01,0,0,0)
	richtext:SetW(opened_base:GetWide())
	richtext:SetMouseInputEnabled(true)
	richtext:GetVBar():SetColor(clr.main.scrollbar)
	richtext:SetMaximumLines(echat.addon:GetVar("max_lines") or 512)

	function richtext:DoRightClick()
		local text = richtext:GetSelectedText()
		if text then
			local bg_clicker = esclib:GenerateBGClicker()
			bg_clicker.Paint = nil

			local text = echat.addon:Translate("copy")
			local font = echat:AdaptiveFont("echat", 16, 500)

			local text_w, text_h = esclib.util:TextSize(text,font)
			local btn = bg_clicker:Add("DButton")
			btn:SetSize(text_w+40, text_h + 10)
			btn:SetText("")
			function btn:Paint(w,h)
				local hovered = self:IsHovered()
				draw.RoundedBox(8,0,0,w,h,hovered and clr.main.button_hover or clr.main.button)
				esclib.draw:MaterialCentered(h*0.6, h*0.5,h*0.3, hovered and clr.main.accent or clr.main.text, echat:GetMaterial("copy.png"))
				draw.SimpleText(text,font, h*1.1, h*0.5, clr.main.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			local mx,my = gui.MouseX(), gui.MouseY()
			btn:SetPos(mx+2,my+2)

			function btn:DoClick()
				if IsValid(richtext) then
					richtext:CopySelectedToClipboard(true)
					bg_clicker:Close()
				end
			end


			function bg_clicker:OnClose()
				btn:Remove()
			end
		end
	end

	richtext:GotoTextEnd()


	------------------------
	--# GO TO END BUTTON #--
	------------------------
	local gotoend_btn = msg_base:Add("DButton")
	gotoend_btn:SetZPos(1)
	gotoend_btn:SetText("")
	function gotoend_btn:DoClick()
		if (richtext:GetVBar():GetScroll() + 50 < richtext.pnlCanvas:GetTall()-richtext:GetTall()) then
			richtext:GotoTextEnd()
		end
	end
	local gotoend_material = echat:GetMaterial("down_arrow.png")
	local gotoend_text = echat.addon:Translate("goto_end")
	local gotoend_button_size = echat:AdaptiveSize(28)
	gotoend_btn:SetSize(gotoend_button_size,gotoend_button_size)
	echat.bg.message_base.gotoend_btn = gotoend_btn
	function gotoend_btn:Paint(w,h)
		if (richtext:GetVBar():GetScroll() + 50 < richtext.pnlCanvas:GetTall()-richtext:GetTall()) then
			self:SetCursor("hand")
			local hovered = self:IsHovered()

			esclib.draw:MaterialCentered(h*0.5, h*0.5+1, h*0.25, hovered and clr.main.accent or clr.main.text, gotoend_material)

		else
			self:SetCursor("arrow")
		end
	end


	--drag area
	pnl:SetDragArea(0,0,pnl:GetWide(),pnl:GetTall()*0.1)
	function pnl:OnSizing(w,h)
		echat.sizing = true
	end
	function pnl:OnEndSizing(w,h)
		echat.sizing = false
		richtext:AppendEmptyToEnd(nil, true)
		self:UpdateDragArea()
		self:InvalidateChildren()
		echat:InvalidateLayout()

		echat.addon:SetVar("size_w", (w / esclib.scrw) or 0.45) --save settings to file
		echat.addon:SetVar("size_h", (h / esclib.scrh) or 0.37)

		if echat.addon:GetVar("ambilight") then
			local colors = {
				echat.addon:GetVar("ambilight_clr1") or Color(0,225,255, 100),
				echat.addon:GetVar("ambilight_clr2") or Color(0,255,157, 100)
			}
			pnl.ambilight = esclib.util:PrecacheAmbilight(8, colors, 1, 1)
			pnl.ambilight:SetDrawBlur(true, self)
		end
	end
	pnl:OnEndSizing(pnl:GetWide(), pnl:GetTall())
	function pnl:OnEndDragging(newx, newy)
		echat.addon:SetVar("pos_x", (newx / esclib.scrw) or 0.02) --save settings to file
		echat.addon:SetVar("pos_y", (newy / esclib.scrh) or 0.41)
	end
	
	pnl:UpdateDragArea()
	echat:InvalidateLayout()
	self:Close() --hidden by default

	echat:LoadModules()
end

--place items in chat depending on size
function echat:InvalidateLayout()
	local chatbox = echat.chatbox
	local richtext = echat.richtext

	local dx, dy, dw, dh = chatbox:GetDockPadding()
	local close_button = echat.chatbox.close_button
	close_button:SetSize(dy,dy)
	close_button:SetPos(chatbox:GetWide()-close_button:GetWide()-5)

	local msg_base = echat.bg.message_base
	msg_base:InvalidateChildren(true)
	msg_base:InvalidateParent(true)
	msg_base:InvalidateLayout(true)

	local gotoend_btn = echat.bg.message_base.gotoend_btn
	gotoend_btn:SetPos(msg_base:GetWide() - gotoend_btn:GetWide()-15, chatbox:GetTall() - gotoend_btn:GetTall() - 70)

	local px,py = chat.GetChatBoxPos()
	local pw,ph = chat.GetChatBoxSize()
	hook.Run("echat.InvalidateLayout", px,py,pw,ph)

end

--lua refresh
if echat.IsValid && echat:IsValid() then echat:Restart() end]=])
A("addons/gms_echat/lua/","echat/core/__core_funcs__.lua",[=[
local gm = GM or GAMEMODE
local netstream = esclib.netstream

function echat:IsTeamChat()
	local mode = echat.bg.mode_pnl:GetText()
	local chat_mode = echat.chat_modes[mode]
	return (mode == echat.addon:Translate("chat_mode_team"))
end

--Override GM:OnPlayerChat to empty function
function gm:OnPlayerChat() end

local function limitStringLength(input, maxLength)
    if #input > maxLength then
        return string.sub(input, 1, maxLength).."..."
    end
    return input
end

function echat:SendMessageToServer(text)
	if not text then return end
	local ply = LocalPlayer()

	local text = string.Trim( text, " " )
	text = string.Trim( text, "\n" )
	text = string.Trim( text, " " )
	text = string.Replace( text, "\n", "\\n" )

	if text == "" then
		esclib.print("Tried to send empty message")
		return
	end

	local is_team = echat:IsTeamChat()

	text=limitStringLength(text, echat.config.max_message_len)

	netstream.Start("echat.Message", is_team, text)
end

function echat:IsValid()
	return IsValid(self.bg)
end

--------------------------
-- CLOSE / OPEN RELATED --
--------------------------
function echat:IsOpened()
	if not self:IsValid() then return false end
	return self.chatbox.opened
end

local mouse_pos = {x=0, y=0}
function echat:Open(mode)
	if not self:IsValid() then return end

	self.chatbox.opened_panel:Show()
	self.chatbox.close_button:Show()

	self.chatbox.opened = true
	self.chatbox.opened_panel:SetAlpha(255)

	self.bg:SetMouseInputEnabled(true)
	self.bg:SetKeyboardInputEnabled(true)
	self.chatbox:MakePopup()
	self.chatbox.text_entry:RequestFocus()

	--restore mouse position
	if mouse_pos.x == 0 then mouse_pos.x = (esclib.scrw or 0) * 0.5 end
	if mouse_pos.y == 0 then mouse_pos.y = (esclib.scrh or 0) * 0.5 end
	input.SetCursorPos( mouse_pos.x, mouse_pos.y )

	hook.Run("StartChat", mode == echat.addon:Translate("chat_mode_team"))
	if mode then
		self.bg.mode_pnl:SetText(mode)
		local tw, th = esclib.util:TextSize(mode,self.bg.mode_pnl:GetFont())
		self.bg.mode_pnl:SetWide(tw+30)
	end

end

function echat:Close()
	if not self:IsValid() then return end

	--Save mouse position
	local mx,my = input.GetCursorPos()
	mouse_pos.x = mx
	mouse_pos.y = my

	self.chatbox.opened_panel:Hide()
	self.chatbox.close_button:Hide()
	CloseDermaMenus()
	self.chatbox.opened = false
	
	--clean chat on close
	if echat.addon:GetVar("clean_chat") then
		self.chatbox.text_entry:SetText("")
	end

	self.bg:SetMouseInputEnabled(false)
	self.bg:SetKeyboardInputEnabled(false)
	self.chatbox:SetMouseInputEnabled(false)
	self.chatbox:SetKeyboardInputEnabled(false)
	timer.Simple(0,function() --gmod thing
		hook.Run("FinishChat")
	end)
end

function echat:Restart()
	if self:IsValid() then
		self.bg:Remove() 
	end
	self:Build()
end

function chat.GetChatBoxPos()
	return echat.chatbox:GetPos()
end

function chat.GetChatBoxSize()
	return echat.chatbox:GetSize()
end

function echat:GetRichtext()
	return IsValid(echat.richtext) and echat.richtext or nil
end

function echat:GetBG()
	return IsValid(echat.bg) and echat.bg or nil
end

function echat:GetChatbox()
	return echat.chatbox
end

function echat:GetBottomPanel()
	return echat.bottom_panel
end

function echat:GoToEnd()
	self:GetRichtext():GotoTextEnd()
end

function echat:AddParsedText(parsed)
	-- esclib.print({"Recieved message to add: ", parsed})
	local richtext = self:GetRichtext()
	if richtext then
		local gotoend = (richtext:GetVBar():GetScroll() + 50 > richtext.pnlCanvas:GetTall()-richtext:GetTall())

		hook.Run("echat.OnParsedRetrieved", parsed)
		-- SUNSET PERF 22/12/2026 : la mise en page reparcourait tout l'historique a chaque mot du message. Elle est
		-- faite avant (largeur du texte) et une fois a la fin (bGroupe : voir AppendItem dans echat_richtext.lua).
		richtext:_PerformLayout()
		richtext.bGroupe = true
		echat:ConvertParsedToRichtext(richtext, parsed)
		richtext:AppendText("\n") --new line
		richtext.bGroupe = false
		richtext:_PerformLayout()

		if gotoend then
			richtext:GotoTextEnd()
		end
	end
end


-----------
// HOOKS //
-----------
hook.Remove("PlayerBindPress", "echat.override.bind")
hook.Add( "PlayerBindPress", "echat.override.bind", function( ply, bind, isActivated )
	if (bind == "messagemode" or bind == "messagemode2") then

		if isActivated then
			if echat:IsOpened() then
				echat:Close()
			else
				echat:Open((bind == "messagemode2") and echat.addon:Translate("chat_mode_team") or echat.addon:Translate("chat_mode_normal"))
			end
		end

		return true -- Doesn't allow any functions to be called for this bind
	end
end )

--RESOLUTION CHANGE
hook.Add( "OnScreenSizeChanged", "echat.onscreenchange", function(oldw,oldh)
	timer.Simple(1,function() echat:Restart() end)
end)

hook.Add("echat_skin_changed","echat.skin_changed_reload",function(skin_name)
	local skin = echat.addon:GetCurrentSkin()
	if skin then
		echat.skin = skin
		echat:Restart()
	end
end)

hook.Add( "HUDShouldDraw", "echat.shoulddraw.removechat", function( name )
	if name == "CHudChat" then return false end
end )

hook.Add("InitPostEntity","echat_buildhook",function()
	echat:Build()
end)

hook.Add("echat_settings_changed","echat.onsettings_change",function(needrestart, changed_vars)
	if needrestart then
		echat:Restart()
	end
end)

hook.Add("OnPauseMenuShow", "echat.prevent_pause_show", function()
	if echat:IsOpened() then return false end
end)
	




------------------------------------
/// REWRITING ORIGINAL FUNCTIONS ///
------------------------------------
--rewrite original functions
-- table - Color. Will set the color for all following strings until the next Color argument.
-- string - Text to be added to the chat box.
-- Player - Adds the name of the player in the player's team color to the chat box.
-- any - Any other type, such as Entity will be converted to string and added as text.
function chat.AddText(...)
	local parsed = echat:FinalParse(...)
	local parsed = echat:ParseText(parsed)
	echat:AddParsedText(parsed)
	chat.PlaySound()
end

-- local function echatMessageNet(len)
-- 	local from_player = net.ReadBool()
-- 	local ply
-- 	if from_player then
-- 		ply = net.ReadEntity()
-- 	end

-- 	local result = esclib:NetReadCompressedTable()
-- 	if not istable(result) or not result.parsed then return end

-- 	if result.text and from_player and IsValid(ply) then
-- 		if hook.Run("OnPlayerChat", ply, result.text, false, not ply:Alive()) then return end
-- 	end

-- 	echat:AddParsedText(result.parsed)
-- 	chat.PlaySound()
-- end
-- net.Receive("echat.Message", echatMessageNet)

netstream.Hook("echat.Message", function(parsed_text, actual_text, from_player)
	local ply
	if isnumber(from_player) then 
		from_player = Entity(from_player)
	end

	if from_player and IsValid(from_player) then
		ply = from_player
	end

	if not istable(parsed_text) then return end

	if actual_text and from_player and IsValid(ply) then
		if hook.Run("OnPlayerChat", ply, actual_text, false, not ply:Alive()) then return end
	end

	echat:AddParsedText(parsed_text)
	chat.PlaySound()
end)

function chat.Open(mode)
	echat:Open((mode == 1) and echat.addon:Translate("chat_mode_normal") or echat.addon:Translate("chat_mode_team"))
end


-----------------
-- CONCOMMANDS --
-----------------
concommand.Add("echat_print_test", function()
	for k = 0,10 do
		timer.Simple(0.2*k, function()
			local text = "<clr:white>hello world! I am a test message!\n1. Numbers: <clr:pink> "
			for s = 1, 9 do text = text..s end
			text = text.."\n<clr:white>2.<shake:0.5> Shaking text!<shake:end>"
			text = text.."\n3.<clr:gold> Colored text!<clr:white>"
			text = text.."\n4.<rainbow> Rainbow text!<clr:white>"
			text = text.."\n5. Emoji! :bone:"
			text = text.."\n6. <bg_col:255,0,255>Background <bg_col:255,0,0>color!<bg_col:end>"
			text = text.."\n7. <font:es_echatmono_30_500>Any font!"

			local text_parsed = echat:ParseText(echat:FinalParse(text))
			echat:AddParsedText(text_parsed)
			chat.PlaySound()
		end)
	end
end)

concommand.Add("echat_fonts", function()
	PrintTable(echat:GetFonts())
end)

concommand.Add("echat_emojis", function()
	PrintTable(echat:GetEmojiList())
end)

concommand.Add("echat_restart", function()
	if echat:IsValid() then echat:Restart() end
end)

concommand.Add("echat_close", function()
	echat:Close()
end)

concommand.Add("echat_open", function()
	echat:Open()
end)]=])
A("addons/gms_echat/lua/","echat/core/complete_helpers.lua",[=[

------------------------------
--# PLAYER NICKNAME HELPER #--
------------------------------
--use: @player_nickname
echat:AddAutoComplete("PlayerHelper", function(text, word)
	if not string.find(word, "@", 1, true) then return end

	word = string.sub(string.lower(word),2,-1)
	local checking = word:len() > 0

	local suggestions = {}
	for k, ply in ipairs(player.GetAll()) do
		local new_text = ((ply.JBR_NomAffiche and ply:JBR_NomAffiche() or ply:Nick()) or "unknown") -- sans grade en tenue BAC
		if checking then
			if not string.find(string.lower(new_text), word, 1, "true") then continue end
		end

		table.insert(suggestions, {type = "player", offset=-1, text=new_text})
	end
	return suggestions
end)



-------------
--# EMOJI #--
-------------
echat:AddAutoComplete("EmojiHelper", function(text, word)
	if not echat.config.emojies then return end
	if word[1] then
		if word[1] ~= ":" then return nil end
	end

	local suggestions = {}
	
	for i, name in ipairs(echat:GetEmojiList()) do
		
		local command_text = string.Trim(":"..name..":") --example
		if (string.find(command_text, word, 1, true) ~= nil) then
			table.insert(suggestions, {type="command", icon=echat:GetEmoji(name), offset=0, text=command_text})
		end

	end

	return suggestions
end)



---------------
--# PARSERS #--
---------------
echat:AddAutoComplete("ParserHelper", function(text, word)
	if word[1] then
		if word[1] ~= echat.COMMAND_BRACKET_1 then return nil end
	end

	local suggestions = {}
	local ply = LocalPlayer()

	for i, name in ipairs(echat:GetParserList()) do
		local parser = echat:GetParser(name)

		if isfunction(parser.custom_check) then
			if not parser.custom_check(ply, parser) then --custom check definition
				continue
			end
		end
		
		local example = parser.example or name
		if istable(example) and table.IsSequential(example) then
			for k,v in ipairs(example) do
				local ex = example[k] or name
				local command_text = string.Trim(echat.COMMAND_BRACKET_1..(ex)..echat.COMMAND_BRACKET_2) --example
				if (string.find(command_text, word, 1, true) ~= nil) then
					table.insert(suggestions, {type="command", icon=parser.icon, offset=0, text=command_text, description = parser.description})
				end
			end
		else
			local command_text = string.Trim(echat.COMMAND_BRACKET_1..(example)..echat.COMMAND_BRACKET_2) --example
			if (string.find(command_text, word, 1, true) ~= nil) then
				table.insert(suggestions, {type="command", offset=0, text=command_text, description = parser.description})
			end
		end

	end

	return suggestions
end)


echat:AddAutoComplete("CustomCommands",function(text, word)
	local suggestions = {}
	for cmd_name, values in pairs(echat.config.custom_commands) do
		local command_text = string.Trim(cmd_name)
		if (string.find(command_text, text, 1, true) ~= nil) then
			table.insert(suggestions, {
				type="command", 
				offset=0, 
				text=command_text, 
				args=values["args"],
				description=values["description"]
			})
		end
	end
	return suggestions
end)



-------------------------------
--# DARKRP DEFAULT COMMANDS #--
-------------------------------
-- /command
if DarkRP then
	echat:AddAutoComplete("DarkRP_Commands",function(text, word)
		if not string.StartsWith(text or "", "/") then return end

		local suggestions = {}
		for k,v in pairs(DarkRP.chatCommands) do
			local command_text = string.Trim("/"..v.command)
	    	if (string.find(command_text, text, 1, true) ~= nil) then
				table.insert(suggestions, {type="command", offset=0, text=command_text,description=v.description})
			end
		end
		return suggestions
	end)
end


-------------------
--# SAM SUPPORT #--
-------------------
if sam and sam.command then
	local commands = sam.command.get_commands()

    local function getSamCommandsAutoComplete(text, word)
		if not string.StartsWith(text or "", "!") then return end

        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in ipairs(commands) do

            if not v.name or not sam.ranks.has_permission(ply:GetUserGroup(), v.permission) then
                continue
            end

            local commandText = string.Trim("!" .. v.name)

            if string.find(commandText, text, 1, true) then
                local args

                if v.args then
                    args = {}

                    for _, arg in ipairs(v.args) do
                        table.insert(args, string.format("<%s>", arg.hint or arg.name))
                    end
                end

                table.insert(suggestions, {
                    type = "command",
                    offset = 0,
                    text = commandText,
                    args = args,
                    description = v.help
                })
            end
        end

        return suggestions
    end

    echat:AddAutoComplete("SAM_Commands", getSamCommandsAutoComplete)
end

----------------------
--# sAdmin support #--
----------------------
if sAdmin then
	local sadmin_prefixes = {"!", "/"}
	local commands = sAdmin.commands

	local function getsAdminAutoComplete(text, word)
		local cont = false
		local cmd_pref = "!"

		for _, pref in ipairs(sadmin_prefixes) do
			if string.StartsWith(text or "", pref) then 
				cont = true
				cmd_pref = pref
				break
			end
		end
		if not cont then return end

        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in pairs(commands) do

            if not v.name then
                continue
            end

            local commandText = cmd_pref..v.name

            if string.find(commandText, text, 1, true) then
                local args

                if v.inputs then
                    args = {}

                    for _, arg in ipairs(v.inputs) do
						if not arg[2] then continue end
                        table.insert(args, string.format("<%s>", arg[2]))
                    end
                end

                table.insert(suggestions, {
                    type = "command",
                    offset = 0,
                    text = commandText,
                    args = args,
                    description = v.help
                })
            end
        end

        return suggestions
    end

	echat:AddAutoComplete("sAdmin_Commands", getsAdminAutoComplete)
end

-------------------
--# ULX SUPPORT #--
-------------------
if ulx then
	local cmds = {}
	local prefix = "!"

	for _,category in pairs(ulx.cmdsByCategory) do
		for _,cmd in ipairs(category) do
			local desc = cmd.helpStr

			local args = {}
			for _, v in ipairs(cmd.args or {}) do
				if not v.hint then continue end
				table.insert(args,  "<"..tostring(v.hint)..">")
			end

			for _, v in ipairs(cmd.say_cmd or {}) do
				if string.len(v) < 2 then continue end
				if v[1] ~= prefix then continue end
				table.insert(cmds, {
					["desc"] = desc, 
					["cmd"] = v,
					["args"] = args,
				})
			end
		end
	end

	local function getsULXAutoComplete(text, word)
		if text[1] ~= prefix then return end

        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in pairs(cmds) do

            local commandText = v.cmd

            if string.find(commandText, text, 1, true) then
                table.insert(suggestions, {
                    type = "command",
                    offset = 0,
                    text = commandText,
                    args = v.args,
                    description = v.desc
                })
            end
        end

        return suggestions
    end

	echat:AddAutoComplete("ULX_Commands", getsULXAutoComplete)
end]=])
A("addons/gms_echat/lua/","echat/core/modules/chatlisteners.lua",[=[
if CLIENT then


local receivers
local currentChatText = {}
local receiverConfigs = {}
local currentConfig = {text = "", hearFunc = function() end} -- Default config is not loaded yet
local fNextFind = 0


local function on(bg)
    local locply = LocalPlayer()
    local clr = echat.addon:GetColors()

    --https://github.com/FPtje/DarkRP/blob/master/gamemode/modules/chat/cl_chatlisteners.lua
    
    --[[---------------------------------------------------------------------------
    addChatReceiver
    Add a chat command with specific receivers
    
    prefix: the chat command itself ("/pm", "/ooc", "/me" are some examples)
    text: the text that shows up when it says "Some people can hear you X"
    hearFunc: a function(ply, splitText) that decides whether this player can or cannot hear you.
        return true if the player can hear you
            false if the player cannot
            nil if you want to prevent the text from showing up temporarily
    ---------------------------------------------------------------------------]]
    function DarkRP.addChatReceiver(prefix, text, hearFunc)
        receiverConfigs[prefix] = {
            text = text,
            hearFunc = hearFunc
        }
    end
    
    --[[---------------------------------------------------------------------------
    removeChatReceiver
    Remove a chat command.
    
    prefix: the command, like in addChatReceiver
    ---------------------------------------------------------------------------]]
    function DarkRP.removeChatReceiver(prefix)
        receiverConfigs[prefix] = nil
    end
    
    --[[---------------------------------------------------------------------------
    Draw the results to the screen
    ---------------------------------------------------------------------------]]
    
    --here we go
    local listcfg = echat.config.chatlisteners_access_control
    local function drawChatReceivers()
        if not receivers then return end
        
        --Role / usergroup based access control
        if listcfg.enabled then
            local have_access = false

            local job = locply:getDarkRPVar("job") or "???"
            local ug = locply:GetUserGroup() or "???"

            local jobs_inversed = listcfg.jobs["__inversed__"]
            local ug_inversed = listcfg.usergroups["__inversed__"]

            --jobs
            if jobs_inversed then
                if listcfg.jobs[job] ~= true then have_access = true end
            else
                if listcfg.jobs[job] == true then have_access = true end
            end

            --usegroup
            if ug_inversed then
                if listcfg.usergroups[ug] ~= true then have_access = true end
            else
                if listcfg.usergroups[ug] == true then have_access = true end
            end

            if not have_access then return end
        end

        local font = echat:AdaptiveFont("echat", 18, 500)
        local fontHeight = draw.GetFontHeight(font)
        
        local x, y = chat.GetChatBoxPos()
        x = x + 6
        y = y - fontHeight - 5
    
        local receiversCount = #receivers
        -- No one hears you
        if receiversCount == 0 then
            esclib.draw:ShadowText(DarkRP.getPhrase("hear_noone", currentConfig.text), font, x, y, clr.default.red, nil, nil, 1)
            return
        -- Everyone hears you
        elseif receiversCount == player.GetCount() - 1 then
            esclib.draw:ShadowText(DarkRP.getPhrase("hear_everyone"), font, x, y, clr.default.green, nil, nil, 1)
            return
        end
        
        esclib.draw:ShadowText(DarkRP.getPhrase("hear_certain_persons", currentConfig.text), font, x, y - (receiversCount * (fontHeight + 4)), clr.default.green, nil, nil, 1)
        for i = 1, receiversCount, 1 do
            if not IsValid(receivers[i]) then
                receivers[i] = receivers[#receivers]
                receivers[#receivers] = nil
                continue
            end
            
            -- SUNSET PERF 22/12/2026 : la liste monte, le reste est au-dessus de l'ecran
            local ly = y - (i - 1) * (fontHeight + 4)
            if ly < -fontHeight then break end

            esclib.draw:ShadowText("- "..(receivers[i].JBR_NomAffiche and receivers[i]:JBR_NomAffiche() or receivers[i]:Nick()), font, x, ly, clr.default.white, nil, nil, 1)
        end

    end
    
    --[[---------------------------------------------------------------------------
    Find out who could hear the player if they were to speak now
    ---------------------------------------------------------------------------]]
    -- SUNSET PERF 22/12/2026 : refait 5 fois par seconde au lieu de chaque image (tous les joueurs, un trace
    -- par joueur proche a la voix). Tout de suite quand on ouvre le chat, parle ou change le texte.
    local function chatGetRecipients()
        if not currentConfig then return end
        if RealTime() < fNextFind then return end
        fNextFind = RealTime() + 0.2
    
        receivers = {}
        for _, ply in ipairs(player.GetAll()) do
            local hidePly = hook.Run("chatHideRecipient", ply)
            if not IsValid(ply) or ply == LocalPlayer() or ply:GetNoDraw() or hidePly then continue end
            
            local val = currentConfig.hearFunc(ply, currentChatText)
    
            -- Return nil to disable the chat recipients temporarily.
            if val == nil then
                receivers = nil
                return
            elseif val == true then
                table.insert(receivers, ply)
            end
        end
    end
    
    --[[---------------------------------------------------------------------------
    Called when the player starts typing
    ---------------------------------------------------------------------------]]
    local function startFind()
        local shouldDraw = hook.Call("HUDShouldDraw", GAMEMODE, "DarkRP_ChatReceivers")
        if shouldDraw == false then return end
    
        currentConfig = receiverConfigs[""]
        fNextFind = 0
        hook.Add("Think", "DarkRP_chatRecipients", chatGetRecipients)
        hook.Add("HUDPaint", "DarkRP_DrawChatReceivers", drawChatReceivers)
    end
    hook.Remove("StartChat", "DarkRP_StartFindChatReceivers")
    hook.Add("StartChat", "DarkRP_StartFindChatReceivers", startFind)
    
    --[[---------------------------------------------------------------------------
    Called when the player stops typing
    ---------------------------------------------------------------------------]]
    local function stopFind()
        hook.Remove("Think", "DarkRP_chatRecipients")
        hook.Remove("HUDPaint", "DarkRP_DrawChatReceivers")
    end
    hook.Remove("FinishChat", "DarkRP_StopFindChatReceivers")
    hook.Add("FinishChat", "DarkRP_StopFindChatReceivers", stopFind)
    
    --[[---------------------------------------------------------------------------
    Find out which chat command the user is typing
    ---------------------------------------------------------------------------]]
    local function findConfig(text)
        local split = string.Explode(' ', text)
        local prefix = string.lower(split[1])
    
        currentChatText = split
    
        currentConfig = receiverConfigs[prefix] or receiverConfigs[""]
        fNextFind = 0
    end
    hook.Remove("ChatTextChanged", "DarkRP_FindChatRecipients")
    hook.Add("ChatTextChanged", "DarkRP_FindChatRecipients", findConfig)
    
    
    --[[---------------------------------------------------------------------------
    Default chat receievers. If you want to add your own ones, don't add them to this file. Add them to a clientside module file instead.
    ---------------------------------------------------------------------------]]
    -- Load after the custom languages have been loaded
    local function loadChatReceivers()
        -- Default talk chat receiver has no prefix
        DarkRP.addChatReceiver("", DarkRP.getPhrase("talk"), function(ply)
            if GAMEMODE.Config.alltalk then return nil end
    
            return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) <
                GAMEMODE.Config.talkDistance * GAMEMODE.Config.talkDistance
        end)
    
        DarkRP.addChatReceiver("/ooc", DarkRP.getPhrase("speak_in_ooc"), function(ply)
            return true 
        end)
        DarkRP.addChatReceiver("//", DarkRP.getPhrase("speak_in_ooc"), function(ply) return true end)
        DarkRP.addChatReceiver("/a", DarkRP.getPhrase("speak_in_ooc"), function(ply) return true end)
        DarkRP.addChatReceiver("/w", DarkRP.getPhrase("whisper"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.whisperDistance * GAMEMODE.Config.whisperDistance end)
        DarkRP.addChatReceiver("/y", DarkRP.getPhrase("yell"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.yellDistance * GAMEMODE.Config.yellDistance end)
        DarkRP.addChatReceiver("/me", DarkRP.getPhrase("perform_your_action"), function(ply) return LocalPlayer():GetPos():DistToSqr(ply:GetPos()) < GAMEMODE.Config.meDistance * GAMEMODE.Config.meDistance end)
        DarkRP.addChatReceiver("/g", DarkRP.getPhrase("talk_to_your_group"), function(ply)
            for _, func in pairs(GAMEMODE.DarkRPGroupChats) do
                if func(LocalPlayer()) and func(ply) then
                    return true
                end
            end
            return false
        end)
    
    
        DarkRP.addChatReceiver("/pm", "PM", function(ply, text)
            if not isstring(text[2]) then return false end
            text[2] = string.lower(tostring(text[2]))
    
            return string.find(string.lower(ply:Nick()), text[2], 1, true) ~= nil or
                string.find(string.lower(ply:SteamName()), text[2], 1, true) ~= nil or
                string.lower(ply:SteamID()) == text[2]
        end)
    
        --[[---------------------------------------------------------------------------
            Voice chat receivers
            ---------------------------------------------------------------------------]]
        local voiceDistance = GAMEMODE.Config.voiceDistance * GAMEMODE.Config.voiceDistance
        DarkRP.addChatReceiver("speak", DarkRP.getPhrase("speak"), function(ply)
            if not LocalPlayer().DRPIsTalking then return nil end
            if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > voiceDistance then return false end
    
            return not GAMEMODE.Config.dynamicvoice or ply:isInRoom()
        end)
    end
    
    loadChatReceivers()

    --[[---------------------------------------------------------------------------
    Called when the player starts using their voice
    ---------------------------------------------------------------------------]]
    local function startFindVoice(ply)
        if ply ~= LocalPlayer() then return end
    
        local shouldDraw = hook.Call("HUDShouldDraw", GAMEMODE, "DarkRP_ChatReceivers")
        if shouldDraw == false then return end
    
        currentConfig = receiverConfigs["speak"]
        fNextFind = 0
        hook.Add("Think", "DarkRP_chatRecipients", chatGetRecipients)
        hook.Add("HUDPaint", "DarkRP_DrawChatReceivers", drawChatReceivers)
    end
    hook.Remove("PlayerStartVoice", "DarkRP_VoiceChatReceiverFinder")
    hook.Add("PlayerStartVoice", "DarkRP_VoiceChatReceiverFinder", startFindVoice)
    
    --[[---------------------------------------------------------------------------
    Called when the player stops using their voice
    ---------------------------------------------------------------------------]]
    local function stopFindVoice(ply)
        if ply ~= LocalPlayer() then return end
    
        stopFind()
    end
    hook.Remove("PlayerEndVoice", "DarkRP_VoiceChatReceiverFinder")
    hook.Add("PlayerEndVoice", "DarkRP_VoiceChatReceiverFinder", stopFindVoice)
    
    


end

local function off(bg) 

end

local function custom_check(bg) 
    return DarkRP ~= nil
end

echat:Module("ChatListeners", on, off, custom_check)



end --IF CLIENT]=])
A("addons/gms_echat/lua/","echat/core/modules/darkrp_overrides.lua",[=[
local format = string.format

-- Nom affiche dans le chat : sans le grade police en tenue BAC (opti_gms_police_rank)
local function ChatNick(ply)
    return ply.JBR_NomAffiche and ply:JBR_NomAffiche() or ply:Nick()
end

--------------------------------
--# REWRITE DARKRP FUNCTIONS #--
--------------------------------
--If you are using a different game mode, don't worry - this code won't cause any errors
local function RewriteDarkRP(bg)
    if not DarkRP then return end

    if echat.config.advert_command["enabled"] then
        DarkRP.declareChatCommand({
            command = "advert",
            description = "Displays an advertisement to everyone in chat.",
            delay = 1.5
        })

        if CLIENT then DarkRP.addChatReceiver("/advert", "advertise", function(ply) return true end) end
    end

    if SERVER then

        --part1: text without access check
        --part2: text with check
        --example of usage:
        -- HalfParse(ply, "[OOC] (superadmin) onexev: ", "text from onexev <clr:blue> text")
        local function HalfParse(ply, part1, part2, inverse)            
            local parsed_tags = echat:ParseText(echat:FinalParse(part1), inverse and ply or nil)
            local parsed_text = echat:ParseText(part2, (not inverse) and ply or nil)
            return table.Add(parsed_tags, parsed_text)
        end

        --https://github.com/FPtje/DarkRP/blob/a3bb21aad0a885b8d87ac5c7da00f772c4e2021f/gamemode/modules/base/sv_util.lua
        function DarkRP.talkToRange(ply, PlayerName, Message, size, default_parse)
            local ents = player.GetHumans()
            local col = team.GetColor(ply:Team())
            local filter = {}

            local plyPos = ply:EyePos()
            local sizeSqr = size * size
        
            for _, v in ipairs(ents) do
                if (v:EyePos():DistToSqr(plyPos) <= sizeSqr) and (v == ply or hook.Run("PlayerCanSeePlayersChat", PlayerName .. ": " .. Message, false, v, ply) ~= false) then
                    table.insert(filter, v)
                end
            end

            if default_parse then
                if Message ~= "" and PlayerName ~= "" then 
                    Message = ": "..Message
                end
                
                local str_without_msg = echat:FinalParse(color_white, PlayerName, Message)
                -- esclib.print("Player " .. ply:Nick() .. " sent message: " .. str_without_msg)
                echat:SendParsedMessageToPlayer(ply, filter, echat:ParseText(str_without_msg), Message)
            else
                local prefix_text = ""
                if PlayerName ~= "" then
                    local expl = string.Explode(" ", PlayerName) --we dont need name, only prefix (ooc / pm etc)
                    prefix_text = expl[1] or ""
                end

                if prefix_text ~= "" and string.StartsWith(ply:Nick() or "", prefix_text) then
                    prefix_text = ""
                else
                    prefix_text = prefix_text.." "
                end

                local str_without_msg = echat:FinalParse(col, prefix_text, ply, color_white, ": ")
                local parsed_tags = echat:ParseText(str_without_msg) --we dont need to parse tags with checks from server
                local parsed_message = echat:ParseText(Message, ply) --parse message with checks
                local result = table.Add(parsed_tags, parsed_message)

                -- esclib.print("Player " .. ply:Nick() .. " sent message: " .. Message)
                echat:SendParsedMessageToPlayer(ply, filter, result, Message)
            end
        end
        
        function DarkRP.talkToPerson(receiver, col1, prefixText, col2, text2, sender)
            if not IsValid(receiver) then return end
            if receiver:IsBot() then return end

            local concatenatedText = (prefixText or "") .. ": " .. (text2 or "")
            
            if sender == receiver or hook.Run("PlayerCanSeePlayersChat", concatenatedText, false, receiver, sender) ~= false then
                sender = sender or Entity(0)
                
                local str_without_msg = echat:FinalParse(col1, prefixText, prefixText != "" and ": " or "", col2 or color_black, text2)
                local result = echat:ParseText(str_without_msg)

                -- esclib.print("Player " .. sender:Nick() .. " sent message to " .. receiver:Nick() .. ": " .. text2)
                echat:SendParsedMessageToPlayer(sender, receiver, result, text2)
            end
        end


        ----------
        --# ME #--
        ----------
        --override default me function
        local function Me(ply, args)
            if args == "" then
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", DarkRP.getPhrase("arguments"), ""))
                return ""
            end
        
            local DoSay = function(text)
                if text == "" then
                    DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", DarkRP.getPhrase("arguments"), ""))
                    return ""
                end
                if GAMEMODE.Config.alltalk then
                    local col = team.GetColor(ply:Team())
                    local name = ChatNick(ply)
                    for _, target in ipairs(player.GetAll()) do
                        DarkRP.talkToPerson(target, col, name .. " " .. text)
                    end
                else
                    local format_str = echat.config.me_command["format"]
                    local text = esclib.text:KeyFormat(format_str, {
                        ["nick"] = ChatNick(ply) or "???",
                        ["text"] = text or "",
                    })
                    DarkRP.talkToRange(ply, "", text, GAMEMODE.Config.meDistance, true)
                end
            end
            return args, DoSay
        end
        if echat.config.me_command["enabled"] then
            DarkRP.defineChatCommand("me", Me, 1.5)
        end

        ----------
        --# PM #--
        ----------
        --override default PM function
        local function PM(ply, args)
            local namepos = string.find(args, " ")
            if not namepos then
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", DarkRP.getPhrase("arguments"), ""))
                return ""
            end
        
            local name = string.sub(args, 1, namepos - 1)
            local msg = string.sub(args, namepos + 1)
        
            if msg == "" then
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", DarkRP.getPhrase("arguments"), ""))
                return ""
            end
        
            local target = DarkRP.findPlayer(name)
            if target == ply then return "" end
        
            if target then
                local col = team.GetColor(ply:Team())
                local pname = ply:Nick()
                local col2 = color_white

                local out_format = echat.config.pm_command["sender"]["format"]
                local in_format = echat.config.pm_command["reciever"]["format"]

                local to_parse = {
                    ["from"] = echat:ParseVararg(ply) or "???",
                    ["to"] = echat:ParseVararg(target) or "???",
                    ["from_nick"] = ChatNick(ply),
                    ["to_nick"] = ChatNick(target),
                }

                local out_text = esclib.text:KeyFormat(out_format, to_parse)
                local in_text = esclib.text:KeyFormat(in_format, to_parse)

                local recievers = player.GetAll()
                echat:SendParsedMessageToPlayer(ply, target, HalfParse(ply, in_text, msg), msg)
                echat:SendParsedMessageToPlayer(ply, ply, HalfParse(ply, out_text, msg), msg)
            else
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("could_not_find", tostring(name)))
            end
        
            return ""
        end
        if echat.config.pm_command["enabled"] then
            DarkRP.defineChatCommand("pm", PM, 1.5)
        end

        -----------
        --# OOC #--
        -----------
        local function OOC(ply, args)
            if not GAMEMODE.Config.ooc then
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("disabled", DarkRP.getPhrase("ooc"), ""))
                return ""
            end

            local rgb_ref = echat.COMMAND_BRACKET_1.."rgb:%d,%d,%d,%d"..echat.COMMAND_BRACKET_2
        
            local DoSay = function(text)
                if text == "" then
                    DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", DarkRP.getPhrase("arguments"), ""))
                    return ""
                end

                local col = team.GetColor(ply:Team())
                team_clr = format(rgb_ref, col.r, col.g, col.b, col.a)

                local tags = esclib.text:KeyFormat(echat.config.ooc_command["format"], {
                    ["jobclr"] = team_clr,
                    ["ply"] = echat:ParseVararg(ply) or "???",
                    ["ply_nick"] = ChatNick(ply),
                    ["steamid"] = ply:SteamID(),
                    ["steamid64"] = ply:SteamID64()
                })

                local recievers = player.GetAll()
                echat:SendParsedMessageToPlayer(ply, recievers, HalfParse(ply, tags, text), text)
            end
            return args, DoSay
        end

        if echat.config.ooc_command["enabled"] then
            DarkRP.defineChatCommand("/", OOC, true, 1.5)
            DarkRP.defineChatCommand("a", OOC, true, 1.5)
            DarkRP.defineChatCommand("ooc", OOC, true, 1.5)
        end


        --------------
        --# ADVERT #--
        --------------
        local function Advert(ply, args)
            if args == "" then
                DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", "argument", ""))
                return ""
            end

            local rgb_ref = echat.COMMAND_BRACKET_1.."rgb:%d,%d,%d,%d"..echat.COMMAND_BRACKET_2

            local DoSay = function(text)
                if text == "" then
                    DarkRP.notify(ply, 1, 4, DarkRP.getPhrase("invalid_x", "argument", ""))
                    return ""
                end

                local col = team.GetColor(ply:Team())
                team_clr = format(rgb_ref, col.r, col.g, col.b, col.a)

                local tags = esclib.text:KeyFormat(echat.config.advert_command["format"], {
                    ["jobclr"] = team_clr,
                    ["ply"] = echat:ParseVararg(ply) or "???",
                    ["ply_nick"] = ChatNick(ply),
                    ["steamid"] = ply:SteamID(),
                    ["steamid64"] = ply:SteamID64()
                })

                local recievers = player.GetAll()
                echat:SendParsedMessageToPlayer(ply, recievers, HalfParse(ply, tags, text), text)
            end
            hook.Call("playerAdverted", nil, ply, args)
            return args, DoSay
        end

        if echat.config.advert_command["enabled"] then
            DarkRP.defineChatCommand("advert", Advert, true, 1.5)
        end
    
    end
end

RewriteDarkRP()]=])
A("addons/gms_echat/lua/","echat/core/modules/game_events.lua",[=[
if SERVER then --only on server

local cfg = echat.config.game_events

----------------------
--# Player connect #--
----------------------
if cfg["player_connect"] and cfg["player_connect"].enable then
    hook.Add("player_connect", "echat.game_event.player_connect", function(data)
        if not data then return end

        local msg = cfg["player_connect"]["format"]
        local formatted_msg = esclib.text:KeyFormat(msg, {
            ["username"] = echat:EscapeParsed(data.name or "Unknown"),
            ["steamid"] = data.networkid or "STEAM_0:0:0",
        })

        local players = player.GetAll()
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)

    end)
    gameevent.Listen( "player_connect" )
end

-------------------------
--# Player disconnect #--
-------------------------
if cfg["player_disconnect"] and cfg["player_disconnect"].enable then
    hook.Add("player_disconnect", "echat.game_event.player_disconnect", function(data)
        if not data then return end

        local msg = cfg["player_disconnect"]["format"]
        local formatted_msg = esclib.text:KeyFormat(msg, {
            ["username"] = echat:EscapeParsed(data.name or "Unknown"),
            ["steamid"] = data.networkid or "STEAM_0:0:0",
            ["reason"] = data.reason or "Unknown"
        })

        local players = player.GetAll()
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)

    end)
    gameevent.Listen( "player_disconnect" )
end

if cfg["server_say"] and cfg["server_say"].enable then
    hook.Add( "player_say", "echat.game_event.player_say", function( data )
        if (not data.userid) or (data.userid != 0) then return end --check if server
        if (not data.text) or (data.text == "") then return end

        local msg = data.text or "???"
        local fmt = cfg["server_say"]["format"]
        local formatted_msg = esclib.text:KeyFormat(fmt, {
            ["text"] = msg,
        })

        local players = player.GetAll()
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)
    end )

    gameevent.Listen( "player_say" )
end


end --IF SERVER



if CLIENT then --ON CLIENT
    
    --Support for say console command
    hook.Add( "player_say", "echat.game_event.player_say", function( data )
        if (not data.userid) then return end
        if (LocalPlayer():UserID() ~= data.userid) then return end
        if (not data.text) or (data.text == "") then return end

        echat:SendMessageToServer(data.text)
    end )
    gameevent.Listen( "player_say" )

end --IF CLIENT
]=])
A("addons/gms_echat/lua/","echat/core/modules/livechat.lua",[=[
if CLIENT then

local function on(bg) 
    local richtext_orig = echat:GetRichtext()
    local bottom_panel = echat:GetBottomPanel()
    if not IsValid(richtext_orig) or not IsValid(bottom_panel) then return end

    local messages = {}
    local clr = echat.addon:GetColors()
    local space_y = echat.addon:GetVar("chat_spacey")


    local chatbox = echat:GetChatbox()
    local px, py, pw, ph = chatbox:GetDockPadding()
    local rich_mar_x, _, _, _ = richtext_orig:GetDockMargin()
    local bot_px, bot_py, bot_pw, bot_ph = bottom_panel:GetDockPadding()

    local base_panel = chatbox:Add("DPanel")
    
    base_panel:SetSize(chatbox:GetWide()-px-pw, chatbox:GetTall())
    base_panel:SetX(px + rich_mar_x)
    base_panel:SetMouseInputEnabled(false)
    base_panel:NoClipping(true)
    base_panel.Paint = nil

    hook.Add("echat.InvalidateLayout", "echat.livechat_updatesize", function(x,y,w,h)
        if not IsValid(base_panel) then hook.Remove("echat.InvalidateLayout", "echat.livechat_updatesize") return end

        local chatbox = echat:GetChatbox()
        local px, py, pw, ph = chatbox:GetDockPadding()

        base_panel:SetSize(chatbox:GetWide()-px-pw, chatbox:GetTall())
    end)

    

    local function UpdatePositions()
        if not IsValid(base_panel) then return end
        local totaly = base_panel:GetTall()-bottom_panel:GetTall()-ph
        for k,pnl in ipairs(messages) do
            if not IsValid(pnl) then 
                table.remove(messages, k)
                continue
            end
            
            local tall = pnl:GetTall()

            pnl:MoveTo(pnl:GetX(), totaly-tall, 0.1, 0, 0.5)

            totaly = totaly - tall
        end
    end

    local function NewMessage(parsed)
        if not echat:IsValid() then return end
        if not IsValid(base_panel) then return end

        local x,y = base_panel:LocalToScreen(0,base_panel:GetTall())

        local messages_len = #messages
        if messages_len >= 10 then
            local pnl = messages[messages_len]
            if IsValid(pnl) then
                pnl:Remove()
            end
        end

        local richtext = vgui.Create("echat.richtext", base_panel)
        richtext:SetVerticalScrollbarEnabled(true)
        richtext:SetW(richtext_orig:GetWide())
        richtext:GetVBar():SetColor(Color(255,255,255,0)) --transparent

        local success = pcall(function()
            echat:ConvertParsedToRichtext(richtext, parsed)
            richtext:NoClipping(true)
            richtext:SetTall(richtext.pnlCanvas.CalculateMaxTall())
        end)

        if not success then
            richtext:Remove() 
            return 
        end

        richtext:SetY(base_panel:GetTall()-py-ph-4)

        function richtext:Close()
            richtext:AlphaTo(0, 0.6, 0, function()
                if not IsValid(richtext) then return end
                richtext:Remove()
            end)
        end

        table.insert(messages, 1, richtext)

        xpcall( 
            timer.Simple, 

            function() --on error
                if not IsValid(richtext) then return end
                richtext:Close()
            end,
            
            echat.addon:GetVar("msg_time") or 6, 
            function()
                if not IsValid(richtext) then return end
                richtext:Close()
            end 
        )

        timer.Simple(0,function()
            UpdatePositions()
        end)

    end

    hook.Add("echat.OnParsedRetrieved", "echat.LiveChatHandler", function(parsed)
        if not echat:IsValid() then return end

        NewMessage(parsed)

    end)

    hook.Add("StartChat", "echat.LiveChatOnOpenChat", function(is_team)
        if not IsValid(base_panel) then return end
        base_panel:Hide()
    end)

    hook.Add("FinishChat", "echat.LiveChatOnCloseChat", function()
        if not IsValid(base_panel) then return end
        base_panel:Show()
    end)
end

local function off(bg) 
    hook.Remove("ChatText", "echat.LiveChatHandler")
    hook.Remove("StartChat", "echat.LiveChatOnOpenChat")
    hook.Remove("FinishChat", "echat.LiveChatOnCloseChat")
    hook.Remove("echat.InvalidateLayout", "echat.livechat_updatesize")
end

local function custom_check(bg) 
    return true
end

echat:Module("LiveChat", on, off, custom_check)

end]=])
A("addons/gms_echat/lua/","echat/core/modules/parser_examples.lua",[=[
if CLIENT then

	echat.addon:AddSettingsTab("parsers_examples", "realm_Client", 10, function(addon, settab, combolist, callback)
	local clr = esclib.addon:GetColors()
	combolist:AddTab( echat.addon:Translate("s_tab_parser_examples"), function(tab_content)

		local scroll = tab_content:Add("esclib.scrollpanel")
		scroll:SetScrollSpeed(15)
		
		local parsers = echat:GetParsers()

		local pnl = scroll:Add("DIconLayout")
		pnl:SetSize(tab_content:GetWide(),tab_content:GetTall())
		local w,h = pnl:GetWide(), pnl:GetTall()

		pnl:SetBorder(w*0.01)
		w = w - pnl:GetBorder()*2

		pnl:SetSpaceY(h*0.02)

		scroll:SetSize(tab_content:GetWide(),tab_content:GetTall()-pnl:GetBorder())

		for name,parser in pairs(parsers) do
			local example = parser.example or parser.uid
			if istable(example) and table.IsSequential(example) then
				example = example[1] or parser.uid
			end
			example = "<"..example.."> Hello world!"

			local parser_pnl = pnl:Add("DPanel")
			function parser_pnl:Paint(w,h)
				draw.RoundedBox(16,0,0,w,h, clr.frame.accent)
				draw.RoundedBox(14,2,2,w-4,h-4, clr.frame.bg)
			end

			local richtext = parser_pnl:Add("echat.richtext")
			richtext:Dock(FILL)
			local mx, my, mw, mh = w*0.015,h*0.03,w*0.015,h*0.03
			richtext:DockMargin(mx,my,mw,mh)

			richtext:SetW(pnl:GetWide())
			richtext:SetHeight(parser_pnl:GetTall())
			richtext:SetVerticalScrollbarEnabled(false)
			richtext:SetMouseInputEnabled(false)

			richtext:InsertColorChange(clr.button.apply.r, clr.button.apply.g, clr.button.apply.b)
			richtext:InsertFontChange(echat:AdaptiveMonoFont("echatmono", 30, 500)) --no need to be adapted
			richtext:AppendText(parser.uid.."\n")

			richtext:InsertFontChange(echat:AdaptiveFont("echat", 16, 500))
			richtext:InsertColorChange(clr.frame.text_gray.r, clr.frame.text_gray.g, clr.frame.text_gray.b)
			richtext:AppendText(parser.description)

			richtext:AppendEmptyLine(12)

			richtext:InsertColorChange(clr.frame.text.r, clr.frame.text.g, clr.frame.text.b)
			richtext:InsertFontChange(echat:AdaptiveFont("echat", 20, 500))
			richtext:AppendText(example)
			richtext:InsertColorChange(clr.button.apply.r, clr.button.apply.g, clr.button.apply.b)
			richtext:AppendText(" -> ")
			richtext:InsertColorChange(clr.frame.text.r, clr.frame.text.g, clr.frame.text.b)
			echat:ConvertParsedToRichtext(richtext, echat:ParseText(example.." "))

			local tall = richtext:GetCanvas():CalculateMaxTall()+my+mh
			parser_pnl:SetSize(w, tall)
		end

		

		return scroll
	end)
end)

end]=])
A("addons/gms_echat/lua/","echat/core/parsers.lua",[=[
local clamp = math.Clamp
local min, max = math.min, math.max
local format = string.format

---------------------------------------
--# USERGROUP CHECKER (from config) #--
---------------------------------------
local function default_checker(ply, parser)
	if not ply then return true end --if server doesnt know msg author then skip check
	local user_group = ply:GetUserGroup()

	if echat.config.rank_parsers[parser["uid"]] then
		return echat.config.rank_parsers[parser["uid"]][user_group]
	else
		return true
	end
end


local function format_time()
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
	local final_str = esclib.text:KeyFormat(echat.config.time_format, {
		["hour"] = format("%02d", hour),
		["minute"] = format("%02d", currentTime.min),
		["second"] = format("%02d", currentTime.sec),
		["hour12"] = format("%02d", hours12),
		["am_pm"] = suffix,
	})

	return final_str
end


----------------
--# RICHTEXT #--
----------------
--This function converts parsed data into richtext functions echat/vgui/echat_richtext.lua
local errorMat = Material("error")
function echat:ConvertParsedToRichtext(richtext, parsed)
	local colors = echat.addon:GetColors()
	
	local clr = Color(255,255,255)
	local stop_shaking = false
	local font_change = nil
	local bg_col_changed = nil

	for _, item in ipairs(parsed) do
		local _type = item.type
		local v = item.value
		
		if _type == "rgb" then
			clr = Color(v.r, v.g, v.b, v.a)
			richtext:InsertColorChange(clr:Unpack())
		elseif _type == "bg_col" then
			bg_col_changed = true
			if not v then
				richtext:InsertBackgroundColorChange(nil)
			else
				richtext:InsertBackgroundColorChange(v.r, v.g, v.b, v.a)
			end
		elseif _type == "text" then
			richtext:AppendText(v)
		elseif _type == "rainbow" then
			richtext:InsertRainbowEffect()
		elseif _type == "separator" then
			richtext:AppendSeparator( )
		elseif _type == "emoji" then
			richtext:AppendEmoji(v)
		elseif _type == "shake" then
			richtext:InsertShakingEffect(v and (clamp(v, 0, 1)) or 0.5)
			stop_shaking = true
		elseif _type == "font" then
			font_change = richtext:GetFont()
			richtext:InsertFontChange(v)
		elseif _type == "adafont" then
			font_change = richtext:GetFont()
			richtext:InsertFontChange(echat:AdaptiveFont("echat", echat.addon:GetVar("base_font_size") or v, 500))
		elseif _type == "adafont_mono" then
			font_change = richtext:GetFont()
			richtext:InsertFontChange(echat:AdaptiveMonoFont("echatmono", echat.addon:GetVar("base_font_size") or v, 500))
		elseif _type == "theme" then
			local clr = colors
			for _, v in ipairs(string.Explode(".", v)) do
				if clr[v] then clr = clr[v] else break end
			end

			if not IsColor(clr) then continue end
			richtext:InsertColorChange(clr.r, clr.g, clr.b, clr.a)
		elseif _type == "time" then
			richtext:AppendText(format_time())
		elseif _type == "link" then
			--copy color
			local clr_copy = table.Copy(clr)
			clr = Color(colors.main.accent.r, colors.main.accent.g, colors.main.accent.b, colors.main.accent.a)
			richtext:InsertColorChange(clr:Unpack())

			richtext:InsertClickable(function()
				gui.OpenURL(v)
			end)
			richtext:AppendText(v)
			richtext:InsertClickable() --remove clickable
			richtext:AppendText("")

			--restore color
			clr = Color(clr_copy:Unpack())
			richtext:InsertColorChange(clr:Unpack())
		elseif _type == "img" then
			local mat = errorMat

			local chatw, chath = chat.GetChatBoxSize()

			local width = min(esclib:AdaptiveSize(v["w"]), chatw-10)
			local height = min(esclib:AdaptiveSize(v["h"]), chath/2-10)

			echat.addon:DownloadMaterial(v["url"], 
				function(mater)
					mat = mater
				end,
				function(errMsg)
					--nothing
				end,
				nil,
				"temp"
			)

			local pnl = vgui.Create("DPanel")
			pnl:SetWide(width)
			pnl:SetHeight(height)
			function pnl:Paint(w,h)
				if mat:IsError() then
					esclib.draw:Border(0,0,w,h,3, colors.main.accent)
					return
				end
				esclib.draw:Material(0,0,w,h,color_white,mat)
			end

			richtext:AppendPanel(pnl)
		end
	end

	--return all back
	if stop_shaking then
		richtext:InsertShakingEffect(0)
	end

	if font_change then
		richtext:InsertFontChange(font_change)
	end

	if bg_col_changed then
		richtext:InsertBackgroundColorChange(nil)
	end
end


local nil_equivalents = {
	["none"] = true,
	["false"] = true,
	["nil"] = true,
	["end"] = true,
	["cancel"] = true,
	["stop"] = true
}

--------------------------
--# REGISTERED PARSERS #--
--------------------------
-- echat:AddParser(
-- 	 unique_name, 
-- 	 encode_func, --to table
-- 	 decode_func, --to string
-- 	 examples, --table or string
-- 	 description, --string
-- 	 custom_check_func, --check for availability
--   icon, --icon material
-- )
--args - command splits args with ":" example: <rgb:10,20,30> -> {1:"rgb", 2:"10,20,30"}

------------------
--# RGB PARSER #--
------------------
local function string_to_color(str)
	local components = {}
	for component in str:gmatch("%d+") do
		table.insert(components, tonumber(component))
	end
	local count = #components

	if count < 3 then return end

	local result = Color(components[1], components[2], components[3], 255)
	if count > 3 then
		result.a = components[4]
	end
	return result
end

local function encode(args) --function itself
	if #args < 2 then return end --nothing to return

	local result = string_to_color(args[2])
	if not result then return end

	return {type="rgb", value=result}
end

local function decode(encoded) --encoded will be {type="rgb", value=result} you need to return string
	return string.format("%s:%d,%d,%d,%d", encoded.type, encoded.value.r, encoded.value.g, encoded.value.b, encoded.value.a)
end

local examples = {"rgb:255,0,0", "rgb:10,10,255,140"}
local description = echat.addon:Translate("rgb_hint") --description of hint in chat
local custom_check = default_checker

echat:AddParser("rgb", encode, decode, examples, description, custom_check, echat:GetEmoji("art")) --add parser to addon



------------------
--# CLR PARSER #--
------------------
local clr_examples = {}
for k,_ in pairs(echat.config.pallete) do
	table.insert(clr_examples, "clr:"..k)
end
echat:AddParser(
	"clr", 

	function(args) 
		if #args < 2 then return end --nothing to return
		if not echat.config.pallete[args[2]] then return end --not in pallete
		return {type="rgb", value=echat.config.pallete[args[2]]} --NOTE: we using other parser type. Will be used decoder from rgb parser
	end, 

	function(encoded) return "" end, --as we use type rgb(other parser) we dont need to specify decoder

	clr_examples, 
	echat.addon:Translate("clr_hint"), 
	default_checker,
	echat:GetEmoji("sparkles")
)


--------------------------
--# THEME COLOR PARSER #--
--------------------------

local theme_examples = {}
if CLIENT then --only on client
	local theme = echat.addon:GetCurrentSkin()
	for _,theme_tab in ipairs(table.GetKeys(theme["colors"])) do
		if theme_tab == "default" then continue end --skip

		for _,theme_clr in ipairs(table.GetKeys(theme["colors"][theme_tab])) do
			local clr = theme["colors"][theme_tab][theme_clr]
			if not IsColor(clr) then continue end

			table.insert(theme_examples, string.format("theme:%s.%s", theme_tab, theme_clr))
		end
	end
end

echat:AddParser(
	"theme", 

	function(args)
		if #args < 2 then return end --nothing to return

		return {type="theme", value=string.format("%s.%s", args[2], args[3])}
	end, 

	function(encoded) 
		return string.format("%s:%s", encoded.type, encoded.value)
	end,

	theme_examples, 
	echat.addon:Translate("clr_hint"), 
	default_checker,
	echat:GetEmoji("fleur_de_lis")
)



-------------------------------
--# BACKGROUND COLOR PARSER #--
-------------------------------
local function encode(args)
	if #args < 2 then return end

	if nil_equivalents[args[2] or ""] then return {type="bg_col", value=nil} end --end background color

	local result = string_to_color(args[2])
	if not result then return end

	return {type="bg_col", value=result}
end

local function decode(encoded)
	return string.format("%s:%d,%d,%d,%d", encoded.type, encoded.value.r, encoded.value.g, encoded.value.b, encoded.value.a)
end

local examples = {"bg_col:255,0,0", "bg_col:none"}
local description = echat.addon:Translate("rgb_hint") --description of hint in chat
local custom_check = default_checker

echat:AddParser("bg_col", encode, decode, examples, description, custom_check, echat:GetEmoji("globe_with_meridians")) --add parser to addon


-------------------
--# FONT PARSER #--
-------------------
--generate examples
local all_fonts = echat:GetFonts()
local allowed_fonts = {}
local font_examples = {} 
for k,v in ipairs(all_fonts) do
	allowed_fonts[v] = true
	table.insert(font_examples, "font:"..v)
end

local function font_decoder(encoded)
	return string.format("%s:%s", encoded.type, encoded.value)
end

--add parser
echat:AddParser(
	"font", 

	function(args)
		if #args < 2 then return end
		if not allowed_fonts[args[2]] then return end 
		return {type="font", value=args[2]}
	end, 

	font_decoder,

	font_examples, 
	echat.addon:Translate("font_hint"), 
	default_checker,
	echat:GetEmoji("abc")
)

local function adaptive_encode(args)
	return {type=args[1], value=args[2]}
end

--adaptive font
echat:AddParser(
	"adafont", 
	adaptive_encode,
	font_decoder,
	{"adafont"}, 
	echat.addon:Translate("font_hint"), 
	default_checker,
	echat:GetEmoji("abc")
)

--adaptive monofont
echat:AddParser(
	"adafont_mono", 
	adaptive_encode,
	font_decoder,
	{"adafont_mono"}, 
	echat.addon:Translate("font_hint"), 
	default_checker,
	echat:GetEmoji("abc")
)






----------------------
--# LINE SEPARATOR #--
----------------------
echat:AddParser(
	"separator", 

	function(args) 
		return {type="separator", value=args[2]}
	end,

	function(encoded)
		return encoded.type --will be <separator>
	end,

	{"separator"}, 
	echat.addon:Translate("separator_hint"), 
	default_checker,
	echat:GetEmoji("construction")
)


----------------------
--# RAINBOW EFFECT #--
----------------------
echat:AddParser(
	"rainbow", 

	function(args) 
		return {type="rainbow"}
	end,

	function(encoded)
		return encoded.type
	end,

	{"rainbow"}, --examples
	echat.addon:Translate("rainbow_hint"), 
	default_checker,
	echat:GetEmoji("rainbow_flag") --icon
)


--------------------
--# SHAKE EFFECT #--
--------------------
echat:AddParser(
	"shake", 

	function(args)
		if nil_equivalents[args[2] or ""] then return {type="shake", value=0} end --end shake effect

		if not tonumber(args[2]) then return end

		return {type="shake", value=args[2]}
	end,

	function(encoded)
		return string.format("%s:%f",encoded.type,encoded.value)
	end,
	
	{"shake:0.5", "shake:none"}, 
	echat.addon:Translate("shaking_hint"), 
	default_checker,
	echat:GetEmoji("zap") --icon
)


-------------------------
--# LOCAL TIME PARSER #--
-------------------------
echat:AddParser(
	"time", 

	function(args) 
		return {type="time"}
	end,

	function(encoded)
		return encoded.type --will be <separator>
	end,

	{"time"}, 
	"", 
	default_checker,
	echat:GetEmoji("date")
)


-------------------
--# LINK PARSER #--
-------------------
echat:AddParser(
	"link", 

	function(args)
		local args_copy = table.Copy(args)
		table.remove(args_copy, 1)
		local url = table.concat(args_copy, ":")
		if string.StartsWith(url, "http://") or string.StartsWith(url, "https://")  then
			return {type="link", value=url}
		end
	end,

	function(encoded)
		return encoded.type
	end,

	{"link:https://"}, 
	"", 
	default_checker,
	echat:GetEmoji("link")
)

--------------------
--# IMAGE PARSER #--
--------------------
echat:AddParser(
	"img", 

	function(args)
		local args_copy = table.Copy(args)
		table.remove(args_copy, 1)

		local width = args_copy[1]
		local height = args_copy[2]
		table.remove(args_copy, 2)
		table.remove(args_copy, 1)
		
		local url = table.concat(args_copy, ":")
		if string.StartsWith(url, "http://") or string.StartsWith(url, "https://")  then
			return {type="img", value={w=max(width, 30), h=max(height, 30), url=url}}
		end
	end,

	function(encoded)
		return encoded.type
	end,

	{"img:100:100:https://"}, 
	"", 
	default_checker,
	echat:GetEmoji("link")
)]=])
A("addons/gms_echat/lua/","echat/core/tools/auto_complete.lua",[=[
-----------------------------
/// AUTO COMPLETE HELPERS ///
-----------------------------
--suggestions must return as {}
--offset is the number by which the command will be shifted. (Useful if you are replacing some character with your sentence.
--example: return {{text="hello" , offset = 0, type = "anything here"}, {text="hello2" , offset = 0, type = "anything here"}}

echat.auto_complete = echat.auto_complete or {}

function echat:AddAutoComplete(uid, func)
	if echat.config.autocompleters[uid] ~= false then --nil == true. except only false
		echat.auto_complete[uid] = func
	end
end

--example: echat:AddCommandHelper("/ooc") --single command
function echat:AddCommandHelper(command_text)
	local fn = function(text)
		if string.find(text, "/", 1, true) ~= 1 then return nil end
    	if (string.find(command_text, text, 1, true) ~= nil) && not string.find(text, command_text, 1, true) then
			return {{text=command_text}}
		end
		return nil
	end
	self:AddAutoComplete(command_text,fn)
end]=])
A("addons/gms_echat/lua/","echat/core/tools/fonts.lua",[=[
local floor = math.floor

--Register font here

echat.font = "Inter" --name from font file
echat.monofont = "Roboto Mono" --name from font file

local current_fontname = "echat"
echat.fonts = echat.fonts or {}
echat.font_exist = echat.font_exist or {}

function echat:GetFonts()
    return echat.fonts
end

local function register_fontname(name)
    if CLIENT then esclib:SetFontName(name) end
    current_fontname = name
end

local function register_font(size, weight)
    if CLIENT then esclib:Font(size,weight) end --register font on client. Font will not be registered if exists
    local name = "es_"..current_fontname.."_"..size.."_"..weight
    if not echat.font_exist[name] then
        table.insert(echat.fonts, name)
        echat.font_exist[name] = true
    end
    return name
end

local function set_font(name) --does nothing on server
    if CLIENT then return esclib:SetFont(name) end
end

function echat:AdaptiveSize(base_size, screen_base)
	local base_size = base_size or 18
	local base_scrh = screen_base or 1080
	local dif = ScrH() / base_scrh

	return floor(base_size * dif)+1
end

function echat:AdaptiveFont(name, base_size, weight)
    register_fontname(name)
    set_font(echat.font)
    return register_font(echat:AdaptiveSize(base_size), weight)
end

function echat:AdaptiveMonoFont(name, base_size, weight)
    register_fontname(name)
    set_font(echat.monofont)
    return register_font(echat:AdaptiveSize(base_size), weight)
end

-------------
--- FONTS ---
-------------
--static fonts for <font> modifier
register_fontname("echat")
set_font(echat.font)
register_font(12,500) --"es_echat_12_500"
register_font(14,500)
register_font(16,500)
register_font(18,500)
register_font(20,500)
register_font(30,500)

register_fontname("echatmono")
set_font(echat.monofont)
register_font(12,500) --"es_echatmono_12_500"
register_font(14,500)
register_font(16,500)
register_font(18,500)
register_font(20,500)
register_font(30,500)]=])
A("addons/gms_echat/lua/","echat/core/tools/module_loader.lua",[=[
-----------------
/// CHATMODES ///
-----------------
echat.chat_modes = echat.chat_modes or {}

function echat:AddChatMode(name, prefix)
	echat.chat_modes[name] = prefix
end
--echat:AddChatMode("Admin", "@")



---------------
/// MODULES ///
---------------
echat.Modules = echat.Modules or {}
function echat:Module(uid,enable_func,close_func,custom_check,refresh_once)
	local restart = false
	if self.Modules[uid] then restart = true end 
	self.Modules[uid] = {
		["enable"] = enable_func,
		["close"] = close_func,
		["custom_check"] = custom_check,
		["enabled"] = false,
		["refresh_once"] = refresh_once
	}
	if restart then self:Restart() end
end

function echat:GetModules()
	return self.Modules
end

function echat:LoadModule(uid,...)
	local v = self.Modules[uid]
	if not v then return end

	local new_enabled = true
	if v["custom_check"] then
		new_enabled = v["custom_check"]()
	end

	local is_enabled = v["enabled"]
	if is_enabled == new_enabled then
		if not v["refresh_once"] and new_enabled then v["enable"](...) end
		return
	else
		if new_enabled then
			v["enable"](...)
		else
			v["close"](...)
		end
	end

	v["enabled"] = new_enabled
end

function echat:LoadModules(...)
	for uid,_ in pairs(self.Modules) do
		self:LoadModule(uid,...)
	end
end]=])
A("addons/gms_echat/lua/","echat/core/tools/parsers_core.lua",[=[
local PLAYER_META = FindMetaTable("Player")

local clr_white = Color(255,255,255)
function PLAYER_META:ChatPrint(text)
    msg = echat:FinalParse(clr_white, text)

	if SERVER then
		echat:SendMessageToPlayer(nil, self, msg)
	else
		echat:AddParsedText( echat:ParseText(msg) )
	end
end

echat.old_print_msg = echat.old_print_msg or PLAYER_META.PrintMessage
function PLAYER_META:PrintMessage(mtype, msg)
	if mtype == HUD_PRINTTALK then
		if SERVER then
			echat:SendMessageToPlayer(nil, self, msg)
		else
			echat:AddParsedText( echat:ParseText(msg) )
		end
	end

	if isfunction(echat.old_print_msg) then echat.old_print_msg(self, mtype, msg) end
end

function PLAYER_META:IsTyping()
	return self:GetNWBool("echat.IsTyping", false)
end

if CLIENT then
	hook.Add("StartChat", "echat.start_istyping", function()
		net.Start("echat.toggle_chat")
			net.WriteBool(true)
		net.SendToServer()
	end)

	hook.Add("FinishChat", "echat.finish_istyping", function()
		net.Start("echat.toggle_chat")
			net.WriteBool(false)
		net.SendToServer()
	end)
end


if SERVER then
	echat.old_print_msg_all = echat.old_print_msg_all or PrintMessage
	function PrintMessage(mtype, msg)
		if mtype == HUD_PRINTTALK then
			echat:SendMessageToPlayer(nil, player.GetAll(), msg)
		end

		if isfunction(echat.old_print_msg_all) then echat.old_print_msg_all(mtype, msg) end
	end
end

local max = math.max
local min = math.min
local getkeys = table.GetKeys
local format = string.format

--------------------------
--# Parsers definition #--
--------------------------
echat.parsers = echat.parsers or {}
--if parser return None then command will not work
function echat:AddParser(
	uid, 
	encode_fn, 
	decode_fn, 
	example, 
	description, 
	custom_check, 
	icon
)
	echat.parsers[uid] = {uid=uid, encode_fn=encode_fn, decode_fn=decode_fn, example=example, description=description, custom_check=custom_check, icon=icon}
end

function echat:GetParser(uid)
	return echat.parsers[uid]
end

function echat:GetParsers()
	return echat.parsers
end

function echat:GetParserList()
	return getkeys(echat.parsers)
end


--------------------------
--# EMOJI USEFUL FUNCS #--
--------------------------
local errormat = Material("error")
function echat:GetEmoji(uid)
	return echat.EmojiMaterials[uid] or errormat
end

function echat:GetEmojiList()
	return getkeys(echat.EmojiMaterials)
end

function echat:GetEmojiTable()
	return echat.EmojiMaterials
end


echat.COMMAND_BRACKET_1 = "<"
echat.COMMAND_BRACKET_2 = ">"
echat.ESCAPE_CHAR = "\\"


--------------------
--# TEXT PARSERS #--
--------------------

--converts usual chat.AddText to string
function echat:ParseVararg(...)
	local args = {...}
	local parsed_str = ""

	local rgb_ref = echat.COMMAND_BRACKET_1.."rgb:%d,%d,%d,%d"..echat.COMMAND_BRACKET_2

	for k, v in ipairs(args) do
		if type(v) == "table" then --if color
			if not (isnumber(v.r) and isnumber(v.g) and isnumber(v.b) and isnumber(v.a)) then
				continue 
			end
			parsed_str = parsed_str..(format(rgb_ref, v.r, v.g, v.b, v.a))
		elseif type(v) == "string" then --if text
			if v == "" then continue end
			parsed_str = parsed_str..v
		elseif IsValid(v) and v:IsPlayer() then

			local team_clr = team.GetColor(v:Team()) or color_white
			local rank = v:GetUserGroup() or "???"
			-- VIP à part du grade SAM (addon sunseteasy_vip, 14/12/2026) : le tag VIP pour un joueur ; le staff garde le sien
			if not echat.config.rank_formats[rank] and SunsetVIP then rank = SunsetVIP.Cle(v, echat.config.rank_formats) end
			local format_str = echat.config.rank_formats["__default__"]
			
			--format by rank
			if echat.config.rank_formats[rank] then format_str = echat.config.rank_formats[rank] end

			--format by steamid
			local steam64 = v:SteamID64() or "???"
			if echat.config.rank_formats[steam64] then format_str = echat.config.rank_formats[steam64] end

			

			-- Tenue BAC : nom sans le grade police (opti_gms_police_rank)
			local nick = v.JBR_NomAffiche and v:JBR_NomAffiche() or v:Nick()
			nick = nick ~= "" and nick or v:SteamName()
			nick = echat:EscapeParsed(nick)

			format_str = esclib.text:KeyFormat(format_str, {
				["rank"] = rank,
				["nick"] = nick,
				["job_color"] = format(rgb_ref, team_clr.r, team_clr.g, team_clr.b, team_clr.a),
				["steamid"] = v:SteamID(),
				["steamid64"] = v:SteamID64(),
			})

			parsed_str = parsed_str..format_str
		else
			parsed_str = parsed_str..tostring(v)
		end 
	end

	return parsed_str or ""
end

function echat:FinalParse(...)
	local vararg_parsed = echat:ParseVararg(...)

	local final_str = esclib.text:KeyFormat(echat.config.message_format, {
		["message"] = vararg_parsed,
	})

	return final_str
end


function echat:ParseCmd(txt, ply)
	if txt == "" then 
		return {type="text", value=echat.COMMAND_BRACKET_1..txt..echat.COMMAND_BRACKET_2}
	end 

	local delimiter = ":"
	local cmd_args = {}
	

	for substring in txt:gmatch("[^" .. delimiter .. "]+") do
		table.insert(cmd_args, substring)
	end

	--first cmd always should be command
	if #cmd_args < 1 then
		return {type="text", value=echat.COMMAND_BRACKET_1..txt..echat.COMMAND_BRACKET_2}
	else
		local command = cmd_args[1]
		local parser = echat:GetParser(command)
		if istable(parser) then
			if isfunction(parser.custom_check) and SERVER then
				if not parser.custom_check(ply, parser) then --custom check definition
					return {type="text", value=echat.COMMAND_BRACKET_1..txt..echat.COMMAND_BRACKET_2}
				end
			end

			local result = parser.encode_fn(cmd_args)

			if not result or result == "" then --if no finded
				return {type="text", value=echat.COMMAND_BRACKET_1..txt..echat.COMMAND_BRACKET_2}
			end
			
			return result
		else
			return {type="text", value=echat.COMMAND_BRACKET_1..txt..echat.COMMAND_BRACKET_2}
		end
	end

	--if nothing found return none
	return
end


function echat:ParseText(txt, ply)
	if not txt then return end

	if echat.config.multiline then
        txt = string.Replace(txt, "\\n", "\n")
    else
        txt = string.Replace(txt, "\n", "")
        txt = string.Replace(txt, "\\n", "")
    end

	local result = {}

	local prev_ind = -1
	local prev_char = ""
	local bracket_match = esclib.text:MatchSplit(txt, "<(.-)>")
	for k,v in ipairs(bracket_match) do
		if v.matched then
			if prev_char == echat.ESCAPE_CHAR then
				local val = result[prev_ind+1]
				if val and val.type == "text" then
					val.value = string.TrimRight(val.value, "\\")
				end
				table.insert(result, {type = "text", value = v.value})
			else
				local parsed_result = self:ParseCmd(string.gsub(v.value, "["..echat.COMMAND_BRACKET_1..echat.COMMAND_BRACKET_2.."]", ""), ply)
				table.insert(result, parsed_result)
				prev_char = ""
				prev_ind = -1
			end
		else
			local emoji_match = esclib.text:MatchSplit(v.value, ":([%w_]+):")

			for k,v in ipairs(emoji_match) do
				if v.matched then
					if prev_char == echat.ESCAPE_CHAR then
						local val = result[prev_ind+1]
						if val and val.type == "text" then
							val.value = string.TrimRight(val.value, "\\")
						end
						table.insert(result, {type = "text", value = v.value})
					else
						table.insert(result, {type = "emoji", value = string.Replace(v.value, ":", "")})
						prev_char = ""
						prev_ind = -1
					end
				else
					local text = v.value
					prev_char = string.sub(text, -1)
					prev_ind = #result
					table.insert(result, {type = "text", value = text})
				end
			end
		end
	end

	return result
end

function echat:ParsedToText(parsed)
	local text = ""

	for _, item in ipairs(parsed) do
		local _type = item.type
		local parser = self:GetParser(_type)

		local value = tostring(item.value or "")
		if parser then 
			value = format("%s%s%s", echat.COMMAND_BRACKET_1, parser.decode_fn(item), echat.COMMAND_BRACKET_2)
		end
		
		text = text .. value
	end

	return text
end

function echat:EscapeParsed(text)
	--command brackets
	local text = string.Replace(text, echat.COMMAND_BRACKET_1, echat.ESCAPE_CHAR..echat.COMMAND_BRACKET_1)

	--emojies
	-- SUNSET PERF 22/12/2026 : sans ":" aucun ":nom:" possible, les 205 remplacements ne servent a rien
	if not string.find(text, ":", 1, true) then return text end
	for _,emoj_name in ipairs(echat:GetEmojiList()) do
		text = string.Replace(text, format(":%s:", emoj_name), format("\\:%s:", emoj_name))
	end
	return text
end

-----------------------
--# VARIABLE PARSER #--
-----------------------
local VARIABLE_PARSE_META = {}

function VARIABLE_PARSE_META:Init()
	self.data = {}
	self:AddText(nil, echat:FinalParse("")) --add time, and fonts to message
end

function VARIABLE_PARSE_META:AddText(ply, text)
    table.insert(self.data, {["text"] = text, ["ply"] = ply})
    return self
end

function VARIABLE_PARSE_META:AddVararg(ply, ...)
	self:AddText(ply, echat:ParseVararg(...))
    return self
end

function VARIABLE_PARSE_META:AddNonParsedText(text)
	table.insert(self.data, {["text"] = text, ["noparse"] = true})
end

function VARIABLE_PARSE_META:AddNonParsedVararg(...)
	self:AddNonParsedText(echat:ParseVararg(...))
    return self
end

VARIABLE_PARSE_META.__index = VARIABLE_PARSE_META

--returns parsed info
function VARIABLE_PARSE_META:Parse()
    local result = {}
    for k,v in ipairs(self.data) do
		if v.noparse then
			table.Add(result, {["type"] = "text", ["value"] = v.text})
		else
        	table.Add(result, echat:ParseText(v.text, v.ply))
		end
    end
    return result
end

-- === EXAMPLE ===
-- local parser = echat:NewVariableParser()
-- parser:AddVararg(nil, "<clr:green>[OOC] ", ply, color_white, ":") --no check for player (nil)
-- parser:AddVararg(ply, text) --protected (uses RBAC)
-- local parsed_data = parser:Parse()
-- ===============
function echat:NewVariableParser()
    local parse_meta = {}
    setmetatable(parse_meta, VARIABLE_PARSE_META)
	parse_meta:Init()
    return parse_meta
end]=])

