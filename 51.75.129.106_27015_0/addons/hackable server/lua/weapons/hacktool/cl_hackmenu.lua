-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/cl_hackmenu.lua
local options = include("cl_hackmenuoptions.lua")

options = options or {}
local tr = hacktoolTranslate.Translate

local function fixLen(s,l)
	s=tostring(s)
	while string.len(s) < l do
		s='0'..s
	end
	return s
end

local Panel = {}

local function drawOutlinedBox( cx, cy, w, h, thickness)
	for i=0, thickness - 1 do
		local ww,hh = w - i-i, h - i-i 
		surface.DrawOutlinedRect( cx - ww/2, cy - hh/2, ww, hh )
	end
end

local col_brightgreen = Color(0,190,0,255)
local col_darkgreen = Color(0,80,0,255)
local col_panelBorder = Color(34,48,77)


function Panel:onEnter()

	local pt = nil
	if self.options.type == "input" then
		self.textEntry:SetKeyboardInputEnabled(false)
		pt = self.options.onclick and self.options.onclick((self.textEntry:GetText() == "") and self.textEntry.placeholder or self.textEntry:GetText())
	elseif self.options.type == "list" and #self.options > 0 then
		pt = self.options[self.options.sel+1].onclick and self.options[self.options.sel+1].onclick()
	else
		pt = nil
	end
	if pt then
		if self.options.type == "list" then
			self.parentOptions[#self.parentOptions + 1] = self.options
		end
	else
		if #self.parentOptions > 0 then
			self.options = self.parentOptions[1]
			self.parentOptions = {}
		end
		return
	end
	if pt.type == "list" then
		self.options = pt
		self.options.sel = 0
	elseif pt.type == "note" then
		self.options = pt
	elseif pt.type == "input" then
		if self.options.type ~= "input" then
--			self.parentOptions[#self.parentOptions + 1] = self.options
		end
		self.options = pt
		self.inputTitle = tr(pt.text)
		self.textEntry:MakePopup()
		self.textEntry:SetNumeric(pt.numberOnly == true)
		self.textEntry:SetMouseInputEnabled(false)
		self.textEntry:SetText('')
		self.textEntry.placeholder = tr(pt.value)
	end
end

function Panel:Init()

	self.drawToScreen = true

	self.options = {text = "Main menu", type = "list", sel = 0}

	for k,v in ipairs(options) do
		if hackMenuSettings[v.id].enabled:GetBool() then
			self.options[#(self.options) + 1] = v
		end
	end

	self.parentOptions = {}

	self.h = ScrH()*0.6
	self.w = self.h*1.5

	self:SetSize(self.w, self.h)
	self:SetPos((ScrW()-self.w)/2,(ScrH() - self.h)/2)

	self:NoClipping(true)


	self.textEntry = vgui.Create("DTextEntry", self)
	self.textEntry:SetFont(hacktoolMats.font11)
	local w,h = hacktoolMats.panelRt:Width(), hacktoolMats.panelRt:Height()
	self.textEntry:SetSize(w*0.7, h*0.1)
	self.textEntry:SetPos(w*0.15, h/2)
	self.textEntry:SetPaintedManually( true )
	self.textEntry:SetTextColor(col_brightgreen)
	self.textEntry:SetPlaceholderColor(col_darkgreen)

	self.textEntry.Paint = function(self,w,h)
		surface.DisableClipping( false )
		drawOutlinedBox( w/2, h/2, w, h, 5)
		self:DrawTextEntryText(self:GetTextColor(), col_darkgreen, col_brightgreen)
		if self:GetText() == "" then
			surface.SetTextColor(self:GetPlaceholderColor())
			surface.SetFont(self:GetFont())
			surface.SetTextPos(0,5)
			surface.DrawText(self.placeholder or "")
		end
	end

	self:SetUpBindings()
end

function Panel:SetTimeout()
end

function Panel:SetUpBindings()
	local nextTime = SysTime()+0.4
	local lastKey = nil
	hook.Add("PlayerButtonDown", "Hacking1", function(ply, key)
		if SysTime() < nextTime or not IsFirstTimePredicted() then return end
		nextTime = SysTime()+0.4
		local flag = true
		if key == KEY_ENTER or key == MOUSE_LEFT then
			self:onEnter()
		elseif key == KEY_UP and self.options.type == "list" then
			self.options.sel = self.options.sel == 0 and #self.options - 1 or self.options.sel - 1
		elseif key == KEY_DOWN and self.options.type == "list" then
			self.options.sel = (self.options.sel + 1) % #self.options
		else
			flag = false
		end
		if flag then
			lastKey = key
		end
	end)

	hook.Add("PlayerButtonUp", "Hacking1", function(ply, key)
		if lastKey == key and SysTime() < nextTime then
			nextTime = SysTime()+0.02
			lastKey = nil
		end
	end)

	local parentPanel = self
	function self.textEntry:OnEnter()
		if SysTime() < nextTime then return end
		nextTime = SysTime()+0.2		
		parentPanel:onEnter()
	end

	local bbind = {"UPARROW","DOWNARROW","MOUSE1","MOUSE2","MWHEELDOWN","MWHEELUP"}

	hook.Add("PlayerBindPress","Hacking2", function(ply, bind, pressed)
		bind = input.LookupBinding(bind)
		if pressed then
			if bind == "MWHEELDOWN" and self.options.type == "list" then
				self.options.sel = (self.options.sel + 1) % #self.options
				self.doBeep('tick',0.2)
			elseif bind == "MWHEELUP" and self.options.type == "list" then
				self.options.sel = self.options.sel == 0 and #self.options - 1 or self.options.sel - 1
				self.doBeep('tick',0.2)
			elseif bind == "MOUSE2" then
				if self.options.type == "input" then
					self.textEntry:SetKeyboardInputEnabled(false)
				end
				if #self.parentOptions > 0 then
					if self.options.type == "note" then
						self.options = self.parentOptions[1]
						self.parentOptions = {}
					else
						self.options = self.parentOptions[#self.parentOptions]
						self.parentOptions[#self.parentOptions] = nil
					end
				else
					return
				end
			end
			for i=1,#bbind do
				if bbind[i] == bind then
					return true
				end
			end
		end
	end,-1)
end

local gradient_u = Material("vgui/gradient-u")
local gradient_d = Material("vgui/gradient-d")

function Panel:OnRemove()
	timer.Remove('hackingPanel_timeout')
	hook.Remove("PlayerBindPress","Hacking2")
	hook.Remove("PlayerButtonDown", "Hacking1")
	hook.Remove("PlayerButtonUp", "Hacking1")
end

local shorterTexts = {}
local function fitText(text,w)
	if shorterTexts[text] ~= nil then
		return shorterTexts[text]
	end
	local originText = text
	local ass = 500
	local flag = false
	local len = text:len() - 1
	while ass > 0 do
		ass = ass - 1
		local tx,ty = surface.GetTextSize(text)
		if tx > w then
			text = string.sub(text,1,len).."..."
			len = len - 1
			flag = true
		else
			if flag then
				shorterTexts[originText] = text
			end
			return text
		end
	end
end

function Panel:DrawOnRt(rt)
	local w, h = rt:Width(), rt:Height()

	render.PushRenderTarget(rt, 0, 0, w, h)
	cam.Start2D()

	surface.SetDrawColor(0,0,0,255)
	surface.DrawRect( 0, 0, w, h )

	surface.SetDrawColor(col_brightgreen)

	surface.SetFont(hacktoolMats.font11)
	surface.SetTextColor(col_brightgreen)

	if self.options.type == "list" and #self.options > 0 then
		for i=-3,3 do
			local hh = h * (0.5 + 0.14*i)
			if i == 0 then 
				surface.SetTextColor(col_brightgreen)
				surface.SetDrawColor(col_brightgreen)
			else
				surface.SetTextColor(col_darkgreen)
				surface.SetDrawColor(col_darkgreen)
			end
			drawOutlinedBox(w/2, hh, w*0.7+h*0.01, h*0.1, h*0.005)
			surface.SetTextPos(w*(0.5-0.33), hh-h*0.04)
			local text = fitText(self.options[(i+self.options.sel)%(#self.options) + 1].text,w*0.68)
			surface.DrawText(tr(text))
		end

	elseif self.options.type == "input" then
		surface.SetFont(hacktoolMats.font11)
		surface.SetTextColor(col_brightgreen)
		surface.SetTextPos( w*0.15, h*0.4)
		surface.DrawText(tr(self.inputTitle))
		self.textEntry:PaintManual()
	elseif self.options.type == "note" then
		surface.SetTextColor(self.options.color or col_brightgreen)
		local tw,th = surface.GetTextSize(tr(self.options.text))
		surface.SetTextPos((w - tw)*0.5,(h - th)*0.5)
		surface.DrawText(tr(self.options.text))
	end

	--draw gradients
	surface.SetDrawColor(0,0,0)
	surface.DrawRect(0, 0, w, h*(0.2))
	surface.SetMaterial(gradient_u)
	surface.DrawTexturedRect(0,h*0.2,w,h*0.1)

	surface.DrawRect(0, h*0.8, w, h*0.2)
	surface.SetMaterial(gradient_d)
	surface.DrawTexturedRect(0,h*0.7,w,h*0.1)

	surface.SetTextColor(col_brightgreen)
	surface.SetFont(hacktoolMats.font12)
	local text = string.format( tr("Success chance")..": %G%%", math.Round(self.swep:GetHackingEnt():GetHackChance()*100))
	local tw,th = surface.GetTextSize(text)
	surface.SetTextPos(w*0.9-tw,h*0.1)
	surface.DrawText(text)

	cam.End2D()
	render.PopRenderTarget()
	return rt
end

local bgMatUnilit = Material("models/weapons/hacktool/hacktool_mon_unilit")

function Panel:Paint()

	local noerr, text = pcall(self.DrawOnRt, self, hacktoolMats.panelRt)

	if not noerr then
		cam.End2D()
		render.PopRenderTarget()
		print("Render error:",text)
	end
	hacktoolMats.panelMat:SetTexture('$basetexture', hacktoolMats.panelRt)

	if self.drawToScreen then
		draw.RoundedBox( 8, 0, 0, self.w, self.h, col_panelBorder)
		surface.SetMaterial(hacktoolMats.panelMat)
		surface.DrawTexturedRect( self.w*0.013, self.h*0.075, self.w*0.974, self.h*0.912 )		
	end

	local w,h = hacktoolMats.vmatrt:Width(),hacktoolMats.vmatrt:Height()

	render.PushRenderTarget(hacktoolMats.vmatrt)
	cam.Start2D()
		render.ClearDepth()
		render.OverrideBlend( true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD )

		surface.SetDrawColor( 255, 255, 255, 255 )

		surface.SetMaterial(bgMatUnilit)
		surface.DrawTexturedRect(0,0,w,h)


		surface.SetMaterial(hacktoolMats.panelMat)
		render.OverrideBlend( true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD )

		surface.DrawTexturedRectRotated(w/2,h/2,996/1024*w,656/1024*h,180)
		render.OverrideBlend( false )

	cam.End2D()
	render.PopRenderTarget()

	hacktoolMats.vmmat:SetTexture('$basetexture', hacktoolMats.vmatrt)

end
vgui.Register("HackMenu0", Panel, "DPanel")
