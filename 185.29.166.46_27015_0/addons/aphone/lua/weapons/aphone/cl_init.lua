-- oink.industries
-- lua source: addons/aphone/lua/weapons/aphone/cl_init.lua
include("shared.lua")

local lastOpen = 0
local vmPos, vmAng
local phoneBg2D = Material("materials/akulla/aphone/phone_bg.png", "smooth 1")
local cursorOutline = Color(40, 40, 40)
local frameBezel = Color(14, 18, 24, 246)
local frameRim = Color(168, 212, 255, 48)
local neutralHDR = Vector(1, 1, 1)
local lightAngleOffset = Angle(0, 90, 0)
local scratchVec = Vector(0, 0, 0)
local scratchLightPos = Vector(0, 0, 0)
local scratchLightAng = Angle(0, 0, 0)
local rtMatrix = Matrix()
local rtTranslate = Vector(0, 0, 0)
local rtRotateShift = Vector(0, 0, 0)
local rtLandscapeAngle = Angle(0, 90, 0)
local rt, matRT

local ratio3D2DNormal = ScrH() / 1080
local ratio3D2D = 1 / ratio3D2DNormal

aphone.cursor_visible = false

local stencilPolyDefault = {
	{x = -1, y = 20},
	{x = 15, y = 0},
	{x = 385, y = 0},
	{x = 405, y = 20},
	{x = 405, y = 840},
	{x = 385, y = 855},
	{x = 15, y = 855},
	{x = -1, y = 840}
}
local stencilPoly = table.Copy(stencilPolyDefault)

local function calculateRatios()
	local ratioH = ScrH() / 1080
	local ratioW = ScrW() / 1920
	local newRatio = ratioH < ratioW and ratioH or ratioW

	ratio3D2D = 1 / newRatio
	ratio3D2DNormal = newRatio

	local saved2D = aphone:GetParameters("Core", "2D", false)
	aphone:ChangeParameters("Core", "2D", false, true)

	local rtW = math.ceil(aphone.GUI.ScaledSize(400))
	local rtH = math.ceil(aphone.GUI.ScaledSize(855))

	rt = GetRenderTargetEx(
		"aphone_oled_rt_" .. rtW .. "_" .. rtH,
		rtW,
		rtH,
		RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(2, 4, 8, 256),
		0,
		IMAGE_FORMAT_RGBA8888
	)

	aphone:ChangeParameters("Core", "2D", saved2D, true)

	if not matRT then
		matRT = CreateMaterial("mat_aphone_oled_rt", "UnlitGeneric", {
			["$basetexture"] = rt:GetName(),
			["$nofog"] = 1,
			["$nolod"] = 1
		})
	else
		matRT:SetTexture("$basetexture", rt)
	end

	if IsValid(aphone.MainDerma) then
		aphone.MainDerma:Remove()
	end

	for k, v in ipairs(stencilPolyDefault) do
		stencilPoly[k].x = v.x * ratio3D2DNormal
		stencilPoly[k].y = v.y * ratio3D2DNormal
	end
end

calculateRatios()

hook.Add("OnScreenSizeChanged", "APhone_Refresh3D2DRatio", calculateRatios)

function aphone.blur_rt(x, y, pass)
	if rt then
		render.BlurRenderTarget(rt, x, y, pass)
	end
end

local function create2DHost(mainDerma)
	local host = vgui.Create("EditablePanel")

	function host:SyncAPhoneFrameSize()
		local mode = aphone.GUI.GetOrientation()

		if mode == "landscape" then
			local pad = math.floor(aphone.GUI.ScaledSize(14))
			local screenW, screenH = aphone.GUI.ScaledSize(855, 400)
			self:SetSize(screenW + pad * 2, screenH + pad * 2)
			self:SetPos(ScrW() - self:GetWide() - 18, ScrH() - self:GetTall() - 18)
			mainDerma:SetPos(pad, pad)
		elseif mode == "flat" then
			local pad = math.floor(aphone.GUI.ScaledSize(10))
			local screenW, screenH = aphone.GUI.ScaledSize(260, 556)
			self:SetSize(screenW + pad * 2, screenH + pad * 2)
			self:SetPos(ScrW() - self:GetWide() - 18, ScrH() - self:GetTall() - 18)
			mainDerma:SetPos(pad, pad)
		else
			self:SetSize(aphone.GUI.ScaledSize(215 * 2, 490 * 2))
			self:SetPos(ScrW() - self:GetWide(), ScrH() - self:GetTall())
			mainDerma:SetPos(aphone.GUI.ScaledSize(15, 63))
		end
	end

	mainDerma:SetParent(host)
	host:SyncAPhoneFrameSize()

	function host:Paint(w, h)
		local mode = aphone.GUI.GetOrientation()

		if mode == "portrait" then return end

		local radius = math.floor(aphone.GUI.ScaledSize(mode == "flat" and 18 or 24))
		draw.RoundedBox(radius, 0, 0, w, h, frameRim)
		draw.RoundedBox(math.max(0, radius - 1), 1, 1, w - 2, h - 2, frameBezel)
	end

	function host:PaintOver(w, h)
		if aphone.GUI.GetOrientation() ~= "portrait" then return end

		surface.SetMaterial(phoneBg2D)
		surface.SetDrawColor(color_white)
		surface.DrawTexturedRect(0, 0, w, h)
	end

	function host:Think()
		if not IsValid(aphone.MainDerma) then
			self:Remove()
			aphone.MainDerma = nil
			return
		end

		if not IsValid(vgui.GetKeyboardFocus()) then
			self:MoveToFront()
		end

		local hoveredPnl = vgui.GetHoveredPanel()

		if input.IsMouseDown(MOUSE_LEFT) and lastOpen < CurTime()
			and not self:IsChildHovered() and not self:IsHovered() and IsValid(hoveredPnl) then
			gui.EnableScreenClicker(false)
			aphone.cursor_visible = false
		end
	end

	return host
end

function SWEP:PostDrawViewModel(vm)
	self.ViewModelFOV = LocalPlayer():GetFOV()

	if not IsValid(aphone.MainDerma) then
		aphone.MainDerma = vgui.Create("aphone_Main")
		aphone.MainDerma:SetMouseInputEnabled(false)
		aphone.MainDerma:SetPos(aphone.GUI.ScaledSize(100, 100))

		aphone.NotifPanel = vgui.Create("DPanel", aphone.MainDerma)
		aphone.NotifPanel:SetSize(aphone.MainDerma:GetSize())
		aphone.NotifPanel:SetPaintBackground(false)
		aphone.NotifPanel:SetMouseInputEnabled(false)
		aphone.NotifPanel:SetVisible(false)
		aphone.NotifPanel:SetZPos(4)

		function aphone.NotifPanel:OnRemove()
			timer.Remove("aphone_NotifHide")
			aphone.RunningNotif = false
		end

		if not aphone:Is2D() then
			aphone.NotifPanel:SetCursor("blank")
		else
			create2DHost(aphone.MainDerma)
		end
	end

	local tAttachment = vm:GetAttachment(1)

	if not tAttachment then return end

	vmPos = tAttachment.Pos
	vmAng = tAttachment.Ang
	scratchVec:Set(vmAng:Up())
	scratchVec:Mul(0.025)
	vmPos:Add(scratchVec)
	vmAng:RotateAroundAxis(vmAng:Up(), -90)

	aphone.VM_Pos = vmPos

	local extAttachment = self:GetAttachment(1)

	if extAttachment then
		aphone.WM_Pos = extAttachment.Pos
		aphone.WM_Ang = extAttachment.Ang
	end

	if not aphone:Is2D() and matRT and not matRT:IsError() then
		local cycle = vm:GetCycle()

		if cycle == 1 then
			aphone.horizontal_ratio = aphone.Horizontal and 1 or 0
		else
			aphone.horizontal_ratio = not aphone.Horizontal and (1 - cycle) or cycle
		end

		local previousHDR = render.GetHDREnabled() and render.GetToneMappingScaleLinear() or nil
		local screenW, screenH = aphone.GUI.ScaledSize(405, 855)

		cam.Start3D2D(vmPos, vmAng, 0.01 * ratio3D2D)
			render.SetStencilWriteMask(0xFF)
			render.SetStencilTestMask(0xFF)
			render.SetStencilReferenceValue(1)
			render.SetStencilCompareFunction(STENCIL_ALWAYS)
			render.SetStencilPassOperation(STENCIL_REPLACE)
			render.SetStencilFailOperation(STENCIL_KEEP)
			render.SetStencilZFailOperation(STENCIL_KEEP)
			render.ClearStencil()

			render.SetStencilEnable(true)
				render.OverrideColorWriteEnable(true, false)
				draw.NoTexture()
				surface.SetDrawColor(color_white)
				surface.DrawPoly(stencilPoly)
				render.OverrideColorWriteEnable(false)
			render.SetStencilCompareFunction(STENCIL_EQUAL)

			if previousHDR then
				render.SetToneMappingScaleLinear(neutralHDR)
			end

			render.SuppressEngineLighting(true)
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(1)
			render.PushFilterMag(TEXFILTER.ANISOTROPIC)
			render.PushFilterMin(TEXFILTER.ANISOTROPIC)
			surface.SetDrawColor(color_white)
			surface.SetMaterial(matRT)
			surface.DrawTexturedRect(-2, 0, screenW, screenH)
			render.PopFilterMin()
			render.PopFilterMag()
			render.SuppressEngineLighting(false)

			if previousHDR then
				render.SetToneMappingScaleLinear(previousHDR)
			end

			render.SetStencilEnable(false)
		cam.End3D2D()
	end

	if extAttachment then
		self:DrawLight(LocalPlayer(), extAttachment)
	end
end

function SWEP:DrawHUD()
	if not vmPos or aphone:Is2D() or not IsValid(aphone.MainDerma) or not rt or not matRT then return end

	render.PushRenderTarget(rt)
		render.Clear(255, 255, 255, 255)
		render.SetWriteDepthToDestAlpha(false)
		render.ClearDepth()
		render.OverrideAlphaWriteEnable(true, true)
			cam.Start2D()
				local size = aphone.MainDerma:GetPos()
				rtMatrix:Identity()
				rtTranslate:SetUnpacked(-size, -size, 0)
				rtMatrix:Translate(rtTranslate)

				if aphone.HorizontalApp then
					rtRotateShift:SetUnpacked(matRT:Width() + size * 2, 0, 0)
					rtMatrix:Translate(rtRotateShift)
					rtMatrix:Rotate(rtLandscapeAngle)
				end

				cam.PushModelMatrix(rtMatrix)
				render.SetColorModulation(1, 1, 1)
				render.SetBlend(1)

				if aphone.cursor_visible then
					if not aphone.MainDerma:IsMouseInputEnabled() then
						aphone.MainDerma:SetMouseInputEnabled(true)
					end

					if not IsValid(vgui.GetKeyboardFocus()) then
						aphone.MainDerma:MoveToFront()
					end
				end

				aphone.MainDerma:PaintManual()

				if aphone.cursor_visible then
					local hoveredPnl = vgui.GetHoveredPanel()

					if lastOpen < CurTime() and not aphone.MainDerma:IsHovered()
						and not aphone.MainDerma:IsChildHovered() and IsValid(hoveredPnl) then
						local screenPos = vmPos:ToScreen()
						screenPos.x = screenPos.x + gui.MouseX() / 1.5
						screenPos.y = screenPos.y + gui.MouseY() / 1.5
						input.SetCursorPos(screenPos.x, screenPos.y)
						aphone.cursor_visible = false

						gui.EnableScreenClicker(false)
						aphone.MainDerma:SetMouseInputEnabled(false)
					end

					local mouseX, mouseY = input.GetCursorPos()
					draw.SimpleText("d", "SVG_20_3D", mouseX, mouseY, cursorOutline, 1, 1)
					draw.SimpleText("d", "SVG_16_3D", mouseX, mouseY, color_white, 1, 1)
				end

				cam.PopModelMatrix()
			cam.End2D()
		render.OverrideAlphaWriteEnable(false)
		render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
end

function SWEP:PrimaryAttack()
	if self:GetOwner() ~= LocalPlayer() then return end

	gui.EnableScreenClicker(true)
	aphone.cursor_visible = true
	lastOpen = CurTime() + 0.1

	if not aphone:Is2D() then
		if aphone.HorizontalApp then
			input.SetCursorPos(aphone.GUI.ScaledSize(527.5, 300))
		else
			input.SetCursorPos(aphone.GUI.ScaledSize(300, 527.5))
		end
	end

	if IsValid(aphone.MainDerma) then
		aphone.MainDerma:SetMouseInputEnabled(true)
		aphone.MainDerma:MoveToFront()
	end
end

function SWEP:Holster()
	if self:GetOwner() ~= LocalPlayer() then return end

	if aphone.Running_App and aphone.Running_App.OnClose then
		aphone.Running_App:OnClose()
	end

	if IsValid(aphone.MainDerma) then
		aphone.MainDerma:Remove()

		if aphone.Horizontal then
			aphone.RequestAnim(1)
		end

		aphone.HorizontalApp = false

		if aphone.cursor_visible then
			aphone.cursor_visible = false
			gui.EnableScreenClicker(false)
		end
	end

	if IsValid(self.lamp) then
		self.lamp:Remove()
		self.lamp = nil
	end
end

function SWEP:OnRemove()
	self:Holster()
end

function SWEP:DrawLight(owner, tAttachment)
	if owner ~= LocalPlayer() or not tAttachment then return end

	local param = aphone:GetParameters("Core", "Flashlight", false)

	if not self.lamp and not param then return end

	if not param then
		if IsValid(self.lamp) then
			self.lamp:Remove()
		end

		self.lamp = nil

		return
	end

	local attAng = tAttachment.Ang
	scratchLightAng:SetUnpacked(
		attAng.p + lightAngleOffset.p,
		attAng.y + lightAngleOffset.y,
		attAng.r + lightAngleOffset.r
	)
	scratchLightPos:Set(tAttachment.Pos)
	scratchVec:Set(scratchLightAng:Up())
	scratchVec:Mul(-0.9)
	scratchLightPos:Add(scratchVec)
	scratchVec:Set(scratchLightAng:Right())
	scratchVec:Mul(-1)
	scratchLightPos:Add(scratchVec)
	scratchVec:Set(scratchLightAng:Forward())
	scratchVec:Mul(-0.6)
	scratchLightPos:Add(scratchVec)

	if not IsValid(self.lamp) then
		local lamp = ProjectedTexture()
		self.lamp = lamp
		self.lampConfigured = false
		lamp:SetTexture("effects/flashlight001")
		lamp:SetFarZ(400)
		lamp:SetPos(scratchLightPos)
		lamp:SetAngles(scratchLightAng)
		lamp:Update()

		return
	end

	-- Perf : propriétés statiques appliquées une seule fois (dès la 2e frame, comme avant) au lieu
	-- d'un SetTexture/SetFarZ/SetBrightness/SetEnableShadows par frame.
	if not self.lampConfigured then
		self.lamp:SetBrightness(4)
		self.lamp:SetEnableShadows(false)
		self.lamp:SetFarZ(300)
		self.lamp:SetTexture("effects/flashlight_border")
		self.lampConfigured = true
	end

	self.lamp:SetPos(scratchLightPos)
	self.lamp:SetAngles(LocalPlayer():EyeAngles())
	self.lamp:Update()
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()

	if IsValid(owner) then
		aphone.RefreshWeapon(owner, self)
		local att = self:GetAttachment(1)

		if att then self:DrawLight(owner, att) end
	end

	self:DrawModel()
end

function SWEP:Reload()
	self.lastanimchange = self.lastanimchange or 0

	if self.lastanimchange < CurTime() then
		aphone.RequestAnim(aphone.Horizontal and 1 or 2)
		self.lastanimchange = CurTime() + 1
	end
end

function SWEP:SecondaryAttack() end

