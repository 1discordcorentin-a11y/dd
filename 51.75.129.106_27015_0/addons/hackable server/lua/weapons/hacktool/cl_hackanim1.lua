-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/cl_hackanim1.lua
local function fixLen(s,l)
	s=tostring(s)
	while string.len(s) < l do
		s='0'..s
	end
	return s
end

local Panel = {}

function Panel:SetUp()
	self.ips = {}
	for i=1,80 do
		self.ips[i]=fixLen(math.floor(self.random()*99+1),2)
	end

	local id = math.ceil(self.random() * 80)

	self.rightip = tostring(self.ips[(id-1)%80+1])..'.'..self.ips[(id-0)%80+1]..'.'..self.ips[(id+1)%80+1]..'.'..self.ips[(id+2)%80+1]

	timer.Create('hackingPanel_shift', 2, 0, function()
		local fst = self.ips[1]
		for i=2,#self.ips do
			self.ips[i-1] = self.ips[i]
		end
		self.ips[#self.ips] = fst
	end)

	self.pos = math.ceil(self.random() * 80)
end

function Panel:Init()
	self.h = ScrH()*0.6
	self.w = self.h*1.5

	self.drawToScreen = false

	self.pos = 1
	self.attempts = 5

	self:SetSize(self.w, self.h)
	self:SetPos((ScrW()-self.w)/2,(ScrH() - self.h)/2)

	self:NoClipping(true)
	self:SetUpBindings()
end

function Panel:SetTimeout(timeStart, timeEnd)
	self.timeStart = timeStart
	self.timeEnd = timeEnd
	timer.Create('hackingPanel_timeout', self.timeEnd - self.timeStart, 1, function() 
		self.OnTimeOut()
	end)
end

function Panel:CheckIp()
	local id = self.pos
	return self.rightip == (tostring(self.ips[(id-1)%80+1])..'.'..self.ips[(id-0)%80+1]..'.'..self.ips[(id+1)%80+1]..'.'..self.ips[(id+2)%80+1])
end

function Panel:SetUpBindings()

	local nextTime = SysTime()+0.4
	local lastKey = nil
	hook.Add("PlayerButtonDown", "Hacking1", function(ply, key)
		if SysTime() < nextTime or not IsFirstTimePredicted() then return end
		nextTime = SysTime()+0.4
		local flag = true
		if key == KEY_ENTER or key == MOUSE_LEFT then
			if self:CheckIp() then
				self.doBeep('bebeep',1)
				self:OnSuccess({CurTime(), self.pos})
			else
				self.attempts = self.attempts - 1
				if self.attempts == 0 then
					self.doBeep('deny',0.8)
					self.OnFail()
					return
				end
				self.doBeep('bzz',0.6)
			end
		elseif key == KEY_RIGHT then
			self.pos = self.pos % 80 + 1
		elseif key == KEY_LEFT then
			self.pos = self.pos == 1 and 80 or self.pos - 1
		elseif key == KEY_UP then
			self.pos = self.pos > 10 and self.pos - 10 or self.pos + 70
		elseif key == KEY_DOWN then
			self.pos = (((self.pos + 10) - 1) % 80) + 1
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

	local bbind = {"RIGHTARROW","LEFTARROW","MOUSE1","MWHEELDOWN","MWHEELUP"}

	hook.Add("PlayerBindPress","Hacking2", function(ply, bind, pressed)
		bind = input.LookupBinding(bind)
		if pressed then
			if bind == "MWHEELDOWN" then
				self.pos = self.pos % 80 + 1
				self.doBeep('tick',0.2)
			elseif bind == "MWHEELUP" then
				self.pos = self.pos == 1 and 80 or self.pos - 1
				self.doBeep('tick',0.2)
			end
			for i=1,#bbind do
				if bbind[i] == bind then
					return true
				end
			end
		end
	end,-1)
end

function Panel:OnRemove()
	timer.Remove('hackingPanel_timeout')
	timer.Remove('hackingPanel_shift')
	hook.Remove("PlayerBindPress","Hacking2")
	hook.Remove("PlayerButtonDown", "Hacking1")
	hook.Remove("PlayerButtonUp", "Hacking1")
end

function Panel:DrawOnRt(rt)
	local w, h = rt:Width(), rt:Height()

	render.PushRenderTarget(rt, 0, 0, w, h)
	cam.Start2D()

		surface.SetDrawColor(0,0,0)
		surface.DrawRect( 0, 0, w, h )

		surface.SetFont(hacktoolMats.font11)
		local tw,th = surface.GetTextSize(self.rightip)
		surface.SetTextPos(w/2 - tw/2,h*0.175)
		surface.SetTextColor(241,22,11,255)
		surface.DrawText(self.rightip)


		for i=1,80 do
			text = self.ips[i]
			local px,py = (i-1)%10, math.floor((i-1)/10)

			local ii = (self.pos > 76 and i < 4) and i + 80 or i

			if ii >= self.pos and ii < (self.pos + 4) then
				surface.SetTextColor(218,0,0,255)
			else
				surface.SetTextColor(218,218,218,255)
			end 
			surface.SetTextPos(w*0.14 + px*w*0.074,h*0.36 + py*0.067*h)
			surface.DrawText(text)
		end

		surface.SetDrawColor(48,163,47,255)
		for i=1,self.attempts do
			surface.DrawRect(w*(0.8+i*0.02), h*0.1, w*0.01, h*0.05)		
		end

		local timeLeft = (self.timeEnd - CurTime())
		text = '00:'..fixLen(math.Round(timeLeft),2)..':'..fixLen((math.Round(timeLeft%1*1000)),3)
		surface.SetFont(hacktoolMats.font12)
		tw,th = surface.GetTextSize(text)
		surface.SetTextPos(w/2 - tw/2,h*0.294)
		surface.SetTextColor(48,163,47,255)
		surface.DrawText(text)

	cam.End2D()
	render.PopRenderTarget()
	return rt
end

local bgMatUnilit = Material("models/weapons/hacktool/hacktool_mon_unilit")

local col_panelBorder = Color(34,48,77)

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

		surface.DrawTexturedRectRotated(w/2,h/2,996*1.1/1024*w,650*1.1/1024*h,180)
		render.OverrideBlend( false )

	cam.End2D()
	render.PopRenderTarget()

	hacktoolMats.vmmat:SetTexture('$basetexture', hacktoolMats.vmatrt)


end
vgui.Register("HackPanel1", Panel, "DPanel")
