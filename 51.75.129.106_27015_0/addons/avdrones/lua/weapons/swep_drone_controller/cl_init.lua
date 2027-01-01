-- oink.industries
-- lua source: addons/avdrones/lua/weapons/swep_drone_controller/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-21 03:14

include("shared.lua")

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:Deploy()
	if not IsFirstTimePredicted() then return true end
	
	return true	
end

function SWEP:Holster()
	if not IsFirstTimePredicted() then return true end
	
	return true
end

function SWEP:Think()
	
end

function SWEP:PrimaryAttack()

end

function SWEP:SecondaryAttack()

end

function SWEP:OnRemove()
	
end

function SWEP:DrawHUD()
	self:DrawCrosshair_()
	if not AVDrones.IsDroneActive() then return end
	if AVDrones.Config.Hud.Disable then return end
	AVDrones.GetDrone():DrawHud()
end

local matScreen = Material("models/anthon/drone_controller_screen")
local TEX_SIZE = 1024
local RTTexture = GetRenderTarget("DroneControllerScreen", TEX_SIZE, TEX_SIZE)

function SWEP:RenderScreen()
	matScreen:SetTexture("$basetexture", RTTexture)
	render.PushRenderTarget(RTTexture, 550, 245, 432, 685)
	cam.Start2D()
	self:DrawScreen()
	cam.End2D()
	render.PopRenderTarget()
end

function SWEP:DrawScreen()
	surface.SetDrawColor(11, 20, 40, 255)
	surface.DrawRect(0, 0, self.ScreenW, self.ScreenH)
	if AVDrones.GetDrone() then
		surface.SetFont("AVDrones.BigFont")
		local textW, textH = surface.GetTextSize(AVDrones.GetDrone():GetDroneName())
		local interSpace = 10

		local headerX = interSpace
		local headerY = interSpace
		local headerH = textH + 20
		local headerW = self.ScreenW - 20

		local contentX = interSpace
		local contentY = headerY + headerH + interSpace
		local contentW = headerW
		local contentH = self.ScreenH - (interSpace * 3) - (headerH * 2)

		local footerX = interSpace
		local footerY = contentY + contentH + interSpace
		local footerW = contentW
		local footerH = self.ScreenH - (headerH + contentH + (interSpace * 4))

		-- Header
		surface.SetDrawColor(0, 0, 0, 128)
		surface.DrawRect(headerX, headerY, headerW, headerH)
		draw.SimpleText(AVDrones.GetDrone():GetDroneName() or "-", "AVDrones.SmallFont", self.ScreenW / 2, 20 + textH / 2, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		-- Content
		surface.DrawRect(contentX, contentY, contentW, contentH)
		draw.SimpleText(AVDrones.Lang.Health..": "..AVDrones.GetDrone():Health(), "AVDrones.BigFont", contentX + contentW / 2, contentY + 50 , Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(AVDrones.Lang.Energy..": "..math.floor(AVDrones.GetDrone():GetEnergy() / AVDrones.GetDrone():GetMaxEnergy() * 100).."%", "AVDrones.BigFont", contentX + contentW / 2, contentY + 150 , Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.DrawText(AVDrones.Lang.PadTutorial, "AVDrones.SmallFont", contentX + contentW / 2, contentY + contentH - 150 , Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		-- Footer (Signal)
		surface.DrawRect(footerX, footerY, footerW, footerH)
		AVDrones.ShowSignal(self.ScreenW / 2, footerY + footerH / 2)
	else
		-- Content (Help text)
		draw.SimpleText("AVDrones", "AVDrones.BigFont", self.ScreenW / 2, 50, Color(198, 163, 94), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.DrawText(AVDrones.Lang.PadWelcomeMessage, "AVDrones.SmallFont", self.ScreenW / 2, self.ScreenH / 2, Color(243, 239, 227), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function SWEP:DrawCrosshair_(x, y)
	local color = Color(255, 255, 255, 20);
	if AVDrones.IsDroneActive() then
		local tr = util.TraceLine( {
			start = AVDrones.GetDrone():GetPos(),
			endpos = AVDrones.GetDrone():GetPos() + LocalPlayer():EyeAngles():Forward() * 100,
			filter = function(ent) if ent:IsPlayer() then return true end end
		})
		if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
			color = Color(0, 255, 0, 20)
		end
		surface.DrawCircle(ScrW() / 2, ScrH() / 2, 100, Color(255, 255, 255, 20))
		surface.DrawCircle(ScrW() / 2, ScrH() / 2, 20, color)
	else
		local tr = util.TraceLine({
			start = LocalPlayer():EyePos(),
			endpos = LocalPlayer():EyePos() + LocalPlayer():EyeAngles():Forward() * 100,
			filter = function(ent) if string.match(ent:GetClass(), "^entity_drone") then return true end end
		})
		if IsValid(tr.Entity) then
			color = Color(0, 255, 0, 20)
		end
		surface.DrawCircle(ScrW() / 2, ScrH() / 2, 10, color)
	end
	return true
end

