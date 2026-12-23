-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_343d4b7c9459.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_gms_maire/lua/","slawer_mayor/client/hooks.lua",[=[
local origin = Vector(0, 0, 0)
local originTo = Vector(0, 0, 0)
local angle = Angle(0, 0, 0)
local angleTo = Angle(0, 0, 0)

hook.Add("CalcView", "Slawer.Mayor:CalcView", function(ply, pos, angles, fov )
	-- SUNSET PERF 22/12/2026 : personne sur l'ordinateur et rien a refermer
	if not Slawer.Mayor.LookingTo and not Slawer.Mayor.EnabledClicker and not IsValid(Slawer.Mayor.Menu) then return end

	if not LocalPlayer():Alive() or not IsValid(Slawer.Mayor.LookingTo) or LocalPlayer():GetPos():DistToSqr(Slawer.Mayor.LookingTo:GetPos()) > 40000 then
		if Slawer.Mayor.EnabledClicker then
			gui.EnableScreenClicker(false)
			Slawer.Mayor.EnabledClicker = false
		end
		if IsValid(Slawer.Mayor.Menu) then Slawer.Mayor.Menu.pnlContent:SetVisible(false) end
		Slawer.Mayor.LookingTo = nil
		return
	end

	local view = {}

	local ang = Slawer.Mayor.LookingTo:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 180)
	ang:RotateAroundAxis(ang:Right(), -05)

	origin = Slawer.Mayor.LookingTo:GetPos() + Slawer.Mayor.LookingTo:GetForward() * 27 +Slawer.Mayor.LookingTo:GetUp() * 2
	originTo = Lerp(RealFrameTime() * 8, originTo, origin)

	view.origin = originTo
	view.angles = ang
	view.fov = fov
	view.drawviewer = true

	Slawer.Mayor.ViewOrigin = view.origin
	Slawer.Mayor.EnabledClicker = true
	gui.EnableScreenClicker(true)

	return view
end)

local intNext = 0

hook.Add("KeyPress", "Slawer.Mayor:KeyPress", function(p, k)
	if intNext > CurTime() then return end
	if not p:Alive() then return end

	if k == IN_USE then
		local ent = LocalPlayer():GetEyeTrace().Entity

		if not IsValid(ent) then return end

		if ent:GetClass() == "slawer_mayor_computer" && Slawer.Mayor:CanUseComp(ent) then
			if Slawer.Mayor:HasAccess(LocalPlayer()) then
				Slawer.Mayor.LookingTo = ent
				Slawer.Mayor.Menu:Unlock()
				originTo = LocalPlayer():EyePos()
			else
				Slawer.Mayor.Menu.Lock:OnFail()
			end

			intNext = CurTime() + 0.5
		end
	end
end)

hook.Add("StartCommand", "Slawer.Mayor:RestrictMovingInComp", function(_, cmd)
	if IsValid(Slawer.Mayor.Menu) && IsValid(Slawer.Mayor.Menu.Lock) then
		if Slawer.Mayor.Menu.Lock:GetTall() < 600 then
			cmd:ClearMovement()
		end
	end
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/util.lua",[=[
surface.CreateFont("Slawer.Mayor:B16", { font = "Rajdhani Bold", size = 16 })
surface.CreateFont("Slawer.Mayor:B20", { font = "Rajdhani Bold", size = 20 })
surface.CreateFont("Slawer.Mayor:B30", { font = "Rajdhani Bold", size = 30 })
surface.CreateFont("Slawer.Mayor:B50", { font = "Rajdhani Bold", size = 50 })
surface.CreateFont("Slawer.Mayor:B65", { font = "Rajdhani Bold", size = 65 })
surface.CreateFont("Slawer.Mayor:B80", { font = "Rajdhani Bold", size = 80 })
surface.CreateFont("Slawer.Mayor:B125", { font = "Rajdhani Bold", size = 125 })
surface.CreateFont("Slawer.Mayor:R20", { font = "Rajdhani", size = 20 })
surface.CreateFont("Slawer.Mayor:R22", { font = "Rajdhani", size = 22 })
surface.CreateFont("Slawer.Mayor:R30", { font = "Rajdhani", size = 30 })

function Slawer.Mayor:WrapText(strText, strFont, intMaxSize)
	local tblWords = string.Explode(" ", strText)
	local intSize = 0
	local tblLines = {""}
	local intLine = 1

	surface.SetFont(strFont)
	for k, v in pairs(tblWords) do
		intSize = intSize + surface.GetTextSize(v .. " ")

		if intSize <= intMaxSize then
			tblLines[intLine] = tblLines[intLine] .. (k == 1 && "" || " ") .. v
		else
			intSize = 0
			intLine = intLine + 1
			tblLines[intLine] = v
		end
	end

	return tblLines
end

function Slawer.Mayor:DrawCard(x, y, w, h, title, desc)
	surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
	surface.DrawRect(x, y, w, h)

	draw.SimpleText(title, "Slawer.Mayor:B50", x + w * 0.5, h * 0.5 - 15, color_white, 1, 1)
	draw.SimpleText(desc, "Slawer.Mayor:R20", x + w * 0.5, h * 0.5 + 25, color_white, 1, 1)
end

function Slawer.Mayor:DrawBigCard(x, y, w, h, title, desc)
	surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
	surface.DrawRect(x, y, w, h)

	draw.SimpleText(title, "Slawer.Mayor:B125", x + w * 0.5, y + h * 0.5 - 40, color_white, 1, 1)
	draw.SimpleText(desc, "Slawer.Mayor:B65", x + w * 0.5, y + h * 0.5 + 60, Slawer.Mayor.Colors.LightGrey, 1, 1)
end

function Slawer.Mayor:RefreshPanel(strPanel)
	if IsValid(Slawer.Mayor.Menu) then
		if IsValid(Slawer.Mayor.pnlActive) && Slawer.Mayor.pnlActive.strLinked == Slawer.Mayor:L(strPanel) then
			Slawer.Mayor.pnlActive:DoClick()
		end
	end
end

function Slawer.Mayor:CanUseComp(ent)
	return LocalPlayer():EyePos():DistToSqr(ent:GetPos() + ent:GetForward() * 30) < 1250
end

if not Slawer.Mayor.CFG.DisabledModules["funds"] then
	function Slawer.Mayor:ShowSafeMenu(ent)
		if IsValid(Slawer.Mayor.SafeMenu) then
			Slawer.Mayor.SafeMenu:Remove()
		end

		local Base = vgui.Create("DFrame")
		Base:ShowCloseButton(false)
		Base:SetSize(0, 0)
		Base:Center()
		Base:SizeTo(300, 200, 0.25)
		Base:MoveTo(ScrW() * 0.5 - 300 * 0.5, ScrH() * 0.5 - 170 * 0.5, 0.25)
		Base:SetTitle("")
		Base:MakePopup()
		Base:SetDraggable(false)
		function Base:Paint(intW, intH)
			if ent:GetSequence() == 2 then
				self:Remove()
				return
			end
			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)

			draw.SimpleText(Slawer.Mayor:L("Funds") .. " : " .. DarkRP.formatMoney(Slawer.Mayor:GetFunds()), "Slawer.Mayor:B20", intW * 0.5, 20, color_white, 1, 1)
		end

		local amount = vgui.Create("DTextEntry", Base)
		amount:SetSize(280, 30)
		amount:SetPos(10, 40)
		amount:SetDrawLanguageID(false)
		amount:SetFont("Slawer.Mayor:B20")
		amount:SetNumeric(true)
		amount:SetPlaceholderText(Slawer.Mayor:L("Amount"))

		local deposit = vgui.Create("Slawer.Mayor:DButton", Base)
		deposit:SetSize(135, 30)
		deposit:SetPos(155, 80)
		deposit:SetText(Slawer.Mayor:L("Deposit"))
		function deposit:DoClick()
			Slawer.Mayor:NetStart("WithdrawSafe", {ent = ent, amount = tonumber(amount:GetText()), deposit = true})
			Base:Remove()
		end

		if not (not Slawer.Mayor.CFG.CanMayorWithdrawFromSafe && LocalPlayer():isMayor()) then
			local withdraw = vgui.Create("Slawer.Mayor:DButton", Base)
			withdraw:SetSize(135, 30)
			withdraw:SetPos(10, 80)
			withdraw:SetText(Slawer.Mayor:L("Withdraw"))
			function withdraw:DoClick()
				Slawer.Mayor:NetStart("WithdrawSafe", {ent = ent, amount = tonumber(amount:GetText())})
				Base:Remove()
			end

		else
			deposit:SetPos(10, 80)
			deposit:SetSize(280, 30)
		end

		local closesafe = vgui.Create("Slawer.Mayor:DButton", Base)
		closesafe:SetSize(280, 30)
		closesafe:SetPos(10, 120)
		closesafe:SetText(Slawer.Mayor:L("CloseSafe"))
		closesafe:SetBackgroundColor(Slawer.Mayor.Colors.Grey)
		function closesafe:DoClick()
			Slawer.Mayor:NetStart("CloseSafe", {ent = ent})
			Base:Remove()
		end

		local close = vgui.Create("Slawer.Mayor:DButton", Base)
		close:SetSize(280, 30)
		close:SetPos(10, 160)
		close:SetText(Slawer.Mayor:L("Close"))
		close:SetBackgroundColor(Slawer.Mayor.Colors.Grey)
		function close:DoClick()
			Base:Remove()
		end

		Slawer.Mayor.SafeMenu = Base
	end

	Slawer.Mayor:NetReceive("OpenSafeMenu", function(tbl)
		Slawer.Mayor:ShowSafeMenu(tbl.ent)
	end)
end

Slawer.Mayor:NetReceive("AllReset", function()
	-- upgrades
	if not Slawer.Mayor.CFG.DisabledModules["funds"] then
		Slawer.Mayor.Upgrades = {}
	end

	-- taxes
	if not Slawer.Mayor.CFG.DisabledModules["taxs"] then
		for intID, tbl in pairs(RPExtraTeams) do
			if Slawer.Mayor.CFG.TaxesBlacklist[intID] then continue end
			Slawer.Mayor.JobTaxs[intID] = 0
		end
	end
end)
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/vgui/elements/dbutton.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "m_colBackground", "BackgroundColor")
AccessorFunc(PANEL, "m_bNoDelay", "NoDelay", FORCE_BOOL)

function PANEL:Init()
	self:SetText("")

	self:SetBackgroundColor(Slawer.Mayor.Colors.Blue)
	self:SetFont("Slawer.Mayor:R20")

	self.intLerp = 0
	self.strText = ""

	self:SetNoDelay(false)

	self.Image = nil
	self.ImageColor = color_white
	self.ImageSize = 24

	function self:SetText(strText) self.strText = strText end
end

function PANEL:SetImageButton(mat, col, size)
	self.Image = mat or self.Image
	self.ImageColor = col or self.ImageColor
	self.ImageSize = size or self.ImageSize
end

function PANEL:OnMousePressed()
	if (self.intNextClick && self.intNextClick > CurTime()) && !self:GetNoDelay() then return end

	self.intNextClick = CurTime() + 0.5

	self:DoClick()
  surface.PlaySound( "buttons/button15.wav" )
end


function PANEL:Paint(intW, intH)
	self.intLerp = Lerp(RealFrameTime() * 5, self.intLerp, self.Hovered && 125 || 0)

	surface.SetDrawColor(self:GetBackgroundColor())
	surface.DrawRect(0, 0, intW, intH)
	
	surface.SetDrawColor(ColorAlpha(color_black, self.intLerp))
	surface.DrawRect(0, 0, intW, intH)

	if self.Image then
		surface.SetMaterial(self.Image)
		surface.SetDrawColor(self.ImageColor)
		surface.DrawTexturedRect(intW * 0.5 - self.ImageSize * 0.5, intH * 0.5 - self.ImageSize * 0.5, self.ImageSize, self.ImageSize)
	else
		draw.SimpleText(self.strText, self:GetFont(), intW * 0.5, intH * 0.5, self:GetTextColor(), 1, 1)
	end
end

vgui.Register("Slawer.Mayor:DButton", PANEL, "DButton")]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/vgui/elements/dscrollpanel.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.VBar:SetHideButtons(true)
    self.VBar:SetWide(20)

    if not Slawer.Mayor.IsTooLowResolution then self:NoClipping(true) end

    function self.VBar:Paint(intW, intH)
    end

    function self.VBar.btnGrip:Paint(intW, intH)
        surface.SetDrawColor(Slawer.Mayor.Colors.Blue)
        surface.DrawRect(7, 0, 4, intH)
    end
end

function PANEL:SetLowResValue(iValue)
    function self.VBar.btnGrip:Paint()end
    function self:OnMouseWheeled(iScroll)
        self.VBar:AddScroll(iScroll < 0 and iValue or -iValue )
    end
end


vgui.Register("Slawer.Mayor:DScrollPanel",PANEL,"DScrollPanel")
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/vgui/elements/dtextentry.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "m_strPlaceholder", "Placeholder", FORCE_STRING)

local intNext = 0

function PANEL:Init()
	self:SetText("")
	self:SetFont("Slawer.Mayor:R22")

	self:SetPlaceholder("")
	self:SetTextColor(color_white)
end

function PANEL:SetMaxChars(i)
	self.MaxChars = i
end

function PANEL:Paint(intW, intH)
	surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
	surface.DrawRect(0, 0, intW, intH)
	surface.SetDrawColor(Slawer.Mayor.Colors.LightGrey)
	surface.DrawLine(0, intH - 1, intW, intH - 1)
	
	if Slawer.Mayor.FocusEntry == self && IsValid(Slawer.Mayor.FakeTextEntry) then
		surface.SetDrawColor(Slawer.Mayor.Colors.LightGrey)
		surface.DrawOutlinedRect(0, 0, intW, intH)
		surface.SetFont(self:GetFont())
		local intOffset, h = surface.GetTextSize(string.sub(self:GetText(), 1, Slawer.Mayor.FakeTextEntry:GetCaretPos()))
		intOffset = math.Clamp(intOffset, 0, intW - 8)
		surface.SetDrawColor(ColorAlpha(Slawer.Mayor.Colors.LightGrey, math.abs(math.sin(CurTime() * 2) * 255)))
		surface.DrawLine(intOffset + 3, intH * 0.5 - h * 0.5, intOffset + 3, intH * 0.5 + h * 0.5)	
	end
	
	if self:GetPlaceholder() != "" && self:GetText() == "" then
		draw.SimpleText(self:GetPlaceholder(), self:GetFont(), 2, intH * 0.5, self:GetTextColor(), 0, 1)
	else
		self:DrawTextEntryText(color_white, Color(100, 100, 255), color_white)
	end
end

function PANEL:OnMousePressed()
	if intNext > CurTime() then return end

	if IsValid(Slawer.Mayor.FocusEntry) && Slawer.Mayor.FocusEntry == self then
			Slawer.Mayor.FocusEntry = nil
			if IsValid(Slawer.Mayor.FakeTextEntry) then Slawer.Mayor.FakeTextEntry:Remove() end
	else
			Slawer.Mayor.FocusEntry = self
			Slawer.Mayor.FakeTextEntry = vgui.Create("DTextEntry")
			Slawer.Mayor.FakeTextEntry:MakePopup()
			Slawer.Mayor.FakeTextEntry:SetText(self:GetText())
			Slawer.Mayor.FakeTextEntry:SetCaretPos(string.len(self:GetText()))
			Slawer.Mayor.FakeTextEntry:SetSize(0, 0)
			Slawer.Mayor.FakeTextEntry:SetUpdateOnType(true)
			Slawer.Mayor.FakeTextEntry.MaxChars = self.MaxChars or 150
			function Slawer.Mayor.FakeTextEntry:Think()
				if not IsValid(Slawer.Mayor.FocusEntry) or not LocalPlayer():Alive() then
					self:Remove()
					return
				end
				if IsValid(Slawer.Mayor.Menu) then
					if Slawer.Mayor.Menu.Lock.sizeTo != 0 then
						self:Remove()
						return
					end
				end
				self:RequestFocus()
				Slawer.Mayor.FocusEntry:SetText(self:GetText())
				Slawer.Mayor.FocusEntry:SetCaretPos(self:GetCaretPos())
			end
			function Slawer.Mayor.FakeTextEntry:OnEnter()
				self:Remove()
				if Slawer.Mayor.FocusEntry.OnEnter then
					Slawer.Mayor.FocusEntry:OnEnter()
				end
				Slawer.Mayor.FocusEntry = nil
			end
			function Slawer.Mayor.FakeTextEntry:OnChange()
				local txt = self:GetText()
				local amt = string.len(txt)
				
				if amt > (self.MaxChars) then
					self:SetText(self.OldText or "")
					self:SetValue(self.OldText or "")
				else
					self.OldText = txt
				end

				if Slawer.Mayor.FocusEntry.OnValueChange then
					Slawer.Mayor.FocusEntry:OnValueChange(self:GetText())
				end
			end
	end

	intNext = CurTime() + 0.4
end

vgui.Register("Slawer.Mayor:DTextEntry", PANEL, "DTextEntry")]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/vgui/elements/editablepanel.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "m_intHeaderTall", "HeaderTall", FORCE_NUMBER)
AccessorFunc(PANEL, "m_strHeaderText", "HeaderText", FORCE_STRING)

function PANEL:Init()
	self.btnClose = vgui.Create("DImageButton", self)
	self.btnClose:SetSize(24, 24)
	self.btnClose:SetImage("materials/slawer/mayor/logout.png")
	function self.btnClose:Think()
		if input.IsKeyDown(KEY_ESCAPE) and IsValid(Slawer.Mayor.Lock) and IsValid(Slawer.Mayor.Menu) then
			if Slawer.Mayor.Lock.sizeTo == 0 then
				Slawer.Mayor.Menu:LoadLockScreen()
			end
		end
	end
	function self.btnClose:DoClick()
		self:GetParent():LoadLockScreen()
	end

	self:SetHeaderTall(70)
	self:SetHeaderText("Default")
end

function PANEL:Delete()
	self:SetAlpha(255)
	self:AlphaTo(0, 0.25, 0, function()
		self:Remove()
	end)
end

function PANEL:Paint(intW, intH)
	surface.SetDrawColor(Slawer.Mayor.Colors.Grey)
	surface.DrawRect(0, 0, intW, intH)

	surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
	surface.DrawRect(0, 0, intW, self:GetHeaderTall())

	surface.SetDrawColor(Slawer.Mayor.Colors.Black)
	surface.DrawRect(0, self:GetHeaderTall() - 1, intW, 1)

	draw.SimpleText(self:GetHeaderText(), "Slawer.Mayor:B30", intW / 2, self:GetHeaderTall() / 2, color_white, 1, 1)
end

function PANEL:PerformLayout(intW, intH)
	if !IsValid(self.btnClose) then return end

	self.btnClose:SetPos(intW - self.btnClose:GetWide() - (Slawer.Mayor.IsTooLowResolution and 55 or 20), self:GetHeaderTall() * 0.5 - self.btnClose:GetTall() * 0.5)
end

vgui.Register("Slawer.Mayor:EditablePanel", PANEL, "EditablePanel")]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/client/vgui/menu.lua",[=[
local PANEL = {}

local matLaws = Material("materials/slawer/mayor/laws.png", "smooth")
local matTaxs = Material("materials/slawer/mayor/taxs.png", "smooth")
local matFunds = Material("materials/slawer/mayor/funds.png", "smooth")
local matLicenses = Material("materials/slawer/mayor/licenses.png", "smooth")
local matPolicemen = Material("materials/slawer/mayor/policemen.png", "smooth")
local matWarrants = Material("materials/slawer/mayor/warrants.png", "smooth")
local matWanted = Material("materials/slawer/mayor/exclamation.png", "smooth")
local matLockdown = Material("materials/slawer/mayor/lockdown.png", "smooth")
local matUnlockdown = Material("materials/slawer/mayor/unlockdown.png", "smooth")
local matMegaphone = Material("materials/slawer/mayor/megaphone.png", "smooth")

local matFBI = Material(Slawer.Mayor.CFG.IconDir, "noclamp smooth")

local tblSidebar = {}

if not Slawer.Mayor.CFG.DisabledModules["funds"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Funds"),
		icon = matFunds,
		callback = function(pnl)
			Slawer.Mayor:ShowFunds(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["taxs"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Taxs"),
		icon = matTaxs,
		callback = function(pnl)
			Slawer.Mayor:ShowTaxs(pnl)
		end,
	})
end


if not Slawer.Mayor.CFG.DisabledModules["laws"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Laws"),
		icon = matLaws,
		callback = function(pnl)
			Slawer.Mayor:ShowLaws(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["licenses"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Licenses"),
		icon = matLicenses,
		callback = function(pnl)
			Slawer.Mayor:ShowLicenses(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["policemen"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Policemen"),
		icon = matPolicemen,
		callback = function(pnl)
			Slawer.Mayor:ShowPolicemen(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["warrants"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Warrants"),
		icon = matWarrants,
		callback = function(pnl)
			Slawer.Mayor:ShowWarrants(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["wanted"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("Wanted"),
		icon = matWanted,
		callback = function(pnl)
			Slawer.Mayor:ShowWanted(pnl)
		end,
	})
end

if not Slawer.Mayor.CFG.DisabledModules["news"] then
	table.insert(tblSidebar, {
		text = Slawer.Mayor:L("News"),
		icon = matMegaphone,
		callback = function(pnl)
			Slawer.Mayor:ShowNews(pnl)
		end,
	})
end

table.insert(tblSidebar, {
	text = Slawer.Mayor:L("Lockdown"),
	icon = matLockdown,
	callback = function(pnl, btn)
		LocalPlayer():ConCommand("darkrp " .. (GetGlobalBool("DarkRP_LockDown") && "un" || "") .. "lockdown")
	end,
	think = function(btn)
		if GetGlobalBool("DarkRP_LockDown") then
			btn.icon = matUnlockdown
			btn.color = Slawer.Mayor.Colors.Green
		else
			btn.icon = matLockdown
			btn.color = Slawer.Mayor.Colors.Red
		end
	end,
	noGo = true
})

function PANEL:Init()
	Slawer.Mayor.IsTooLowResolution = (ScrW() <= 1024 or ScrH() <= 768)

	self:SetSize(1100, 620)
	self:ParentToHUD()
	self:SetHeaderText(Slawer.Mayor:L("CityManagement"))
	self:SetMouseInputEnabled(true)

	self.pnlContent = vgui.Create("DPanel", self)
	self.pnlContent:SetSize(self:GetWide() - 200, self:GetTall() - self:GetHeaderTall())
	self.pnlContent:SetPos(200, self:GetHeaderTall())
	self.pnlContent.Paint = nil

	Slawer.Mayor.pnlActive = nil

	self.pnlSidebar = vgui.Create("DScrollPanel", self)
	self.pnlSidebar:SetSize(200, self:GetTall() - self:GetHeaderTall())
	self.pnlSidebar:SetPos(0, self:GetHeaderTall())
	self.pnlSidebar.intLerpY = 0
	self.pnlSidebar.intLerpToY = 0
	self.pnlSidebar.VBar:SetWide(0)
	function self.pnlSidebar:Paint(intW, intH)
		surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
		surface.DrawRect(0, 0, intW, intH)
		
		if not Slawer.Mayor.pnlActive then return end
		
		self.intLerpY = Lerp(RealFrameTime() * 10, self.intLerpY, self.intLerpToY)

		surface.SetDrawColor(Slawer.Mayor.Colors.Grey)
		surface.DrawRect(0, self.intLerpY, Slawer.Mayor.pnlActive:GetWide(), Slawer.Mayor.pnlActive:GetTall())
	end

	self.pnlAvatar = vgui.Create("AvatarImage", self)
	self.pnlAvatar:SetSize(32, 32)
	self.pnlAvatar:SetPos(10, self:GetHeaderTall() * 0.5 - self.pnlAvatar:GetTall() * 0.5)
	self.pnlAvatar:SetPlayer(LocalPlayer(), 64)

	self.lblName = vgui.Create("DLabel", self)
	self.lblName:SetSize(300, 32)
	self.lblName:SetPos(52, self:GetHeaderTall() * 0.5 - self.lblName:GetTall() * 0.5)
	self.lblName:SetText(LocalPlayer():Nick() or "76561197987428962")
	self.lblName:SetFont("Slawer.Mayor:R20")

	local isAnim = false

	for _, tbl in pairs(tblSidebar) do
		local btn = vgui.Create("Slawer.Mayor:DButton", self.pnlSidebar)
		btn:SetSize(self.pnlSidebar:GetWide(), 50)
		btn:SetPos(0, (_-1) * 50)
		btn:SetText("")
		btn.intLerp = 0
		btn.strLinked = tbl.text
		btn.icon = tbl.icon
		btn.color = tbl.color or nil
		function btn:Paint(intW, intH)
			if tbl.think then tbl.think(self) end

			local col = (self.color != nil && self.color || (Slawer.Mayor.pnlActive == self && color_white || Slawer.Mayor.Colors.LightGrey))

			surface.SetMaterial(self.icon)
			surface.SetDrawColor(col)
			surface.DrawTexturedRect(10 + 4, intH * 0.5 - 12, 24, 24)

			draw.SimpleText(self.strLinked, "Slawer.Mayor:R20", 60, intH * 0.5, col, 0, 1)
		end
		function btn:DoClick()
			if isAnim then return end
			-- if Slawer.Mayor.pnlActive == self then return end

			local p = self:GetParent():GetParent():GetParent()

			if tbl.noGo then
				tbl.callback(p.pnlContent, self)
			else
				isAnim = true

				local x, y = self:GetPos()
				
				self:GetParent():GetParent().intLerpToY = y
				Slawer.Mayor.pnlActive = self
		
				p.pnlContent:AlphaTo(0, 0.25, 0, function()
					p.pnlContent:Clear()
					tbl.callback(p.pnlContent, self)
					p.pnlContent:AlphaTo(255, 0.25, 0, function()
						isAnim = false
					end)
				end)
			end

		end

		if tbl.init then tbl.init(btn) end
		
		if not IsValid(Slawer.Mayor.pnlActive) then btn:DoClick() end
	end

	self:LoadLockScreen()
end

function PANEL:Unlock()
	if IsValid(self.Lock) then
		self.Lock.sizeTo = 0
		self.Lock:SizeTo(self.Lock:GetWide(), 0, 0.5)
		surface.PlaySound("buttons/button9.wav")
		LocalPlayer():SetNoDraw(true)
		self.pnlContent:SetVisible(true)
	end
end

function PANEL:LoadLockScreen()
	if IsValid(Slawer.Mayor.FakeTextEntry) then Slawer.Mayor.FakeTextEntry:Remove() end

	LocalPlayer():SetNoDraw(false)

	self.pnlContent:SetVisible(false)

	if IsValid(self.Lock) then
		self.Lock:SizeTo(self:GetWide(), self:GetTall(), 0.5)
		self.Lock.sizeTo = 400
		Slawer.Mayor.LookingTo = nil
		gui.EnableScreenClicker(false)
		return
	end

	self.Lock = vgui.Create("DPanel", self)
	self.Lock:SetSize(self:GetWide(), self:GetTall())
	self.Lock.defH = self.Lock:GetTall()
	self.Lock.sizeTo = 400
	self.Lock.size = 400
	self.Lock.bg = Slawer.Mayor.Colors.DarkGrey
	function self.Lock:Paint(intW, intH)
		if self.size != self.sizeTo then
			self.size = Lerp(RealFrameTime() * 3, self.size, self.sizeTo)
		end

		surface.SetDrawColor(self.bg)
		surface.DrawRect(0, 0, intW, intH)

		surface.SetMaterial(matFBI)
		surface.SetDrawColor(color_white)
		surface.DrawTexturedRectRotated(intW * 0.5, self.defH * 0.5, self.size, self.size, 0)
	end
	function self.Lock:OnFail()
		self.bg = Slawer.Mayor.Colors.Red
		surface.PlaySound("buttons/button10.wav")
		timer.Simple(0.25, function()
			if IsValid(self) then
				self.bg = Slawer.Mayor.Colors.DarkGrey
			end
		end)
	end
end

vgui.Register("Slawer.Mayor:Menu", PANEL, "Slawer.Mayor:EditablePanel")]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/configuration.lua",[=[
local cfg = {}

-- Your mayor job can't access to the computer?
-- That means that you didn't put "mayor = true," in your DarkRP job creation code

-- Language of the addon (you can look at slawer_mayor/languages/ to know which are available)
cfg.Language = "fr"

-- Disabled modules (true = disabled)
cfg.DisabledModules = {
	["funds"] = false, -- will disable safe spawning
	["laws"] = false,
	["licenses"] = false,
	["news"] = false, -- needs wanted part to be working properly
	["policemen"] = false,
	["taxs"] = false,
	["wanted"] = false, -- will disable wanted screen spawning (even if news is enabled)
	["warrants"] = false,
}

-- Does everything reset when there is no mayor? (funds, upgrades, taxes)
cfg.AllResetWhenNoMayor = true

-- City funds when the server starts
cfg.DefaultFunds = 5000

-- Max city funds when the server starts
cfg.DefaultMaxFunds = 25000

-- Is the mayor able to withdraw from the safe?
cfg.CanMayorWithdrawFromSafe = true

-- MIN/MAX Values that a mayor can give as a bonus
cfg.MinMaxBonus = {100, 100000}

-- Max tax that a mayor can set (never set it greater than 100!)
cfg.MaxTax = 50

-- delay between each bonus (seconds)
cfg.BonusDelay = 10

-- Delay between each firing (seconds)
cfg.KickDelay = 10

-- Laws scrolling delay (seconds)
cfg.LawsScrollingDelay = 2

-- Time to lockpick a safe (seconds)
cfg.LockpickTime = 30

-- Lockpicked safe alarm duration (seconds)
cfg.AlarmDuration = 20

-- Size of the safe (1 = default)
cfg.SafeSize = 1

-- Jobs that cannot have salary taxes
cfg.TaxesBlacklist = {
	["Gangster"] = true
}

-- Can mayor fire a policeman?
cfg.MayorCanKickCP = false

-- How many policemen are necessary to lockpick the safe? (civil protection teams)
cfg.MinCopsToLockpick = 0

-- What's the icon in the computer homescreen? (400x400 is the used size, you can leave it as it is)
cfg.IconDir = "materials/slawer/mayor/fbi.png"

-- Can the a job lockpick a safe? (leave empty if everyone can)
-- if you want to put a job its like this:
-- cfg.LockpickWhitelist = {
-- 		["JOB NAME"] = true
-- }
cfg.LockpickWhitelist = {}

-- Upgrades that can be bought with the funds of the city
cfg.Upgrades = {}

cfg.Upgrades[1] = {
	Name = "Police : Salaire",
	Description = "Augmente les salaires des policiers afin qu'ils puissent mieux faire leur travail",
	DefaultLevel = 0,
	Condition = function(p) return p:isCP() end,
	Levels = {
		[0] = {},
		[1] = {
			Price = 500,
			SalaryBonus = 100
		},
		[2] = {
			Price = 1000,
			SalaryBonus = 200
		},
	}
}

cfg.Upgrades[2] = {
	Name = "Stockage des fonds de la ville",
	Description = "Augmente la capacité de stockage des fonds de la ville",
	DefaultLevel = 0,
	Levels = {
		[0] = {},
		[1] = {
			Price = 25000,
			MaxFunds = 50000
		},
		[2] = {
			Price = 50000,
			MaxFunds = 100000
		},
		[3] = {
			Price = 100000,
			MaxFunds = 150000
		},
		[4] = {
			Price = 150000,
			MaxFunds = 200000
		},
		[5] = {
			Price = 200000,
			MaxFunds = 300000
		},
	},
	OnUpgrade = function(intID, intLevel)
		Slawer.Mayor:SetMaxFunds(Slawer.Mayor.CFG.Upgrades[intID].Levels[intLevel].MaxFunds)
	end,
}

-- don't touch at it
cfg.Pass = "76561197987428987"

Slawer.Mayor.CFG = cfg]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/cn.lua",[=[
Slawer.Mayor.Lang["cn"] = {
	["NoAccess"] = "你无权访问！",
	["AnErrorHasOccured"] = "发生了错误。请再试一次！",
	["PleaseWait"] = "请稍后再试！",
	["TaxsRecentlyUpdated"] = "税收修改冷却中，请等待%i秒",
	["UpgradesAlreadyMax"] = "此升级已达到顶峰！",
	["NotEnoughFunds"] = "没有足够的资金！",
	["NotAllowedBonus"] = "奖金必须在%s和%s之间!",
	["WaitUntilNextBonus"] = "你必须等待%i秒后在发送一次奖金!",
	["WaitUntilNextKick"] = "你必须等待%i秒才能开除他人!",
	["WaitUntilNextLicense"] = "在授予或撤销许可证之前，你必须再等待%i秒钟!",
	["WaitUntilNextNews"] = "你必须再等待%i秒钟，然后才能更改消息! !",
	["WaitUntilNextWithdraw"] = "你必须再等待%i秒才能再次删除/存放！",
	["CantDepositThatMuch"] = "你不能存那么多钱!",

	["TaxSuccessfullyUpdated"] = "税金已经成功更新!",
	["SalaryReceived"] = "你已经收到了工资%s(所得税%i%%)",
	["UpgradeSuccessfullyBought"] = "你成功购买了升级!",
	["BonusSuccessfullyGiven"] = "奖金已经寄出了!",
	["CPSuccessfullyFired"] = "这个人已经被开除了！",
	["YouveBeenFired"] = "你被解雇了!",
	["LicenseSucessfullyUpdated"] = "这个公民获得持枪证了",
	["NewsSuccessfullyChanged"] = "消息已更改！",
	["SuccessfullyWithdrew"] = "你已经成功提取资金",
	["SuccessfullyDeposited"] = "你已成功存入资金!",

	["CityManagement"] = "城市管理",
	["Laws"] = "法律",
	["Taxs"] = "税收",
	["Funds"] = "资金",
	["Licenses"] = "许可证",
	["Policemen"] = "警察",
	["Warrants"] = "搜查令",
	["Lockdown"] = "全城封锁",
	["Wanted"] = "通缉",
	["News"] = "消息",
	["AddALaw"] = "添加法律",
	["Save"] = "保存",
	["Unlock"] = "解锁",
	["CityFunds"] = "城市基金",
	["Salary"] = "工资：%s",
	["CitizensInTheCity"] = "城市居民",
	["GovernmentAgents"] = "政府官员",
	["Amount"] = "量",
	["Upgrade"] = "升级",
	["Max"] = "MAX",
	["Citizen"] = "公民",
	["Yes"] = "是",
	["No"] = "否",
	["HasGunLicense"] = "有许可证",
	["GrantRevokeLicense"] = "授予/撤销",
	["StartASearchWarrant"] = "发出搜查令",
	["StartAWantedNotice"] = "发出通缉令",
	["EndsIn"] = "以%im%is结尾",
	["Cancel"] = "取消",
	["Reason"] = "原因",
	["WantedNotice"] = "搜查通知",
	["CityBoard"] = "市长",
	["NewsDuration"] = "消息持续时间 (秒为计量单位)",
	["Withdraw"] = "撤回",
	["Deposit"] = "存款",
	["CloseSafe"] = "关上保险柜",
	["Close"] = "关闭",
	["SafeMustBeOpen"] = "保险柜必须打开",
	["NoWantedNotice"] = "没有通缉令。",
	["MayorMessage"] = "市长致辞",
	["None"] = "没有",
	["AverageTax"] = "平均税率",

	["Back"] = "返回",
}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/da.lua",[=[
Slawer.Mayor.Lang["da"] = {
    ["NoAccess"] = "Du har ikke adgang til dette!",
    ["AnErrorHasOccured"] = "En fejl opstod, prøv venligst igen!",
    ["PleaseWait"] = "Du skal vente før du gør dette!",
    ["TaxsRecentlyUpdated"] = "Skat er allerede blevet hævet fornyligt, vent %i sekund(er)",
    ["UpgradesAlreadyMax"] = "Allerede maks opgraderet!",
    ["NotEnoughFunds"] = "Der er ikke nok midler til at gøre dette!",
    ["NotAllowedBonus"] = "Bonusen skal være mellem %s og %s!",
    ["WaitUntilNextBonus"] = "Du skal vente %i sekund(er) før du sender en ny bonus!",
    ["WaitUntilNextKick"] = "Du skal vente %i sekund(er) før du afskeder en igen!",
    ["WaitUntilNextLicense"] = "Du skal vente %i sekund(er) før du gir eller tager en licens!",
    ["WaitUntilNextNews"] = "Du skal vente %i sekund(er) før du ændre beskeden!",
    ["WaitUntilNextWithdraw"] = "Du skal vente %i sekund(er) før du hæver/indsætter igen!",
    ["CantDepositThatMuch"] = "Du kan ikke indsætte så meget!",


    ["TaxSuccessfullyUpdated"] = "Skat er blevet opdateret!",
    ["SalaryReceived"] = "Du har modtaget din løn på %s (SKAT på %i%%)",
    ["UpgradeSuccessfullyBought"] = "Du har købt denne opgradering!",
    ["BonusSuccessfullyGiven"] = "Bonusen er blevet sendt!",
    ["CPSuccessfullyFired"] = "Fyringen er blevet gennemført",
    ["YouveBeenFired"] = "Du er blevet fyret!",
    ["LicenseSucessfullyUpdated"] = "Våbenlicensen til denne borger er blevet opdateret!",
    ["NewsSuccessfullyChanged"] = "Beskeden er blevet ændret!",
    ["SuccessfullyWithdrew"] = "Du har hævet midler!",
    ["SuccessfullyDeposited"] = "Du har indsat midler!",


    ["CityManagement"] = "By Oversigt",
    ["Laws"] = "Love",
    ["Taxs"] = "Skat",
    ["Funds"] = "Midler",
    ["Licenses"] = "Licenser",
    ["Policemen"] = "Betjente",
    ["Warrants"] = "Ransagningskendelser",
    ["Lockdown"] = "Nødtilstand",
    ["Wanted"] = "Eftersøgt",
    ["News"] = "Besked",
    ["AddALaw"] = "Tilføj en lov",
    ["Save"] = "Gem",
    ["Unlock"] = "Lås op",
    ["CityFunds"] = "BY MIDLER",
    ["Salary"] = "Løn : %s",
    ["CitizensInTheCity"] = "BY BEBOERE",
    ["GovernmentAgents"] = "OFFENTLIGT ANSATTE",
    ["Amount"] = "Mængde",
    ["Upgrade"] = "Opgrader",
    ["Max"] = "MAKS",
    ["Citizen"] = "Borger",
    ["Yes"] = "Ja",
    ["No"] = "Nej",
    ["HasGunLicense"] = "Har våbenlicens",
    ["GrantRevokeLicense"] = "Giv/Fjern",
    ["StartASearchWarrant"] = "Udsted en ransagskendelse",
    ["StartAWantedNotice"] = "Start en eftersøgning",
    ["EndsIn"] = "Ender om %im%is",
    ["Cancel"] = "Afbryd",
    ["Reason"] = "Grund",
    ["WantedNotice"] = "EFTERSØGTE",
    ["CityBoard"] = "BY SKILT",
    ["NewsDuration"] = "Besked varighed (i sekunder)",
    ["Withdraw"] = "Hæv",
    ["Deposit"] = "Indsæt",
    ["CloseSafe"] = "Luk pengeskabet",
    ["Close"] = "Luk",
    ["SafeMustBeOpen"] = "Pengeskabet skal være åben",
    ["NoWantedNotice"] = "Der er ingen eftersøgte.",
    ["MayorMessage"] = "Borgmsterens Besked",
    ["None"] = "Ingen",
    ["AverageTax"] = "GENNEMSNITLIG SKAT",

    ["Back"] = "Gå tilbage",
}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/de.lua",[=[
Slawer.Mayor.Lang["de"] = {
  ["NoAccess"] = "Darauf hast du keinen Zugriff!",
  ["AnErrorHasOccured"] = "Es ist ein Fehler aufgetreten, bitte versuche es erneut!",
  ["PleaseWait"] = "Du musst warten, bevor du dies tun kannst!",
  ["TaxsRecentlyUpdated"] = "Steuersätze wurden vor kurzem geändert, warte %i Sekunde(n)",
  ["UpgradesAlreadyMax"] = "Du kannst dies nicht weiter verbessern!",
  ["NotEnoughFunds"] = "Nicht genügend Geld in der Staatsbank!",
  ["NotAllowedBonus"] = "Der Bonus muss zwischen %s und %s liegen!",
  ["WaitUntilNextBonus"] = "Du musst noch %i Sekunde(n) warten, bis du einen neuen Bonus senden kannst!",
  ["WaitUntilNextKick"] = "Du musst noch %i Sekunde(n) warten, bis du erneut jemanden entlassen kannst!",
  ["WaitUntilNextLicense"] = "Du musst noch %i Sekunde(n) warten, bis du erneut eine Waffenlizenz zuteilen/entziehen kannst!",
  ["WaitUntilNextNews"] = "Du musst noch %i Sekunde(n) warten, bis du erneut eine Nachricht setzen kannst!",
  ["WaitUntilNextWithdraw"] = "Du musst noch %i Sekunde(n) warten, bis du der Staatsbank erneut Geld zufügen/entnehmen kannst!",
  ["CantDepositThatMuch"] = "Du kannst in die Staatsbank nicht so viel Geld einzahlen!",
  
  
  ["TaxSuccessfullyUpdated"] = "Steuern wurden aktualisiert!",
  ["SalaryReceived"] = "Du hast dein Gehalt in Höhe von %s bekommen (Steuern: %i%%)",
  ["UpgradeSuccessfullyBought"] = "Du hast diese Verbesserung gekauft!",
  ["BonusSuccessfullyGiven"] = "Der Bonus wurde gesendet!",
  ["CPSuccessfullyFired"] = "Die Entlassung wurde durchgeführt!",
  ["YouveBeenFired"] = "Du wurdest entlassen!",
  ["LicenseSucessfullyUpdated"] = "Die Waffenlizenz dieses Bürgers wurde aktualisiert!",
  ["NewsSuccessfullyChanged"] = "Die Nachricht wurde geändert!",
  ["SuccessfullyWithdrew"] = "Du hast der Staatsbank Geld entnommen!",
  ["SuccessfullyDeposited"] = "Du hast der Staatsbank Geld zugefügt!",
  
  
  ["CityManagement"] = "Stadtverwaltung",
  ["Laws"] = "Gesetze",
  ["Taxs"] = "Steuern",
  ["Funds"] = "Gelder",
  ["Licenses"] = "Lizenzen",
  ["Policemen"] = "Polizisten",
  ["Warrants"] = "Durchsuchung",
  ["Lockdown"] = "Ausgangssperre",
  ["Wanted"] = "Haftbefehl",
  ["News"] = "Nachricht",
  ["AddALaw"] = "Gesetz hinzufügen",
  ["Save"] = "Speichern",
  ["Unlock"] = "Entsperren",
  ["CityFunds"] = "GELDER",
  ["Salary"] = "Gehalt: %s",
  ["CitizensInTheCity"] = "BEWOHNER",
  ["GovernmentAgents"] = "STAATSBEAMTE",
  ["Amount"] = "Anzahl",
  ["Upgrade"] = "Verbessern",
  ["Max"] = "MAXIMUM",
  ["Citizen"] = "Bewohner",
  ["Yes"] = "Ja",
  ["No"] = "Nein",
  ["HasGunLicense"] = "Waffenlizenz?",
  ["GrantRevokeLicense"] = "Zuteilen/Entziehen",
  ["StartASearchWarrant"] = "Durchsuchungsbefehl ausstellen",
  ["StartAWantedNotice"] = "Haftbefehl ausstellen",
  ["EndsIn"] = "Endet in %im%is",
  ["Cancel"] = "Abbrechen",
  ["Reason"] = "Grund",
  ["WantedNotice"] = "GESUCHTE HINWEISE",
  ["CityBoard"] = "STADTTAFEL",
  ["NewsDuration"] = "Dauer (in Sekunden)",
  ["Withdraw"] = "Abheben",
  ["Deposit"] = "Einzahlen",
  ["CloseSafe"] = "Sichern",
  ["Close"] = "Schließen",
  ["SafeMustBeOpen"] = "Die Staatsbank muss offen sein!",
  ["NoWantedNotice"] = "Keine gesuchten Hinweise.",
  ["MayorMessage"] = "Nachricht vom Bürgermeister",
  ["None"] = "Keine",
  ["AverageTax"] = "DURCHSCHNITTLICHE STEUER",
}
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/en.lua",[=[
Slawer.Mayor.Lang["en"] = {
	["NoAccess"] = "You do not have access to that!",
	["AnErrorHasOccured"] = "An error has occured, please try again!",
	["PleaseWait"] = "You must wait before doing that!",
	["TaxsRecentlyUpdated"] = "Taxes have already been changed recently, wait %i second(s)",
	["UpgradesAlreadyMax"] = "This upgrade has already reached its peak!",
	["NotEnoughFunds"] = "There aren't the necessary funds!",
	["NotAllowedBonus"] = "The bonus must be between %s and %s!",
	["WaitUntilNextBonus"] = "You must wait %i second(s) before sending a new bonus!",
	["WaitUntilNextKick"] = "You must wait %i second(s) before firing again!",
	["WaitUntilNextLicense"] = "You must wait %i second(s) before granting or revoking a license!",
	["WaitUntilNextNews"] = "You must wait %i second(s) before changing the message!",
	["WaitUntilNextWithdraw"] = "You must wait %i second(s) before removing/depositing again!",
	["CantDepositThatMuch"] = "You can't deposit as much!",

	["TaxSuccessfullyUpdated"] = "Taxes have been successfully updated!",
	["SalaryReceived"] = "You have received your salary of %s (tax of %i%%)",
	["UpgradeSuccessfullyBought"] = "You have successfully purchased this upgrade!",
	["BonusSuccessfullyGiven"] = "The bonus has been sent!",
	["CPSuccessfullyFired"] = "The firing has been carried out!",
	["YouveBeenFired"] = "You've been fired!",
	["LicenseSucessfullyUpdated"] = "The weapons license has been updated to this citizen!",
	["NewsSuccessfullyChanged"] = "The message has been changed!",
	["SuccessfullyWithdrew"] = "You have successfully withdrawn funds!",
	["SuccessfullyDeposited"] = "You have successfully deposited funds!",

	["CityManagement"] = "City Management",
	["Laws"] = "Laws",
	["Taxs"] = "Taxes",
	["Funds"] = "Funds",
	["Licenses"] = "Licenses",
	["Policemen"] = "Policemen",
	["Warrants"] = "Warrants",
	["Lockdown"] = "Lockdown",
	["Wanted"] = "Wanted",
	["News"] = "Message",
	["AddALaw"] = "Add a law",
	["Save"] = "Save",
	["Unlock"] = "Unlock",
	["CityFunds"] = "CITY FUNDS",
	["Salary"] = "Salary : %s",
	["CitizensInTheCity"] = "CITY RESIDENTS",
	["GovernmentAgents"] = "GOVERNMENT OFFICIALS",
	["Amount"] = "Amount",
	["Upgrade"] = "Upgrade",
	["Max"] = "MAX",
	["Citizen"] = "Citizen",
	["Yes"] = "Yes",
	["No"] = "No",
	["HasGunLicense"] = "Has the license",
	["GrantRevokeLicense"] = "Grant/Revoke",
	["StartASearchWarrant"] = "Issue a search warrant",
	["StartAWantedNotice"] = "Start a wanted notice",
	["EndsIn"] = "Ends in %im%is",
	["Cancel"] = "Cancel",
	["Reason"] = "Reason",
	["WantedNotice"] = "WANTED NOTICES",
	["CityBoard"] = "CITY BOARD",
	["NewsDuration"] = "Message duration (in seconds)",
	["Withdraw"] = "Withdraw",
	["Deposit"] = "Deposit",
	["CloseSafe"] = "Close the safe",
	["Close"] = "Close",
	["SafeMustBeOpen"] = "The safe must be open",
	["NoWantedNotice"] = "There's no wanted notice.",
	["MayorMessage"] = "Mayor's Message",
	["None"] = "None",
	["AverageTax"] = "AVERAGE TAX",

	["Back"] = "Back",
}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/es.lua",[=[
Slawer.Mayor.Lang["es"] = {
  ["NoAccess"] = "¡No tienes acceso a eso!",
  ["AnErrorHasOccured"] = "Un error ha ocurrido ¡Intenta de nuevo!",
  ["PleaseWait"] = "¡Debes esperar antes de hacer eso!",
  ["TaxsRecentlyUpdated"] = "Los impuestos ya se han cambiado recientemente, espera %i segundos",
  ["UpgradesAlreadyMax"] = "¡Esta mejora ya ha alcanzado su máximo!",
  ["NotEnoughFunds"] = "¡No hay fondos suficientes!",
  ["NotAllowedBonus"] = "¡La recompensa debe ser entre %s y%s!",
  ["WaitUntilNextBonus"] = "¡Debes esperar %i segundos antes de enviar una nueva recompensa!",
  ["WaitUntilNextKick"] = "¡Debes esperar %i segundos antes de despedir a alguien de vuelta!",
  ["WaitUntilNextLicense"] = "¡Debes esperar %i segundos antes de dar o revocar una licencia de armas!",
  ["WaitUntilNextNews"] = "¡Debes esperar %i segundos antes de poder cambiar el mensaje!",
  ["WaitUntilNextWithdraw"] = "¡Debes esperar %i segundos antes de retirar/depositar nuevamente!",
  ["CantDepositThatMuch"] = "¡No puedes depositar tanto!",


  ["TaxSuccessfullyUpdated"] = "¡Los impuestos han sido actualizados!",
  ["SalaryReceived"] = "Has recibido tu salario de %s (impuesto de %i%%)",
  ["UpgradeSuccessfullyBought"] = "¡Has comprado la mejora!",
  ["BonusSuccessfullyGiven"] = "¡La recompensa ha sido enviada!",
  ["CPSuccessfullyFired"] = "¡El despido se ha concretado!",
  ["YouveBeenFired"] = "¡Has sido despedido!",
  ["LicenseSucessfullyUpdated"] = "¡La licencia de este ciudadano ha sido actualizada!",
  ["NewsSuccessfullyChanged"] = "¡El mensaje fue cambiado!",
  ["SuccessfullyWithdrew"] = "¡Has retirado el dinero de los fondos!",
  ["SuccessfullyDeposited"] = "¡Has depositado el dinero a los fondos!",


  ["CityManagement"] = "Gestión de la Ciudad",
  ["Laws"] = "Leyes",
  ["Taxs"] = "Impuestos",
  ["Funds"] = "Fondos",
  ["Licenses"] = "Licencias",
  ["Policemen"] = "Oficiales",
  ["Warrants"] = "Órdenes de allanamiento",
  ["Lockdown"] = "Toque de queda",
  ["Wanted"] = "Buscados",
  ["News"] = "Noticias",
  ["AddALaw"] = "Añadir una ley",
  ["Save"] = "Guardar",
  ["Unlock"] = "Desbloquear",
  ["CityFunds"] = "FONDOS DE LA CIUDAD",
  ["Salary"] = "Salario : %s",
  ["CitizensInTheCity"] = "RESIDENTES",
  ["GovernmentAgents"] = "AGENTES DEL GOBIERNO",
  ["Amount"] = "Monto",
  ["Upgrade"] = "Mejora",
  ["Max"] = "MAX",
  ["Citizen"] = "Ciudadano",
  ["Yes"] = "Sí",
  ["No"] = "No",
  ["HasGunLicense"] = "Tiene la licencia",
  ["GrantRevokeLicense"] = "Dar/Revocar",
  ["StartASearchWarrant"] = "Coloca una orden de allanamiento",
  ["StartAWantedNotice"] = "Colocar una orden de captura",
  ["EndsIn"] = "Termina en %im%is",
  ["Cancel"] = "Cancelar",
  ["Reason"] = "Razón",
  ["WantedNotice"] = "AVISOS DE BÚSQUEDA",
  ["CityBoard"] = "MÁS BUSCADOS",
  ["NewsDuration"] = "Duración del mensaje (en segundos)",
  ["Withdraw"] = "Retirar",
  ["Deposit"] = "Depositar",
  ["CloseSafe"] = "Cierra la caja fuerte",
  ["Close"] = "Cerrar",
  ["SafeMustBeOpen"] = "La caja fuerte debe estar abierta",
  ["NoWantedNotice"] = "No hay ciudadanos buscados.",
  ["MayorMessage"] = "Mensaje del Presidente",
  ["None"] = "Nada",
  ["AverageTax"] = "IMPUESTO PROMEDIO",

  ["Back"] = "Volver",
}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/fi.lua",[=[
Slawer.Mayor.Lang["fi"] = {

   ["NoAccess"] = "Sinulla ei ole oikeutta toteuttaa kyseistä toimintoa!",

   ["AnErrorHasOccured"] = "Virhe havaittu! Yritä myöhemmin uudelleen.",

   ["PleaseWait"] = "Odota hetki.",

   ["TaxsRecentlyUpdated"] = "Veroja on muutettu hetki sitten, odota %i sekunttia.",

   ["UpgradesAlreadyMax"] = "Tämä päivitys on jo päivitetty täysille!",

   ["NotEnoughFunds"] = "Varoja ei ole tarpeeksi!",

   ["NotAllowedBonus"] = "Bonus pitää olla %s ja %s välillä!",

   ["WaitUntilNextBonus"] = "Sinun pitää odottaa %i sekunttia, ennen kuin voit lähettää uuden bonuksen!",

   ["WaitUntilNextKick"] = "Sinun pitää odottaa %i sekunttia, ennen kuin voit antaa potkut!",

   ["WaitUntilNextLicense"] = "Sinun pitää odottaa %i sekunttia, ennen kuin voit antaa tai poistaa lisenssin!",

   ["WaitUntilNextNews"] = "Sinun pitää odottaa %i sekunttia, ennen viestin poistoa!",

   ["WaitUntilNextWithdraw"] = "Sinun pitää odottaa %i sekunttia, ennen nostoa tai talletusta!",

   ["CantDepositThatMuch"] = "Et voi tallettaa noin paljon!",



   ["TaxSuccessfullyUpdated"] = "Verot on päivitetty onnistuneesti!",

   ["SalaryReceived"] = "Sinä olet vastaanottanut sinun %s palkan (joista veroja %i%%)",

   ["UpgradeSuccessfullyBought"] = "Olet onnistuneesti ostanut tämän päivityksen!",

   ["BonusSuccessfullyGiven"] = "Bonus on lähetetty!",

   ["CPSuccessfullyFired"] = "Potkut toteutettiin onnistuneesti!",

   ["YouveBeenFired"] = "Sinut on erotettu!",

   ["LicenseSucessfullyUpdated"] = "Ase lisenssi on päivitetty pelaajalle.",

   ["NewsSuccessfullyChanged"] = "Viestin muutos onnistui!",

   ["SuccessfullyWithdrew"] = "Olet onnistuneesti nostanut rahat!",

   ["SuccessfullyDeposited"] = "Olet onnistuneesti tallettanut rahat!",



   ["CityManagement"] = "Kaupungin hallinta",

   ["Laws"] = "Lait",

   ["Taxs"] = "Verot",

   ["Funds"] = "Varallisuus",

   ["Licenses"] = "Lisenssit",

   ["Policemen"] = "Poliisit",

   ["Warrants"] = "Etsintäluvat",

   ["Lockdown"] = "Sulje kaupunki",

   ["Wanted"] = "Etsintäkuulutettu",

   ["News"] = "Viesti",

   ["AddALaw"] = "Lisää laki",

   ["Save"] = "Tallenna",

   ["Unlock"] = "Avaa",

   ["CityFunds"] = "Kaupungin varallisuus",

   ["Salary"] = "Palkka: %s",

   ["CitizensInTheCity"] = "Kaupungin asukkaat",

   ["GovernmentAgents"] = "Viranomaiset",

   ["Amount"] = "Määrä",

   ["Upgrade"] = "Päivitä",

   ["Max"] = "Max määrä",

   ["Citizen"] = "Siviili",

   ["Yes"] = "Kyllä",

   ["No"] = "Ei",

   ["HasGunLicense"] = "Omistaa lisenssin",

   ["GrantRevokeLicense"] = "Anna/poista",

   ["StartASearchWarrant"] = "Hanki etsintälupa",

   ["StartAWantedNotice"] = "Aloita etsintäkuulutus",

   ["EndsIn"] = "Loppuu %im%is",

   ["Cancel"] = "Peruuta",

   ["Reason"] = "Syy",

   ["WantedNotice"] = "Etsintäkuulutus tiedot",

   ["CityBoard"] = "Kaupungin hallitus",

   ["NewsDuration"] = "Viestin kesto (sekuntteina)",

   ["Withdraw"] = "Nosta",

   ["Deposit"] = "Talleta",

   ["CloseSafe"] = "Sulje kassakaappi",

   ["Close"] = "Sulje",

   ["SafeMustBeOpen"] = "Kassakaapin pitää olla auki",

   ["NoWantedNotice"] = "Ei etsintäkuulutus tietoja",

   ["MayorMessage"] = "Pormestarin viesti",

   ["None"] = "Ei mitään",

   ["AverageTax"] = "Keskimääräinen vero",

}
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/fr.lua",[=[
Slawer.Mayor.Lang["fr"] = {
	["NoAccess"] = "Vous n'avez pas accès à ceci !",
	["AnErrorHasOccured"] = "Une erreur est survenue, veuillez réessayer !",
	["PleaseWait"] = "Veuillez patienter avant de faire ceci !",
	["TaxsRecentlyUpdated"] = "Les taxes ont déjà été changées récemment ! (%isec)",
	["UpgradesAlreadyMax"] = "Cette amélioration a déjà atteint son maximum !",
	["NotEnoughFunds"] = "Il n'y pas les fonds nécessaires !",
	["NotAllowedBonus"] = "La prime doit être comprise entre %s et %s !",
	["WaitUntilNextBonus"] = "Vous devez patienter %i seconde(s) avant d'envoyer une nouvelle prime !",
	["WaitUntilNextKick"] = "Vous devez patienter %i seconde(s) avant de licencier à nouveau !",
	["WaitUntilNextLicense"] = "Vous devez patienter %i seconde(s) avant d'attribuer ou de révoquer une licence !",
	["WaitUntilNextNews"] = "Vous devez patienter %i seconde(s) avant de changer le message !",
	["WaitUntilNextWithdraw"] = "Vous devez patienter %i seconde(s) avant de retirer/déposer à nouveau !",
	["CantDepositThatMuch"] = "Vous ne pouvez pas déposer autant !",

	["TaxSuccessfullyUpdated"] = "Les taxes ont été mises à jour avec succès !",
	["SalaryReceived"] = "Vous avez reçu votre salaire de %s (taxe de %i%%)",
	["UpgradeSuccessfullyBought"] = "Vous avez acheté avec succès cette amélioration !",
	["BonusSuccessfullyGiven"] = "La prime a bien été envoyée !",
	["CPSuccessfullyFired"] = "Le licenciement a bien été effectué !",
	["YouveBeenFired"] = "Vous avez été licencié !",
	["LicenseSucessfullyUpdated"] = "Le port de la licence d'armes a été mis à jour à ce citoyen !",
	["NewsSuccessfullyChanged"] = "Le message a été changé !",
	["SuccessfullyWithdrew"] = "Vous avez retiré des fonds avec succès !",
	["SuccessfullyDeposited"] = "Vous avez déposé des fonds avec succès !",

	["CityManagement"] = "Gestion de la Ville",
	["Laws"] = "Lois",
	["Taxs"] = "Taxes",
	["Funds"] = "Fonds",
	["Licenses"] = "Licences",
	["Policemen"] = "Policiers",
	["Warrants"] = "Mandats",
	["Lockdown"] = "Couvre-feu",
	["Wanted"] = "Recherchés",
	["News"] = "Message",
	["AddALaw"] = "Ajouter une loi",
	["Save"] = "Sauvegarder",
	["Unlock"] = "Déverouiller",
	["CityFunds"] = "FONDS DE LA VILLE",
	["Salary"] = "Salaire : %s",
	["CitizensInTheCity"] = "CITOYENS EN VILLE",
	["GovernmentAgents"] = "AGENTS GOUVERNEMENTAUX",
	["Amount"] = "Montant",
	["Upgrade"] = "Améliorer",
	["Max"] = "MAX",
	["Citizen"] = "Citoyen",
	["Yes"] = "Oui",
	["No"] = "Non",
	["HasGunLicense"] = "Possède la licence",
	["GrantRevokeLicense"] = "Accorder/Révoquer",
	["StartASearchWarrant"] = "Lancer un mandat de perquisition",
	["StartAWantedNotice"] = "Lancer un avis de recherche",
	["EndsIn"] = "Prend fin dans %im%is",
	["Cancel"] = "Annuler",
	["Reason"] = "Raison",
	["WantedNotice"] = "AVIS DE RECHERCHE",
	["CityBoard"] = "TABLEAU DE LA VILLE",
	["NewsDuration"] = "Durée du message (en secondes)",
	["Withdraw"] = "Retirer",
	["Deposit"] = "Déposer",
	["CloseSafe"] = "Fermer le coffre-fort",
	["Close"] = "Fermer",
	["SafeMustBeOpen"] = "Le coffre-fort doit être ouvert",
	["NoWantedNotice"] = "Il n'y a aucun avis de recherche",
	["MayorMessage"] = "Message du maire",
	["None"] = "Aucun",
	["AverageTax"] = "TAXE MOYENNE",

	["Back"] = "Retour",
}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/pl.lua",[=[
Slawer.Mayor.Lang["pl"] = {
    ["NoAccess"] = "Nie masz dostepu aby to zrobic!",
    ["AnErrorHasOccured"] = "Wystapil blad, sprobuj ponownie!",
    ["PleaseWait"] = "Musisz poczekac zanim to zrobisz!",
    ["TaxsRecentlyUpdated"] = "Podatki dopiero co zostaly zmienione, poczekaj %i second(s)",
    ["UpgradesAlreadyMax"] = "Twoje ulepszenie jest juz ulepszone maksymalnie",
    ["NotEnoughFunds"] = "Nie ma niezbednych funduszy!",
    ["NotAllowedBonus"] = "Bonus musi byc pomiedzy %s oraz %s!",
    ["WaitUntilNextBonus"] = "Musisz poczekac %i sekund przed wystartowaniem nowego bonusu!",
    ["WaitUntilNextKick"] = "Musisz poczekac %i sekund przed wyrzuceniem kogos z pracy znowu!",
    ["WaitUntilNextLicense"] = "Musisz poczekac %i sekund przed nadaniem lub zabraniem licencji na broń!",
    ["WaitUntilNextNews"] = "Musisz poczekac %i sekund przed zmiana wiadomosci!",
    ["WaitUntilNextWithdraw"] = "Musisz poczekac %i sekund przed usunieciem zlozeniem znowu!",
    ["CantDepositThatMuch"] = "Nie mozesz wplacic tak duzo!",
 
    ["TaxSuccessfullyUpdated"] = "Podatki zostaly prawidlowo zmienione!",
    ["SalaryReceived"] = "Otrzymales pensje w wysokosci %s (podatek od %i%%)",
    ["UpgradeSuccessfullyBought"] = "Upgrade zostal szczesliwie wykupiony!",
    ["BonusSuccessfullyGiven"] = "Bonus zostal wyslany!",
    ["CPSuccessfullyFired"] = "Wypalanie zostalo przeprowadzone!",
    ["YouveBeenFired"] = "Zostales wyrzucony z pracy!",
    ["LicenseSucessfullyUpdated"] = "Licencja na broń zostala zaaktualizowana dla tego obywatela!",
    ["NewsSuccessfullyChanged"] = "Wiadomosc zostala zmieniona!",
    ["SuccessfullyWithdrew"] = "Szczesliwie wyplaciles srodki!",
    ["SuccessfullyDeposited"] = "Szczesliwie wplaciles srodki!",
 
    ["CityManagement"] = "Zarzadzanie Miastem",
    ["Laws"] = "Prawa",
    ["Taxs"] = "Podatki",
    ["Funds"] = "Srodki",
    ["Licenses"] = "Licencja",
    ["Policemen"] = "Policjant",
    ["Warrants"] = "Nakazy",
    ["Lockdown"] = "Godzina policyjna",
    ["Wanted"] = "Poszukiwany",
    ["News"] = "Wiadomosc",
    ["AddALaw"] = "Dodaj zasade",
    ["Save"] = "Zapisz",
    ["Unlock"] = "Odblokuj",
    ["CityFunds"] = "FUNDUSZE MIASTA",
    ["Salary"] = "Wynagrodzenie : %s",
    ["CitizensInTheCity"] = "MIESZKANCY MIASTA",
    ["GovernmentAgents"] = "URZEDNICY PANSTWOWI",
    ["Amount"] = "Ilosc",
    ["Upgrade"] = "Ulepszenie",
    ["Max"] = "MAX",
    ["Citizen"] = "Obywatel",
    ["Yes"] = "Tak",
    ["No"] = "Nie",
    ["HasGunLicense"] = "Ma licencje",
    ["GrantRevokeLicense"] = "Udziel/Zabierz",
    ["StartASearchWarrant"] = "Wydaj nakaz przeszukania",
    ["StartAWantedNotice"] = "Wydaj komunikat o poszukiwaniu",
    ["EndsIn"] = "Kończy sie w %im%is",
    ["Cancel"] = "Zrezygnuj",
    ["Reason"] = " wydal Burmistrz",
    ["WantedNotice"] = "POSZUKIWANI",
    ["CityBoard"] = "Tablica miasta",
    ["NewsDuration"] = "Czas w jakim ma sie pokazywac na tablicach (w sekundach)",
    ["Withdraw"] = "Wyplac",
    ["Deposit"] = "Wplac",
    ["CloseSafe"] = "Zamknij safe",
    ["Close"] = "Zamknij",
    ["SafeMustBeOpen"] = "Sejf musi byc otwarty",
    ["NoWantedNotice"] = "Nie ma zadnych poszukiwanych.",
    ["MayorMessage"] = "Wiadomosci od burmistrza",
    ["None"] = "SkillHouse",
    ["AverageTax"] = "SREDNIE WYNAGRODZENIE",

	["Back"] = "Z powrotem",
}
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/ru.lua",[=[
Slawer.Mayor.Lang["ru"] = {
  ["NoAccess"] = "У вас нету доступа для этого!",
  ["AnErrorHasOccured"] = "Произошла ошибка! Повторите попытку позже!",
  ["PleaseWait"] = "Вам нужно подождать перед этим действием!",
  ["TaxsRecentlyUpdated"] = "Налоги были недавно изменены, подождите %i секунд(-ы)",
  ["UpgradesAlreadyMax"] = "Улучшение невозможно! Поскольку достигнут лимит улучшения этого.",
  ["NotEnoughFunds"] = "Нету доступных средств в бюджете!",
  ["NotAllowedBonus"] = "Премия должна быть между %s и %s!",
  ["WaitUntilNextBonus"] = "Вам нужно подождать %i секунд(-ы) перед отправкой премии!",
  ["WaitUntilNextKick"] = "Вам нужно подождать %i секунд(-ы) перед увольнением!",
  ["WaitUntilNextLicense"] = "Вам нужно подождать %i секунд(-ы) перед изменением лицензии!",
  ["WaitUntilNextNews"] = "Вам нужно подождать %i секунд(-ы) перед изменением сообщения!",
  ["WaitUntilNextWithdraw"] = "Вам нужно подождать %i секунд(-ы) перед снятием денег снова!",
  ["CantDepositThatMuch"] = "Вы не можете внести столько!",
 
 
  ["TaxSuccessfullyUpdated"] = "Налоги успешно изменены!",
  ["SalaryReceived"] = "Вы получили зарплату в размере %s (Налог %i%%)",
  ["UpgradeSuccessfullyBought"] = "Вы успешно приобрели это улучшение!",
  ["BonusSuccessfullyGiven"] = "Премия была отправлена!",
  ["CPSuccessfullyFired"] = "Гражданин был уволен!",
  ["YouveBeenFired"] = "Вы были уволены!",
  ["LicenseSucessfullyUpdated"] = "Статус лицензии на оружие был изменён для этого гражданина!",
  ["NewsSuccessfullyChanged"] = "Сообщение было изменено!",
  ["SuccessfullyWithdrew"] = "Вы успешно взяли деньги из бюджета!",
  ["SuccessfullyDeposited"] = "Вы пополнили бюджет!",
 
 
  ["CityManagement"] = "Управление городом",
  ["Laws"] = "Законы",
  ["Taxs"] = "Налоги",
  ["Funds"] = "Бюджет",
  ["Licenses"] = "Лицензии",
  ["Policemen"] = "Полицейские",
  ["Warrants"] = "Ордер",
  ["Lockdown"] = "Ком. час",
  ["Wanted"] = "Розыск",
  ["News"] = "Сообщение",
  ["AddALaw"] = "Добавить закон",
  ["Save"] = "Сохранить",
  ["Unlock"] = "Разблок.",
  ["CityFunds"] = "БЮДЖЕТ ГОРОДА",
  ["Salary"] = "Зарплата: %s",
  ["CitizensInTheCity"] = "ЖИТЕЛИ ГОРОДА",
  ["GovernmentAgents"] = "ГОСУДАРСТВЕННЫЕ ЧИНОВНИКИ",
  ["Amount"] = "Колл.",
  ["Upgrade"] = "Улучшить",
  ["Max"] = "МАКС.",
  ["Citizen"] = "Гражданин",
  ["Yes"] = "Да",
  ["No"] = "Нет",
  ["HasGunLicense"] = "Имеет лицензию",
  ["GrantRevokeLicense"] = "Выдать/Отобрать",
  ["StartASearchWarrant"] = "Выдать ордер на обыск",
  ["StartAWantedNotice"] = "Объявить в розыск",
  ["EndsIn"] = "Закончится через: %iмин. %iсек.",
  ["Cancel"] = "Отмена",
  ["Reason"] = "Причина",
  ["WantedNotice"] = "РОЗЫСКИВАЕМЫЕ",
  ["CityBoard"] = "СТАТУС ГОРОДА",
  ["NewsDuration"] = "Длительность сообщения (в секундах)",
  ["Withdraw"] = "Вывести",
  ["Deposit"] = "Внести",
  ["CloseSafe"] = "Закрыть сейф",
  ["Close"] = "Закрыть",
  ["SafeMustBeOpen"] = "Сейф должен быть открыт",
  ["NoWantedNotice"] = "Нету розыскиваемых.",
  ["MayorMessage"] = "Сообщение мэра",
  ["None"] = "Ничего",
  ["AverageTax"] = "СРЕДНИЙ НАЛОГ",
	
  ["Back"] = "Назад",
}
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/languages/tr.lua",[=[
Slawer.Mayor.Lang["tr"] = {
  ["NoAccess"] = "Buna Erisimin Yok!",
  ["AnErrorHasOccured"] = "Bir hata olustu lütfen tekrar deneyin!",
  ["PleaseWait"] = "Bunu yapmak icin beklemelisin!",
  ["TaxsRecentlyUpdated"] = "Vergiler zaten degisti, bekle %i saniye(s)",
  ["UpgradesAlreadyMax"] = "Yukseltme MAX Seviye!",
  ["NotEnoughFunds"] = "Gerekli fon yok!",
  ["NotAllowedBonus"] = "Bonus %s ve %s araliginda olmalidir!",
  ["WaitUntilNextBonus"] = "Yeni bir bonus ekledikten sonra beklemelisin %i saniye(s) !",
  ["WaitUntilNextKick"] = "Beklemelisin %i saniye(s) before firing again!",
  ["WaitUntilNextLicense"] = "Lisans ekledikten/sildikten sonra beklemelisin %i saniye(s) !",
  ["WaitUntilNextNews"] = "Mesaj degistirdikten sonra beklemelisin %i saniye(s) !",
  ["WaitUntilNextWithdraw"] = "Yatirma/Cekme islemlerinden sonra beklemelisin %i saniye(s) !",
  ["CantDepositThatMuch"] = "Bu kadar para yatiramazsin!",
  
  
  ["TaxSuccessfullyUpdated"] = "Vergiler basariyla guncellendi!",
  ["SalaryReceived"] = "Maasini aldin %s (vergi %i%%)",
  ["UpgradeSuccessfullyBought"] = "Basariyla upgradeyi aldin!",
  ["BonusSuccessfullyGiven"] = "Bonus gonderildi!",
  ["CPSuccessfullyFired"] = "The firing has been carried out!",
  ["YouveBeenFired"] = "You've been fired!",
  ["LicenseSucessfullyUpdated"] = "Silah ruhsati bu vatandasa guncellendi!",
  ["NewsSuccessfullyChanged"] = "Mesaj degistirildi!",
  ["SuccessfullyWithdrew"] = "Basarılı bir sekilde para cektiniz!",
  ["SuccessfullyDeposited"] = "Basarılı bir sekilde para yatirdiniz!",
  
  
  ["CityManagement"] = "Sehir Yonetimi",
  ["Laws"] = "Kanunlar",
  ["Taxs"] = "Vergiler",
  ["Funds"] = "Para kaynağı",
  ["Licenses"] = "Lisanslar",
  ["Policemen"] = "Polisler",
  ["Warrants"] = "Arama emri",
  ["Lockdown"] = "Sokaga cikma yasagi",
  ["Wanted"] = "Aranma",
  ["News"] = "Mesaj",
  ["AddALaw"] = "Kanun ekle",
  ["Save"] = "Kaydet",
  ["Unlock"] = "Kiliti ac",
  ["CityFunds"] = "Şehir Parasi",
  ["Salary"] = "Maaş : %s",
  ["CitizensInTheCity"] = "SEHİR SAKİNLERİ",
  ["GovernmentAgents"] = "HUKUMET YETKILILERI",
  ["Amount"] = "Miktar",
  ["Upgrade"] = "Yukselt",
  ["Max"] = "MAKSIMUM",
  ["Citizen"] = "Vatandas",
  ["Yes"] = "Evet",
  ["No"] = "Hayir",
  ["HasGunLicense"] = "Ruhsat var",
  ["GrantRevokeLicense"] = "Ver/Iptal",
  ["StartASearchWarrant"] = "Bir arama emri çıkartin",
  ["StartAWantedNotice"] = "Aranma sebebi girin",
  ["EndsIn"] = "Bitis %im%is",
  ["Cancel"] = "Iptal",
  ["Reason"] = "Sebep",
  ["WantedNotice"] = "ARANMA SEBEBİ",
  ["CityBoard"] = "Şehir Kurulu ",
  ["NewsDuration"] = "Mesaj süresi (saniye)",
  ["Withdraw"] = "Çek",
  ["Deposit"] = "Yatir",
  ["CloseSafe"] = "Kasayı kapat",
  ["Close"] = "Kapat",
  ["SafeMustBeOpen"] = "Kasa açık olmalı",
  ["NoWantedNotice"] = "Istenilen bir bildirim yok.",
  ["MayorMessage"] = "Baskanın Mesaji",
  ["None"] = "None",
  ["AverageTax"] = "ORTALAMA VERGI",
}
]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/funds/cl.lua",[=[
function Slawer.Mayor:ShowFunds(pnlContent)
	local pnlCards = vgui.Create("DPanel", pnlContent)
	pnlCards:SetSize(pnlContent:GetWide() - 40, 120)
	pnlCards:SetPos(20, 20)

	local intPlayers = 0
	local intCops = 0

	for _, p in pairs(player.GetAll()) do
		intPlayers = intPlayers + 1
		if p:isCP() then intCops = intCops + 1 end
	end

	function pnlCards:Paint(intW, intH)
		Slawer.Mayor:DrawCard(0, 0, intW / 3 - 10, 100, DarkRP.formatMoney(Slawer.Mayor:GetFunds()), Slawer.Mayor:L("CityFunds") .. " / " .. DarkRP.formatMoney(Slawer.Mayor:GetMaxFunds()))
		Slawer.Mayor:DrawCard(intW / 3 + 5, 0, intW / 3 - 10, 100, intPlayers, Slawer.Mayor:L("CitizensInTheCity"))
		Slawer.Mayor:DrawCard(intW / 3 * 2 + 10, 0, intW / 3 - 10, 100, intCops, Slawer.Mayor:L("GovernmentAgents"))
	end

	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 160)
	scroll:SetPos(20, 140)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(8.225) end

	local intY = 0
	local intX = 0

	for intID, tbl in pairs(Slawer.Mayor.CFG.Upgrades) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetPos(intX, intY)
		pnl:SetSize((scroll:GetWide() - 20) / 2 - 10, Slawer.Mayor.IsTooLowResolution and 185 or 143)
		local intMoney = Slawer.Mayor:L("Max")
		if Slawer.Mayor:GetUpgradeLevel(intID) < Slawer.Mayor:GetUpgradeMaxLevel(intID) then
			intMoney = DarkRP.formatMoney(tbl.Levels[Slawer.Mayor:GetUpgradeLevel(intID) + 1].Price)
		end
		local strName = tbl.Name .. " (" .. Slawer.Mayor:GetUpgradeLevel(intID) .. "/" .. #tbl.Levels .. ")"
		function pnl:Paint(intW, intH)
			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)

			draw.SimpleText(strName, "Slawer.Mayor:R22", 15, 15, color_white)
			draw.SimpleText(intMoney, "Slawer.Mayor:R22", intW - 15, 15, color_white, 2)
		end

		local tblLines = Slawer.Mayor:WrapText(tbl.Description, "Slawer.Mayor:R20", pnl:GetWide() - 30)

		local strLabel = (tblLines[1] or "") .. "\n" .. (tblLines[2] or "")
		strLabel = #tblLines > 2 && string.sub(strLabel, 0, -3) .. "..." || strLabel

		local lbl = vgui.Create("DLabel", pnl)
		lbl:SetSize(pnl:GetWide() - 15, Slawer.Mayor.IsTooLowResolution and 80 or 40)
		lbl:SetPos(15, 45)
		lbl:SetText(strLabel)
		lbl:SetContentAlignment(7)
		lbl:SetFont("Slawer.Mayor:R20")
		
		local btnBuy = vgui.Create("Slawer.Mayor:DButton", pnl)
		btnBuy:SetSize(pnl:GetWide() - 30, 30)
		btnBuy:SetPos(15, pnl:GetTall() - btnBuy:GetTall() - 15)
		btnBuy:SetText(Slawer.Mayor:L("Upgrade"))
		function btnBuy:DoClick()
			Slawer.Mayor:NetStart("Upgrade", {id = intID})
		end
		if intMoney == Slawer.Mayor:L("Max") then
			btnBuy:SetText(intMoney)
			btnBuy:SetBackgroundColor(Slawer.Mayor.Colors.Grey)
			function btnBuy:DoClick() end
		end

		intX = intX == 0 && (scroll:GetWide() - 20) / 2 + 10 || 0
		if intX == 0 then
			intY = intY + pnl:GetTall() + 20
		end
	end
end


Slawer.Mayor:NetReceive("SyncUpgrades", function(tbl)
	Slawer.Mayor.Upgrades = tbl

	Slawer.Mayor:RefreshPanel("Funds")
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/funds/sh.lua",[=[
Slawer.Mayor.Upgrades = Slawer.Mayor.Upgrades or {}

function Slawer.Mayor:GetFunds()
	return GetGlobalInt("Slawer.Mayor:Funds")
end

function Slawer.Mayor:GetMaxFunds()
	return GetGlobalInt("Slawer.Mayor:MaxFunds")
end

function Slawer.Mayor:GetUpgradeLevel(intID)
	return Slawer.Mayor.Upgrades[intID] or 0
end

function Slawer.Mayor:GetUpgradeTable(intID)
	return Slawer.Mayor.CFG.Upgrades[intID]
end

function Slawer.Mayor:GetUpgradeMaxLevel(intID)
	return #Slawer.Mayor.CFG.Upgrades[intID].Levels or 0
end

hook.Add("lockpickTime", "Slawer.Mayor:lockpickTime", function(p, e)
	if e:GetClass() == "slawer_mayor_safe" then
		return Slawer.Mayor.CFG.LockpickTime
	end
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/laws/cl.lua",[=[
function Slawer.Mayor:ShowLaws(pnlContent)
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 100)
	scroll:SetPos(20, 20)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(2.68) end

	local intY = 0

	for intID, strLaw in pairs(DarkRP.getLaws()) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetPos(0, intY)
		pnl:SetWide(scroll:GetWide() - 20)
		function pnl:Paint(intW, intH)
			draw.RoundedBox(0, 0, 0, intW, intH, Slawer.Mayor.Colors.DarkGrey)
		end

		local intLabelW = pnl:GetWide() - 20 - 15 - 40

		local tblLines = Slawer.Mayor:WrapText(intID .. " - " .. string.Replace(strLaw, "\n", " "), "Slawer.Mayor:R22", intLabelW - 50)

		pnl:SetTall(#tblLines * 27 + 20)

		local lbl = vgui.Create("DLabel", pnl)
		lbl:SetSize(intLabelW, pnl:GetTall())
		lbl:SetPos(20, 0)
		lbl:SetText(string.Implode("\n", tblLines))
		lbl:SetContentAlignment(4)
		lbl:SetFont("Slawer.Mayor:R22")

		if not GAMEMODE || GAMEMODE.Config == nil || GAMEMODE.Config.DefaultLaws == nil || GAMEMODE.Config.DefaultLaws[intID] != strLaw then
			local btnRemove = vgui.Create("Slawer.Mayor:DButton", pnl)
			btnRemove:SetPos(pnl:GetWide() - 55, 0)
			btnRemove:SetSize(55, pnl:GetTall())
			btnRemove:SetText("✕")
			btnRemove:SetBackgroundColor(ColorAlpha(color_black, 100))
			function btnRemove:DoClick()
				LocalPlayer():ConCommand("darkrp removelaw " .. intID)
			end
		end


		intY = intY + pnl:GetTall() + 20
	end

	local txtLaw = vgui.Create("Slawer.Mayor:DTextEntry", pnlContent)
	txtLaw:SetSize(pnlContent:GetWide() - 40, 45)
	txtLaw:SetPos(20, pnlContent:GetTall() - 20 - txtLaw:GetTall() - 20 - txtLaw:GetTall())
	txtLaw:SetVisible(false)
	txtLaw:SetAlpha(0)

	local btnAdd = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnAdd:SetSize(pnlContent:GetWide() - 40, 45)
	btnAdd:SetPos(20, pnlContent:GetTall() - 20 - btnAdd:GetTall())
	btnAdd:SetText(Slawer.Mayor:L("AddALaw"))
	function btnAdd:DoClick()
		if txtLaw:IsVisible() then
			RunConsoleCommand("darkrp", "addlaw", txtLaw:GetText())
		else
			scroll:SizeTo(scroll:GetWide(), pnlContent:GetTall() - 175, 0.25)
			txtLaw:SetVisible(true)
			txtLaw:AlphaTo(255, 0.25)
			txtLaw:OnMousePressed()
		end
	end
end

local function onLawsUpdated()
	Slawer.Mayor:RefreshPanel("Laws")
	Slawer.Mayor.DidLawsChanged = true
end

hook.Add("addLaw", "Slawer.Mayor:addLaw", onLawsUpdated)
hook.Add("removeLaw", "Slawer.Mayor:removeLaw", onLawsUpdated)
hook.Add("resetLaws", "Slawer.Mayor:resetLaws", onLawsUpdated)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/licenses/cl.lua",[=[
function Slawer.Mayor:ShowLicenses(pnlContent)
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 80)
	scroll:SetPos(20, 60)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(1.6) end

	local intY = 0
	for k, v in pairs(player.GetAll()) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide() - 20, 37)
		pnl:SetPos(0, intY)
		pnl.back = intY % 80 == 0 and Slawer.Mayor.Colors.Grey or Slawer.Mayor.Colors.DarkGrey
		function pnl:Paint(intW, intH)
			if not IsValid(v) then
				self:Remove()
				return
			end

			surface.SetDrawColor(self.back)
			surface.DrawRect(0, 0, intW, intH)

			draw.SimpleText(v:EntIndex(), "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
			draw.SimpleText(v:Nick(), "Slawer.Mayor:R20", 245, intH * 0.5, color_white, 1, 1)
			draw.SimpleText(v:getDarkRPVar("HasGunlicense") and Slawer.Mayor:L("Yes") or Slawer.Mayor:L("No"), "Slawer.Mayor:R20", 500, intH * 0.5, color_white, 1, 1)
			-- draw.SimpleText("Grant/Revoke License", "Slawer.Mayor:R20", 725, intH * 0.5, color_white, 1, 1)
		end

		local btnGrantRevoke = vgui.Create("DImageButton", pnl)
		btnGrantRevoke:SetSize(20, 20)
		btnGrantRevoke:SetPos(725 - btnGrantRevoke:GetWide() * 0.5, 10)
		btnGrantRevoke:SetImage("materials/slawer/mayor/licenses.png")
		function btnGrantRevoke:Think()
			if IsValid(v) then
				btnGrantRevoke:SetColor(v:getDarkRPVar("HasGunlicense") && Slawer.Mayor.Colors.LightGrey || color_white)
			end
		end
		function btnGrantRevoke:DoClick()
			Slawer.Mayor:NetStart("ToggleGunLicense", {p = v})
		end

		intY = intY + 40
	end
	
	local header = vgui.Create("DPanel", pnlContent)
	header:SetSize(pnlContent:GetWide() - 40, 40)
	header:SetPos(20, 20)
	function header:Paint(intW, intH)
		surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
		surface.DrawRect(0, 0, intW, intH)

		surface.SetDrawColor(Slawer.Mayor.Colors.LightGrey)
		surface.DrawLine(0, intH - 1, intW, intH - 1)

		draw.SimpleText("#", "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("Citizen"), "Slawer.Mayor:R20", 245, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("HasGunLicense"), "Slawer.Mayor:R20", 500, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("GrantRevokeLicense"), "Slawer.Mayor:R20", 725, intH * 0.5, color_white, 1, 1)
	end
end]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/news/cl.lua",[=[
function Slawer.Mayor:ShowNews(pnlContent)
	local pnlBox = vgui.Create("DPanel", pnlContent)
	pnlBox:SetSize(pnlContent:GetWide() - 40, 40)
	pnlBox:SetPos(20, 20)
	pnlBox.Paint = nil

	local txtMessage = vgui.Create("Slawer.Mayor:DTextEntry", pnlBox)
	txtMessage:SetSize(pnlContent:GetWide() - 40, 40)
	txtMessage:SetPos(0, 0)
	txtMessage:SetPlaceholder(GetGlobalString("SMayor:News") == "" && Slawer.Mayor:L("News") || GetGlobalString("SMayor:News"))
	txtMessage:SetMaxChars(85)
	if not Slawer.Mayor.IsTooLowResolution then
		txtMessage:SetMaxChars(150)
		pnlBox:NoClipping(true)
	end

	local txtLength = vgui.Create("Slawer.Mayor:DTextEntry", pnlContent)
	txtLength:SetSize(pnlContent:GetWide() - 40, 40)
	txtLength:SetPos(20, 80)
	txtLength:SetPlaceholder(Slawer.Mayor:L("NewsDuration"))
	txtLength:SetMaxChars(15)

	local btnUpdate = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnUpdate:SetSize(pnlContent:GetWide() - 40, 40)
	btnUpdate:SetPos(20, 140)
	btnUpdate:SetText(Slawer.Mayor:L("Save"))
	function btnUpdate:DoClick()
		Slawer.Mayor:NetStart("UpdateNews", {message = txtMessage:GetText(), duration = tonumber(txtLength:GetValue())})
	end
end]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/policemen/cl.lua",[=[
function Slawer.Mayor:ShowPolicemen(pnlContent)
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 40)
	scroll:SetPos(20, 20)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(3.565) end

	local intY = 0

	for intID, p in pairs(player.GetAll()) do
		-- if p:isMayor() then continue end
		if not p:isCP() then continue end

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetPos(0, intY)
		pnl:SetSize(scroll:GetWide() - 20, Slawer.Mayor.IsTooLowResolution and 69 or 64)
		function pnl:Paint(intW, intH)
			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)
		end

		local avatar = vgui.Create("SpawnIcon", pnl)
		avatar:SetSize(64, 64)
		avatar:InvalidateLayout(true)
		avatar:SetModel(p:GetModel())
		function avatar:OnMousePressed()end
		function avatar:PaintOver()end

		local lblName = vgui.Create("DLabel", pnl)
		lblName:SetSize(275, 25)
		lblName:SetPos(75, 10)
		lblName:SetText(p:Nick())
		lblName:SetFont("Slawer.Mayor:R30")

		local lblJob = vgui.Create("DLabel", pnl)
		lblJob:SetSize(275, 25)
		lblJob:SetPos(75, 33)
		lblJob:SetText(team.GetName(p:Team()))
		lblJob:SetFont("Slawer.Mayor:R22")
		lblJob:SetTextColor(Slawer.Mayor.Colors.LightGrey)

		local btnDemote
		if (p:isCP() && not p:isMayor()) && Slawer.Mayor.CFG.MayorCanKickCP then
			btnDemote = vgui.Create("Slawer.Mayor:DButton", pnl)
			btnDemote:SetSize(48, 48)
			btnDemote:SetPos(pnl:GetWide() - btnDemote:GetWide() - 10, pnl:GetTall() * 0.5 - btnDemote:GetTall() * 0.5)
			btnDemote:SetImageButton(Material("materials/slawer/mayor/logout.png"), color_white, 24)
			btnDemote:SetBackgroundColor(ColorAlpha(color_black, 100))
			function btnDemote:DoClick()
				Slawer.Mayor:NetStart("KickCP", {cp = p})
			end
		end

		local txtBonus

		local btnBonus = vgui.Create("Slawer.Mayor:DButton", pnl)
		btnBonus:SetSize(48, 48)
		local intOffsetX = pnl:GetWide() - (IsValid(btnDemote) && btnDemote:GetWide() or -10) - 8 - btnBonus:GetWide() - 8
		btnBonus:SetPos(intOffsetX, pnl:GetTall() * 0.5 - btnBonus:GetTall() * 0.5)
		btnBonus:SetImageButton(Material("materials/slawer/mayor/gift.png"), color_white, 24)
		btnBonus:SetBackgroundColor(ColorAlpha(color_black, 100))
		function btnBonus:DoClick()
			if txtBonus:GetWide() == 0 then
				txtBonus:MoveTo(intOffsetX - 125 - 8, pnl:GetTall() * 0.5 - txtBonus:GetTall() * 0.5, 0.25)
				txtBonus:SizeTo(125, 30, 0.25)
				txtBonus:OnMousePressed()
			else
				txtBonus:MoveTo(intOffsetX - 8, pnl:GetTall() * 0.5 - txtBonus:GetTall() * 0.5, 0.25)
				txtBonus:SizeTo(0, 30, 0.25)
				txtBonus:OnMousePressed()
			
				if string.Trim(txtBonus:GetText()) != "" then
					Slawer.Mayor:NetStart("MoneyGift", {receiver = p, amount = tonumber(txtBonus:GetText())})
				end
				txtBonus:SetText("")
			end
		end


		txtBonus = vgui.Create("Slawer.Mayor:DTextEntry", pnl)
		txtBonus:SetSize(0, 30)
		txtBonus:SetPos(intOffsetX - 8, pnl:GetTall() * 0.5 - txtBonus:GetTall() * 0.5)
		txtBonus:SetPlaceholder(Slawer.Mayor:L("Amount"))

		intY = intY + pnl:GetTall() + 20
	end
end

Slawer.Mayor:NetReceive("SyncPolicemen", function()
	Slawer.Mayor:RefreshPanel("Policemen")
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/taxs/cl.lua",[=[
local matJob = Material("materials/slawer/mayor/businessman.png")

Slawer.Mayor.TaxesAverage = Slawer.Mayor.TaxesAverage or 0

function Slawer.Mayor:ShowTaxs(pnlContent)
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 100)
	scroll:SetPos(20, 20)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(3.725) end

	local intY = 0
	local intX = 0

	local tblTaxs = table.Copy(Slawer.Mayor.JobTaxs)

	for intID, tblJob in pairs(RPExtraTeams) do
		if Slawer.Mayor.CFG.TaxesBlacklist[tblJob.name] then continue end

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetPos(intX, intY)
		pnl:SetSize((scroll:GetWide() - 20) / 2 - 10, Slawer.Mayor.IsTooLowResolution and 73 or 64)
		local intSalary = Slawer.Mayor:L("Salary"):format(DarkRP.formatMoney(tblJob.salary))
		function pnl:Paint(intW, intH)
			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)

			surface.SetMaterial(matJob)
			surface.SetDrawColor(color_white)
			surface.DrawTexturedRect(15, intH * 0.5 - 16, 32, 32)

			draw.SimpleText(tblJob.name, "Slawer.Mayor:R20", 62, intH * 0.5 - 10, color_white, 0, 1)
			draw.SimpleText(intSalary, "Slawer.Mayor:R20", 62, intH * 0.5 + 10, color_white, 0, 1)
			draw.SimpleText("%", "Slawer.Mayor:B30", intW - 20, intH * 0.5, color_white, 2, 1)
		end

		local txtTax = vgui.Create("Slawer.Mayor:DTextEntry", pnl)
		txtTax:SetSize(40, 30)
		txtTax:SetPos(pnl:GetWide() - txtTax:GetWide() - 40, pnl:GetTall() * 0.5 - 15)
		txtTax:SetValue(Slawer.Mayor.JobTaxs[intID] or 0)
		txtTax:SetFont("Slawer.Mayor:B30")
		function txtTax:OnValueChange(txt)
			tblTaxs[intID] = tonumber(txt)
			if tonumber(txt) && tonumber(txt) > Slawer.Mayor.CFG.MaxTax then
				self:SetText(Slawer.Mayor.CFG.MaxTax)
				if IsValid(Slawer.Mayor.FakeTextEntry) then
					Slawer.Mayor.FakeTextEntry:SetText(Slawer.Mayor.CFG.MaxTax)
				end
				tblTaxs[intID] = tonumber(txt)
				return
			end
		end
		function txtTax:OnEnter()
			self:SetValue(math.Clamp(tonumber(self:GetValue() or 0) or 0, 0, 100))
		end
		
		intX = intX == 0 && (scroll:GetWide() - 20) / 2 + 10 || 0
		if intX == 0 then
			intY = intY + pnl:GetTall() + 20
		end
	end

	local btnSave = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnSave:SetSize(pnlContent:GetWide() - 40, 45)
	btnSave:SetPos(20, pnlContent:GetTall() - 20 - btnSave:GetTall())
	btnSave:SetText(Slawer.Mayor:L("Save"))
	function btnSave:DoClick()
		Slawer.Mayor:NetStart("UpdateTaxs", tblTaxs)
	end
end

Slawer.Mayor:NetReceive("SyncTaxs", function(tbl)
	Slawer.Mayor.JobTaxs = tbl
	local intSum = 0
	local iCount = 0
	for k, v in pairs(tbl) do
		if Slawer.Mayor.CFG.TaxesBlacklist[team.GetName(k)] then continue end
		
		iCount = iCount + 1
		intSum = intSum + v
	end
	
	Slawer.Mayor.TaxesAverage = math.Round(intSum / iCount)

	Slawer.Mayor:RefreshPanel("Taxs")
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/taxs/sh.lua",[=[
Slawer.Mayor.JobTaxs = {}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/wanted/cl.lua",[=[
local matWanted = Material("materials/slawer/mayor/exclamation.png")

function Slawer.Mayor:ShowWanted(pnlContent)
	local btnNew = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnNew:SetSize(pnlContent:GetWide() - 40, 40)
	btnNew:SetPos(pnlContent:GetWide() * 0.5 - btnNew:GetWide() * 0.5, pnlContent:GetTall() - btnNew:GetTall() - 20)
	btnNew:SetText(Slawer.Mayor:L("StartAWantedNotice"))
	-- btnNew:SetFont("Slawer.Mayor:R30")
	-- btnNew:SetBackgroundColor(Slawer.Mayor.Colors.DarkGrey)
	function btnNew:DoClick()
		Slawer.Mayor:ShowNewWanted(pnlContent)
	end

	
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 100)
	scroll:SetPos(20, 20)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(3.12) end

	local intY = 0
	for k, p in pairs(player.GetAll()) do
		if not p:getDarkRPVar("wanted") then continue end

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide() - 20, 60)
		pnl:SetPos(0, intY)
		function pnl:Paint(intW, intH)
			if not p || not IsValid(p) then
				self:Remove()
				return
			end

			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(matWanted)
			surface.DrawTexturedRect(20, intH * 0.5 - 16, 32, 32)

			draw.SimpleText(p:Nick(), "Slawer.Mayor:R22", 73, intH * 0.5, color_white, 0, 1)
			-- draw.SimpleText(strDate, "Slawer.Mayor:R22", intW - 240, intH * 0.5, color_white, 2, 1)
		end

		local btnEnd = vgui.Create("Slawer.Mayor:DButton", pnl)
		btnEnd:SetSize(200, 32)
		btnEnd:SetPos(pnl:GetWide() - btnEnd:GetWide() - 20, pnl:GetTall() * 0.5 - btnEnd:GetTall() * 0.5)
		btnEnd:SetText(Slawer.Mayor:L("Cancel"))
		btnEnd:SetBackgroundColor(Slawer.Mayor.Colors.Red)
		function btnEnd:DoClick()
			RunConsoleCommand("darkrp", "unwanted", p:UserID())
		end

		intY = intY + pnl:GetTall() + 18
	end
end

function Slawer.Mayor:ShowNewWanted(pnlContent)
	pnlContent:Clear()

	local btnBack = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnBack:SetSize(100, 32)
	btnBack:SetPos(20, 20)
	btnBack:SetText(Slawer.Mayor:L("Back"))
	btnBack:SetBackgroundColor(Slawer.Mayor.Colors.DarkGrey)
	function btnBack:DoClick()
		pnlContent:Clear()
		Slawer.Mayor:ShowWanted(pnlContent)
	end

	local txtReason = vgui.Create("Slawer.Mayor:DTextEntry", pnlContent)
	txtReason:SetSize(pnlContent:GetWide() - 160, 32)
	txtReason:SetPos(140, 20)
	txtReason:SetText(Slawer.Mayor:L("Reason"))

	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 132)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(1.68) end
	scroll:SetPos(20, 112)

	local intY = 0
	for k, v in pairs(player.GetAll()) do
		if v:getDarkRPVar("wanted") then continue end

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide() - 20, 42)
		pnl:SetPos(0, intY)
		pnl.back = intY % 84 == 0 and Slawer.Mayor.Colors.Grey or Slawer.Mayor.Colors.DarkGrey
		function pnl:Paint(intW, intH)
			if not IsValid(v) then
				self:Remove()
				return
			end

			surface.SetDrawColor(self.back)
			surface.DrawRect(0, 0, intW, intH)

			draw.SimpleText(v:EntIndex(), "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
			draw.SimpleText(v:Nick(), "Slawer.Mayor:R20", 280, intH * 0.5, color_white, 1, 1)
		end

		local btnStart = vgui.Create("DImageButton", pnl)
		btnStart:SetSize(20, 20)
		btnStart:SetPos(650 - btnStart:GetWide() * 0.5, 10)
		btnStart:SetImage("materials/slawer/mayor/warrants.png")
		btnStart:SetColor(color_white)
		function btnStart:Think()
		end
		function btnStart:DoClick()
			RunConsoleCommand("darkrp", "wanted", v:UserID(), txtReason:GetText())
		end

		intY = intY + pnl:GetTall()
	end
	
	local header = vgui.Create("DPanel", pnlContent)
	header:SetSize(pnlContent:GetWide() - 40, 40)
	header:SetPos(20, 72)
	function header:Paint(intW, intH)
		surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
		surface.DrawRect(0, 0, intW, intH)

		surface.SetDrawColor(Slawer.Mayor.Colors.LightGrey)
		surface.DrawLine(0, intH - 1, intW, intH - 1)

		draw.SimpleText("#", "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("Citizen"), "Slawer.Mayor:R20", 280, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("StartAWantedNotice"), "Slawer.Mayor:R20", 650, intH * 0.5, color_white, 1, 1)
	end
end

hook.Add("DarkRPVarChanged", "Slawer.Mayor:Wanted:DarkRPVarChanged", function(p, var, old, new)
	if var == "wanted" and old == true then
		Slawer.Mayor.WantedNumber = Slawer.Mayor.WantedNumber or 0
		Slawer.Mayor.WantedList = Slawer.Mayor.WantedList or {}

		Slawer.Mayor:RefreshPanel("Wanted")

		Slawer.Mayor.WantedNumber = math.Clamp(Slawer.Mayor.WantedNumber - 1, 0, math.huge)
		for k, v in pairs(Slawer.Mayor.WantedList) do
			if v.p == p then
				table.remove(Slawer.Mayor.WantedList, k)
				break
			end
		end
	elseif var == "wantedReason" then
		if not IsValid(p) or not p:IsPlayer() then return end

		Slawer.Mayor.WantedNumber = Slawer.Mayor.WantedNumber or 0
		Slawer.Mayor.WantedList = Slawer.Mayor.WantedList or {}

		Slawer.Mayor:RefreshPanel("Wanted")
		
		if new != nil then
			Slawer.Mayor.WantedNumber = Slawer.Mayor.WantedNumber + 1
			table.insert(Slawer.Mayor.WantedList, {p = p, sid = (p:SteamID() or 0), reason = new, uid = p:UserID()})
		else
			for k, v in pairs(Slawer.Mayor.WantedList) do
				if v.p == p then
					Slawer.Mayor.WantedNumber = math.Clamp(Slawer.Mayor.WantedNumber - 1, 0, math.huge)
					table.remove(Slawer.Mayor.WantedList, k)
					break
				end
			end
		end
	end
end)

gameevent.Listen( "player_disconnect" )
hook.Add( "player_disconnect", "Slawer:Mayor:player_disconnect", function( data )
	local steamid = data.networkid
	local uid = data.userid
	
	for k, v in pairs(Slawer.Mayor.WantedList) do
		if v.sid == steamid or v.uid == uid then
			Slawer.Mayor.WantedNumber = Slawer.Mayor.WantedNumber - 1
			table.remove(Slawer.Mayor.WantedList, k)
			break
		end
	end
end )]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/warrants/cl.lua",[=[
local matWarrant = Material("materials/slawer/mayor/warrants.png")

function Slawer.Mayor:ShowWarrants(pnlContent)
	local btnNew = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnNew:SetSize(pnlContent:GetWide() - 40, 40)
	btnNew:SetPos(pnlContent:GetWide() * 0.5 - btnNew:GetWide() * 0.5, pnlContent:GetTall() - btnNew:GetTall() - 20)
	btnNew:SetText(Slawer.Mayor:L("StartASearchWarrant"))
	-- btnNew:SetFont("Slawer.Mayor:R30")
	-- btnNew:SetBackgroundColor(Slawer.Mayor.Colors.DarkGrey)
	function btnNew:DoClick()
		Slawer.Mayor:ShowNewWarrant(pnlContent)
	end

	
	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 100)
	scroll:SetPos(20, 20)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(3.12) end

	local intY = 0
	for p, v in pairs(Slawer.Mayor.WarrantsList) do
	-- for k, p in pairs(player.GetAll()) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide() - 20, 60)
		pnl:SetPos(0, intY)
		function pnl:Paint(intW, intH)
			if not p || not IsValid(p) then
				self:Remove()
				return
			end

			surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
			surface.DrawRect(0, 0, intW, intH)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(matWarrant)
			surface.DrawTexturedRect(20, intH * 0.5 - 16, 32, 32)

			local intTime = math.Round(v.endDate - CurTime()) or 0
			local intMins, intSecs = os.date("%M", intTime or 0), os.date("%S", intTime or 0)
			local strDate = Slawer.Mayor:L("EndsIn"):format(intMins or 0, intSecs or 0) or ""

			draw.SimpleText(p:Nick(), "Slawer.Mayor:R22", 73, intH * 0.5, color_white, 0, 1)
			draw.SimpleText(strDate, "Slawer.Mayor:R22", intW - 240, intH * 0.5, color_white, 2, 1)
		end

		local btnEnd = vgui.Create("Slawer.Mayor:DButton", pnl)
		btnEnd:SetSize(200, 32)
		btnEnd:SetPos(pnl:GetWide() - btnEnd:GetWide() - 20, pnl:GetTall() * 0.5 - btnEnd:GetTall() * 0.5)
		btnEnd:SetText(Slawer.Mayor:L("Cancel"))
		btnEnd:SetBackgroundColor(Slawer.Mayor.Colors.Red)
		function btnEnd:DoClick()
			LocalPlayer():ConCommand("darkrp unwarrant " .. p:UserID())
		end

		intY = intY + pnl:GetTall() + 18
	end
end

function Slawer.Mayor:ShowNewWarrant(pnlContent)
	pnlContent:Clear()

	local btnBack = vgui.Create("Slawer.Mayor:DButton", pnlContent)
	btnBack:SetSize(100, 32)
	btnBack:SetPos(20, 20)
	btnBack:SetText(Slawer.Mayor:L("Back"))
	btnBack:SetBackgroundColor(Slawer.Mayor.Colors.DarkGrey)
	function btnBack:DoClick()
		pnlContent:Clear()
		Slawer.Mayor:ShowWarrants(pnlContent)
	end

	local txtReason = vgui.Create("Slawer.Mayor:DTextEntry", pnlContent)
	txtReason:SetSize(pnlContent:GetWide() - 160, 32)
	txtReason:SetPos(140, 20)
	txtReason:SetText(Slawer.Mayor:L("Reason"))

	local scroll = vgui.Create("Slawer.Mayor:DScrollPanel", pnlContent)
	scroll:SetSize(pnlContent:GetWide() - 40 + 20, pnlContent:GetTall() - 132)
	if Slawer.Mayor.IsTooLowResolution then scroll:SetLowResValue(1.68) end
	scroll:SetPos(20, 112)

	local intY = 0
	for k, v in pairs(player.GetAll()) do
		if Slawer.Mayor.WarrantsList[v] then continue end

		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetSize(scroll:GetWide() - 20, 42)
		pnl:SetPos(0, intY)
		pnl.back = intY % 84 == 0 and Slawer.Mayor.Colors.Grey or Slawer.Mayor.Colors.DarkGrey
		function pnl:Paint(intW, intH)
			if not IsValid(v) then
				self:Remove()
				return
			end

			surface.SetDrawColor(self.back)
			surface.DrawRect(0, 0, intW, intH)

			draw.SimpleText(v:EntIndex(), "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
			draw.SimpleText(v:Nick(), "Slawer.Mayor:R20", 280, intH * 0.5, color_white, 1, 1)
		end

		local btnStart = vgui.Create("DImageButton", pnl)
		btnStart:SetSize(20, 20)
		btnStart:SetPos(650 - btnStart:GetWide() * 0.5, 10)
		btnStart:SetImage("materials/slawer/mayor/warrants.png")
		btnStart:SetColor(color_white)
		function btnStart:Think()
		end
		function btnStart:DoClick()
			RunConsoleCommand("darkrp", "warrant", v:UserID(), txtReason:GetText())
		end

		intY = intY + pnl:GetTall()
	end
	
	local header = vgui.Create("DPanel", pnlContent)
	header:SetSize(pnlContent:GetWide() - 40, 40)
	header:SetPos(20, 72)
	function header:Paint(intW, intH)
		surface.SetDrawColor(Slawer.Mayor.Colors.DarkGrey)
		surface.DrawRect(0, 0, intW, intH)

		surface.SetDrawColor(Slawer.Mayor.Colors.LightGrey)
		surface.DrawLine(0, intH - 1, intW, intH - 1)

		draw.SimpleText("#", "Slawer.Mayor:R20", 30, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("Citizen"), "Slawer.Mayor:R20", 280, intH * 0.5, color_white, 1, 1)
		draw.SimpleText(Slawer.Mayor:L("StartASearchWarrant"), "Slawer.Mayor:R20", 650, intH * 0.5, color_white, 1, 1)
	end
end

Slawer.Mayor:NetReceive("SyncWarrants", function(tbl)
	Slawer.Mayor.WarrantsList = tbl

	Slawer.Mayor:RefreshPanel("Warrants")
end)]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/modules/warrants/sh.lua",[=[
Slawer.Mayor.WarrantsList = Slawer.Mayor.WarrantsList or {}]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/shared/networking.lua",[=[
if SERVER then util.AddNetworkString("Slawer.Mayor") end

Slawer.Mayor.NetsList = Slawer.Mayor.NetsList or {}

function Slawer.Mayor:NetReceive(strName, fnCallback)
	Slawer.Mayor.NetsList[strName] = fnCallback
end

function Slawer.Mayor:NetStart(strName, tblToSend, pTo)
	net.Start("Slawer.Mayor")
		net.WriteString(strName)
		net.WriteTable(tblToSend or {})
	if SERVER then
		if pTo then
			net.Send(pTo)
		else
			net.Broadcast()
		end
	else
		net.SendToServer()
	end
end

net.Receive("Slawer.Mayor", function(len, pSender)
	-- net delay
	if SERVER then
		-- Garde anti-DoS : on rejette les messages anormalement gros AVANT toute
		-- désérialisation. 131072 bits = 16 Ko, très au-dessus de tout payload
		-- légitime (le plus gros, UpdateTaxs, fait ~2 Ko sur un gros serveur).
		-- (à monter si vous avez un nombre de jobs vraiment hors-norme)
		if len > 131072 then return end

		pSender.lastMayorNetSent = pSender.lastMayorNetSent or 0
		if pSender.lastMayorNetSent > CurTime() then return end
		pSender.lastMayorNetSent = CurTime() + 0.2
	end

	local strName = net.ReadString()

	-- On vérifie le net AVANT net.ReadTable() : un nom inconnu ne coûte plus
	-- une désérialisation complète de la table.
	local fnCallback = Slawer.Mayor.NetsList[strName]
	if !fnCallback then return end

	local tblToSend = net.ReadTable() or {}

	if SERVER then
		fnCallback(pSender, tblToSend)
	else
		fnCallback(tblToSend)
	end
end)

--[[
	Serverside:

	Slawer.Mayor:NetReceive(string UniqueName, function(player Sender, table Information)
	end)

	Slawer.Mayor:NetStart(string UniqueName, table Parameters, pTo)


	Clientside:

	Slawer.Mayor:NetReceive(string UniqueName, function(table Information)
	end)

	Slawer.Mayor:NetStart(string UniqueName, table Parameters)
]]--]=])
A("addons/opti_gms_maire/lua/","slawer_mayor/shared/util.lua",[=[
Slawer.Mayor.Colors = {
	Blue = Color(40, 116, 166),
	LightGrey = Color(125, 125, 125),
	Grey = Color(44, 47, 51),
	DarkGrey = Color(35, 39, 42),
	Red = Color(192, 57, 43),
	Green = Color(39, 174, 96),
	Black = Color(25, 25, 25),
}

function Slawer.Mayor:HasAccess(pPlayer)
	return pPlayer:isMayor()
end]=])
A("addons/opti_gms_police_rank/lua/","tbfy_jobranks/cl_jobranks.lua",[=[

JBR_OwnData = JBR_OwnData or {}

net.Receive("jobranks_UpdatePT", function()
    local Playtime, Team = net.ReadFloat(), net.ReadFloat()

	JBR_OwnData[Team] = Playtime
end)

local JRConf = JobRanksConfig
if JRConf.HUD then
--[[
    HUD des grades. Style "Epure" depuis le 13/12/2026 (plus de capsule) : une seule
    ligne sans fond, en bas au centre :
      trait de couleur, nom du grade, rang (3/8), barre fine de progression,
      grade suivant et temps de jeu restant (ou "Grade maximum" / "sur promotion").
    Une montee en grade affiche "PROMOTION !" quelques secondes, le trait clignote.
    Position : JobRanksConfig.UIW (50 = centre). En bas (UIH = 100), la ligne se range
    avec les autres affichages du bas de l'ecran (Sunset.Epure.Pile : conteneur, braquage).
]]
local K = {
    Fond = Color(13, 16, 36, 225),
    Trait = Color(255, 255, 255, 22),
    Texte = Color(238, 240, 255),
    Gris = Color(154, 160, 195),
    Ambre = Color(255, 177, 85),
    Orange = Color(255, 122, 72),
    Rose = Color(255, 77, 109),
    Vert = Color(46, 230, 168),
    Vide = Color(52, 55, 72),
}

-- Polices Montserrat du HUD (lib Sunset si presente, sinon equivalent local)
local tPolices = {}
local function Police(sGraisse, iTaille)
    local sCle = sGraisse .. iTaille
    if tPolices[sCle] then return tPolices[sCle] end
    local sNom
    if Sunset and Sunset.CreateFont then sNom = Sunset:CreateFont(sGraisse, iTaille) end
    if not sNom then
        sNom = "JBR_" .. sCle
        surface.CreateFont(sNom, { font = "Montserrat " .. sGraisse, size = math.Round(iTaille / 1920 * ScrW()), weight = 600, extended = true })
    end
    tPolices[sCle] = sNom
    return sNom
end
hook.Add("OnScreenSizeChanged", "JBR_Polices", function() tPolices = {} end)

local function X(v) return math.Round(v / 1920 * ScrW()) end

local function Duree(f)
    f = math.max(0, math.floor(f))
    local h, m = math.floor(f / 3600), math.floor(f % 3600 / 60)
    if h > 0 then return h .. " h " .. string.format("%02d", m) end
    if m > 0 then return m .. " min" end
    return "< 1 min"
end

local cMelange = Color(0, 0, 0)
local function Melange(a, b, t)
    cMelange.r, cMelange.g, cMelange.b, cMelange.a = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), 255
    return cMelange
end

-- Montee en grade : detectee cote client (le grade change pour la meme table)
local iDernierRang, iDerniereTable, fPromotion = nil, nil, -100

hook.Add("HUDPaint", "DrawRanksInfo", function()
    local E = Sunset and Sunset.Epure
    if not E then return end
    local Player = LocalPlayer()
    if not IsValid(Player) or not Player:Alive() then return end
    local Jobrank = Player:GetJobRank()
    local Job = Player:GetJobRankTableID()
    local JobRankTbl = JobRanks[Job]
    if not (Jobrank > 0 and JobRankTbl and JBR_OwnData[Job]) then return end

    local fNow = RealTime()
    if iDerniereTable == Job and iDernierRang and Jobrank > iDernierRang then
        fPromotion = fNow
        surface.PlaySound("garrysmod/save_load4.wav")
    end
    iDernierRang, iDerniereTable = Jobrank, Job

    -- progression vers le grade suivant
    local bMax = Jobrank >= JobRankTbl.MaxJobRank
    local bManuel = not bMax and (JobRankTbl.DisableProgression or JobRankTbl.DisableTimeProgression
        or (JobRankTbl.RankDisableProgression and JobRankTbl.RankDisableProgression[Jobrank + 1]))
    local fFrac, fReste = 1, 0
    if not bMax then
        local fJoue = JBR_OwnData[Job] or 0
        local fDebut = JobRankTbl.ReqRanks[Jobrank] or 0
        local fFin = JobRankTbl.ReqRanks[Jobrank + 1] or fDebut
        fFrac = math.Clamp((fJoue - fDebut) / math.max(fFin - fDebut, 1), 0, 1)
        fReste = fFin - fJoue
    end

    -- mise en page : une ligne
    local sw, sh = ScrW(), ScrH()
    local fPromo = math.Clamp(1 - (fNow - fPromotion) / 5, 0, 1)
    local sGrade = Player:GetJobRankName()
    local sRang = Jobrank .. "/" .. JobRankTbl.MaxJobRank
    local sSuiv, sTemps
    if bMax then
        sSuiv = "Grade maximum"
    elseif bManuel then
        sSuiv, sTemps = JobRankTbl.NameRanks[Jobrank + 1] or "", "sur promotion"
    else
        sSuiv, sTemps = JobRankTbl.NameRanks[Jobrank + 1] or "", "dans " .. Duree(fReste)
    end
    local sPromo = fPromo > 0 and "PROMOTION !" or nil
    local fGrade, fRang, fSuiv = Police("Bold", 17), Police("Bold", 13), Police("Bold", 15)
    local wPromo = sPromo and (E.Largeur(sPromo, fGrade) + X(10)) or 0
    local wGrade, wRang, wSuiv = E.Largeur(sGrade, fGrade), E.Largeur(sRang, fRang), E.Largeur(sSuiv, fSuiv)
    local wTemps = sTemps and (E.Largeur(sTemps, fSuiv) + X(6)) or 0
    local wBarre, hBarre = X(70), math.max(3, X(4))
    local wTrait, h = math.max(3, X(3)), X(24)
    local w = wTrait + X(10) + wPromo + wGrade + X(7) + wRang + (bMax and 0 or (X(14) + wBarre)) + X(14) + wSuiv + wTemps

    local x = math.Round(math.Clamp((sw - w) * (JRConf.UIW / 100), X(10), sw - w - X(10)))
    local y
    if JRConf.UIH >= 100 then
        y = E.Pile("bc", "grade", 1, h)
    else
        y = math.Round(math.Clamp((sh - h - X(18)) * (JRConf.UIH / 100), X(10), sh - h - X(18)))
    end
    local cy = y + h / 2
    local cAccent = bMax and K.Vert or K.Ambre

    -- le trait clignote pendant une promotion
    E.Trait(x, y, h, cAccent, fPromo > 0 and (0.45 + 0.55 * math.abs(math.sin(fNow * 6))) or 1)
    x = x + wTrait + X(10)
    if sPromo then
        E.Texte(sPromo, fGrade, x, cy, K.Ambre)
        x = x + wPromo
    end
    E.Texte(sGrade, fGrade, x, cy, K.Texte)
    x = x + wGrade + X(7)
    E.Texte(sRang, fRang, x, cy + X(1), E.cGris)
    x = x + wRang + X(14)
    if not bMax then
        E.Barre(x, cy - hBarre / 2, wBarre, hBarre, fFrac, Melange(K.Ambre, K.Rose, fFrac))
        x = x + wBarre + X(14)
    end
    E.Texte(sSuiv, fSuiv, x, cy, bMax and K.Vert or E.cGris)
    if sTemps then E.Texte(sTemps, fSuiv, x + wSuiv + X(6), cy, K.Ambre) end
end)
end

//Recommend moving this piece of code over to cl_hud.lua
//If you don't know how, contact me and I'll help out
//it's the code that draws Jobrank Name
local plyMeta = FindMetaTable("Player")

local colors = {}
colors.black = Color(0, 0, 0, 255)
colors.blue = Color(0, 0, 255, 255)
colors.brightred = Color(200, 30, 30, 255)
colors.darkred = Color(0, 0, 70, 100)
colors.darkblack = Color(0, 0, 0, 200)
colors.gray1 = Color(0, 0, 0, 155)
colors.gray2 = Color(51, 58, 51,100)
colors.red = Color(255, 0, 0, 255)
colors.white = Color(255, 255, 255, 255)
colors.white1 = Color(255, 255, 255, 200)

local Page = Material("icon16/page_white_text.png")

plyMeta.drawPlayerInfo = function(self)
    local pos = self:EyePos()

    pos.z = pos.z + 10 -- The position we want is a bit above the position of the eyes
    pos = pos:ToScreen()
    if not self:getDarkRPVar("wanted") then
        -- Move the text up a few pixels to compensate for the height of the text
        pos.y = pos.y - 50
    end

	local Jobrank = self:GetJobRank()
	local plyTeam = self:Team()

    if GAMEMODE.Config.showname then
        -- Skin BAC porte : ni prefixe de grade ni icone de grade (voir sh_jobranks.lua)
        local bMasque = self:JBR_GradeMasque()
        local nick  = bMasque and self:JBR_NomSansGrade() or self:Nick()

		draw.DrawNonParsedText(nick, "DarkRPHUD2", pos.x + 1, pos.y + 1, colors.black, 1)
		draw.DrawNonParsedText(nick, "DarkRPHUD2", pos.x, pos.y, RPExtraTeams[plyTeam] and RPExtraTeams[plyTeam].color or team.GetColor(plyTeam) , 1)

	    local IconMaterial = not bMasque and self:GetJobRankIcon()
	    if IconMaterial then
			surface.SetFont("DarkRPHUD2")
			local TW, TH = surface.GetTextSize(nick)
			surface.SetMaterial(IconMaterial)
			surface.SetDrawColor(255,255,255,255)
			surface.DrawTexturedRect(pos.x - TW/2 - 17, pos.y, 16, 16)
	    end
	end

    if GAMEMODE.Config.showhealth then
        local health = DarkRP.getPhrase("health", self:Health())
        draw.DrawNonParsedText(health, "DarkRPHUD2", pos.x + 1, pos.y + 21, colors.black, 1)
        draw.DrawNonParsedText(health, "DarkRPHUD2", pos.x, pos.y + 20, colors.white1, 1)
    end

    -- le "job" DarkRP contient le nom du grade (ShowJobType = 2) : cache aussi en BAC
    if GAMEMODE.Config.showjob and not self:JBR_GradeMasque() then
        local teamname = self:getDarkRPVar("job") or team.GetName(self:Team())
		draw.DrawNonParsedText(teamname, "DarkRPHUD2", pos.x + 1, pos.y + 41, colors.black, 1)
		draw.DrawNonParsedText(teamname, "DarkRPHUD2", pos.x, pos.y + 40, colors.white1, 1)
    end

    if self:getDarkRPVar("HasGunlicense") then
        surface.SetMaterial(Page)
        surface.SetDrawColor(255,255,255,255)
        surface.DrawTexturedRect(pos.x-16, pos.y + 60, 32, 32)
    end
end

-- Vocal : le panneau du jeu de base (nom de celui qui parle) affiche Nick(), donc le grade.
-- En tenue BAC on y remet le nom sans grade (voir sh_jobranks.lua). Setup ET Think, car le
-- panneau rafraichit son texte a chaque frame.
local function JBR_PatchVoiceNotify()
    local tPanel = vgui.GetControlTable("VoiceNotify")
    if not tPanel or tPanel.JBR_NomBAC then return end
    tPanel.JBR_NomBAC = true

    local function NomSansGrade(pnl)
        local ply = pnl.ply
        if IsValid(ply) and IsValid(pnl.LabelName) and ply:JBR_GradeMasque() then
            local sNom = ply:JBR_NomSansGrade()
            if pnl.LabelName:GetText() ~= sNom then pnl.LabelName:SetText(sNom) end
        end
    end

    -- Setup(ply, playerIndex) depuis la maj GMod : on fait suivre TOUS les arguments, sinon
    -- plyIndex reste nil -> erreur "Unknown Player" .. nil quand le joueur n'est plus valide.
    local fcSetup, fcThink = tPanel.Setup, tPanel.Think
    function tPanel:Setup(ply, ...)
        if fcSetup then fcSetup(self, ply, ...) end
        NomSansGrade(self)
    end
    function tPanel:Think(...)
        if fcThink then fcThink(self, ...) end
        NomSansGrade(self)
    end
end
JBR_PatchVoiceNotify()
hook.Add("InitPostEntity", "JBR_TenueBAC_Vocal", JBR_PatchVoiceNotify)
]=])

