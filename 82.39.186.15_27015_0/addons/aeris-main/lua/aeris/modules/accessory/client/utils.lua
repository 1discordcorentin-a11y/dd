-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/client/utils.lua
local DROPDOWN_MAX_H = 320

function Aeris.ACC:BuildDropdown(vParent, tBones)
	local RNDX = Argon.RNDX
	tBones = tBones or Aeris.ACC.Config.Bones

	local cPanelBg = Aeris:Color(255, 255, 255, 255 * 0.92)
	local cPanelOutline = Aeris:Color(0, 0, 0, 255 * 0.18)
	local cMutedText = Aeris:Color(115, 115, 115)

	local vDropdown = vParent:Add("Aeris:Button")
	vDropdown:SetSize(RY(404), RY(55))
	vDropdown:SetText("")
	vDropdown.Extended = false
	vDropdown.Selected = 1
	vDropdown.Bones = tBones
	vDropdown.bDynamicBones = tBones[1] ~= nil and tBones[1].id ~= nil

	local function GetSelectedBone()
		local tList = vDropdown.Bones or tBones
		if vDropdown.bDynamicBones then
			for _, tBone in ipairs(tList) do
				if tBone.id == vDropdown.Selected then
					return tBone
				end
			end

			return tList[1]
		end

		return tList[vDropdown.Selected]
	end

	vDropdown.Paint = function(self, w, h)
		local sFlags
		if IsValid(self.ExtendedPanel) then
			sFlags = RNDX.NO_BL + RNDX.NO_BR
		end

		RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(17, 17, 17, 255 * 0.1), sFlags)
		RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1), RY(3), sFlags)

		local tBone = GetSelectedBone()
		draw.SimpleText(
			tBone and tBone.name or "Sélectionnez",
			Aeris:Font(25, "Regular"),
			RY(20),
			h / 2,
			cMutedText,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER
		)

		RNDX.DrawMaterial(
			0,
			w - RY(19) - RY(24),
			RY(16),
			RY(24),
			RY(24),
			cMutedText,
			Argon:Material("aeris/accessory/arrow.png")
		)
	end

	vDropdown.DoClick = function(self)
		if IsValid(self.ExtendedPanel) then
			self.ExtendedPanel:Remove()

			return
		end

		local tList = self.Bones or tBones
		local iRowH = RY(40)
		local iContentH = #tList * iRowH
		local iPanelH = math.min(iContentH, RY(DROPDOWN_MAX_H))

		local vExtended = vParent:Add("DPanel")
		self.ExtendedPanel = vExtended
		vExtended:SetWide(vDropdown:GetWide())
		vExtended:SetPos(vDropdown:GetPos())
		vExtended:SetY(vExtended:GetY() + vDropdown:GetTall() + RY(15))
		vExtended:SetTall(iPanelH)
		vExtended:SetPaintBackground(false)

		vExtended.Paint = function(_, w, h)
			RNDX.Draw(RY(14), 0, 0, w, h, color_white, RNDX.BLUR)
			RNDX.Draw(RY(14), 0, 0, w, h, color_white, RNDX.BLUR)
			RNDX.Draw(RY(14), 0, 0, w, h, color_white, RNDX.BLUR)
			RNDX.Draw(RY(14), 0, 0, w, h, color_white, RNDX.BLUR)
			RNDX.Draw(RY(14), 0, 0, w, h, Aeris:Color(17, 17, 17, 255 * 0.1))
			RNDX.DrawOutlined(RY(14), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1), RY(3))
		end

		local vScroll = vExtended:Add("DScrollPanel")
		vScroll:Dock(FILL)
		vScroll:DockMargin(RY(2), RY(2), RY(2), RY(2))

		local vBar = vScroll:GetVBar()
		vBar:SetWide(RY(6))
		vBar:SetHideButtons(true)
		vBar.Paint = function(_, w, h)
			RNDX.Draw(RY(3), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1))
		end
		vBar.btnGrip.Paint = function(_, w, h)
			RNDX.Draw(RY(3), 0, 0, w, h, Aeris:Color(21, 128, 252))
		end

		for iBone, tBone in ipairs(tList) do
			local vBone = vScroll:Add("Aeris:Button")
			vBone:Dock(TOP)
			vBone:SetTall(iRowH)
			vBone:SetText("")

			vBone.Paint = function(_, w, h)
				draw.SimpleText(
					tBone.name,
					Aeris:Font(22, "Regular"),
					RY(20),
					h / 2,
					cMutedText,
					TEXT_ALIGN_LEFT,
					TEXT_ALIGN_CENTER
				)
			end

			vBone.DoClick = function()
				local iValue = self.bDynamicBones and tBone.id or iBone
				self.Selected = iValue
				self.ExtendedPanel:Remove()

				if self.DoSelect then
					self.DoSelect(iValue)
				end
			end
		end
	end

	return vDropdown
end

function Aeris.ACC:CreateSlider(vSliderPanel, iMinValue, iMaxValue, iDecimals, fValueChanged)
	local RNDX = Argon.RNDX
	local cSliderTrack = Aeris:Color(255, 255, 255, 255 * 0.1)

	local vSlider = vSliderPanel:Add("DPanel")
	vSlider:SetSize(RY(260), RY(11))
	vSlider.iProgress = 0

	vSlider.Paint = function(self, w, h)
		RNDX.Draw(0, 0, h / 2 - RY(3) / 2, w, RY(3), cSliderTrack)
		RNDX.Draw(0, 0, h / 2 - RY(3) / 2, w * self.iProgress / 100, RY(3), Aeris:Color(21, 128, 252))
	end

	local vSliderButton = vSliderPanel:Add("DButton")
	vSliderButton:SetSize(RY(11), RY(11))
	vSliderButton:SetPos(vSlider:GetPos())
	vSliderButton:SetText("")

	vSliderButton.Paint = function(_, w, h)
		RNDX.DrawCircle(h / 2, h / 2, h, Aeris:Color(21, 128, 252))
	end

	iMinValue = iMinValue or 0
	iMaxValue = iMaxValue or 1

	local iOldValue = iMinValue

	vSliderButton.Think = function(self)
		if not self:IsDown() then return end

		local iX = select(1, vSliderPanel:LocalCursorPos())
		iX = math.Clamp(iX, vSlider:GetX(), vSlider:GetX() + vSlider:GetWide() - self:GetWide())
		self:SetX(iX)

		vSlider.iProgress = (iX - vSlider:GetX()) / (vSlider:GetWide() - self:GetWide()) * 100

		local iValue = math.Round(iMinValue + vSlider.iProgress * (iMaxValue - iMinValue) / 100, iDecimals)
		if iValue == iOldValue then return end

		iOldValue = iValue
		fValueChanged(iValue)
	end

	return vSlider, vSliderButton
end

function Aeris.ACC:GetBonePose(tPoses, eBody, sBone)
	local iBone = eBody:LookupBone(sBone)

	return iBone and tPoses[iBone] and tPoses[iBone].matrix
end

function Aeris.ACC:FindBones(eBody, tNames)
	local tBones = {}
	for iBone = 0, eBody:GetBoneCount() - 1 do
		local sName = eBody:GetBoneName(iBone)
		for _, sPart in ipairs(tNames) do
			if string.find(sName, sPart, 1, true) then tBones[iBone] = true end
		end
	end

	return tBones
end

function Aeris.ACC:GetMainBone(tVertex)
	local iBone, flBest = 0, -1
	for _, tWeight in ipairs(tVertex.weights) do
		if tWeight.weight > flBest then iBone, flBest = tWeight.bone, tWeight.weight end
	end

	return iBone
end

