-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/cl_hackanim3.lua
local function fixLen(s,l)
	s=tostring(s)
	while string.len(s) < l do
		s='0'..s
	end
	return s
end

local Panel = {}

function Panel:SetUp()
	self.somerandomness = self.random() * 200
	self.timings = {}
end

function Panel:Init()

	self.drawToScreen = true

	self.h = ScrH()*0.6
	self.w = self.h*1.5
	self.speed = 0.5
	self.difficulty = 0.05

	self:SetSize(self.w, self.h)
	self:SetPos((ScrW()-self.w)/2,(ScrH() - self.h)/2)

	self.pos = 1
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

function Panel:SetUpBindings()
	local nextTime = SysTime()+0.4
	local lastKey = nil
	hook.Add("PlayerButtonDown", "Hacking1", function(ply, key)
		if SysTime() < nextTime or not IsFirstTimePredicted() then return end
		nextTime = SysTime()+0.4
		local flag = true
		if key == KEY_ENTER or key == MOUSE_LEFT then
			local val = math.sin(self.pos + (1+0.1*self.pos)*(self.somerandomness + SysTime()-self.timeStart))
			table.insert(self.timings, SysTime())
			if math.abs(val)<0.12 then
				if self.pos == 8 then
					self.doBeep('bebeep',0.5)
					self:OnSuccess({self.timings})
					return
				end
				self.doBeep('beep',0.5)
				self.pos = self.pos + 1
			else
				self.doBeep('bzz',0.8)
				self.pos = self.pos == 1 and 1 or self.pos - 1
			end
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

	hook.Add("PlayerBindPress","Hacking2", function(ply, bind, pressed)
		bind = input.LookupBinding(bind)
		if bind == "MWHEELDOWN" or bind == "MWHEELUP" then return true end
		if pressed and "MOUSE1" == bind then
			return true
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

local function drawOutlinedBox( x, y, w, h, thickness)
	for i=0, thickness - 1 do
		surface.DrawOutlinedRect( x + i, y + i, w - i * 2, h - i * 2 )
	end
end

function Panel:DrawOnRt(rt)
	local w, h = rt:Width(), rt:Height()

	local function drawStick(pos, sel)
		local sx, sy = w * 0.031, h * 0.163
		local ad = 0
		if sel then
			surface.SetDrawColor(229,208,53)
			ad = sx*0.13
		else
			surface.SetDrawColor(255,255,255,255)
		end
		local val = pos < self.pos and 0 or math.sin(pos + (1+0.1*pos)*(self.somerandomness + SysTime()-self.timeStart))
		local px,py = w*(0.5 + (pos - 4.5)*0.06), h * (0.573 + 0.16 * val)
		surface.DrawRect(px - sx/2-ad, py - sy - h*0.025 - ad, sx + ad*2, sy + ad*2)
		surface.DrawRect(px - sx/2-ad, py + h*0.025 - ad, sx + ad*2, sy + ad*2)
	end

	render.PushRenderTarget(rt, 0, 0, w, h)
	cam.Start2D()

	surface.SetDrawColor(0,0,0,255)
	surface.DrawRect( 0, 0, w, h )

	surface.SetDrawColor(255,0,0,255)
	local px,py,sx,sy = w/2, h*0.573, w*0.62, h*0.8
	drawOutlinedBox(px-sx/2, py - sy/2,sx,sy,h*0.006)
	sy = h*0.04
	surface.DrawRect(px-sx/2, py - sy/2, sx, sy)

	drawStick(self.pos, true)
	for i=1,8 do
		drawStick(i, false)
	end

	--Draw time
	local timeLeft = (self.timeEnd - CurTime())
	text = '00:'..fixLen(math.Round(timeLeft),2)..':'..fixLen((math.Round(timeLeft%1*1000)),3)
	surface.SetFont(hacktoolMats.font12)
	local tw,th = surface.GetTextSize(text)
	surface.SetTextPos(w/2 - tw/2,h*0.1)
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
	render.Clear(0,0,0,255,true)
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
vgui.Register("HackPanel3", Panel, "DPanel")
