-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/client/interface.lua
local DATA_DIR = "aeris_accessory"

local function GetUIColors()
	return {
		textDark = Aeris:Color(25, 47, 71),
		mutedText = Aeris:Color(115, 115, 115),
		panelBg = Aeris:Color(255, 255, 255, 255 * 0.94),
		panelOutline = Aeris:Color(0, 0, 0, 255 * 0.18),
		topBarBg = Aeris:Color(237, 242, 252),
		closeBg = Aeris:Color(31, 43, 56),
		closeIcon = Aeris:Color(220, 10, 45),
		cancelBg = Aeris:Color(255, 220, 220),
		cancelText = Aeris:Color(220, 50, 60),
		confirmBg = Aeris:Color(191, 251, 80),
		confirmText = Aeris:Color(37, 44, 53)
	}
end

local function GetConfigFileName(sModel)
	local fileName = string.Replace(sModel, "/", "_")
	fileName = string.Replace(fileName, "\\", "_")
	fileName = string.gsub(fileName, "%.mdl$", "")

	return DATA_DIR .. "/" .. fileName .. ".json"
end

function Aeris.ACC:LoadAccessoryConfig(sAccID)
	local tAccConf = Aeris.ACC.Config.Accessories[sAccID]
	if not tAccConf or not tAccConf.model then return nil end

	local fileName = GetConfigFileName(tAccConf.model)
	if not file.Exists(fileName, "DATA") then return nil end

	local sJSON = file.Read(fileName, "DATA")
	if not sJSON then return nil end

	return util.JSONToTable(sJSON)
end

local function FindAccessoryModel(sAccID)
	for _, tAcc in ipairs(LocalPlayer().AccessoriesModel or {}) do
		if tAcc.id == sAccID then
			return tAcc
		end
	end
end

local CAM_DIST = 90
local CAM_PITCH_MIN = -25
local CAM_PITCH_MAX = 55
local CAM_SENS = 0.12

local function IsConfiguring()
	return IsValid(Aeris.ACC.vInterface)
end

local function InitOrbitCamera(pPlayer)
	local aEye = pPlayer:EyeAngles()
	Aeris.ACC._camYaw = aEye.y + 180
	Aeris.ACC._camPitch = 12
	Aeris.ACC._camDist = CAM_DIST
	Aeris.ACC._frozenAng = Angle(aEye.p, aEye.y, 0)
	Aeris.ACC._camOrigin = nil
	Aeris.ACC._camAngles = nil
end

local function ClearOrbitCamera()
	Aeris.ACC._camYaw = nil
	Aeris.ACC._camPitch = nil
	Aeris.ACC._camDist = nil
	Aeris.ACC._frozenAng = nil
	Aeris.ACC._camOrigin = nil
	Aeris.ACC._camAngles = nil
end

local function GetFocusPos(pPlayer)
	local boneId = pPlayer:LookupBone("ValveBiped.Bip01_Spine2")
	if boneId then
		local pos = pPlayer:GetBonePosition(boneId)
		if pos then return pos end
	end

	if Aeris.ACC:IsPokemon(pPlayer) then
		local iResolved = Aeris.ACC:ResolveAccessoryBoneId(pPlayer, 0, true)
		if iResolved then
			local pos = pPlayer:GetBonePosition(iResolved)
			if pos then return pos end
		end
	end

	local vMins, vMaxs = pPlayer:OBBMins(), pPlayer:OBBMaxs()

	return pPlayer:GetPos() + (vMins + vMaxs) * 0.5
end

function Aeris.ACC:IsConfiguring()
	return IsConfiguring()
end

function Aeris.ACC:OpenInterface(sAccID, bForceSave)
	if not Aeris.ACC:CanUseAccessories(LocalPlayer()) then return end

	if IsValid(Aeris.vMainFrame) then
		Aeris.vMainFrame:Remove()
	end

	local RNDX = Argon.RNDX
	local c = GetUIColors()

	if IsValid(self.vInterface) then
		self.vInterface:Remove()
	end

	local tAccTable = FindAccessoryModel(sAccID)
	if not tAccTable then return end

	local pLocal = LocalPlayer()
	local TP = Aeris.ThirdPerson
	if TP then
		self._prevTPMode = TP.Mode
		if TP.Mode == 5 then
			TP.Mode = 1
		end
	end

	InitOrbitCamera(pLocal)

	local vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(RY(466), RY(799))
	vFrame:CenterVertical()
	vFrame:SetX(RY(200))
	vFrame:MakePopup()
	vFrame:SetKeyboardInputEnabled(false)

	vFrame.Think = function(self)
		local bOrbit = input.IsMouseDown(MOUSE_RIGHT)
		gui.EnableScreenClicker(not bOrbit)
		self:SetMouseInputEnabled(not bOrbit)
	end

	vFrame.OnRemove = function()
		gui.EnableScreenClicker(false)
		ClearOrbitCamera()

		if TP and self._prevTPMode then
			TP.Mode = self._prevTPMode
			self._prevTPMode = nil
		end
	end

	self.vInterface = vFrame

	local vTopBar = vFrame:Add("DPanel")
	vTopBar:SetSize(vFrame:GetWide(), RY(141))
	vTopBar.Paint = function(_, w, h)
		RNDX.Draw(RY(20), 0, 0, w, h, Aeris:Color(26, 38, 48), RNDX.NO_BL+RNDX.NO_BR)
		RNDX.DrawOutlined(RY(20), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1), RY(3), RNDX.NO_BL+RNDX.NO_BR)

		RNDX.DrawMaterial(0, RY(27), RY(34), RY(24), RY(24), color_white, Argon:Material("aeris/accessory/settings.png"))
		draw.SimpleText("Configuration", Aeris:Font(34, "Medium"), RY(54), RY(34), color_white)
		draw.DrawText(
			"Clic droit + souris pour tourner autour\nde votre personnage.",
			Aeris:Font(16, "Regular"),
			RY(26),
			RY(70),
			c.mutedText
		)
	end

	local vConfirm

	local vClose = vTopBar:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(RY(62), RY(62))
	vClose:SetPos(vTopBar:GetWide() - vClose:GetWide() - RY(32), RY(38))
	vClose.ClickSound = false
	vClose.DoClick = function()
		if IsValid(vConfirm) then
			vConfirm:DoClick()
		end
	end
	
	vClose.Paint = function(_, w, h)
		RNDX.Draw(RY(22), 0, 0, w, h, Aeris:Color(31, 43, 56))
		RNDX.DrawOutlined(RY(22), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.05), RY(4))
		RNDX.DrawMaterial(0, w / 2 - RY(22)/2, h / 2 - RY(22)/2, RY(22), RY(22), Aeris:Color(220, 10, 45), Argon:Material("aeris/close_icon.png"))
	end

	if not bForceSave then
		local vCloseButton = vTopBar:Add("Aeris:Button")
		vCloseButton:SetText("")
		vCloseButton:SetSize(RY(50), RY(50))
		vCloseButton:SetPos(vTopBar:GetWide() - vCloseButton:GetWide() - RY(32), RY(25))

		vCloseButton.ClickSound = false

		vCloseButton.DoClick = function()
			vFrame:Remove()
		end

		vCloseButton.Paint = function(_, w, h)
			RNDX.Draw(RY(12), 0, 0, w, h, c.closeBg)
			RNDX.DrawMaterial(
				0,
				w / 2 - RY(8),
				h / 2 - RY(8),
				RY(16),
				RY(16),
				c.closeIcon,
				Argon:Material("aeris/close_icon.png")
			)
		end
	end

	local vSettings = vFrame:Add("DPanel")
	vSettings:SetY(vTopBar:GetTall())
	vSettings:SetSize(vFrame:GetWide(), vFrame:GetTall() - vSettings:GetY())
	vSettings.Paint = function(_, w, h)
		RNDX.Draw(RY(20), 0, 0, w, h, Aeris:Color(26, 38, 48), RNDX.NO_TL+RNDX.NO_TR)
		RNDX.DrawOutlined(RY(20), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1), RY(3), RNDX.NO_TL+RNDX.NO_TR)
		draw.SimpleText("Partie du corps", Aeris:Font(29, "Medium"), RY(28), RY(24), color_white)
	end

	local tLoadedConfig = Aeris.ACC:LoadAccessoryConfig(sAccID)
	local tBaseConfig = Aeris.ACC.Config.Accessories[sAccID]
		and Aeris.ACC.Config.Accessories[sAccID].base_config
	local bPokemon = Aeris.ACC:IsPokemon(pLocal)
	local tBones = Aeris.ACC:GetBonesForPlayer(pLocal)

	if tLoadedConfig then
		if tLoadedConfig.posoffset then tAccTable.posoffset = tLoadedConfig.posoffset end
		if tLoadedConfig.angleoffset then tAccTable.angleoffset = tLoadedConfig.angleoffset end
		if tLoadedConfig.sizeoffset then tAccTable.sizeoffset = tLoadedConfig.sizeoffset end
		if tLoadedConfig.boneindex ~= nil then
			if bPokemon then
				for _, tBone in ipairs(tBones) do
					if tBone.id == tLoadedConfig.boneindex then
						tAccTable.boneindex = tLoadedConfig.boneindex
						break
					end
				end
			elseif Aeris.ACC.Config.Bones[tLoadedConfig.boneindex] then
				tAccTable.boneindex = tLoadedConfig.boneindex
			end
		end
	elseif tBaseConfig and not bPokemon then
		if tBaseConfig.pos then tAccTable.posoffset = Vector(tBaseConfig.pos) end
		if tBaseConfig.ang then tAccTable.angleoffset = Angle(tBaseConfig.ang) end
		if tBaseConfig.scale then tAccTable.sizeoffset = Vector(tBaseConfig.scale) end
		if tBaseConfig.bone then tAccTable.boneindex = Aeris.ACC:GetBoneIndex(tBaseConfig.bone) end
	end

	if bPokemon and (tAccTable.boneindex == nil or not Aeris.ACC:IsValidBoneIndex(pLocal, tAccTable.boneindex)) then
		tAccTable.boneindex = tBones[1] and tBones[1].id or 0
	end

	local vDropdown = Aeris.ACC:BuildDropdown(vSettings, tBones)
	vDropdown:SetPos(RY(28), RY(67))
	vDropdown.Selected = tAccTable.boneindex or Aeris.ACC:GetDefaultBoneIndex(pLocal)
	vDropdown.DoSelect = function(iBone)
		tAccTable.boneindex = iBone
	end

	local tOffsets = {
		{
			name = "Angles",
			text = "Angle",
			value = Angle(tAccTable.angleoffset or Angle(0, 0, 0)),
			maxvalue = 360
		},
		{
			name = "Scale",
			text = "Scale",
			value = Vector(tAccTable.sizeoffset or Vector(1, 1, 1)),
			maxvalue = Aeris.ACC.Config.MaxSizeOffset
		},
		{
			name = "Position",
			text = "Pos",
			value = Vector(tAccTable.posoffset or Vector(0, 0, 0)),
			maxvalue = Aeris.ACC.Config.MaxPosOffset
		}
	}

	local iY = RY(142)

	for _, tOffset in ipairs(tOffsets) do
		local vOffset = vSettings:Add("DPanel")
		vOffset:SetSize(RY(404), RY(131))
		vOffset:SetPos(RY(28), iY)
		iY = iY + vOffset:GetTall() + RY(16)

		local tTranslate = {}
		if tOffset.name == "Angles" then
			tTranslate = {
				x = "pitch",
				y = "yaw",
				z = "roll"
			}
		end

		local iLabelY = RY(40)

		for _, sOldAxe in ipairs({ "x", "y", "z" }) do
			local sAxe = tTranslate[sOldAxe] or sOldAxe
			local iMinValue = (tOffset.name == "Scale") and 0 or -tOffset.maxvalue

			local vSlider, vButton = Aeris.ACC:CreateSlider(vOffset, iMinValue, tOffset.maxvalue, 1, function(iValue)
				tOffset.value[sAxe] = iValue

				if tOffset.name == "Position" then
					tAccTable.posoffset = tOffset.value
				elseif tOffset.name == "Angles" then
					tAccTable.angleoffset = tOffset.value
				elseif tOffset.name == "Scale" then
					tAccTable.sizeoffset = tOffset.value
				end
			end)

			tOffset.sliders = tOffset.sliders or {}
			tOffset.sliders[sAxe] = vSlider
			vSlider:SetPos(RY(140), iLabelY + RY(10))

			local iCurrentValue = tOffset.value[sAxe] or ((tOffset.name == "Scale") and 1 or 0)
			local iProgress = (iCurrentValue - iMinValue) / (tOffset.maxvalue - iMinValue) * 100
			vSlider.iProgress = iProgress

			local iButtonX = vSlider:GetX() + (vSlider:GetWide() - vButton:GetWide()) * iProgress / 100
			vButton:SetPos(iButtonX, vSlider:GetY())

			iLabelY = iLabelY + RY(32)
		end

		vOffset.Paint = function(_, w, h)
			draw.SimpleText(tOffset.name, Aeris:Font(29, "Medium"), 0, 0, color_white)

			local iTextY = RY(40)
			for _, sOldAxe in ipairs({ "x", "y", "z" }) do
				local sAxe = tTranslate[sOldAxe] or sOldAxe
				draw.SimpleText(
					tOffset.text .. " " .. sOldAxe:upper() .. " : " .. math.Round(tOffset.value[sAxe] or 0, 1),
					Aeris:Font(25, "Regular"),
					0,
					iTextY,
					c.mutedText
				)
				iTextY = iTextY + RY(32)
			end
		end
	end

	if not bForceSave then
		local vCancel = vSettings:Add("Aeris:Button")
		vCancel:SetSize(RY(191), RY(45))
		vCancel:SetPos(RY(28), RY(594))
		vCancel:SetText("")

		vCancel.Paint = function(_, w, h)
			RNDX.Draw(RY(10), 0, 0, w, h, c.cancelBg)
			draw.SimpleText("Annuler", Aeris:Font(25, "Regular"), w / 2, h / 2, c.cancelText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		vCancel.DoClick = function()
			vFrame:Remove()
		end
	end

	vConfirm = vSettings:Add("Aeris:Button")
	if not bForceSave then
		vConfirm:SetSize(RY(191), RY(45))
		vConfirm:SetPos(RY(241), RY(594))
	else
		vConfirm:SetSize(vSettings:GetWide() - RY(28 * 2), RY(45))
		vConfirm:SetPos(RY(28), RY(594))
	end

	vConfirm:SetText("")
	vConfirm.Paint = function(_, w, h)
		RNDX.Draw(RY(10), 0, 0, w, h, Aeris:Color(36, 100, 93))
		draw.SimpleText("Sauvegarder", Aeris:Font(25, "Regular"), w / 2, h / 2, Aeris:Color(0, 238, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	vConfirm.DoClick = function()
		local AngleValue, ScaleValue, PositionValue

		for _, tOffset in ipairs(tOffsets) do
			if tOffset.name == "Position" then
				PositionValue = tOffset.value
			elseif tOffset.name == "Angles" then
				AngleValue = tOffset.value
			elseif tOffset.name == "Scale" then
				ScaleValue = tOffset.value
			end
		end

		local tAccConf = Aeris.ACC.Config.Accessories[sAccID]
		if tAccConf and tAccConf.model then
			if not file.IsDir(DATA_DIR, "DATA") then
				file.CreateDir(DATA_DIR)
			end

			file.Write(GetConfigFileName(tAccConf.model), util.TableToJSON({
				accessoryid = sAccID,
				angleoffset = AngleValue,
				posoffset = PositionValue,
				sizeoffset = ScaleValue,
				boneindex = vDropdown.Selected
			}, true))
		end

		net.Start("Aeris:ACC:ChangeAccessoryOffsets")
		net.WriteString(sAccID)
		net.WriteAngle(AngleValue)
		net.WriteVector(PositionValue)
		net.WriteVector(ScaleValue)
		net.WriteUInt(vDropdown.Selected, 8)
		net.SendToServer()

		vFrame:Remove()
	end
end

hook.Add("CreateMove", "Aeris.ACC.FreezeMove", function(cmd)
	if not IsConfiguring() then return end

	cmd:ClearMovement()
	cmd:RemoveKey(IN_JUMP)
	cmd:RemoveKey(IN_DUCK)
	cmd:RemoveKey(IN_WALK)
	cmd:RemoveKey(IN_SPEED)
	cmd:RemoveKey(IN_USE)
	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)

	if Aeris.ACC._frozenAng then
		cmd:SetViewAngles(Aeris.ACC._frozenAng)
	end
end)

hook.Add("PlayerBindPress", "Aeris.ACC.BlockBinds", function(_, sBind)
	if not IsConfiguring() then return end

	local sLower = string.lower(sBind or "")
	if string.find(sLower, "forward", 1, true)
		or string.find(sLower, "back", 1, true)
		or string.find(sLower, "moveleft", 1, true)
		or string.find(sLower, "moveright", 1, true)
		or string.find(sLower, "jump", 1, true)
		or string.find(sLower, "duck", 1, true)
		or string.find(sLower, "speed", 1, true)
	then
		return true
	end
end)

hook.Add("InputMouseApply", "Aeris.ACC.OrbitCamera", function(cmd, x, y, ang)
	if not IsConfiguring() then return end
	if not input.IsMouseDown(MOUSE_RIGHT) then return end

	Aeris.ACC._camYaw = (Aeris.ACC._camYaw or 0) - x * CAM_SENS
	Aeris.ACC._camPitch = math.Clamp(
		(Aeris.ACC._camPitch or 12) + y * CAM_SENS,
		CAM_PITCH_MIN,
		CAM_PITCH_MAX
	)

	if Aeris.ACC._frozenAng then
		cmd:SetViewAngles(Aeris.ACC._frozenAng)
	end

	return true
end)

hook.Add("CalcView", "Aeris.ACC.CalcView", function(ply, _, _, fov)
	if not IsConfiguring() then return end
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local vFocus = GetFocusPos(ply)
	local aOrbit = Angle(Aeris.ACC._camPitch or 12, Aeris.ACC._camYaw or 0, 0)
	local vDesired = vFocus - aOrbit:Forward() * (Aeris.ACC._camDist or CAM_DIST)

	local tr = util.TraceHull({
		start = vFocus,
		endpos = vDesired,
		mins = Vector(-4, -4, -4),
		maxs = Vector(4, 4, 4),
		filter = ply,
		mask = MASK_SOLID_BRUSHONLY
	})

	local vTargetOrigin = tr.HitPos + tr.HitNormal * 4
	local aTargetAngles = (vFocus - vTargetOrigin):Angle()

	Aeris.ACC._camOrigin = LerpVector(
		FrameTime() * 12,
		Aeris.ACC._camOrigin or vTargetOrigin,
		vTargetOrigin
	)
	Aeris.ACC._camAngles = LerpAngle(
		FrameTime() * 12,
		Aeris.ACC._camAngles or aTargetAngles,
		aTargetAngles
	)

	return {
		origin = Aeris.ACC._camOrigin,
		angles = Aeris.ACC._camAngles,
		fov = fov,
		drawviewer = true
	}
end)

hook.Add("ShouldDrawLocalPlayer", "Aeris.ACC.DrawLocalPlayer", function(ply)
	if ply ~= LocalPlayer() then return end
	if IsConfiguring() then
		return true
	end
end)

local fnOldShouldDraw

hook.Add("Aeris:Loaded", "Aeris.ACC.HideHUD", function()
	if fnOldShouldDraw then return end
	if not Aeris.HUD or not Aeris.HUD.ShouldDraw then return end

	fnOldShouldDraw = Aeris.HUD.ShouldDraw

	function Aeris.HUD.ShouldDraw()
		if IsConfiguring() then
			return false
		end

		return fnOldShouldDraw()
	end
end)

if not fnOldShouldDraw and Aeris.HUD and Aeris.HUD.ShouldDraw then
	fnOldShouldDraw = Aeris.HUD.ShouldDraw

	function Aeris.HUD.ShouldDraw()
		if IsConfiguring() then
			return false
		end

		return fnOldShouldDraw()
	end
end

hook.Add("HUDShouldDraw", "Aeris.ACC.HideHUD", function()
	if not IsConfiguring() then return end

	return false
end)

