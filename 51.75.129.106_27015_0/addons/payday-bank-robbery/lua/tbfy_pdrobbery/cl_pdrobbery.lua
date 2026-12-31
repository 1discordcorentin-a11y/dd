-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/tbfy_pdrobbery/cl_pdrobbery.lua

local LangTbl = PDRobberyConfig.Language[PDRobberyConfig.LanguageToUse]

net.Receive("PBankRB_GotBag", function() local Bool, What = net.ReadBool(), net.ReadString() LocalPlayer().GotBag = Bool LocalPlayer().TypeBag = What end)
net.Receive("PBankRB_Interacting", function()
	local Bool, StartTime, InteractTime = net.ReadBool(), net.ReadFloat(), net.ReadFloat()

	LocalPlayer().Grabbing = Bool
	LocalPlayer().GrabStart = StartTime
	LocalPlayer().InteractTime = InteractTime or 0
end)
net.Receive("PBankRB_Keycard", function() local Bool = net.ReadBool() LocalPlayer().HasKeycard = Bool end)

net.Receive("PBankRB_UpdateEquipment", function() 
	local equipment = net.ReadUInt(4)
	if equipment != 0 then
		local amount = net.ReadUInt(12)
		LocalPlayer().PDEquipment[equipment] = amount 
	else
		LocalPlayer().PDEquipment = {}
	end
end)

net.Receive("PBankRB_DetectorLocation", function()
	vgui.Create("pdbank_detector_location")
end)

surface.CreateFont("paydayr_text", {
	font = "Arial",
	size = 20,
	weight = 1000,
	antialias = true,
})

//Credit to Bobblehead for creating ScissorCircle function
//Modified by ToBadForYou
function render.SetScissorCirclePercent(x,y,radius, Percent)
	if x then
		render.ClearStencil()
		render.SetStencilTestMask(255)
		render.SetStencilWriteMask(255)
		render.SetStencilEnable(true)
		render.SetStencilReferenceValue(1)

		render.SetStencilCompareFunction(STENCIL_NEVER)
		render.SetStencilPassOperation(STENCIL_KEEP)
		render.SetStencilFailOperation(STENCIL_REPLACE)
		render.SetStencilZFailOperation(STENCIL_REPLACE)

		draw.NoTexture()
		surface.SetDrawColor(color_white)

		local poly = {}
		local v = 500
		poly[1] = {x = x, y = y}
		for i = 0, v*Percent do
			poly[i+2] = {x = math.sin(-math.rad(i/v*360)) * (-radius) + x, y = math.cos(-math.rad(i/v*360)) * (-radius) + y}
		end

		surface.DrawPoly(poly)

		render.SetStencilCompareFunction(STENCIL_EQUAL)
		render.SetStencilPassOperation(STENCIL_REPLACE)
		render.SetStencilFailOperation(STENCIL_KEEP)
		render.SetStencilZFailOperation(STENCIL_KEEP)

	else
		render.SetStencilEnable(false)
	end
end

local function drawIconHUD(mat, text, yOffset)
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(5, ScrH()/4 + yOffset, 32, 32)
	draw.SimpleTextOutlined(text,"paydayr_text",45, ScrH()/4+yOffset+18,color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER,2,color_black)
end

local DrillMat = Material("tobadforyou/pd_drill.png")
local ExplosiveMat = Material("tobadforyou/pd_explosives.png")
local KeycardMat = Material("tobadforyou/pd_keycard.png")
local BagMat = Material("tobadforyou/pd_bag.png")
local CircleHUD = Material("tobadforyou/pd_circlehud.png", "noclamp smooth")
local CircleSize = 65
hook.Add("HUDPaint", "PDR_HUDPaint", function()
    local ply = LocalPlayer()
    local trace = {}
    trace.start = ply:GetShootPos()
    trace.endpos = trace.start + ply:GetAimVector() * 100
    trace.filter = ply
    local entity = util.TraceLine(trace).Entity
    if IsValid(entity) && entity.DrawHUD then
        local coords = entity:LocalToWorld(entity:OBBCenter()):ToScreen()
        entity:DrawHUD(coords.x, coords.y)
    end	
	
	local RobbConf = PDRobberyConfig
	local IconStart = 0

	local DrillAmount = ply:getPDEquipment(PDEquipment.DRILL)
	local ExplosiveAmount = ply:getPDEquipment(PDEquipment.EXPLOSIVE)
	local DHUDConf = RobbConf.DrillHUD
	local EHUDConf = RobbConf.ExplosiveHUD
	if PDRobberyConfig.DrillAsEquipment and (DHUDConf == 1 or (DHUDConf == 2 and ply:IsCriminal()) or (DHUDConf == 3 and DrillAmount > 0)) then
		drawIconHUD(DrillMat, DrillAmount, IconStart)
		IconStart = IconStart + 37
	end
	if EHUDConf == 1 or (EHUDConf == 2 and ply:IsCriminal()) or (EHUDConf == 3 and ExplosiveAmount > 0) then
		drawIconHUD(ExplosiveMat, ExplosiveAmount, IconStart)
		IconStart = IconStart + 37
	end
	if ply.GotBag and ply.TypeBag then
		draw.SimpleTextOutlined(string.format(LangTbl.ButtonToDrop, RobbConf.DropBagKeyText),"paydayr_text",ScrW()/2,ScrH()/12+25,color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM,2,color_black)
		drawIconHUD(BagMat, ply.TypeBag, IconStart)
		IconStart = IconStart + 37
    end
	if ply.HasKeycard then
		drawIconHUD(KeycardMat, "", IconStart)
		IconStart = IconStart + 37
	end

	if ply.Grabbing then
		local StartBG = ply.GrabStart
		local ITime = ply.InteractTime

		local Percent = math.Clamp((CurTime() - StartBG) / ITime, 0, 1)
		local TimeLeft = math.Clamp((CurTime() - StartBG - ITime)*-1, 0, ITime)

		local ScX = ScrW()/2
		local ScY = ScrH()/2

		render.SetScissorCirclePercent(ScX,ScY,30, Percent)

		surface.SetMaterial(CircleHUD)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ScX-CircleSize/2, ScY-CircleSize/2, CircleSize, CircleSize)

		render.SetScissorCirclePercent()
	    draw.SimpleTextOutlined(math.Round(TimeLeft,1),"paydayr_text",ScrW()/2,ScrH()/2,color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,2,color_black)
	end
end )

hook.Add("PreDrawHalos", "PDR_DrawHolos", function()
	local tbl = {}
	if LocalPlayer().GotBag then
		if LocalPlayer():IsCriminal() then
			for k,v in pairs(ents.FindByClass("tbfy_pdr_van")) do
				table.insert(tbl, v)
			end
		elseif LocalPlayer():IsGovernment() then
			for k,v in pairs(ents.FindByClass("tbfy_pdr_police_dropoff")) do
				table.insert(tbl, v)
			end
		end
		if #tbl > 0 then
			halo.Add(tbl, Color(255, 0, 0), 5, 5, 1, true, true)
		end
	end
end)

local PDBagLastPress = 0
local PDLastExplosives = 0
hook.Add("Think","PDDrop_Keys",function()
	if LocalPlayer().GotBag and input.IsKeyDown(PDRobberyConfig.DropBagKey) then
		if PDBagLastPress < CurTime() then
			net.Start("PBankRB_DropBag")
			net.SendToServer()
			PDBagLastPress = CurTime() + 1
		end
	elseif LocalPlayer():getPDEquipment(PDEquipment.EXPLOSIVE) > 0 and input.IsKeyDown(PDRobberyConfig.SetExplosivesKey) then
		if PDLastExplosives < CurTime() then
			net.Start("PBankRB_SetExplosives")
			net.SendToServer()
			PDLastExplosives = CurTime() + 1
		end
	end
end)

surface.CreateFont( "MButtonText", {
	font = "default",
	size = 10,
	weight = 1000,
	antialias = true,
} )

surface.CreateFont( "pdr_paneltext", {
	font = "Verdana",
	size = 17,
	weight = 1000,
	antialias = true,
})

local MainPanelColor = Color(243,239,227,245)
local HeaderColor = Color(11,20,40,255)
local TabListColors = Color(215,215,220,255)
local ButtonColor = Color(11,20,40,255)
local ButtonColorHovering = Color(34,48,77,255)
local ButtonColorPressed = Color(49,67,97,255)
local ButtonOutline = Color(34,48,77,255)
local HeaderH = 25

hook.Add("HUDDrawDoorData", "DontDrawSecHUDDoor", function(Door)
	if Door:GetNWBool("keycardreq", false) then return true end
end)

net.Receive("tbfy_EditCameraMenu", function()
	local Screen = net.ReadEntity()
	local CamEdit = vgui.Create("tbfy_camera_edit")
	CamEdit:UpdateSettings(Screen, Screen:GetCamera())
end)

local PANEL = {}

local PanTypes = {
[1] = "Pan",
[2] = "PanLeftMiddleLeft",
[3] = "PanRightMiddleRight",
}
local IdleTypes = {
[1] = "Idle",
[2] = "IdleLeft",
[3] = "IdleRight",
}
local ScreenModels = {
[1] = {N = "Small Screen", M = "models/props_c17/tv_monitor01.mdl", CamPos = Vector(25,0,0), CamLookAt = Vector(0,0,-3), FOV = 90},
[2] = {N = "Small Monitor", M = "models/props_lab/monitor01b.mdl", CamPos = Vector(25,0,0), CamLookAt = Vector(0,0,0), FOV = 75},
[3] = {N = "Computer Screen", M = "models/props/cs_office/computer_monitor.mdl", CamPos = Vector(15,0,10), CamLookAt = Vector(0,0,10), FOV = 120},
[4] = {N = "TV", M = "models/props/cs_office/tv_plasma.mdl", CamPos = Vector(25,0,10), CamLookAt = Vector(0,0,10), FOV = 130},
[5] = {N = "Old Monitor", M = "models/props_lab/monitor01a.mdl", CamPos = Vector(25,0,-5), CamLookAt = Vector(0,0,-5), FOV = 125},
[6] = {N = "Hanging Monitor", M = "models/props_wasteland/controlroom_monitor001b.mdl", CamPos = Vector(30,0,0), CamLookAt = Vector(0,0,-10), FOV = 125},
}
function PANEL:Init()
    self:ShowCloseButton(false)
	self:SetTitle("")
	self:MakePopup()

	self.UpDownAng = 0
	self.LeftRightAng = 0
	self.TypeSelected = 1
	self.ScreenModelID = 1

    self.TopDPanel = vgui.Create("DPanel", self)
	self.TopDPanel.Paint = function(selfp, W,H)
		draw.RoundedBoxEx(8, 0, 0, W, H, HeaderColor, true, true, false, false)
		draw.SimpleText(LangTbl.CameraSettingsMenu, "pdr_paneltext", W/2, H/2, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	self.CameraList = vgui.Create("DScrollPanel", self)
	self.CameraList.Paint = function(selfp, W, H)
		draw.RoundedBox(4, 0, 0, W-15, H, TabListColors)
	end

	self.CameraList.VBar.Paint = function() end
	self.CameraList.VBar.btnUp.Paint = function() end
    self.CameraList.VBar.btnDown.Paint = function() end
	self.CameraList.VBar.btnGrip.Paint = function() end

	self.Camera = vgui.Create( "DModelPanel", self.CameraList)
	self.Camera:SetModel("models/tobadforyou/surveillance_camera.mdl")
	self.Camera:SetFOV(65)
	self.Camera:SetLookAt(Vector(0,0,0))
	self.Camera:SetCamPos(Vector(25,0,0))
	local CameraEnt = self.Camera:GetEntity()
	CameraEnt:SetSequence("Idle")
	self.Camera:SetAnimated(true)
	self.Camera.LayoutEntity = function(selfp, Ent)
		if selfp.ShouldPan then
			if CameraEnt:GetCycle() >= 1 then
				CameraEnt:SetCycle(0)
			end
			selfp:RunAnimation()
		else
			return
		end
	end

	local OldPaint = self.Camera.Paint
	self.Camera.Paint = function(selfp,W,H) draw.RoundedBox(8, 0, 0, W, H, Color(49,67,97,255)) OldPaint(selfp,W,H) end

	self.UpDown = vgui.Create("DNumSlider", self.CameraList)
	self.UpDown:SetText(LangTbl.CamUpDown)
	self.UpDown:SetMin(-45)
	self.UpDown:SetMax(45)
	self.UpDown:SetDecimals(0)
	self.UpDown.Label:SetTextColor(Color(0,0,0,255))
	self.UpDown.OnValueChanged = function(selfp, NewValue)
		self.UpDownAng = NewValue
		if IsValid(CameraEnt) then
			CameraEnt:ManipulateBoneAngles(2, Angle(0, self.UpDownAng, 0))
		end
	end

	self.LeftRight = vgui.Create("DNumSlider", self.CameraList)
	self.LeftRight:SetText(LangTbl.CamLeftRight)
	self.LeftRight:SetMin(-45)
	self.LeftRight:SetMax(45)
	self.LeftRight:SetDecimals(0)
	self.LeftRight.Label:SetTextColor(Color(0,0,0,255))
	self.LeftRight.OnValueChanged = function(selfp, NewValue)
		if self.Camera.ShouldPan then
			self.LeftRightAng = 0
		else
			self.LeftRightAng = NewValue
		end
		if IsValid(CameraEnt) then
			CameraEnt:ManipulateBoneAngles(1, Angle(0, 0, self.LeftRightAng))
		end
	end

	self.CamType = vgui.Create("DComboBox", self.CameraList)
	self.CamType:SetValue("Select Idle Type")
	self.CamType:AddChoice("Middle")
	self.CamType:AddChoice("Left")
	self.CamType:AddChoice("Right")
	self.CamType.OnSelect = function(selfp, index, value)
		self.TypeSelected = index
		if self.Camera.ShouldPan then
			CameraEnt:SetSequence(CameraEnt:LookupSequence(PanTypes[self.TypeSelected]))
		else
			CameraEnt:SetSequence(CameraEnt:LookupSequence(IdleTypes[self.TypeSelected]))
		end
	end

	self.Pan = vgui.Create("DCheckBoxLabel", self.CameraList)
	self.Pan:SetText(LangTbl.CamPan)
	self.Pan:SetValue(0)
	self.Pan.Label:SetTextColor(Color(0,0,0,255))
	self.Pan.OnChange = function(selfp, val)
		if val then
			self.CamType:Clear()
			self.CamType:SetValue("Select Pan Type")
			self.CamType:AddChoice("Pan Left to Right")
			self.CamType:AddChoice("Pan Left to Middle")
			self.CamType:AddChoice("Pan Right to Middle")
			self.LeftRightAng = 0
			CameraEnt:ManipulateBoneAngles(1, Angle(0, 0, self.LeftRightAng))
			CameraEnt:ManipulateBoneAngles(2, Angle(0, self.UpDownAng, 0))
			CameraEnt:SetSequence(CameraEnt:LookupSequence(PanTypes[self.TypeSelected]))
			self.Camera.ShouldPan = true
		else
			self.CamType:Clear()
			self.CamType:SetValue("Select Idle Type")
			self.CamType:AddChoice("Middle")
			self.CamType:AddChoice("Left")
			self.CamType:AddChoice("Right")
			CameraEnt:SetSequence(CameraEnt:LookupSequence(IdleTypes[self.TypeSelected]))
			self.Camera.ShouldPan = false
		end
	end

	self.Screen = vgui.Create( "DModelPanel", self.CameraList)
	self.Screen.LayoutEntity = function(selfp, Ent) end
	local OldPaint = self.Screen.Paint
	self.Screen.Paint = function(selfp,W,H) draw.RoundedBox(8, 0, 0, W, H, Color(49,67,97,255)) OldPaint(selfp,W,H) end

	self.ScreenModel = vgui.Create("DComboBox", self.CameraList)
	self.ScreenModel:SetValue("Select Screen Model")
	for k,v in ipairs(ScreenModels) do
		self.ScreenModel:AddChoice(v.N)
	end
	self.ScreenModel.OnSelect = function(selfp, index, value)
		local STbl = ScreenModels[index]
		self.Screen:SetModel(STbl.M)
		self.Screen:SetCamPos(STbl.CamPos)
		self.Screen:SetLookAt(STbl.CamLookAt)
		self.Screen:SetFOV(STbl.FOV)

		self.ScreenModelID = index
	end

	local STbl = ScreenModels[1]
	self.Screen:SetModel(STbl.M)
	self.Screen:SetFOV(STbl.FOV)
	self.Screen:SetLookAt(STbl.CamLookAt)
	self.Screen:SetCamPos(STbl.CamPos)

	self.Mixer = vgui.Create("DColorMixer", self.CameraList)
	self.Mixer:SetColor(Color(255,255,255,255))
	self.Mixer:SetAlphaBar(false)
	self.Mixer.ValueChanged = function(selfp, C)
		if IsValid(self.Camera) then
			self.Camera:SetColor(Color(C.r,C.g,C.b,C.a))
		end
	end

	self.UpdateScreen = vgui.Create("tbfy_button", self.CameraList)
	self.UpdateScreen:SetBText("Update Screen")
	self.UpdateScreen.DoClick = function()
		net.Start("tbfy_updatescreen")
			net.WriteFloat(self.ScreenModelID)
		net.SendToServer()
	end

	self.UpdateButton = vgui.Create("tbfy_button", self.CameraList)
	self.UpdateButton:SetBText(LangTbl.CameraUpdateSettings)
	self.UpdateButton.DoClick = function()
		local CTbl = self.Mixer:GetColor()
		net.Start("tbfy_update_camerasettings")
			net.WriteFloat(self.UpDownAng)
			net.WriteFloat(self.LeftRightAng)
			net.WriteBool(self.Camera.ShouldPan)
			net.WriteFloat(self.TypeSelected)
			net.WriteFloat(CTbl.r)
			net.WriteFloat(CTbl.g)
			net.WriteFloat(CTbl.b)
		net.SendToServer()
		self:Remove()
	end

	self.CloseButton = vgui.Create("tbfy_button", self)
	self.CloseButton:SetBText("X")
	self.CloseButton.DoClick = function() self:Remove() end
end


function PANEL:UpdateSettings(Screen, Cam)
	if IsValid(Screen) then
		local M = Screen:GetModel()
		local STbl = ScreenModels[1]
		for k,v in ipairs(ScreenModels) do
			if v.M == M then
				STbl = v
				break
			end
		end
		self.Screen:SetModel(M)
		self.Screen:SetFOV(STbl.FOV)
		self.Screen:SetLookAt(STbl.CamLookAt)
		self.Screen:SetCamPos(STbl.CamPos)
	end

	local VCam = self.Camera:GetEntity()
	local BoneAng = Cam:GetManiB()
	self.LeftRightAng = BoneAng.r
	self.UpDownAng = BoneAng.y

	VCam:ManipulateBoneAngles(1, Angle(0, 0, self.LeftRightAng))
	VCam:ManipulateBoneAngles(2, Angle(0, self.UpDownAng, 0))
	self.Mixer:SetColor(Cam:GetColor())
end

function PANEL:Paint(W,H)
	draw.RoundedBoxEx(8, 0, HeaderH, W, H-HeaderH, MainPanelColor,false,false,true,true)
end

local Width, Height = 400, 345
function PANEL:PerformLayout()
	self:SetPos(ScrW()/2-Width/2, ScrH()/2-Height/2)
	self:SetSize(Width, Height)

    self.TopDPanel:SetPos(0,0)
	self.TopDPanel:SetSize(Width,HeaderH)

	local HStart = HeaderH+5
	self.CameraList:SetPos(5,HStart)
	self.CameraList:SetSize(Width+5, Height-35)

	self.Camera:SetPos(Width-165, 5)
	self.Camera:SetSize(150,145)

	self.UpdateButton:SetPos(Width-165,120)
	self.UpdateButton:SetSize(150,30)

	self.Screen:SetPos(Width-165, 160)
	self.Screen:SetSize(150,145)

	self.UpdateScreen:SetPos(Width-165,275)
	self.UpdateScreen:SetSize(150,30)

	local MiddleW = (Width-25-self.Camera:GetWide())/2
	self.UpDown:SetPos(MiddleW-100,5)
	self.UpDown:SetSize(200,25)

	self.ScreenModel:SetPos(10, 100)
	self.ScreenModel:SetSize(125,20)

	self.LeftRight:SetPos(MiddleW-100,40)
	self.LeftRight:SetSize(200,25)

	self.CamType:SetPos(10,75)
	self.CamType:SetSize(125,20)

	self.Pan:SetPos(145,75)
	self.Pan:SetSize(50,20)

	self.Mixer:SetPos(5, 125)
	self.Mixer:SetSize(200,180)

	self.CloseButton:SetPos(Width-HeaderH,HeaderH/2-9)
	self.CloseButton:SetSize(20, 20)
end
vgui.Register("tbfy_camera_edit", PANEL, "DFrame")

//From PAYDAY Banker System
net.Receive("pdbank_depositbox_type", function()
	vgui.Create("pdbank_choose_depositbox_type")
end)

local PANEL = {}

function PANEL:PaintButtons(DermaButton)
	DermaButton.Paint = function()
		local W,H = DermaButton:GetWide(), DermaButton:GetTall()
		derma.SkinHook( "Paint", "Button", DermaButton, W, H )
		surface.SetDrawColor(50,50,50,200)
		surface.DrawRect( 0, 0, W, H)
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, W, H )
	end
end

function PANEL:Init()
    self:ShowCloseButton(false)
	self:SetTitle("")
	self:MakePopup()

    self.ListLayoutL = vgui.Create("DScrollPanel", self)
	//Whacky workaround
	self.ListLayoutL.VBar.Paint = function() end
	self.ListLayoutL.VBar.btnUp.Paint = function() end
    self.ListLayoutL.VBar.btnDown.Paint = function() end
	self.ListLayoutL.VBar.btnGrip.Paint = function() end

	self.Set1x1 = vgui.Create("DButton", self.ListLayoutL)
	self.Set1x1:SetText("Set 1x1")
	self.Set1x1:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set1x1)
	self.Set1x1:SetFont("MButtonText")
	self.Set1x1.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("1x1") net.SendToServer() end

	self.Set2x3 = vgui.Create("DButton", self.ListLayoutL)
	self.Set2x3:SetText("Set 2x3")
	self.Set2x3:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set2x3)
	self.Set2x3:SetFont("MButtonText")
	self.Set2x3.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("2x3") net.SendToServer() end

	self.Set2x5 = vgui.Create("DButton", self.ListLayoutL)
	self.Set2x5:SetText("Set 2x5")
	self.Set2x5:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set2x5)
	self.Set2x5:SetFont("MButtonText")
	self.Set2x5.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("2x5") net.SendToServer() end

    self.ListLayoutR = vgui.Create("DScrollPanel", self)
	//Whacky workaround
	self.ListLayoutR.VBar.Paint = function() end
	self.ListLayoutR.VBar.btnUp.Paint = function() end
    self.ListLayoutR.VBar.btnDown.Paint = function() end
	self.ListLayoutR.VBar.btnGrip.Paint = function() end

	self.Set2x2 = vgui.Create("DButton", self.ListLayoutR)
	self.Set2x2:SetText("Set 2x2")
	self.Set2x2:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set2x2)
	self.Set2x2:SetFont("MButtonText")
	self.Set2x2.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("2x2") net.SendToServer() end

	self.Set2x4 = vgui.Create("DButton", self.ListLayoutR)
	self.Set2x4:SetText("Set 2x4")
	self.Set2x4:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set2x4)
	self.Set2x4:SetFont("MButtonText")
	self.Set2x4.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("2x4") net.SendToServer() end

	self.Set3x3 = vgui.Create("DButton", self.ListLayoutR)
	self.Set3x3:SetText("Set 3x3")
	self.Set3x3:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.Set3x3)
	self.Set3x3:SetFont("MButtonText")
	self.Set3x3.DoClick = function() net.Start("pdbank_depositbox_settype") net.WriteString("3x3") net.SendToServer() end

	self.CloseButton = vgui.Create("DButton", self)
	self.CloseButton:SetText("Close")
	self.CloseButton.DoClick = function() self:Remove() end
	self.CloseButton:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.CloseButton)
end

function PANEL:Paint(W,H)
    surface.SetDrawColor(0,0,0,200)
	surface.DrawRect( 0, 0, W, H)
	surface.SetDrawColor( 0, 0, 0, 255 )
	surface.DrawOutlinedRect( 0, 0, W, H )
end

local Width, Height = 250, 105
function PANEL:PerformLayout()
	self:SetPos(ScrW()/2-Width/2, ScrH()/2-Height/2)
	self:SetSize(Width, Height)

	local WForLayout = Width/2-7.5

	self.ListLayoutL:SetPos(5,5)
	self.ListLayoutL:SetSize(WForLayout, Height-35)

    self.Set1x1:SetSize(WForLayout, 20)

	self.Set2x3:SetPos(0,25)
	self.Set2x3:SetSize(WForLayout, 20)

	self.Set2x5:SetPos(0,50)
	self.Set2x5:SetSize(WForLayout, 20)

	self.ListLayoutR:SetPos(10+WForLayout,5)
	self.ListLayoutR:SetSize(WForLayout, Height-35)

    self.Set2x2:SetSize(WForLayout, 20)

	self.Set2x4:SetPos(0,25)
	self.Set2x4:SetSize(WForLayout, 20)

	self.Set3x3:SetPos(0,50)
	self.Set3x3:SetSize(WForLayout, 20)

	self.CloseButton:SetPos(5,Height-25)
	self.CloseButton:SetSize(Width-10, 20)
end
vgui.Register("pdbank_choose_depositbox_type", PANEL, "DFrame")

local PANEL = {}

function PANEL:PaintButtons(DermaButton)
	DermaButton.Paint = function()
		local W,H = DermaButton:GetWide(), DermaButton:GetTall()
		derma.SkinHook( "Paint", "Button", DermaButton, W, H )
		surface.SetDrawColor(50,50,50,200)
		surface.DrawRect( 0, 0, W, H)
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.DrawOutlinedRect( 0, 0, W, H )
	end
end

function PANEL:Init()
	self:ShowCloseButton(false)
	self:SetTitle("")
	self:MakePopup()

	self.location = vgui.Create("DTextEntry", self)

	self.setLocation = vgui.Create("DButton", self)
	self.setLocation:SetText("Set Location")
	self.setLocation.DoClick = function()
		net.Start("PBankRB_DetectorLocation")
			net.WriteString(self.location:GetValue())
		net.SendToServer()
		 self:Remove()
	 end
	self.setLocation:SetTextColor(Color(200,200,200,255))
	self:PaintButtons(self.setLocation)
end

function PANEL:Paint(W,H)
  surface.SetDrawColor(0,0,0,200)
	surface.DrawRect( 0, 0, W, H)
	surface.SetDrawColor( 0, 0, 0, 255 )
	surface.DrawOutlinedRect( 0, 0, W, H )
end

local Width, Height = 250, 55
function PANEL:PerformLayout()
	self:SetPos(ScrW()/2-Width/2, ScrH()/2-Height/2)
	self:SetSize(Width, Height)

	self.location:SetPos(5, 5)
	self.location:SetSize(Width - 10, 20)

	self.setLocation:SetPos(5,Height-25)
	self.setLocation:SetSize(Width-10, 20)
end
vgui.Register("pdbank_detector_location", PANEL, "DFrame")

hook.Add("tbfy_InitSetup","PDR_InitSetup",function()
	local CatName = "PAYDAY Robbery"
	TBFY_SH:SetupCategory(CatName)

	TBFY_SH:SetupEntity(CatName, "Safe", "tbfy_pdr_safe", "models/props_vtmb/safe.mdl")
	TBFY_SH:SetupEntity(CatName, "Weapon Cache", "tbfy_pdr_cache", "models/props_crates/supply_crate02.mdl", Vector(0,0,6.5))

	TBFY_SH:SetupEntity(CatName, "Deposit Box", "tbfy_pdr_depositbox", "models/tobadforyou/deposit_box.mdl", Vector(0,0,4))
	TBFY_SH:SetupCustomFunctionDraw(CatName, "tbfy_pdr_depositbox", function(SWEP)
		draw.SimpleTextOutlined("Remember to set type after spawning the deposit box","Trebuchet24",ScrW()/2,5,Color(255,255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP,2,Color(0,0,0,255))
		draw.SimpleTextOutlined("(By pressing +USE(E) on the deposit box)","Trebuchet24",ScrW()/2,30,Color(255,255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP,2,Color(0,0,0,255))
	end)

	TBFY_SH:SetupEntity(CatName, "Escape Van", "tbfy_pdr_van", "models/props/cs_militia/van.mdl")
	TBFY_SH:SetupEntity(CatName, "Police Drop-off", "tbfy_pdr_police_dropoff", "models/props/cs_assault/MoneyPallet.mdl")

	TBFY_SH:SetupEntity(CatName, "Security Camera", "tbfy_camera", "models/tobadforyou/surveillance_camera.mdl")
	TBFY_SH:SetupCustomFunctionL(CatName, "tbfy_camera", function(SWEP)
		if IsValid(SWEP.GhostEnt) then
			if SWEP.CurStage == 1 then
					SWEP.CurStage = 2
					net.Start("tbfy_spawn_entity")
						net.WriteString("tbfy_camera")
						net.WriteVector(SWEP.GhostEnt:GetPos())
						net.WriteAngle(SWEP.GhostEnt:GetAngles())
					net.SendToServer()
					SWEP.GhostEnt:SetModel("models/props_c17/tv_monitor01.mdl")
			elseif SWEP.CurStage == 2 then
				SWEP.CurStage = 1
				net.Start("tbfy_spawn_entity")
					net.WriteString("tbfy_screen")
					net.WriteVector(SWEP.GhostEnt:GetPos())
					net.WriteAngle(SWEP.GhostEnt:GetAngles())
				net.SendToServer()
				SWEP.GhostEnt:SetModel("models/tobadforyou/surveillance_camera.mdl")
			end
		end
	end)
	TBFY_SH:SetupCustomFunctionThink(CatName, "tbfy_camera", function(SWEP)
		local Player = SWEP.Owner
		local PTrace = Player:GetEyeTrace()
		local GEnt = SWEP.GhostEnt
		local Offset = Vector(0,0,0)

		if IsValid(GEnt) then
			if SWEP.CurStage == 1 then
				Offset = GEnt:GetForward()*10.5
			elseif SWEP.CurStage == 2 then
				Offset = Vector(0,0,10)
			end

			local Ang = Player:GetAngles()
			GEnt:SetAngles(Angle(0,Ang.y-180,0))
			GEnt:SetPos(PTrace.HitPos+Offset)
		end
	end)

	TBFY_SH:SetupEntity(CatName, "Detector System", "tbfy_pdr_detector", "models/freeman/metal_detector.mdl")
	TBFY_SH:SetupCustomFunctionL(CatName, "tbfy_pdr_detector", function(SWEP)
		if IsValid(SWEP.GhostEnt) then
			if SWEP.CurStage == 1 then
					SWEP.CurStage = 2
					net.Start("tbfy_spawn_entity")
						net.WriteString("tbfy_pdr_detector")
						net.WriteVector(SWEP.GhostEnt:GetPos())
						net.WriteAngle(SWEP.GhostEnt:GetAngles())
					net.SendToServer()
					SWEP.GhostEnt:SetModel("models/props_lab/monitor01a.mdl")
			elseif SWEP.CurStage == 2 then
				SWEP.CurStage = 3
				net.Start("tbfy_spawn_entity")
					net.WriteString("tbfy_pdr_computer")
					net.WriteVector(SWEP.GhostEnt:GetPos())
					net.WriteAngle(SWEP.GhostEnt:GetAngles())
				net.SendToServer()
				SWEP.GhostEnt:SetModel("models/props/de_nuke/light_red2.mdl")
			elseif SWEP.CurStage == 3 then
				SWEP.CurStage = 1
				net.Start("tbfy_spawn_entity")
					net.WriteString("tbfy_pdr_alarm")
					net.WriteVector(SWEP.GhostEnt:GetPos())
					net.WriteAngle(SWEP.GhostEnt:GetAngles())
				net.SendToServer()
				SWEP.GhostEnt:SetModel("models/freeman/metal_detector.mdl")
			end
		end
	end)
	TBFY_SH:SetupCustomFunctionThink(CatName, "tbfy_pdr_detector", function(SWEP)
		local Player = SWEP.Owner
		local PTrace = Player:GetEyeTrace()
		local GEnt = SWEP.GhostEnt
		local Offset = Vector(0,0,0)

		if IsValid(GEnt) then
			if SWEP.CurStage == 1 then
				Offset = Vector(0,0,52)
			elseif SWEP.CurStage == 2 then
				Offset = Vector(0,0,12)
			end

			GEnt:SetPos(PTrace.HitPos+Offset)
			local Ang = Player:GetAngles()
			GEnt:SetAngles(Angle(0,Ang.y-180,0))
		end
	end)

	TBFY_SH:SetupCMDButton(CatName, "Save Escape Vans", "save_vanlocations")
	TBFY_SH:SetupCMDButton(CatName, "Save Police Drop-offs", "save_pdroplocations")
	TBFY_SH:SetupCMDButton(CatName, "Save Safes", "save_safelocations")
	TBFY_SH:SetupCMDButton(CatName, "Save Detector Systems", "save_detectionsystem")
	TBFY_SH:SetupCMDButton(CatName, "Save Weapon Caches", "save_cachelocations")
	TBFY_SH:SetupCMDButton(CatName, "Save Security Cameras", "save_securitycameras")
	TBFY_SH:SetupCMDButton(CatName, "Save Keycard Systems", "save_keycardsystem")
	TBFY_SH:SetupCMDButton(CatName, "Save Depositboxes", "save_rdepositboxes")
	TBFY_SH:SetupCMDButton(CatName, "Respawn All Entities", "pd_respawn_ents")
end)

