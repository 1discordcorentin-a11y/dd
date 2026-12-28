-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/smooth_scroll.lua
local DEFAULT_SPEED = 10
local DEFAULT_WHEEL_STEP = 100

function Aeris.SetupSmoothScroll(vScrollPanel, vBar, tOptions)
	tOptions = tOptions or {}

	if not IsValid(vScrollPanel) then return end

	vBar = vBar or vScrollPanel:GetVBar()
	if not IsValid(vBar) then return end

	if vScrollPanel.bAerisSmoothScroll then return end
	vScrollPanel.bAerisSmoothScroll = true

	local flSpeed = tOptions.speed or DEFAULT_SPEED
	local iWheelStep = tOptions.wheelStep or DEFAULT_WHEEL_STEP
	local iScroll = vBar:GetScroll()

	vScrollPanel.iTargetScroll = iScroll
	vScrollPanel.iCurrentScroll = iScroll
	vScrollPanel.bAerisInternalScroll = false

	local oldSetScroll = vBar.SetScroll
	function vBar:SetScroll(iNewScroll)
		if not vScrollPanel.bAerisInternalScroll then
			local flOldScroll = self:GetScroll()

			if math.abs(iNewScroll - flOldScroll) >= 0.01 then
				vScrollPanel.iTargetScroll = iNewScroll
				vScrollPanel.iCurrentScroll = iNewScroll
			end
		end

		return oldSetScroll(self, iNewScroll)
	end

	function vScrollPanel:OnMouseWheeled(delta)
		local iNewTarget = math.Clamp(self.iTargetScroll - delta * iWheelStep, 0, vBar.CanvasSize)
		if iNewTarget ~= self.iTargetScroll then Aeris:PlaySound("page_scroll", 0.3) end
		self.iTargetScroll = iNewTarget
		return true
	end

	local oldThink = vScrollPanel.Think
	function vScrollPanel:Think()
		self.iCurrentScroll = Lerp(FrameTime() * flSpeed, self.iCurrentScroll, self.iTargetScroll)

		self.bAerisInternalScroll = true
		vBar:SetScroll(self.iCurrentScroll)
		self.bAerisInternalScroll = false

		if oldThink then
			oldThink(self)
		end
	end

	function vScrollPanel:SetScrollTarget(iTarget, bInstant)
		self.iTargetScroll = math.Clamp(iTarget or 0, 0, vBar.CanvasSize or 0)

		if bInstant then
			self.iCurrentScroll = self.iTargetScroll
			self.bAerisInternalScroll = true
			vBar:SetScroll(self.iCurrentScroll)
			self.bAerisInternalScroll = false
		end
	end
end

